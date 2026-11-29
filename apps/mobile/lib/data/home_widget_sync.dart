import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:home_widget/home_widget.dart';

import 'package:hijri/hijri_calendar.dart';

import '../app_services.dart';
import '../domain/dhikr_reminders.dart';
import '../domain/hijri.dart';
import '../domain/khatma.dart';
import '../domain/prayer_schedule.dart';
import '../domain/quran.dart';
import '../ui/prayer_model.dart';

/// Feeds the home-screen widget (Android: PrayerWidgetProvider, iOS: PrayerWidget):
/// seven days of prayer times and Hijri dates, so the widget keeps working when
/// the app is not opened. The small widget shows the next prayer, its time and a countdown; the wide
/// one adds the day, both dates and the six times (owner 2026-11-22).
class HomeWidgetSync {
  HomeWidgetSync(this.s);
  final AppServices s;

  static const appGroup = 'group.org.rattil.app';
  static const androidProvider = 'org.rattil.app.PrayerWidgetProvider';

  /// The medium widget (owner 2026-11-20): day, Hijri + Gregorian date, the six times, countdown.
  static const androidMediumProvider = 'org.rattil.app.PrayerWidgetMediumProvider';
  static const iosName = 'PrayerWidget';
  static const days = 7;

  /// The seven widgets added 2026-11-29 (owner approved the mockups in project-files _sync/new-widgets):
  /// Hijri date, ayah, dhikr, Mushaf + khatma, Ramadan and the Eids, the dhikr of the time, all times (large).
  /// Android receivers in org.rattil.app; on iPhone they are kinds of the same widget extension.
  static const androidExtraProviders = [
    'org.rattil.app.HijriDateWidget',
    'org.rattil.app.AyahWidget',
    'org.rattil.app.DhikrWidget',
    'org.rattil.app.MushafWidget',
    'org.rattil.app.SeasonsWidget',
    'org.rattil.app.TimeDhikrWidget',
    'org.rattil.app.AllTimesWidget',
  ];
  static const iosExtraKinds = [
    'HijriDateWidget',
    'AyahWidget',
    'DhikrWidget',
    'MushafWidget',
    'SeasonsWidget',
    'TimeDhikrWidget',
    'AllTimesWidget',
  ];

  /// Ayahs the ayah widget turns through (one an hour). Whole ayahs whose meaning stands alone, the text
  /// itself always comes from the bundled KFGQPC Mushaf text (owner rule: never written by us).
  /// [shortAyahs] fit the small widget.
  static const shortAyahs = [
    AyahRef(94, 5), AyahRef(94, 6), AyahRef(2, 152), AyahRef(20, 25), AyahRef(1, 2), AyahRef(93, 5), //
    AyahRef(15, 99), AyahRef(51, 56), AyahRef(23, 118), AyahRef(71, 10), AyahRef(55, 13), AyahRef(50, 18),
  ];
  static const longAyahs = [
    AyahRef(13, 28), AyahRef(2, 153), AyahRef(2, 186), AyahRef(2, 201), AyahRef(3, 8), AyahRef(3, 139), //
    AyahRef(7, 23), AyahRef(14, 7), AyahRef(14, 41), AyahRef(16, 128), AyahRef(25, 74), AyahRef(29, 69),
    AyahRef(33, 41), AyahRef(40, 60), AyahRef(47, 7), AyahRef(64, 11), AyahRef(2, 45), AyahRef(17, 24),
    AyahRef(18, 10),
  ];

  /// Longest ayah (characters) a bookmarked ayah may have to show in the medium widget.
  static const maxWidgetAyah = 200;

  /// Tests replace the platform calls.
  @visibleForTesting
  static Future<void> Function(String key, String value)? debugSave;

  String? _last;

  /// Duha prayer starts about a quarter of an hour after sunrise (when the sun has risen a spear's length).
  static const _duhaAfterSunrise = Duration(minutes: 15);

  static const _names = {
    'fajr': ('الفجر', 'Fajr'),
    'dhuhr': ('الظهر', 'Dhuhr'),
    'asr': ('العصر', 'Asr'),
    'maghrib': ('المغرب', 'Maghrib'),
    'isha': ('العشاء', 'Isha'),
  };

