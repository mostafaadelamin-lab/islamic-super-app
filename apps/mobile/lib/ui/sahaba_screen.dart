import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_services.dart';
import '../build_flags.dart';
import '../domain/lessons.dart';
import '../domain/sahaba.dart';
import '../domain/stories.dart';
import '../theme/app_theme.dart';
import '../theme/design_tokens.dart';
import 'adaptive.dart';
import 'audio_widgets.dart';
import 'in_app_doc_screen.dart';
import 'l10n_ext.dart';
import 'lessons_screen.dart' show loadLessons, lessonEpisode;
import 'play_origin.dart';
import 'r_icon.dart';
import 'stories_screen.dart' show NarrationBar, InlineNarrationPlayer;
import 'story_screen.dart';

Future<SahabaCatalog>? _cache;

/// The stories file (3 MB), read once per run.
Future<SahabaCatalog> loadSahaba() =>
    _cache ??= rootBundle.loadString('assets/content/sahaba.v1.json').then(SahabaCatalog.parse);

/// Test hook: replaces the catalog.
void debugSetSahaba(SahabaCatalog c) => _cache = Future.value(c);

/// Quizzes the owner has not reviewed yet are shown only in test builds, marked «قيد المراجعة».
bool quizVisible(Quiz? q) => q != null && (q.approved || !kStoreBuild);

String _norm(String s) => s
    .replaceAll(RegExp('[ً-ْٰـ]'), '')
    .replaceAll(RegExp('[أإآٱ]'), 'ا')
    .replaceAll('ى', 'ي')
    .replaceAll('ة', 'ه')
    .toLowerCase();

const _doorIcons = <String, RIconData>{
  'ten': RIcons.star,
  'sahaba': RIcons.people,
  'women': RIcons.people,
  'tabiin': RIcons.book,
  'prophets': RIcons.crown,
  'seerah': RIcons.openBook,
  'sunnah': RIcons.hisn,
};

void openSahabaItem(BuildContext context, SahabaCatalog cat, SahabaItem item, {List<SahabaItem>? list}) {
  final s = context.services;
  if (item is ProphetStory) {
    final story = s.content.stories.byId(item.story);
    Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => ProphetScreen(item: item, story: story)),
    );
    return;
  }
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => SahabaStoryScreen(catalog: cat, item: item, list: list ?? cat.inGroup(item.group)),
    ),
  );
}

/// Card at the top of «افهم دينك» that opens the section.
class SahabaEntryCard extends StatelessWidget {
  const SahabaEntryCard({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    const cream = Color(0xFFF3E9D2);
    return Padding(
      padding: const EdgeInsets.fromLTRB(DesignTokens.spaceLg, DesignTokens.spaceSm, DesignTokens.spaceLg, DesignTokens.spaceXs),
      child: Material(
        key: const Key('sahaba.entry'),
        borderRadius: BorderRadius.circular(DesignTokens.radiusLg),
        clipBehavior: Clip.antiAlias,
        child: Ink(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topCenter,
              end: Alignment.bottomCenter,
              colors: [AppTheme.brand('heroTop'), AppTheme.brand('heroBottom')],
            ),
          ),
          child: InkWell(
            onTap: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const SahabaHubScreen())),
            child: Padding(
              padding: const EdgeInsets.all(DesignTokens.spaceLg),
              child: Row(
                children: [
                  Container(
                    padding: const EdgeInsets.all(DesignTokens.spaceSm),
                    decoration: BoxDecoration(
                      color: cream.withValues(alpha: 0.15),
                      borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
                    ),
                    child: const RIcon(RIcons.people, color: cream, size: 28),
                  ),
                  const SizedBox(width: DesignTokens.spaceMd),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Flexible(
                              child: Text(
                                l.sahabaTitle,
                                style: theme.textTheme.titleMedium?.copyWith(color: cream, fontWeight: FontWeight.w700),
                              ),
                            ),
                            const SizedBox(width: DesignTokens.spaceSm),
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 1),
                              decoration: BoxDecoration(
                                color: AppTheme.brand('gold'),
                                borderRadius: BorderRadius.circular(DesignTokens.radiusPill),
                              ),
                              child: Text(
                                l.sahabaNew,
                                style: theme.textTheme.labelSmall?.copyWith(color: AppTheme.brand('heroDeep')),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 4),
                        Text(
                          l.sahabaEntrySub,
                          style: theme.textTheme.bodySmall?.copyWith(color: cream.withValues(alpha: 0.85)),
                        ),
                      ],
                    ),
                  ),
                  RIcon(RIcons.chevronForward, color: cream.withValues(alpha: 0.8)),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// The three marks of a story: 📖 read, 🎧 listen, ✓ done.
class StoryBadges extends StatelessWidget {
  const StoryBadges({super.key, required this.item});
  final SahabaItem item;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final done = context.services.settings.storyRead(item.id);
    return Wrap(
      spacing: 4,
      runSpacing: 2,
      children: [
        if (item is! ProphetStory) _Badge(icon: RIcons.openBook, label: l.sahabaBadgeRead, kind: 0),
        if (item.audio.isNotEmpty) _Badge(icon: RIcons.headphones, label: l.sahabaBadgeAudio, kind: 1),
        if (done) _Badge(key: Key('badge.done.${item.id}'), icon: RIcons.check, label: l.sahabaBadgeDone, kind: 2),
      ],
    );
  }
}

class _Badge extends StatelessWidget {
  const _Badge({super.key, required this.icon, required this.label, required this.kind});
  final RIconData icon;
  final String label;
  final int kind;

