// «دعاء الركوب» in the car and the traveller's notice (owner 2026-11-29), the parts that run in Dart.
//
// The phone's own code does what must work while the app is closed:
//  * Android (android/.../CarDua.kt, TravelAlert.kt): the car's Bluetooth connecting plays the dua in a
//    short media service; low-power position updates post the traveller's notice.
//  * iPhone (ios/Runner/AppDelegate.swift): an App Intent «دعاء الركوب» the Shortcuts app runs when CarPlay
//    or the car's Bluetooth connects; region monitoring around home posts the traveller's notice.
// This side keeps their settings in step, plays the dua when CarPlay / Android Auto open the app's lists,
// and checks the distance whenever the app opens.

import 'dart:async';
import 'dart:io';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:geolocator/geolocator.dart';

import '../domain/adhkar.dart' show AdhkarSession;
import '../domain/stories.dart';
import '../domain/travel.dart';
import '../l10n/app_localizations.dart';
import 'drive_mode.dart';
import 'location.dart';
import 'recitation.dart';
import 'settings.dart';

/// The duas' recordings ship inside the app; the player plays a copy in the app's storage.
class TravelDuas {
  TravelDuas({AssetBundle? bundle, Future<Directory> Function()? root}) : _bundle = bundle ?? rootBundle, _root = root;

  final AssetBundle _bundle;
  final Future<Directory> Function()? _root;
  Future<TravelContent>? _content;

  static const series = 'travel-duas';

  Future<TravelContent> load() async => _content ??= _bundle.loadString(TravelContent.asset).then(TravelContent.parse);

  static Episode episode(TravelDua d) => Episode(
    id: 'travel-${d.id}',
    titleAr: '${d.titleAr} · حصن المسلم',
    titleEn: '${d.titleEn} · Hisn al-Muslim',
    url: d.url,
    status: ReviewStatus.approved,
  );

  /// The bundled recording of an episode of [series] as a file (null for other series or no storage).
  Future<String?> file(String seriesId, String episodeId) async {
    if (seriesId != series || _root == null) return null;
    final c = await load();
    final d = c.dua(episodeId.replaceFirst('travel-', ''));
    if (d == null) return null;
    try {
      final dir = Directory('${(await _root()).path}/travel');
      if (!dir.existsSync()) dir.createSync(recursive: true);
      final f = File('${dir.path}/${d.asset.split('/').last}');
      if (!f.existsSync() || f.lengthSync() == 0) {
        final data = await _bundle.load(d.asset);
        await f.writeAsBytes(data.buffer.asUint8List(data.offsetInBytes, data.lengthInBytes), flush: true);
      }
      return f.path;
    } catch (e) {
      debugPrint('travel dua file: $e');
      return null;
    }
  }
}

/// Plays «دعاء الركوب» when the car opens the app (CarPlay connects, Android Auto lists the app), at most
/// once per ride, and sends the setting to the phone's own code (Bluetooth on Android, Shortcuts on iPhone).
class CarDuaController extends ChangeNotifier {
  CarDuaController({
    required this.settings,
    required this.narration,
    required this.drive,
    required this.duas,
    required this.clock,
    this.adhkarNow,
    MethodChannel? channel,
  }) : _channel = channel ?? const MethodChannel(channelName) {
    settings.addListener(_onSettings);
    _last = _key();
  }

  static const channelName = 'org.rattil.app/car_dua';

  final SettingsController settings;
  final NarrationController narration;
  final DriveModeController drive;
  final TravelDuas duas;
  final DateTime Function() clock;

  /// The adhkar of the time now (from today's prayer times); null: by the clock alone.
  final AdhkarSession Function()? adhkarNow;
  final MethodChannel _channel;
  String _last = '';
  Episode? _playing;

  String _key() => [
    settings.carDua,
    settings.carDuaClip,
    settings.carBluetooth.join(','),
    settings.locale.languageCode,
  ].join('|');

  void _onSettings() {
    final k = _key();
    if (k == _last) return;
    _last = k;
    unawaited(sync());
  }

  /// Sends the setting to the phone's own code.
  Future<void> sync() async {
    try {
      final c = await duas.load();
      final d = c.dua(settings.carDuaClip) ?? c.dua(TravelContent.rideId)!;
      final l = lookupAppLocalizations(settings.locale);
      await _channel.invokeMethod<void>('config', {
        'enabled': settings.carDua,
        'devices': [for (final x in settings.carBluetooth) x.split('|').last],
        'asset': d.asset,
        'title': d.title(settings.isArabic),
        'body': l.carDuaPlaying,
        'stop': l.carDuaStop,
        'gapMinutes': rideGap.inMinutes,
      });
    } on MissingPluginException {
      // tests, web
    } on PlatformException catch (e) {
      debugPrint('car dua config: $e');
    }
  }