  /// The widget data as JSON (also used by the tests).
  String build() {
    final inputs = PrayerInputs.resolve(s.content, s.settings);
    final schedule = PrayerSchedule(s.content.calculator);
    final ar = s.settings.locale.languageCode != 'en';
    final today = PrayerSchedule.localDate(inputs.location, s.clock().toUtc());
    final iqama = s.settings.iqamaPlan;
    final out = <Map<String, Object?>>[];
    for (var i = -1; i < days; i++) {
      final d = today.add(Duration(days: i));
      final day = inputs.day(schedule, d, s.settings.adjustments);
      if (day == null) continue;
      final h = hijriFor(d, arabic: ar);
      out.add({
        'd': '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}',
        'h': ar ? '${h.day.toString().padLeft(2, '0')} ${h.monthName} ${h.year}' : '${h.day} ${h.monthName} ${h.year}',
        // Hijri day, month and year apart for the Hijri date widget.
        'hn': h.day,
        'hm': h.monthName,
        'hy': h.year,
        'p': [
          for (final e in _names.entries)
            [e.key, ar ? e.value.$1 : e.value.$2, day.day.utc[e.key]!.millisecondsSinceEpoch],
        ],
        // Sunrise for the medium widget's six times (it is shown, never counted down to).
        'sr': day.day.utc['sunrise']!.millisecondsSinceEpoch,
        // Iqama instants in the order of 'p' (owner 2026-11-22: the widgets count down to the iqama after the adhan).
        if (iqama != null)
          'iq': [
            for (final k in _names.keys) day.day.utc[k]!.add(Duration(minutes: iqama[k] ?? 0)).millisecondsSinceEpoch,
          ],
      });
    }
    // 'pal': the user's colour style, so the widgets use the app's colours (owner 2026-11-22).
    return jsonEncode({
      'v': 1,
      'lang': ar ? 'ar' : 'en',
      'c12': s.settings.clock12,
      'pal': s.settings.palette,
      'days': out,
      ...extras(today, ar),
    });
  }

  /// The data of the seven widgets of 2026-11-29 (everything but the prayer times).
  @visibleForTesting
  Map<String, Object?> extras(DateTime today, bool ar) {
    final q = s.content.quran;
    List<Object> ayah(AyahRef r) {
      final su = q.surah(r.surah);
      return [su.ayahs[r.ayah - 1], ar ? su.nameAr : su.translit, r.ayah, r.surah];
    }

    // The user's bookmarks instead of our list (setting «آية الويدجت من علاماتي»).
    final marked = [
      if (s.settings.widgetAyahFromBookmarks)
        for (final b in s.bookmarks.active)
          if (q.isValid(AyahRef(b.surah, b.ayah)) && q.surah(b.surah).ayahs[b.ayah - 1].length <= maxWidgetAyah)
            AyahRef(b.surah, b.ayah),
    ];
    final items = s.content.adhkar.items;
    final dhikr = [
      for (final d in dhikrReminderItems)
        if (d.index < items.length) [items[d.index].text, items[d.index].meta.count],
    ];
    final last = s.settings.lastRead;
    final k = s.khatma.current;
    Map<String, Object?>? mushaf;
    if (last != null && q.isValid(last)) {
      final page = q.pageOf(last);
      final su = q.surah(last.surah);
      mushaf = {'sn': ar ? su.nameAr : su.translit, 's': last.surah, 'a': last.ayah, 'pg': page, 'j': q.juzOf(last)};
    }
    Map<String, Object?>? khatma;
    if (k != null && !k.finished) {
      final w = k.wirdPages(k.done);
      khatma = {
        'n': k.name,
        'd': k.done,
        'w': k.wirds,
        'day': (daysBetween(k.startDate, today) + 1).clamp(1, k.wirds),
        'f': w.from,
        't': w.to,
        'pct': (k.fraction * 100).round(),
      };
    }
    return {
      'ays': [for (final r in marked.isNotEmpty ? marked : shortAyahs) ayah(r)],
      'aym': [
        for (final r in marked.isNotEmpty ? marked : [...longAyahs, ...shortAyahs]) ayah(r),
      ],
      'dk': dhikr,
      'mu': mushaf,
      'kh': khatma,
      'ss': seasons(today, ar),
    };
  }