  @override
  Widget build(BuildContext context) {
    final dark = Theme.of(context).brightness == Brightness.dark;
    final (bg, fg) = switch (kind) {
      0 => (dark ? const Color(0xFF4A3A22) : const Color(0xFFF1E2C4), dark ? const Color(0xFFE9CF9A) : const Color(0xFF7A5520)),
      1 => (dark ? const Color(0xFF243A4A) : const Color(0xFFDDE8EE), dark ? const Color(0xFFA9C8DA) : const Color(0xFF2D5670)),
      _ => (dark ? const Color(0xFF22422E) : const Color(0xFFDCEBDD), dark ? const Color(0xFFA8D5B0) : const Color(0xFF2E6B3A)),
    };
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 1),
      decoration: BoxDecoration(color: bg, borderRadius: BorderRadius.circular(DesignTokens.radiusPill)),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          RIcon(icon, size: 12, color: fg),
          const SizedBox(width: 3),
          Text(label, style: TextStyle(fontSize: 11, color: fg, height: 1.4)),
        ],
      ),
    );
  }
}

/// «قصة اليوم»: on the home screen and at the top of the section.
class StoryOfDayCard extends StatelessWidget {
  const StoryOfDayCard({super.key, this.margin});
  final EdgeInsetsGeometry? margin;