  /// Android: the phone's paired Bluetooth devices («name|address»), after asking for the permission.
  Future<List<String>?> pairedDevices() async {
    try {
      final list = await _channel.invokeListMethod<String>('paired');
      return list;
    } on MissingPluginException {
      return null;
    } on PlatformException {
      return null;
    }
  }

  /// iPhone: opens the Shortcuts app (to add the «when CarPlay connects» automation).
  Future<bool> openShortcuts() async {
    try {
      return await _channel.invokeMethod<bool>('openShortcuts') ?? false;
    } catch (_) {
      return false;
    }
  }

  /// The car opened the app ([source]: 'carplay' or 'auto'). Plays the dua when on and due.
  Future<bool> onCarConnected(String source) async {
    if (!settings.carDua) return false;
    final now = clock();
    if (!rideDue(now, settings.carDuaLast)) return false;
    // Something chosen in the car already plays: leave it.
    if (narration.isPlaying || drive.isActive) return false;
    // The phone's own code keeps the same «once per ride» for the car's Bluetooth / the iPhone shortcut.
    if (!await _nativeTurn()) return false;
    await settings.setCarDuaLast(now);
    await play(settings.carDuaClip);
    return true;
  }

  Future<bool> _nativeTurn() async {
    try {
      return await _channel.invokeMethod<bool>('takeTurn', {'gapMinutes': rideGap.inMinutes}) ?? true;
    } on MissingPluginException {
      return true;
    } on PlatformException {
      return true;
    }
  }

  /// Plays one of the duas ([TravelContent.rideId], travelId, returnId).
  Future<void> play(String id) async {
    final c = await duas.load();
    final d = c.dua(id);
    if (d == null) return;
    final e = TravelDuas.episode(d);
    _playing = e;
    narration.removeListener(_onNarration);
    narration.addListener(_onNarration);
    await narration.playEpisode(TravelDuas.series, e, remember: false, playlist: [e]);
  }

  /// When the dua ends: the adhkar of the time, if chosen.
  void _onNarration() {
    final e = _playing;
    if (e == null) return;
    if (narration.episode?.id != e.id) {
      _playing = null;
      narration.removeListener(_onNarration);
      return;
    }
    if (narration.state == RecitationState.paused && narration.position == Duration.zero) {
      _playing = null;
      narration.removeListener(_onNarration);
      if (settings.carDuaThenAdhkar) unawaited(drive.start(adhkarNow?.call() ?? _byClock()));
    }
  }

  AdhkarSession _byClock() {
    final n = clock();
    final h = n.hour;
    return h >= 4 && h < 15 ? AdhkarSession.morning : AdhkarSession.evening;
  }

  @override
  void dispose() {
    settings.removeListener(_onSettings);
    narration.removeListener(_onNarration);
    super.dispose();
  }
}

/// Result of turning the traveller's notice on.
enum TravelPermission { always, whileUsing, denied }

/// The traveller's notice: home, the distance, and the phone's own background checks.
class TravelAlertController extends ChangeNotifier {
  TravelAlertController({
    required this.settings,
    required this.location,
    required this.duas,
    required this.homeDefault,
    MethodChannel? channel,
  }) : _channel = channel ?? const MethodChannel(channelName) {
    settings.addListener(_onSettings);
    _last = _key();
  }

  static const channelName = 'org.rattil.app/travel';

  final SettingsController settings;
  final LocationProvider location;
  final TravelDuas duas;

  /// The prayer-times city (lat, lng, Arabic and English names): home when none was chosen.
  final ({double lat, double lng, String nameAr, String nameEn}) Function() homeDefault;
  final MethodChannel _channel;
  String _last = '';

  /// The last distance from home found while the app was open (km), or null.
  double? lastKm;

  String _key() {
    final h = settings.travelHome;
    return [settings.travelAlert, settings.travelAirport, h?.lat, h?.lng, settings.locale.languageCode].join('|');
  }

  void _onSettings() {
    final k = _key();
    if (k == _last) return;
    _last = k;
    unawaited(sync());
  }

  ({double lat, double lng, String nameAr, String nameEn}) get home => settings.travelHome ?? homeDefault();

  String homeName(bool ar) {
    final h = home;
    return ar ? h.nameAr : h.nameEn;
  }

  /// Turns the notice on: home (if none yet), location «all the time», then the background checks.
  Future<TravelPermission> enable() async {
    final h = settings.travelHome ?? homeDefault();
    if (settings.travelHome == null) await settings.setTravelHome(h.lat, h.lng, h.nameAr, h.nameEn);
    final p = await askAlways();
    await settings.setTravelAlert(p != TravelPermission.denied);
    return p;
  }

