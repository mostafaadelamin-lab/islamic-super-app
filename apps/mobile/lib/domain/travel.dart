// «دعاء الركوب» when the phone connects to the car, and the traveller's notice (owner 2026-11-29).
//
// Every text comes from a published source (tools/travel_build.py): the duas from «حصن المسلم» with its
// recordings, the hadith from Sahih Muslim 686, the explanation and the distance from Ibn Baz's fatwas in
// «الرخص الشرعية». Only titles and the decisions below (when to notify, when to play) are ours.
import 'dart:convert';
import 'dart:math' as math;

import 'adhkar.dart' show AdhkarSession;

/// One of the duas (riding, travelling, returning) with its recording.
class TravelDua {
  const TravelDua({
    required this.id,
    required this.titleAr,
    required this.titleEn,
    required this.text,
    required this.url,
    required this.asset,
    required this.sourceAr,
    required this.sourceEn,
  });

  final String id;
  final String titleAr;
  final String titleEn;

  /// «حصن المسلم» as published with the recording (verbatim).
  final String text;

  /// The recording online (hisnmuslim.com) and its copy inside the app.
  final String url;
  final String asset;
  final String sourceAr;
  final String sourceEn;

  String title(bool ar) => ar ? titleAr : titleEn;
  String source(bool ar) => ar ? sourceAr : sourceEn;

  factory TravelDua.fromJson(Map<String, dynamic> j) => TravelDua(
    id: j['id'] as String,
    titleAr: j['titleAr'] as String,
    titleEn: j['titleEn'] as String,
    text: j['text'] as String,
    url: j['url'] as String,
    asset: j['asset'] as String,
    sourceAr: j['sourceAr'] as String,
    sourceEn: j['sourceEn'] as String,
  );
}

class TravelContent {
  const TravelContent({
    required this.distanceKm,
    required this.duas,
    required this.hadith,
    required this.hadithSourceAr,
    required this.hadithSourceEn,
    required this.hadithUrl,
    required this.explain,
    required this.topics,
  });

  static const asset = 'assets/content/travel.v1.json';
  static const rideId = 'ride';
  static const travelId = 'travel';
  static const returnId = 'return';

  /// Ibn Baz: «يقدر بثمانين كيلو» (fatwa 10143).
  final int distanceKm;
  final List<TravelDua> duas;

  /// Sahih Muslim 686 (from the Companion on).
  final String hadith;
  final String hadithSourceAr;
  final String hadithSourceEn;
  final String hadithUrl;

  /// Ibn Baz fatwa ids shown as the simple explanation (their text is in «الرخص الشرعية»).
  final List<int> explain;

  /// «الرخص الشرعية» topics the traveller page links to.
  final List<String> topics;

  TravelDua? dua(String id) => duas.where((d) => d.id == id).firstOrNull;

  factory TravelContent.parse(String raw) {
    final j = jsonDecode(raw) as Map<String, dynamic>;
    final h = j['hadith'] as Map<String, dynamic>;
    return TravelContent(
      distanceKm: j['distanceKm'] as int,
      duas: [for (final d in j['duas'] as List) TravelDua.fromJson(d as Map<String, dynamic>)],
      hadith: h['text'] as String,
      hadithSourceAr: h['sourceAr'] as String,
      hadithSourceEn: h['sourceEn'] as String,
      hadithUrl: h['url'] as String,
      explain: [for (final x in j['explain'] as List) x as int],
      topics: [for (final x in j['topics'] as List) x as String],
    );
  }
}

/// Back within this distance of home, the trip is over: the next trip notifies again. Far below the travel
/// distance, so moving around its edge does not notify twice.
const travelResetKm = 25;

/// The dua is not played again when the car connects again within this time (a stop on the way).
const rideGap = Duration(minutes: 30);

/// Great-circle distance in km.
double distanceKm(double lat1, double lng1, double lat2, double lng2) {
  const r = 6371.0;
  double rad(double d) => d * math.pi / 180;
  final dLat = rad(lat2 - lat1);
  final dLng = rad(lng2 - lng1);
  final a =
      math.sin(dLat / 2) * math.sin(dLat / 2) +
      math.cos(rad(lat1)) * math.cos(rad(lat2)) * math.sin(dLng / 2) * math.sin(dLng / 2);
  return 2 * r * math.asin(math.min(1, math.sqrt(a)));
}