  @override
  Widget build(BuildContext context) {
    return FutureBuilder<SahabaCatalog>(
      future: loadSahaba(),
      builder: (context, snap) {
        final cat = snap.data;
        final item = cat?.ofDay(DateTime.now());
        if (cat == null || item == null) return const SizedBox.shrink();
        final l = context.l10n;
        final theme = Theme.of(context);
        const cream = Color(0xFFF3E9D2);
        final group = cat.groups.where((g) => g.id == item.group).firstOrNull;
        final minutes = switch (item) {
          final SahabaStory s => s.minutes,
          final SunnahStory s => s.minutes,
          _ => 0,
        };
        final quiz = quizVisible(item.quiz);
        Widget pill(String key, RIconData icon, String label, VoidCallback onTap) => Padding(
          padding: const EdgeInsetsDirectional.only(end: DesignTokens.spaceXs),
          child: Material(
            color: cream.withValues(alpha: 0.16),
            borderRadius: BorderRadius.circular(DesignTokens.radiusPill),
            child: InkWell(
              key: Key(key),
              borderRadius: BorderRadius.circular(DesignTokens.radiusPill),
              onTap: onTap,
              child: Padding(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    RIcon(icon, size: 14, color: cream),
                    const SizedBox(width: 4),
                    Text(label, style: theme.textTheme.labelMedium?.copyWith(color: cream)),
                  ],
                ),
              ),
            ),
          ),
        );
        return Padding(
          padding: margin ?? const EdgeInsets.symmetric(horizontal: DesignTokens.spaceLg, vertical: DesignTokens.spaceSm),
          child: Material(
            key: const Key('sahaba.ofDay'),
            borderRadius: BorderRadius.circular(DesignTokens.radiusLg),
            clipBehavior: Clip.antiAlias,
            child: Ink(
              decoration: const BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topLeft,
                  end: Alignment.bottomRight,
                  colors: [Color(0xFF8A5A2B), Color(0xFF5E3A1A)],
                ),
              ),
              child: InkWell(
                onTap: () => openSahabaItem(context, cat, item),
                child: Padding(
                  padding: const EdgeInsets.all(DesignTokens.spaceLg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        group == null ? l.sahabaOfDay : '${l.sahabaOfDay} · ${group.title(context.isArabic)}',
                        style: theme.textTheme.labelMedium?.copyWith(color: AppTheme.brand('gold')),
                      ),
                      const SizedBox(height: 4),
                      Text(
                        item.ar,
                        style: theme.textTheme.titleLarge?.copyWith(color: cream, fontWeight: FontWeight.w700),
                      ),
                      if (item.sub != null && item.sub!.isNotEmpty || minutes > 0)
                        Text(
                          [
                            if (item.sub != null && item.sub!.isNotEmpty) item.sub!,
                            if (minutes > 0) l.sahabaMinutes(context.num(minutes)),
                          ].join(' · '),
                          maxLines: 2,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(color: cream.withValues(alpha: 0.85)),
                        ),
                      const SizedBox(height: DesignTokens.spaceSm),
                      Wrap(
                        runSpacing: 4,
                        children: [
                          pill('ofDay.read', RIcons.openBook, l.sahabaRead, () => openSahabaItem(context, cat, item)),
                          if (item.audio.isNotEmpty)
                            pill('ofDay.listen', RIcons.headphones, l.sahabaListen, () => playSahabaAudio(context, item, 0)),
                          if (quiz)
                            pill(
                              'ofDay.quiz',
                              RIcons.help,
                              l.sahabaQuizCount(context.num(item.quiz!.items.length)),
                              () => Navigator.of(context).push(
                                MaterialPageRoute<void>(
                                  builder: (_) => SahabaStoryScreen(
                                    catalog: cat,
                                    item: item,
                                    list: cat.inGroup(item.group),
                                    startOnQuiz: true,
                                  ),
                                ),
                              ),
                            ),
                        ],
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
        );
      },
    );
  }
}

/// Plays the [i]th «استمع» episode of [item] in the shared narration player (same id as in
/// «افهم دينك», so a lesson already downloaded there plays offline).
Future<void> playSahabaAudio(BuildContext context, SahabaItem item, int i) async {
  final s = context.services;
  final a = item.audio[i];
  LessonSeries? series;
  try {
    series = (await loadLessons()).byId(a.series);
  } catch (_) {
    series = null;
  }
  if (!context.mounted) return;
  final Episode ep;
  final String seriesId;
  LessonEpisode? le;
  if (series != null && a.n - 1 < series.episodes.length) le = series.episodes[a.n - 1];
  if (series != null && le != null) {
    ep = lessonEpisode(context, series, le);
    seriesId = series.playerSeries;
  } else {
    seriesId = 'lessons-${a.series}';
    ep = Episode(
      id: '${a.series}-${a.n}',
      titleAr: '${a.seriesTitle} · ${a.title}',
      titleEn: a.title,
      url: a.url,
      durationSec: a.seconds > 0 ? a.seconds : null,
      status: ReviewStatus.approved,
    );
  }
  PlayOrigin.remember(context, seriesId);
  await s.narration.playEpisode(seriesId, ep);
}

/// The section: «قصة اليوم», the seven doors and the saved stories.
class SahabaHubScreen extends StatelessWidget {
  const SahabaHubScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final ar = context.isArabic;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(
        title: Text(l.sahabaTitle),
        actions: [
          FutureBuilder<SahabaCatalog>(
            future: loadSahaba(),
            builder: (context, snap) => IconButton(
              key: const Key('sahaba.search'),
              tooltip: l.sahabaSearch,
              icon: const RIcon(RIcons.search),
              onPressed: snap.data == null
                  ? null
                  : () => Navigator.of(context).push(
                      MaterialPageRoute<void>(builder: (_) => SahabaListScreen(catalog: snap.data!, group: null)),
                    ),
            ),
          ),
        ],
      ),
      bottomNavigationBar: const Column(mainAxisSize: MainAxisSize.min, children: [NarrationBar(), MiniPlayer()]),
      body: ReadableWidth(
        child: FutureBuilder<SahabaCatalog>(
          future: loadSahaba(),
          builder: (context, snap) {
            if (snap.hasError) return Center(child: Text(l.sahabaLoadError));
            final cat = snap.data;
            if (cat == null) return const Center(child: CircularProgressIndicator());
            return ListenableBuilder(
              listenable: context.services.settings,
              builder: (context, _) {
                final st = context.services.settings;
                final saved = [for (final id in st.savedStories) ?cat.byId(id)];
                Widget door(SahabaGroup g, {bool wide = false}) {
                  final items = cat.inGroup(g.id);
                  final audio = items.where((x) => x.audio.isNotEmpty).length;
                  final read = items.where((x) => st.storyRead(x.id)).length;
                  return Card(
                    key: Key('sahaba.door.${g.id}'),
                    margin: EdgeInsets.zero,
                    child: InkWell(
                      borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
                      onTap: () => Navigator.of(context).push(
                        MaterialPageRoute<void>(builder: (_) => SahabaListScreen(catalog: cat, group: g)),
                      ),
                      child: Padding(
                        padding: const EdgeInsets.all(DesignTokens.spaceMd),
                        child: Flex(
                          direction: wide ? Axis.horizontal : Axis.vertical,
                          crossAxisAlignment: CrossAxisAlignment.center,
                          children: [
                            Container(
                              padding: const EdgeInsets.all(DesignTokens.spaceSm),
                              decoration: BoxDecoration(
                                color: theme.colorScheme.secondary.withValues(alpha: 0.18),
                                borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
                              ),
                              child: RIcon(_doorIcons[g.id] ?? RIcons.book, color: theme.colorScheme.primary),
                            ),
                            SizedBox(width: wide ? DesignTokens.spaceMd : 0, height: wide ? 0 : DesignTokens.spaceSm),
                            Flexible(
                              fit: wide ? FlexFit.tight : FlexFit.loose,
                              child: Column(
                                crossAxisAlignment: wide ? CrossAxisAlignment.start : CrossAxisAlignment.center,
                                children: [
                                  Text(
                                    g.title(ar),
                                    textAlign: wide ? TextAlign.start : TextAlign.center,
                                    style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                                  ),
                                  const SizedBox(height: 2),
                                  Text(
                                    [
                                      l.sahabaStoriesCount(context.num(items.length)),
                                      if (audio > 0) l.sahabaAudioCount(context.num(audio)),
                                      if (read > 0) l.sahabaReadCount(context.num(read)),
                                    ].join(' · '),
                                    textAlign: wide ? TextAlign.start : TextAlign.center,
                                    style: theme.textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                  );
                }

                final doors = [for (final g in cat.groups) if (g.id != 'sunnah') g];
                final sunnah = cat.groups.where((g) => g.id == 'sunnah').firstOrNull;
                return ListView(
                  key: const Key('sahaba.hub'),
                  padding: const EdgeInsets.only(bottom: DesignTokens.spaceXl),
                  children: [
                    Padding(
                      padding: const EdgeInsets.fromLTRB(DesignTokens.spaceLg, DesignTokens.spaceMd, DesignTokens.spaceLg, 0),
                      child: Text(l.sahabaIntro, style: theme.textTheme.bodyMedium),
                    ),
                    const StoryOfDayCard(),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: DesignTokens.spaceLg),
                      child: GridView.count(
                        crossAxisCount: MediaQuery.sizeOf(context).width > 700 ? 3 : 2,
                        shrinkWrap: true,
                        physics: const NeverScrollableScrollPhysics(),
                        mainAxisSpacing: DesignTokens.spaceSm,
                        crossAxisSpacing: DesignTokens.spaceSm,
                        childAspectRatio: 1.25,
                        children: [for (final g in doors) door(g)],
                      ),
                    ),
                    if (sunnah != null)
                      Padding(
                        padding: const EdgeInsets.fromLTRB(DesignTokens.spaceLg, DesignTokens.spaceSm, DesignTokens.spaceLg, 0),
                        child: door(sunnah, wide: true),
                      ),
                    if (saved.isNotEmpty) ...[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(DesignTokens.spaceLg, DesignTokens.spaceLg, DesignTokens.spaceLg, 0),
                        child: Text(l.sahabaSaved, style: theme.textTheme.titleSmall),
                      ),
                      for (final it in saved) _StoryTile(catalog: cat, item: it, list: saved),
                    ],
                    Padding(
                      padding: const EdgeInsets.fromLTRB(DesignTokens.spaceLg, DesignTokens.spaceLg, DesignTokens.spaceLg, 0),
                      child: Text(l.sahabaSourcesNote, style: theme.textTheme.bodySmall),
                    ),
                  ],
                );
              },
            );
          },
        ),
      ),
    );
  }
}

class _StoryTile extends StatelessWidget {
  const _StoryTile({required this.catalog, required this.item, required this.list, this.number});
  final SahabaCatalog catalog;
  final SahabaItem item;
  final List<SahabaItem> list;
  final int? number;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final done = context.services.settings.storyRead(item.id);
    return Card(
      margin: const EdgeInsets.symmetric(horizontal: DesignTokens.spaceLg, vertical: 3),
      child: ListTile(
        key: Key('sahaba.item.${item.id}'),
        leading: CircleAvatar(
          radius: 18,
          backgroundColor: done
              ? const Color(0xFF2E6B3A).withValues(alpha: 0.15)
              : theme.colorScheme.secondary.withValues(alpha: 0.18),
          child: number != null
              ? Text(context.num(number!), style: theme.textTheme.labelLarge)
              : RIcon(
                  done ? RIcons.check : (_doorIcons[item.group] ?? RIcons.book),
                  size: 18,
                  color: done ? const Color(0xFF2E6B3A) : theme.colorScheme.primary,
                ),
        ),
        title: Text(item.ar, style: const TextStyle(fontWeight: FontWeight.w600)),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            if (item.sub != null && item.sub!.isNotEmpty)
              Text(item.sub!, maxLines: 1, overflow: TextOverflow.ellipsis, style: theme.textTheme.bodySmall),
            const SizedBox(height: 3),
            StoryBadges(item: item),
          ],
        ),
        trailing: const RIcon(RIcons.chevron, size: 18),
        onTap: () => openSahabaItem(context, catalog, item, list: list),
      ),
    );
  }
}

/// One door's stories (or, with no [group], a search across all of them).
class SahabaListScreen extends StatefulWidget {
  const SahabaListScreen({super.key, required this.catalog, required this.group});
  final SahabaCatalog catalog;
  final SahabaGroup? group;