  Future<void> disable() => settings.setTravelAlert(false);

  /// «دعاء السفر» at the airport: the same location «all the time» as the notice.
  Future<TravelPermission> enableAirport() async {
    final p = await askAlways();
    await settings.setTravelAirport(p != TravelPermission.denied);
    return p;
  }

  Future<void> disableAirport() => settings.setTravelAirport(false);

  /// Location permission for the background check (the system asks «while using» first, then «always»).
  Future<TravelPermission> askAlways() async {
    try {
      var p = await Geolocator.checkPermission();
      if (p == LocationPermission.denied) p = await Geolocator.requestPermission();
      if (p == LocationPermission.whileInUse) p = await Geolocator.requestPermission();
      return switch (p) {
        LocationPermission.always => TravelPermission.always,
        LocationPermission.whileInUse => TravelPermission.whileUsing,
        _ => TravelPermission.denied,
      };
    } catch (_) {
      return TravelPermission.denied;
    }
  }

  Future<TravelPermission> permission() async {
    try {
      return switch (await Geolocator.checkPermission()) {
        LocationPermission.always => TravelPermission.always,
        LocationPermission.whileInUse => TravelPermission.whileUsing,
        _ => TravelPermission.denied,
      };
    } catch (_) {
      return TravelPermission.denied;
    }
  }

  /// True unless the phone gives the app only an approximate position (Android 12+, iOS 14+).
  Future<bool> precise() async {
    try {
      return await Geolocator.getLocationAccuracy() != LocationAccuracyStatus.reduced;
    } catch (_) {
      return true;
    }
  }

  Future<void> openAppSettings() async {
    try {
      await Geolocator.openAppSettings();
    } catch (_) {}
  }

  /// Makes the current position home.
  Future<bool> setHomeHere(String Function(double lat, double lng, bool ar) nameOf) async {
    final r = await location.current();
    if (r is! LocationFound) return false;
    await settings.setTravelHome(r.lat, r.lng, nameOf(r.lat, r.lng, true), nameOf(r.lat, r.lng, false));
    return true;
  }

  /// Sends home and the notice's words to the phone's own code (it checks while the app is closed).
  Future<void> sync() async {
    try {
      final c = await duas.load();
      final h = home;
      final l = lookupAppLocalizations(settings.locale);
      await _channel.invokeMethod<void>('config', {
        'enabled': settings.travelAlert,
        'lat': h.lat,
        'lng': h.lng,
        'limitKm': c.distanceKm,
        'resetKm': travelResetKm,
        'title': l.travelNoticeTitle,
        // {km} and {city} are filled in by the phone when it posts the notice.
        'body': l.travelNoticeBody('{km}', settings.isArabic ? h.nameAr : h.nameEn),
        'arabicDigits': settings.isArabic,
        'channel': l.travelNoticeChannel,
        // «دعاء السفر» at an airport (airports.v1.json, OurAirports): the dua's own text as the notice.
        'airport': settings.travelAirport,
        'airportTitle': l.airportNoticeTitle,
        'airportBody': c.dua(TravelContent.travelId)?.text ?? '',
        'airportAsset': airportsAsset,
        // «هل أنت مسافر؟» at airports, stations (OpenStreetMap) and ports; «نعم» plays the travel dua.
        'stationsAsset': stationsAsset,
        // {place} is filled in by the phone.
        'askBody': l.travelAskBody('{place}'),
        'placeAirport': l.travelAskAirport,
        'placeStation': l.travelAskStation,
        'placePort': l.travelAskPort,
        'yes': l.travelAskYes,
        'no': l.travelAskNo,
        'travelAsset': c.dua(TravelContent.travelId)?.asset ?? 'assets/audio/travel/207.mp3',
        'travelTitle': l.travelAskDuaTitle,
      });
    } on MissingPluginException {
      // tests, web
    } on PlatformException catch (e) {
      debugPrint('travel config: $e');
    }
  }

  /// While the app is open: the distance now (the phone's own code posts the notice once per trip).
  Future<void> check() async {
    if (!settings.travelAlert && !settings.travelAirport) return;
    final r = await location.current();
    if (r is! LocationFound) return;
    final h = home;
    lastKm = distanceKm(h.lat, h.lng, r.lat, r.lng);
    notifyListeners();
    try {
      await _channel.invokeMethod<void>('position', {'lat': r.lat, 'lng': r.lng});
    } on MissingPluginException {
      // tests, web
    } on PlatformException catch (e) {
      debugPrint('travel position: $e');
    }
  }

  @override
  void dispose() {
    settings.removeListener(_onSettings);
    super.dispose();
  }
}