enum TripStep { none, notify, reset }

/// What a new position means: the first time beyond [limitKm] on a trip → notify; back near home → a new trip.
/// The same rule runs on the phone in the background (TravelAlert.kt, AppDelegate.swift TravelMonitor).
TripStep tripStep({required double km, required bool notified, required int limitKm}) {
  if (!notified && km >= limitKm) return TripStep.notify;
  if (notified && km <= travelResetKm) return TripStep.reset;
  return TripStep.none;
}

/// True when the dua may play now: never played, or the last time was more than [gap] ago.
bool rideDue(DateTime now, DateTime? last, {Duration gap = rideGap}) => last == null || now.difference(last) >= gap;

/// The adhkar of the time (owner 2026-11-29): morning from Fajr until Asr, evening after Asr (and at
/// night until Fajr). [fajr] and [asr] are today's times in the same clock as [now].
AdhkarSession sessionAt(DateTime now, {required DateTime fajr, required DateTime asr}) =>
    !now.isBefore(fajr) && now.isBefore(asr) ? AdhkarSession.morning : AdhkarSession.evening;

/// Rounds a distance for the notice («نحو ٩٢ كم»).
int roundKm(double km) => km.round();

/// Airports with scheduled flights (OurAirports, public domain; tools/airports_build.py): [iata, lat, lng, radius km].
const airportsAsset = 'assets/content/airports.v1.json';

class Airport {
  const Airport(this.iata, this.lat, this.lng, this.radiusKm);
  final String iata;
  final double lat;
  final double lng;
  final double radiusKm;

  static List<Airport> parse(String raw) => [
    for (final a in (jsonDecode(raw) as Map<String, dynamic>)['airports'] as List)
      Airport(a[0] as String, (a[1] as num).toDouble(), (a[2] as num).toDouble(), (a[3] as num).toDouble()),
  ];
}

/// The airport the phone is at, or null. The same rule runs on the phone (TravelAlert.kt, TravelMonitor).
Airport? airportAt(List<Airport> airports, double lat, double lng) {
  for (final a in airports) {
    if ((a.lat - lat).abs() > 0.2 || (a.lng - lng).abs() > 0.3) continue;
    if (distanceKm(a.lat, a.lng, lat, lng) <= a.radiusKm) return a;
  }
  return null;
}

/// Intercity bus/microbus stations and ports (OpenStreetMap, ODbL; tools/stations_build.py):
/// [osm id, lat, lng, radius km, kind 'b' station | 'p' port].
const stationsAsset = 'assets/content/stations.v1.json';

enum TravelPlaceKind { airport, station, port }

/// A place where «هل أنت مسافر؟» is asked (owner 2026-11-30): airport, travel station or port.
class TravelPlace {
  const TravelPlace(this.id, this.lat, this.lng, this.radiusKm, this.kind);
  final String id;
  final double lat;
  final double lng;
  final double radiusKm;
  final TravelPlaceKind kind;

  static List<TravelPlace> parseStations(String raw) => [
    for (final a in (jsonDecode(raw) as Map<String, dynamic>)['stations'] as List)
      TravelPlace(
        'osm:${a[0]}',
        (a[1] as num).toDouble(),
        (a[2] as num).toDouble(),
        (a[3] as num).toDouble(),
        a[4] == 'p' ? TravelPlaceKind.port : TravelPlaceKind.station,
      ),
  ];

  static List<TravelPlace> fromAirports(List<Airport> airports) => [
    for (final a in airports) TravelPlace(a.iata, a.lat, a.lng, a.radiusKm, TravelPlaceKind.airport),
  ];
}

/// The travel place at [lat], [lng], or null. A station or port needs a precise position ([precise]):
/// it is a few hundred metres across. The same rule runs on the phone (TravelAlert.kt, TravelMonitor).
TravelPlace? placeAt(List<TravelPlace> places, double lat, double lng, {bool precise = true}) {
  for (final a in places) {
    if ((a.lat - lat).abs() > 0.2 || (a.lng - lng).abs() > 0.3) continue;
    if (a.kind != TravelPlaceKind.airport && !precise) continue;
    if (distanceKm(a.lat, a.lng, lat, lng) <= a.radiusKm) return a;
  }
  return null;
}