  @override
  State<SahabaListScreen> createState() => _SahabaListScreenState();
}

class _SahabaListScreenState extends State<SahabaListScreen> {
  String _q = '';

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final cat = widget.catalog;
    final g = widget.group;
    final all = g == null ? [for (final x in cat.groups) ...cat.inGroup(x.id)] : cat.inGroup(g.id);
    final q = _norm(_q.trim());
    final items = [
      for (final s in all)
        if (q.isEmpty || _norm(s.ar).contains(q) || _norm(s.sub ?? '').contains(q)) s,
    ];
    final ten = g?.id == 'ten' && q.isEmpty ? cat.tenHadith : null;
    return Scaffold(
      appBar: AppBar(title: Text(g?.title(context.isArabic) ?? l.sahabaSearch)),
      bottomNavigationBar: const Column(mainAxisSize: MainAxisSize.min, children: [NarrationBar(), MiniPlayer()]),
      body: ReadableWidth(
        child: ListenableBuilder(
          listenable: context.services.settings,
          builder: (context, _) => ListView(
            key: const Key('sahaba.list'),
            padding: const EdgeInsets.only(bottom: DesignTokens.spaceXl),
            children: [
              Padding(
                padding: const EdgeInsets.fromLTRB(DesignTokens.spaceLg, DesignTokens.spaceMd, DesignTokens.spaceLg, DesignTokens.spaceXs),
                child: TextField(
                  key: const Key('sahaba.searchField'),
                  autofocus: g == null,
                  decoration: InputDecoration(
                    prefixIcon: const RIcon(RIcons.search),
                    hintText: l.sahabaSearchHint,
                    isDense: true,
                  ),
                  onChanged: (v) => setState(() => _q = v),
                ),
              ),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: DesignTokens.spaceLg, vertical: DesignTokens.spaceXs),
                child: Row(
                  children: [
                    Text(l.sahabaMarks, style: theme.textTheme.bodySmall),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Wrap(
                        spacing: 4,
                        children: [
                          _Badge(icon: RIcons.openBook, label: l.sahabaBadgeRead, kind: 0),
                          _Badge(icon: RIcons.headphones, label: l.sahabaBadgeAudio, kind: 1),
                          _Badge(icon: RIcons.check, label: l.sahabaBadgeDone, kind: 2),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              if (g != null && _groupNote(context, g.id) != null)
                Padding(
                  padding: const EdgeInsets.symmetric(horizontal: DesignTokens.spaceLg, vertical: DesignTokens.spaceXs),
                  child: Text(_groupNote(context, g.id)!, style: theme.textTheme.bodySmall),
                ),
              if (ten != null)
                Card(
                  key: const Key('sahaba.tenHadith'),
                  margin: const EdgeInsets.symmetric(horizontal: DesignTokens.spaceLg, vertical: DesignTokens.spaceSm),
                  child: Padding(
                    padding: const EdgeInsets.all(DesignTokens.spaceLg),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(ten.text, style: theme.textTheme.bodyLarge?.copyWith(height: 1.9)),
                        const Divider(),
                        Text(ten.source, style: theme.textTheme.bodySmall),
                      ],
                    ),
                  ),
                ),
              if (items.isEmpty)
                Padding(
                  padding: const EdgeInsets.all(DesignTokens.spaceXl),
                  child: Text(l.sahabaNoResults, textAlign: TextAlign.center),
                ),
              for (final (i, it) in items.indexed)
                _StoryTile(catalog: cat, item: it, list: items, number: g?.id == 'ten' && q.isEmpty ? i + 1 : null),
            ],
          ),
        ),
      ),
    );
  }

