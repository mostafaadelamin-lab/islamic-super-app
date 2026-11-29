import 'dart:async';

import 'package:flutter/material.dart';

import '../app_services.dart';
import '../data/location.dart';
import '../data/shortcuts.dart';
import '../domain/adhkar.dart';
import '../domain/quran.dart';
import '../domain/tasbih.dart';

import 'adaptive.dart';
import 'adhkar_screen.dart';
import 'audio_widgets.dart';
import 'help_screen.dart';
import 'hisn_screen.dart';
import 'khatma_screen.dart';
import 'widgets.dart' show openSurah;
import 'stories_screen.dart' show NarrationBar;
import 'home_screen.dart';
import 'locate.dart';
import 'l10n_ext.dart';
import 'more_screen.dart';
import 'parent_gate.dart';
import 'prayer_screen.dart';
import 'videos_home_screen.dart';
import 'surah_list_screen.dart';
import 'tasbih_screen.dart';
import 'r_icon.dart';
import 'shell_back.dart';
import 'travel_screen.dart' show DuaScreen, TravelerScreen;

/// Bottom navigation (a side rail on tablets): Home, Quran, Prayer, Adhkar, Videos, More.
/// The recitation mini player sits above the bar while audio is active.
class HomeShell extends StatefulWidget {
  const HomeShell({super.key});

  @override
  State<HomeShell> createState() => HomeShellState();
}

class HomeShellState extends State<HomeShell> {
  int _index = 0;
  int get index => _index;

  /// The tabs opened before this one, newest last (owner 2026-11-24: back goes to the page before, not
  /// always Home). Home clears it, so back from Home leaves the app as before.
  final List<int> _history = [];

  void select(int i) {
    if (i == _index) return;
    setState(() {
      if (i == 0) {
        _history.clear();
      } else {
        _history
          ..remove(i)
          ..add(_index);
      }
      _index = i;
    });
  }

  /// Back to the tab opened before this one (Home when there is none).
  void back() {
    if (_index == 0) return;
    setState(() => _index = _history.isEmpty ? 0 : _history.removeLast());
  }