  /// The next start of Ramadan, Eid al-Fitr and Eid al-Adha (and the one after, so the widget still
  /// counts right when the app is not opened for a while), as local dates "yyyy-mm-dd" (Umm al-Qura with
  /// the user's Hijri shift).
  @visibleForTesting
  List<List<Object>> seasons(DateTime today, bool ar) {
    final h = hijriFor(today, arabic: ar);
    final shift = clampHijriOffset(hijriOffsetDays);
    String iso(DateTime d) => '${d.year}-${d.month.toString().padLeft(2, '0')}-${d.day.toString().padLeft(2, '0')}';
    final out = <List<Object>>[];
    for (final e in const [
      ('ramadan', 9, 1, 'رمضان', 'Ramadan'),
      ('fitr', 10, 1, 'عيد الفطر', 'Eid al-Fitr'),
      ('adha', 12, 10, 'عيد الأضحى', 'Eid al-Adha'),
    ]) {
      final dates = <String>[];
      for (var y = h.year; y <= h.year + 2 && dates.length < 2; y++) {
        final g = HijriCalendar().hijriToGregorian(y, e.$2, e.$3);
        final local = DateTime(g.year, g.month, g.day - shift);
        if (!local.isBefore(DateTime(today.year, today.month, today.day))) dates.add(iso(local));
      }
      out.add([e.$1, ar ? e.$4 : e.$5, ...dates]);
    }
    return out;
  }

  /// Writes the data and refreshes the widget when anything changed.
  Future<void> sync({bool force = false}) async {
    try {
      final data = build();
      if (!force && data == _last) return;
      _last = data;
      final save = debugSave;
      if (save != null) {
        await save('rattil.widget', data);
        return;
      }
      if (kIsWeb) return;
      await HomeWidget.setAppGroupId(appGroup);
      await HomeWidget.saveWidgetData<String>('rattil.widget', data);
      await HomeWidget.updateWidget(qualifiedAndroidName: androidProvider, iOSName: iosName);
      if (defaultTargetPlatform == TargetPlatform.android) {
        await HomeWidget.updateWidget(qualifiedAndroidName: androidMediumProvider);
        for (final p in androidExtraProviders) {
          await HomeWidget.updateWidget(qualifiedAndroidName: p);
        }
      } else {
        for (final k in iosExtraKinds) {
          await HomeWidget.updateWidget(iOSName: k);
        }
      }
      // Android: redraw at every prayer (the next prayer and the highlight move) and after midnight.
      if (defaultTargetPlatform == TargetPlatform.android) {
        final now = s.clock();
        final prayerTimes = <DateTime>[
          for (final d in (jsonDecode(data)['days'] as List))
            for (final p in (d['p'] as List))
              if ((p[2] as int) > now.millisecondsSinceEpoch) DateTime.fromMillisecondsSinceEpoch(p[2] as int),
          for (final d in (jsonDecode(data)['days'] as List))
            for (final t in (d['iq'] as List? ?? const []))
              if ((t as int) > now.millisecondsSinceEpoch) DateTime.fromMillisecondsSinceEpoch(t),
        ];
        final times = <DateTime>{
          ...prayerTimes,
          for (var d = 1; d <= days; d++) DateTime(now.year, now.month, now.day + d, 0, 0, 5),
        }.toList()..sort();
        await HomeWidget.scheduleWidgetUpdates(times.take(100).toList(), qualifiedAndroidName: androidProvider);
        await HomeWidget.scheduleWidgetUpdates(times.take(100).toList(), qualifiedAndroidName: androidMediumProvider);
        // The dhikr of the time also changes 15 minutes after sunrise (Duha); the ayah and dhikr widgets turn
        // every hour on their own (updatePeriodMillis), the date ones after midnight.
        final duha = <DateTime>[
          for (final d in (jsonDecode(data)['days'] as List))
            if (d['sr'] is int && (d['sr'] as int) + _duhaAfterSunrise.inMilliseconds > now.millisecondsSinceEpoch)
              DateTime.fromMillisecondsSinceEpoch((d['sr'] as int) + _duhaAfterSunrise.inMilliseconds),
        ];
        final withDuha = ({...times, ...duha}.toList()..sort()).take(100).toList();
        for (final p in androidExtraProviders) {
          await HomeWidget.scheduleWidgetUpdates(withDuha, qualifiedAndroidName: p);
        }
      }
    } catch (e) {
      // No widget support (tests, desktop) or no widget placed: nothing to do.
      debugPrint('home widget: $e');
    }
  }
}