  String? _groupNote(BuildContext context, String id) {
    final l = context.l10n;
    return switch (id) {
      'sunnah' => l.sahabaNoteSunnah,
      'prophets' => l.sahabaNoteProphets,
      'seerah' => l.sahabaNoteSeerah,
      'tabiin' => l.sahabaNoteTabiin,
      _ => null,
    };
  }
}

/// A prophet: «استمع» (Sheikh al-Sha'rawi) and the Quranic verses of the story.
class ProphetScreen extends StatelessWidget {
  const ProphetScreen({super.key, required this.item, required this.story});
  final ProphetStory item;
  final QuranStory? story;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(item.ar)),
      bottomNavigationBar: const Column(mainAxisSize: MainAxisSize.min, children: [NarrationBar(), MiniPlayer()]),
      body: ReadableWidth(
        child: ListView(
          padding: const EdgeInsets.all(DesignTokens.spaceLg),
          children: [
            if (story != null)
              Card(
                margin: EdgeInsets.zero,
                child: ListTile(
                  key: const Key('prophet.verses'),
                  leading: RIcon(RIcons.quran, color: theme.colorScheme.primary),
                  title: Text(l.sahabaVerses),
                  subtitle: Text(l.sahabaVersesSub(context.num(story!.ayahCount))),
                  trailing: const RIcon(RIcons.chevron, size: 18),
                  onTap: () {
                    context.services.settings.setStoryRead(item.id, true);
                    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => StoryScreen(story: story!)));
                  },
                ),
              ),
            const SizedBox(height: DesignTokens.spaceMd),
            _ListenCard(item: item),
          ],
        ),
      ),
    );
  }
}

/// «استمع»: the episodes about this story, from series already in «افهم دينك».
class _ListenCard extends StatelessWidget {
  const _ListenCard({required this.item});
  final SahabaItem item;

  @override
  Widget build(BuildContext context) {
    if (item.audio.isEmpty) return const SizedBox.shrink();
    final s = context.services;
    final l = context.l10n;
    final theme = Theme.of(context);
    const cream = Color(0xFFF3E9D2);
    return ListenableBuilder(
      listenable: s.narration,
      builder: (context, _) {
        final playingId = s.narration.episode?.id;
        return Container(
          key: const Key('sahaba.listen'),
          decoration: BoxDecoration(
            color: AppTheme.brand('heroDeep'),
            borderRadius: BorderRadius.circular(DesignTokens.radiusLg),
          ),
          padding: const EdgeInsets.all(DesignTokens.spaceMd),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              for (final (i, a) in item.audio.indexed) ...[
                Row(
                  children: [
                    IconButton.filled(
                      key: Key('sahaba.listen.$i'),
                      style: IconButton.styleFrom(backgroundColor: AppTheme.brand('gold')),
                      icon: RIcon(
                        playingId == '${a.series}-${a.n}' && s.narration.isPlaying ? RIcons.pause : RIcons.play,
                        color: AppTheme.brand('heroDeep'),
                      ),
                      onPressed: () {
                        if (playingId == '${a.series}-${a.n}') {
                          s.narration.isPlaying ? s.narration.pause() : s.narration.resume();
                        } else {
                          playSahabaAudio(context, item, i);
                        }
                      },
                    ),
                    const SizedBox(width: DesignTokens.spaceSm),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            '${l.sahabaListen}: ${a.sheikh}',
                            style: theme.textTheme.titleSmall?.copyWith(color: cream, fontWeight: FontWeight.w700),
                          ),
                          Text(
                            l.sahabaListenFrom(a.seriesTitle, a.title),
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: theme.textTheme.bodySmall?.copyWith(color: cream.withValues(alpha: 0.8)),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (playingId == '${a.series}-${a.n}' && s.narration.isActive) const InlineNarrationPlayer(),
                if (i < item.audio.length - 1) const SizedBox(height: DesignTokens.spaceSm),
              ],
            ],
          ),
        );
      },
    );
  }
}

/// Reading a story: text from the book (word meanings from its footnotes on tap), «استمع», the source,
/// ✓ when read to the end, the next story, and «اختبر نفسك».
class SahabaStoryScreen extends StatefulWidget {
  const SahabaStoryScreen({
    super.key,
    required this.catalog,
    required this.item,
    required this.list,
    this.startOnQuiz = false,
  });
  final SahabaCatalog catalog;
  final SahabaItem item;
  final List<SahabaItem> list;
  final bool startOnQuiz;

  @override
  State<SahabaStoryScreen> createState() => _SahabaStoryScreenState();
}

class _SahabaStoryScreenState extends State<SahabaStoryScreen> {
  final _scroll = ScrollController();
  final _taps = <TapGestureRecognizer>[];
  late bool _quiz = widget.startOnQuiz && quizVisible(widget.item.quiz);

  SahabaItem get item => widget.item;

  @override
  void initState() {
    super.initState();
    _scroll.addListener(_onScroll);
  }

  void _onScroll() {
    final p = _scroll.position;
    if (!_quiz && p.maxScrollExtent > 0 && p.pixels >= p.maxScrollExtent - 120) {
      final st = context.services.settings;
      if (!st.storyRead(item.id)) st.setStoryRead(item.id, true);
    }
  }

