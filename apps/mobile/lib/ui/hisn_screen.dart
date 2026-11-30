import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_services.dart';
import '../domain/adhkar.dart';
import '../l10n/app_localizations.dart';
import '../theme/design_tokens.dart';
import 'adhkar_screen.dart';
import 'adhkar_look.dart';
import 'dhikr_audio.dart';
import 'dhikr_hadith.dart';
import 'dhikr_tools.dart';
import 'l10n_ext.dart';
import 'review_notice.dart';
import 'adaptive.dart';
import 'r_icon.dart';
import 'travel_screen.dart' show TravelDuasScreen;

/// Hisn al-Muslim: chapter list with a filter.
class HisnScreen extends StatefulWidget {
  const HisnScreen({super.key, this.section, this.title});

  /// Opens filtered to one section (e.g. 'sleep'), titled [title].
  final String? section;
  final String? title;

  @override
  State<HisnScreen> createState() => _HisnScreenState();
}

const _daily = ['morningEvening', 'sleep', 'prayer', 'remembrance'];
const _duas = ['hardship', 'illness', 'travel', 'home', 'food', 'people', 'nature', 'hajj'];
const _icons = <String, RIconData>{
  'morningEvening': RIcons.sunHigh,
  'sleep': RIcons.moon,
  'prayer': RIcons.prayer,
  'remembrance': RIcons.beads,
  'hardship': RIcons.dua,
  'illness': RIcons.shield,
  'travel': RIcons.location,
  'home': RIcons.home,
  'food': RIcons.calendarCheck,
  'people': RIcons.kids,
  'nature': RIcons.sunrise,
  'hajj': RIcons.kaaba,
  'rideTravel': RIcons.car,
};

Widget _header(BuildContext context, String text) => Padding(
  padding: const EdgeInsets.fromLTRB(
    DesignTokens.spaceLg,
    DesignTokens.spaceMd,
    DesignTokens.spaceLg,
    DesignTokens.spaceXs,
  ),
  child: Text(
    text,
    style: Theme.of(
      context,
    ).textTheme.titleMedium?.copyWith(color: Theme.of(context).colorScheme.primary, fontWeight: FontWeight.w700),
  ),
);

class _CategoryTile extends StatelessWidget {
  const _CategoryTile({
    required this.id,
    required this.title,
    required this.count,
    required this.selected,
    required this.onTap,
  });
  final String id;
  final String title;
  final int count;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    return Card(
      key: Key('hisnSection-$id'),
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      color: selected ? scheme.primaryContainer : null,
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(14),
        side: BorderSide(color: selected ? scheme.primary : scheme.outlineVariant, width: selected ? 2 : 1),
      ),
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(DesignTokens.spaceSm),
          child: Row(
            children: [
              Container(
                width: 36,
                height: 36,
                decoration: BoxDecoration(color: scheme.primaryContainer, borderRadius: BorderRadius.circular(10)),
                alignment: Alignment.center,
                child: RIcon(_icons[id] ?? RIcons.dua, color: scheme.primary, size: 20),
              ),
              const SizedBox(width: DesignTokens.spaceSm),
              Expanded(
                child: Text(title, style: const TextStyle(fontWeight: FontWeight.w600, fontSize: 13.5), maxLines: 2),
              ),
              Text(context.num(count), style: TextStyle(color: scheme.primary, fontSize: 12)),
            ],
          ),
        ),
      ),
    );
  }
}