  @override
  void initState() {
    super.initState();
    shortcutRequests.addListener(_onShortcut);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      _onShortcut();
      if (!mounted) return;
      unawaited(_promptsAtStart());
      // Prayer times and the place name follow the phone's position (the
      // "automatic location" setting, on by default) unless a city was picked.
      final s = context.services;
      if (s.settings.autoLocation && (s.settings.cityNeverChosen || s.settings.cityId == 'gps')) {
        unawaited(locateAndSave(s, keepMethod: true).catchError((Object _) => const LocationUnavailable()));
      } else {
        // A place name that failed earlier (no network) or was saved by older rules.
        unawaited(refreshPlaceName(s).catchError((Object _) {}));
      }
    });
  }

  /// One dialog at most per start: the iPhone alarm offer first, else the share suggestion.
  Future<void> _promptsAtStart() async {
    if (await maybeOfferAdhanAlarm(context)) return;
    if (mounted) await maybeShowSharePrompt(context, isoDay(context.services.clock()));
  }

  @override
  void dispose() {
    shortcutRequests.removeListener(_onShortcut);
    super.dispose();
  }

  /// Opens the section of a home-screen shortcut.
  void _onShortcut() {
    final type = shortcutRequests.value;
    if (type == null || !mounted) return;
    shortcutRequests.value = null;
    switch (type) {
      case 'quran':
        select(1);
      case 'prayer':
        select(2);
      case 'adhkar':
        select(3);
      case 'reels':
        select(4);
      case 'tasbih':
        Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const TasbihScreen()));
      case 'khatma':
        Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const KhatmaScreen()));
      // The traveller's notice (owner 2026-11-29) and «دعاء الركوب» when it could not play by itself.
      case 'traveler':
        Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const TravelerScreen()));
      case 'dua:ride' || 'dua:travel' || 'dua:return':
        final id = type.substring(4);
        unawaited(context.services.carDua?.play(id));
        Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => DuaScreen(duaId: id)));
      case 'adhkar:morning' || 'adhkar:evening':
        select(3);
        final session = type == 'adhkar:evening' ? AdhkarSession.evening : AdhkarSession.morning;
        Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => AdhkarSessionScreen(initial: session)));
      default:
        // Home-screen widgets (owner 2026-11-29): 'ayah:<surah>:<ayah>' and 'hisn:<section>'.
        final p = type.split(':');
        if (p.length == 3 && p[0] == 'ayah') {
          final s = int.tryParse(p[1]), a = int.tryParse(p[2]);
          if (s != null && a != null && context.services.content.quran.isValid(AyahRef(s, a))) {
            select(1);
            unawaited(openSurah(context, s, ayah: a));
          }
        } else if (p.length == 2 && p[0] == 'hisn') {
          select(3);
          final title = hisnSectionTitle(context, p[1]);
          Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => HisnScreen(section: p[1], title: title),
            ),
          );
        }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final body = switch (_index) {
      0 => HomeScreen(onSelectTab: select),
      1 => const SurahListScreen(),
      2 => const PrayerScreen(),
      3 => const AdhkarScreen(),
      // Parent lock: children use the app (Google Play Families policy, owner 2026-11-20).
      4 => const ParentGate(child: VideosHomeScreen()),
      _ => const MoreScreen(),
    };
    // A back arrow on every tab but Home; it and the phone's back button return to the tab opened
    // before (Home when there is none), and only Home leaves the app.
    final tab = ShellBack(goHome: _index == 0 ? null : back, child: body);
    final content = PopScope(
      canPop: _index == 0,
      onPopInvokedWithResult: (didPop, _) {
        if (!didPop) back();
      },
      child: tab,
    );
    final items = [
      (RIcons.home, RIcons.home, l.navHome),
      (RIcons.quran, RIcons.quran, l.navQuran),
      (RIcons.prayer, RIcons.prayer, l.navPrayer),
      (RIcons.dua, RIcons.dua, l.navAdhkar),
      (RIcons.reels, RIcons.reels, l.navVideos),
      (RIcons.more, RIcons.more, l.navMore),
    ];
    if (Adaptive.isWide(context)) {
      // Tablets and landscape: a side rail, the tab centred at a comfortable width,
      // and the mini player under the content.
      final extended = Adaptive.isExpanded(context);
      return Scaffold(
        body: SafeArea(
          child: Row(
            children: [
              NavigationRail(
                key: const Key('navRail'),
                selectedIndex: _index,
                onDestinationSelected: select,
                extended: extended,
                labelType: extended ? NavigationRailLabelType.none : NavigationRailLabelType.all,
                destinations: [
                  for (final (icon, selected, label) in items)
                    NavigationRailDestination(icon: RIcon(icon), selectedIcon: RIcon(selected), label: Text(label)),
                ],
              ),
              const VerticalDivider(width: 1),
              Expanded(
                child: Column(
                  children: [
                    Expanded(
                      child: ReadableWidth(maxWidth: Adaptive.tabWidth, child: content),
                    ),
                    const NarrationBar(),
                    const MiniPlayer(),
                  ],
                ),
              ),
            ],
          ),
        ),
      );
    }
    return Scaffold(
      body: content,
      bottomNavigationBar: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          // Owner (2026-11-11): a story keeps playing after leaving its page, so its player
          // (play/pause/stop) stays on the main screens too.
          const NarrationBar(),
          const MiniPlayer(),
          NavigationBar(
            key: const Key('navBar'),
            labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
            selectedIndex: _index,
            onDestinationSelected: select,
            destinations: [
              for (final (icon, selected, label) in items)
                NavigationDestination(icon: RIcon(icon), selectedIcon: RIcon(selected), label: label),
            ],
          ),
        ],
      ),
    );
  }
}

/// iPhone with iOS 26+, once (owner 2026-11-26): the adhan now rings as ONE notification with its first
/// 30 s, so offer the system alarm that rings the whole adhan (also one notification, even on silent).
/// Returns whether the dialog was shown.
Future<bool> maybeOfferAdhanAlarm(BuildContext context) async {
  final s = context.services;
  final p = s.adhan.parts;
  final st = s.settings;
  if (p == null || st.adhanAlarmOffered || st.adhanIosAlarm || !st.adhanEnabled || st.adhanSound != 'adhan') {
    return false;
  }
  final state = await p.alarmState();
  if (state != 'notDetermined' || !context.mounted) return false;
  await st.setAdhanAlarmOffered();
  if (!context.mounted) return false;
  final l = context.l10n;
  final yes = await showDialog<bool>(
    context: context,
    builder: (context) => AlertDialog(
      key: const Key('adhanAlarmOffer'),
      icon: const RIcon(RIcons.alarm),
      title: Text(l.adhanAlarmOfferTitle),
      content: Text(l.adhanAlarmOfferBody),
      actions: [
        TextButton(
          key: const Key('adhanAlarmOfferLater'),
          onPressed: () => Navigator.of(context).pop(false),
          child: Text(l.helpNotNow),
        ),
        FilledButton(
          key: const Key('adhanAlarmOfferYes'),
          onPressed: () => Navigator.of(context).pop(true),
          child: Text(l.setupAlarmAction),
        ),
      ],
    ),
  );
  if (yes == true && await p.requestAlarms() == 'authorized') {
    await st.setAdhanIosAlarm(true);
    await s.adhan.sync(force: true);
  }
  return true;
}

/// Title of a Hisn al-Muslim section a home-screen widget opens.
String hisnSectionTitle(BuildContext context, String id) {
  final l = context.l10n;
  return switch (id) {
    'sleep' => l.hisnSectionSleep,
    'prayer' => l.hisnSectionPrayer,
    'morningEvening' => l.adhkarMorningTitle,
    _ => l.hisnSectionRemembrance,
  };
}