  @override
  void dispose() {
    _scroll.dispose();
    for (final t in _taps) {
      t.dispose();
    }
    super.dispose();
  }

  SahabaItem? get _next {
    final i = widget.list.indexWhere((x) => x.id == item.id);
    return i >= 0 && i + 1 < widget.list.length ? widget.list[i + 1] : null;
  }

  void _meaning(String word, String meaning) {
    final theme = Theme.of(context);
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => Padding(
        padding: const EdgeInsets.fromLTRB(DesignTokens.spaceLg, 0, DesignTokens.spaceLg, DesignTokens.spaceXl),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(context.l10n.sahabaWordMeaning, style: theme.textTheme.labelMedium),
            const SizedBox(height: DesignTokens.spaceSm),
            Text(word, key: const Key('meaning.word'), style: theme.textTheme.titleLarge),
            const SizedBox(height: DesignTokens.spaceXs),
            Text(meaning, key: const Key('meaning.text'), style: theme.textTheme.bodyLarge?.copyWith(height: 1.8)),
          ],
        ),
      ),
    );
  }

  /// A paragraph: the word before each `{k}` marker is dotted-underlined and opens its meaning.
  Widget _para(SahabaPara p, Map<String, String> notes, TextStyle base) {
    final t = p.text;
    final heading = t.length < 60 && (t.startsWith('[') || t.endsWith(':')) && !t.contains('{');
    if (t.trim() == '* * *') {
      return Padding(
        padding: const EdgeInsets.symmetric(vertical: DesignTokens.spaceSm),
        child: Text('*   *   *', textAlign: TextAlign.center, style: base.copyWith(color: AppTheme.brand('gold'))),
      );
    }
    final spans = <InlineSpan>[];
    var at = 0;
    for (final m in SahabaPara.marker.allMatches(t)) {
      final before = t.substring(at, m.start);
      final meaning = notes[m.group(1)];
      final ws = before.lastIndexOf(RegExp(r'[\s"«(]'));
      final word = before.substring(ws + 1);
      spans.add(TextSpan(text: before.substring(0, ws + 1)));
      if (meaning == null || word.isEmpty) {
        spans.add(TextSpan(text: word));
      } else {
        final r = TapGestureRecognizer()..onTap = () => _meaning(word, meaning);
        _taps.add(r);
        spans.add(
          TextSpan(
            text: word,
            recognizer: r,
            style: TextStyle(
              decoration: TextDecoration.underline,
              decorationStyle: TextDecorationStyle.dotted,
              decorationColor: AppTheme.brand('gold'),
              decorationThickness: 2,
            ),
          ),
        );
      }
      at = m.end;
    }
    spans.add(TextSpan(text: t.substring(at)));
    final quoted = t.startsWith('"') && t.endsWith('"');
    return Padding(
      padding: const EdgeInsets.only(bottom: DesignTokens.spaceSm),
      child: Text.rich(
        TextSpan(children: spans),
        textAlign: quoted ? TextAlign.center : TextAlign.start,
        style: heading
            ? base.copyWith(fontWeight: FontWeight.w700, color: Theme.of(context).colorScheme.primary)
            : quoted
            ? base.copyWith(color: Theme.of(context).colorScheme.primary)
            : base,
      ),
    );
  }

  Future<void> _share() async {
    final l = context.l10n;
    final text = switch (item) {
      final SahabaStory s => '${s.ar}\n\n${s.paras.take(6).map((p) => p.plain).join('\n')}\n…\n\n${_sourceLine(s)}',
      final SunnahStory s => '${s.ar}\n\n${s.hadith}\n\n${s.attribution} · ${s.grade}',
      _ => item.ar,
    };
    await context.services.sharer.shareText('$text\n\n${l.sahabaShareFooter}');
  }

  String _sourceLine(SahabaStory s) {
    final b = widget.catalog.books[s.book];
    final where = [
      if (s.vol != null && s.vol!.isNotEmpty) context.l10n.sahabaVol(context.num(s.vol!)),
      if (s.page != null) context.l10n.sahabaPage(context.num(s.page!)),
    ].join(' · ');
    return b == null ? where : '«${b.ar}» · ${b.author}${where.isEmpty ? '' : ' · $where'}';
  }

  void _textSize() {
    final st = context.services.settings;
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      builder: (context) => ListenableBuilder(
        listenable: st,
        builder: (context, _) => Padding(
          padding: const EdgeInsets.fromLTRB(DesignTokens.spaceLg, 0, DesignTokens.spaceLg, DesignTokens.spaceXl),
          child: Row(
            children: [
              const RIcon(RIcons.textSize, size: 18),
              Expanded(
                child: Slider(
                  key: const Key('sahaba.scale'),
                  min: 0.85,
                  max: 1.6,
                  divisions: 15,
                  value: st.storyScale,
                  onChanged: st.setStoryScale,
                ),
              ),
              const RIcon(RIcons.textSize, size: 30),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final st = context.services.settings;
    final hasQuiz = quizVisible(item.quiz);
    for (final t in _taps) {
      t.dispose();
    }
    _taps.clear();
    return Scaffold(
      appBar: AppBar(
        title: Text(item.ar, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          IconButton(key: const Key('sahaba.textSize'), tooltip: l.sahabaTextSize, icon: const RIcon(RIcons.textSize), onPressed: _textSize),
          ListenableBuilder(
            listenable: st,
            builder: (context, _) {
              final saved = st.savedStories.contains(item.id);
              return IconButton(
                key: const Key('sahaba.save'),
                tooltip: l.sahabaSave,
                icon: RIcon(RIcons.bookmark, color: saved ? AppTheme.brand('gold') : null),
                onPressed: () => st.toggleSavedStory(item.id),
              );
            },
          ),
          IconButton(key: const Key('sahaba.share'), tooltip: l.sahabaShare, icon: const RIcon(RIcons.share), onPressed: _share),
        ],
      ),
      bottomNavigationBar: const Column(mainAxisSize: MainAxisSize.min, children: [NarrationBar(), MiniPlayer()]),
      body: ReadableWidth(
        child: ListenableBuilder(
          listenable: st,
          builder: (context, _) {
            final base = (theme.textTheme.bodyLarge ?? const TextStyle()).copyWith(
              fontSize: 18 * st.storyScale,
              height: 2.0,
            );
            return ListView(
              key: const Key('sahaba.read'),
              controller: _scroll,
              padding: const EdgeInsets.fromLTRB(DesignTokens.spaceLg, DesignTokens.spaceMd, DesignTokens.spaceLg, DesignTokens.spaceXl),
              children: [
                _ListenCard(item: item),
                if (item.audio.isNotEmpty) const SizedBox(height: DesignTokens.spaceSm),
                if (hasQuiz)
                  SegmentedButton<bool>(
                    key: const Key('sahaba.tabs'),
                    segments: [
                      ButtonSegment(value: false, label: Text(l.sahabaTabStory)),
                      ButtonSegment(value: true, label: Text(l.sahabaQuiz)),
                    ],
                    selected: {_quiz},
                    showSelectedIcon: false,
                    onSelectionChanged: (v) => setState(() => _quiz = v.first),
                  ),
                const SizedBox(height: DesignTokens.spaceSm),
                if (_quiz)
                  QuizView(key: ValueKey('quiz.${item.id}'), id: item.id, quiz: item.quiz!)
                else ...[
                  Card(
                    margin: EdgeInsets.zero,
                    child: Padding(
                      padding: const EdgeInsets.all(DesignTokens.spaceLg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            item.ar,
                            textAlign: TextAlign.center,
                            style: theme.textTheme.headlineSmall?.copyWith(
                              color: theme.colorScheme.primary,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                          const SizedBox(height: DesignTokens.spaceMd),
                          ..._body(base),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(height: DesignTokens.spaceSm),
                  _doneRow(),
                  if (_next != null) ...[
                    const SizedBox(height: DesignTokens.spaceSm),
                    Card(
                      margin: EdgeInsets.zero,
                      child: ListTile(
                        key: const Key('sahaba.next'),
                        leading: RIcon(_doorIcons[_next!.group] ?? RIcons.book, color: theme.colorScheme.primary),
                        title: Text(l.sahabaNext(_next!.ar)),
                        subtitle: _next!.sub == null ? null : Text(_next!.sub!, maxLines: 1, overflow: TextOverflow.ellipsis),
                        trailing: const RIcon(RIcons.chevron, size: 18),
                        onTap: () => Navigator.of(context).pushReplacement(
                          MaterialPageRoute<void>(
                            builder: (_) => SahabaStoryScreen(catalog: widget.catalog, item: _next!, list: widget.list),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _doneRow() {
    final l = context.l10n;
    final st = context.services.settings;
    final done = st.storyRead(item.id);
    return Align(
      alignment: AlignmentDirectional.centerStart,
      child: FilterChip(
        key: const Key('sahaba.done'),
        avatar: RIcon(RIcons.check, size: 16, color: done ? const Color(0xFF2E6B3A) : null),
        label: Text(done ? l.sahabaBadgeDone : l.sahabaMarkRead),
        selected: done,
        showCheckmark: false,
        onSelected: (v) => st.setStoryRead(item.id, v),
      ),
    );
  }

  List<Widget> _body(TextStyle base) {
    final l = context.l10n;
    final theme = Theme.of(context);
    Widget source(String line, {String? anchor}) => Container(
      margin: const EdgeInsets.only(top: DesignTokens.spaceMd),
      padding: const EdgeInsets.only(top: DesignTokens.spaceSm),
      decoration: BoxDecoration(border: Border(top: BorderSide(color: theme.dividerColor))),
      child: Row(
        children: [
          const RIcon(RIcons.book, size: 16),
          const SizedBox(width: 6),
          Expanded(child: Text(line, key: const Key('sahaba.sourceLine'), style: theme.textTheme.bodySmall)),
          TextButton(
            key: const Key('sahaba.source'),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => InAppDocScreen(title: l.sahabaSource, asset: InAppDocScreen.sourcesAsset, anchor: 'sahaba'),
              ),
            ),
            child: Text(l.sahabaSource),
          ),
        ],
      ),
    );
    final it = item;
    if (it is SahabaStory) {
      return [
        for (final p in it.paras.skip(it.paras.isNotEmpty && SahabaPara.marker.hasMatch(it.paras.first.text) == false && _norm(it.paras.first.text).startsWith(_norm(it.ar).split(' ').first) ? 1 : 0))
          _para(p, it.notes, base),
        if (it.notes.isNotEmpty)
          Padding(
            padding: const EdgeInsets.only(top: DesignTokens.spaceSm),
            child: Text(l.sahabaMeaningsHint, style: theme.textTheme.bodySmall),
          ),
        source(_sourceLine(it)),
      ];
    }
    if (it is SunnahStory) {
      return [
        Container(
          padding: const EdgeInsets.all(DesignTokens.spaceMd),
          decoration: BoxDecoration(
            color: theme.colorScheme.secondary.withValues(alpha: 0.10),
            borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
          ),
          child: Text(it.hadith, key: const Key('sunnah.hadith'), style: base),
        ),
        const SizedBox(height: DesignTokens.spaceXs),
        Text('${it.attribution} · ${it.grade}', style: theme.textTheme.bodySmall),
        const SizedBox(height: DesignTokens.spaceMd),
        Text(l.sahabaExplain, style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.primary)),
        const SizedBox(height: DesignTokens.spaceXs),
        for (final p in it.explanation.split('\n'))
          if (p.trim().isNotEmpty)
            Padding(padding: const EdgeInsets.only(bottom: DesignTokens.spaceSm), child: Text(p.trim(), style: base)),
        source(l.sahabaSunnahSource),
      ];
    }
    return const [];
  }
}

/// «اختبر نفسك»: three questions, each answer showing the sentence of the story that holds it.
class QuizView extends StatefulWidget {
  const QuizView({super.key, required this.id, required this.quiz, this.kids = false});
  final String id;
  final Quiz quiz;

  /// Kids: stars instead of a score line.
  final bool kids;

  @override
  State<QuizView> createState() => _QuizViewState();
}

class _QuizViewState extends State<QuizView> {
  int _i = 0;
  int? _picked;
  int _score = 0;
  bool get _done => _i >= widget.quiz.items.length;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final items = widget.quiz.items;
    const ok = Color(0xFF2E6B3A);
    const bad = Color(0xFF9A3B2B);
    if (_done) {
      return Card(
        key: const Key('quiz.result'),
        margin: EdgeInsets.zero,
        child: Padding(
          padding: const EdgeInsets.all(DesignTokens.spaceXl),
          child: Column(
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  for (var k = 0; k < items.length; k++)
                    RIcon(
                      RIcons.star,
                      size: 36,
                      color: k < _score ? AppTheme.brand('gold') : theme.disabledColor,
                    ),
                ],
              ),
              const SizedBox(height: DesignTokens.spaceSm),
              Text(
                l.sahabaQuizScore(context.num(_score), context.num(items.length)),
                style: theme.textTheme.titleMedium,
              ),
              const SizedBox(height: DesignTokens.spaceSm),
              OutlinedButton(
                key: const Key('quiz.retry'),
                onPressed: () => setState(() {
                  _i = 0;
                  _picked = null;
                  _score = 0;
                }),
                child: Text(l.sahabaQuizRetry),
              ),
            ],
          ),
        ),
      );
    }
    final q = items[_i];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (!widget.quiz.approved)
          Padding(
            padding: const EdgeInsets.only(bottom: DesignTokens.spaceSm),
            child: Text(l.sahabaQuizPending, key: const Key('quiz.pending'), style: theme.textTheme.bodySmall?.copyWith(color: bad)),
          ),
        LinearProgressIndicator(value: (_i + (_picked == null ? 0 : 1)) / items.length),
        const SizedBox(height: DesignTokens.spaceSm),
        Card(
          margin: EdgeInsets.zero,
          child: Padding(
            padding: const EdgeInsets.all(DesignTokens.spaceLg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l.sahabaQuizOf(context.num(_i + 1), context.num(items.length)), style: theme.textTheme.labelMedium),
                const SizedBox(height: 4),
                Text(q.question, key: const Key('quiz.question'), style: theme.textTheme.titleMedium),
                const SizedBox(height: DesignTokens.spaceMd),
                for (final (k, o) in q.options.indexed)
                  Padding(
                    padding: const EdgeInsets.only(bottom: DesignTokens.spaceSm),
                    child: OutlinedButton(
                      key: Key('quiz.option.$k'),
                      style: OutlinedButton.styleFrom(
                        alignment: AlignmentDirectional.centerStart,
                        padding: const EdgeInsets.all(DesignTokens.spaceMd),
                        side: BorderSide(
                          color: _picked == null
                              ? theme.dividerColor
                              : k == q.answer
                              ? ok
                              : k == _picked
                              ? bad
                              : theme.dividerColor,
                          width: _picked != null && (k == q.answer || k == _picked) ? 2 : 1,
                        ),
                        backgroundColor: _picked != null && k == q.answer ? ok.withValues(alpha: 0.08) : null,
                      ),
                      onPressed: _picked != null
                          ? null
                          : () => setState(() {
                              _picked = k;
                              if (k == q.answer) _score++;
                            }),
                      child: Row(
                        children: [
                          Expanded(child: Text(o, style: theme.textTheme.bodyLarge)),
                          if (_picked != null && k == q.answer) const RIcon(RIcons.check, color: ok, size: 18),
                        ],
                      ),
                    ),
                  ),
                if (_picked != null && q.proof.isNotEmpty)
                  Container(
                    key: const Key('quiz.proof'),
                    padding: const EdgeInsets.all(DesignTokens.spaceMd),
                    decoration: BoxDecoration(
                      color: theme.colorScheme.secondary.withValues(alpha: 0.12),
                      borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
                    ),
                    child: Text.rich(
                      TextSpan(
                        children: [
                          TextSpan(text: '${l.sahabaQuizProof} ', style: const TextStyle(fontWeight: FontWeight.w700)),
                          TextSpan(text: '«${q.proof}»'),
                        ],
                      ),
                      style: theme.textTheme.bodyMedium?.copyWith(height: 1.8),
                    ),
                  ),
              ],
            ),
          ),
        ),
        const SizedBox(height: DesignTokens.spaceSm),
        if (_picked != null)
          FilledButton(
            key: const Key('quiz.next'),
            onPressed: () => setState(() {
              _i++;
              _picked = null;
              if (_done) context.services.settings.setQuizScore(widget.id, _score);
            }),
            child: Text(_i + 1 < items.length ? l.sahabaQuizNext : l.sahabaQuizFinish),
          ),
        const SizedBox(height: DesignTokens.spaceXs),
        Text(l.sahabaQuizNote, style: theme.textTheme.bodySmall, textAlign: TextAlign.center),
      ],
    );
  }
}