class _HisnScreenState extends State<HisnScreen> {
  String _filter = '';
  late String? _section = widget.section;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final s = context.services;
    final norm = s.content.normalizer;
    final q = norm.normalize(_filter);
    final sections = s.content.adhkar.sections;
    final inSection = sections.where((x) => x.id == _section).firstOrNull?.chapters;
    final chapters = [
      for (final c in s.content.adhkar.hisn)
        if ((inSection == null || inSection.contains(c.index + 1)) &&
            (q.isEmpty || norm.normalize(c.title).contains(q)))
          c,
    ];
    return Scaffold(
      appBar: AppBar(title: Text(widget.title ?? l.adhkarHisn)),
      body: ReadableWidth(
        child: Column(
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(DesignTokens.spaceLg, DesignTokens.spaceSm, DesignTokens.spaceLg, 0),
              child: TextField(
                key: const Key('hisnFilter'),
                decoration: InputDecoration(labelText: l.adhkarHisnSearch, prefixIcon: const RIcon(RIcons.search)),
                onChanged: (v) => setState(() => _filter = v),
              ),
            ),
            if (!context.isArabic) ReviewNotice(l.adhkarArabicOnly),
            Expanded(
              child: ListView(
                key: const Key('hisnList'),
                padding: const EdgeInsets.only(bottom: DesignTokens.spaceXl),
                children: [
                  // Owner 2026-11-29: the categories of the adhkar section live here, in two groups (the
                  // daily adhkar and the duas); a category opens its chapters below, «الكل» shows them all.
                  if (sections.isNotEmpty && q.isEmpty && widget.section == null)
                    Column(
                      key: const Key('hisnSections'),
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        for (final (title, ids) in [(l.adhkarDaily, _daily), (l.adhkarDuas, _duas)]) ...[
                          _header(context, title),
                          Padding(
                            padding: const EdgeInsets.symmetric(horizontal: DesignTokens.spaceLg),
                            child: LayoutBuilder(
                              builder: (context, c) {
                                final cols = c.maxWidth >= 640 ? 3 : 2;
                                final w = (c.maxWidth - DesignTokens.spaceSm * (cols - 1)) / cols;
                                return Wrap(
                                  spacing: DesignTokens.spaceSm,
                                  runSpacing: DesignTokens.spaceSm,
                                  children: [
                                    for (final id in ids)
                                      if (sections.where((x) => x.id == id).firstOrNull case final sec?)
                                        SizedBox(
                                          width: w,
                                          child: _CategoryTile(
                                            id: id,
                                            title: hisnSectionName(l, id),
                                            count: sec.chapters.length,
                                            selected: _section == id,
                                            onTap: () => setState(() => _section = _section == id ? null : id),
                                          ),
                                        ),
                                    // Owner 2026-11-30: the riding, travel and return duas with their recordings
                                    // belong with the duas (not on the home screen).
                                    if (ids == _duas)
                                      SizedBox(
                                        width: w,
                                        child: _CategoryTile(
                                          id: 'rideTravel',
                                          title: l.carDuasTitle,
                                          count: 3,
                                          selected: false,
                                          onTap: () => Navigator.of(context).push(
                                            MaterialPageRoute<void>(builder: (_) => const TravelDuasScreen()),
                                          ),
                                        ),
                                      ),
                                  ],
                                );
                              },
                            ),
                          ),
                        ],
                      ],
                    ),
                  Row(
                    children: [
                      Expanded(
                        child: _header(
                          context,
                          _section == null ? l.adhkarHubAllChapters : hisnSectionName(l, _section!),
                        ),
                      ),
                      if (_section != null && widget.section == null)
                        Padding(
                          padding: const EdgeInsetsDirectional.only(
                            end: DesignTokens.spaceLg,
                            top: DesignTokens.spaceMd,
                          ),
                          child: ActionChip(
                            key: const Key('hisnSection-all'),
                            label: Text(l.hisnSectionAll),
                            onPressed: () => setState(() => _section = null),
                          ),
                        ),
                    ],
                  ),
                  if (chapters.isEmpty)
                    Padding(
                      padding: const EdgeInsets.all(DesignTokens.spaceLg),
                      child: Center(child: Text(l.quranNoResults)),
                    ),
                  for (final c in chapters)
                    ListTile(
                      key: Key('hisn-${c.index}'),
                      leading: CircleAvatar(
                        backgroundColor: Theme.of(context).colorScheme.secondaryContainer,
                        foregroundColor: Theme.of(context).colorScheme.onSecondaryContainer,
                        child: Text(context.num(c.index + 1)),
                      ),
                      title: Text(c.title, textDirection: TextDirection.rtl),
                      subtitle: Text(l.adhkarHisnCount(context.num(c.items.length))),
                      onTap: () => Navigator.of(
                        context,
                      ).push(MaterialPageRoute<void>(builder: (_) => HisnChapterScreen(chapter: c))),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class HisnChapterScreen extends StatefulWidget {
  const HisnChapterScreen({super.key, required this.chapter});
  final HisnChapter chapter;

  @override
  State<HisnChapterScreen> createState() => _HisnChapterScreenState();
}

class _HisnChapterScreenState extends State<HisnChapterScreen> {
  HisnChapter get chapter => widget.chapter;

  /// Taps per dhikr in the one-per-page view (kept here so a counter scrolled away keeps its count).
  late final List<int> _taps = List.filled(chapter.items.length, 0);
  late final List<int> _targets = [for (final t in chapter.items) countStatedIn(t)];
  final _autoExit = AdhkarAutoExit();

  bool _isDone(int i) => _taps[i] >= _targets[i];

  void _tap(int i) {
    HapticFeedback.selectionClick();
    setState(() => _taps[i] = _isDone(i) ? 0 : _taps[i] + 1);
  }

  @override
  void dispose() {
    _autoExit.dispose();
    super.dispose();
  }

  Widget _item(BuildContext context, int i) {
    final l = context.l10n;
    final source = l.adhkarShareSourceChapter(chapter.title, context.num(chapter.index + 1));
    return Card(
      key: Key('hisnItem-$i'),
      margin: const EdgeInsets.fromLTRB(DesignTokens.spaceLg, DesignTokens.spaceMd, DesignTokens.spaceLg, 0),
      child: Padding(
        padding: const EdgeInsets.fromLTRB(DesignTokens.spaceLg, DesignTokens.spaceLg, DesignTokens.spaceLg, 0),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              dhikrShown(chapter.items[i], tashkeel: context.services.settings.adhkarTashkeel),
              textDirection: TextDirection.rtl,
              style: dhikrStyle(context),
            ),
            const SizedBox(height: DesignTokens.spaceSm),
            DhikrAudioUrl(
              pick: (m) => m.forHisn(chapter.index, i),
              builder: (context, url) => Center(child: DhikrListenButton(url: url, compact: true)),
            ),
            if (context.services.settings.adhkarCards)
              HisnCounter(key: Key('hisnCounter-$i'), target: _targets[i], count: _taps[i], onTap: () => _tap(i)),
            Wrap(
              alignment: WrapAlignment.end,
              children: [
                DhikrHadithButton(key: Key('hisnHadith-$i'), pick: (m) => m.forHisn(chapter.index, i)),
                CopyButton(text: chapter.items[i]),
                DhikrActions(
                  text: chapter.items[i],
                  source: source,
                  where: '$source · ${context.num(i + 1)}',
                  keyPrefix: 'hisn$i',
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final settings = context.services.settings;
    final l = context.l10n;
    return StopDhikrAudioOnExit(
      child: AdhkarLook(
        child: Scaffold(
          appBar: AppBar(
            title: Text(chapter.title, textDirection: TextDirection.rtl),
            actions: const [AdhkarViewToggle(), AdhkarSettingsButton(view: false)],
          ),
          body: ReadableWidth(
            child: ListenableBuilder(
              listenable: settings,
              builder: (context, _) {
                // Counters exist only in the one-per-page view; there, finishing the last one goes back.
                _autoExit.update(
                  this.context,
                  complete:
                      settings.adhkarCards && _taps.isNotEmpty && Iterable<int>.generate(_taps.length).every(_isDone),
                  celebrate: l.adhkarDoneAll,
                  onAgain: () => setState(() => _taps.fillRange(0, _taps.length, 0)),
                );
                final offline = DhikrOfflineFor(
                  group: 'hisn-${chapter.index}',
                  pick: (m) => [for (var i = 0; i < chapter.items.length; i++) m.forHisn(chapter.index, i)],
                );
                return settings.adhkarCards
                    ? Column(
                        children: [
                          offline,
                          Expanded(
                            child: CardPager(
                              count: chapter.items.length,
                              builder: _item,
                              onIndex: (_) => unawaited(DhikrPlayer.instance.stop()),
                            ),
                          ),
                        ],
                      )
                    : ListView(
                        key: const Key('hisnChapter'),
                        padding: const EdgeInsets.only(bottom: DesignTokens.spaceXl),
                        children: [offline, for (var i = 0; i < chapter.items.length; i++) _item(context, i)],
                      );
              },
            ),
          ),
        ),
      ),
    );
  }
}

/// UI label of a Hisn section id (hisn-sections.json).
String hisnSectionName(AppLocalizations l, String id) => switch (id) {
  'remembrance' => l.hisnSectionRemembrance,
  'morningEvening' => l.hisnSectionMorningEvening,
  'sleep' => l.hisnSectionSleep,
  'prayer' => l.hisnSectionPrayer,
  'home' => l.hisnSectionHome,
  'food' => l.hisnSectionFood,
  'travel' => l.hisnSectionTravel,
  'hardship' => l.hisnSectionHardship,
  'illness' => l.hisnSectionIllness,
  'nature' => l.hisnSectionNature,
  'people' => l.hisnSectionPeople,
  'hajj' => l.hisnSectionHajj,
  _ => id,
};

/// Tap counter under a Hisn al-Muslim dhikr in the one-per-page view (target from the text, else 1).
/// The count lives in the chapter screen, so it survives paging and tells the screen when all are done.
class HisnCounter extends StatelessWidget {
  const HisnCounter({super.key, required this.target, required this.count, required this.onTap});
  final int target;
  final int count;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final done = count >= target;
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: DesignTokens.spaceMd),
      child: Center(
        child: InkResponse(
          onTap: onTap,
          radius: 70,
          child: Container(
            width: 120,
            height: 120,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: done ? scheme.primary : scheme.primaryContainer,
              border: Border.all(color: scheme.secondary.withValues(alpha: 0.6), width: 4),
            ),
            child: done
                ? RIcon(RIcons.check, size: 48, color: scheme.onPrimary)
                : Text(
                    '${context.num(count)} / ${context.num(target)}',
                    style: TextStyle(fontSize: 26, fontWeight: FontWeight.w700, color: scheme.onPrimaryContainer),
                  ),
          ),
        ),
      ),
    );
  }
}
