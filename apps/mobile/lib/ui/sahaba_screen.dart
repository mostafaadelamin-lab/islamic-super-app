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
import 'sahaba_book.dart';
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
                        style: const TextStyle(fontFamily: bookFont, fontSize: 24, height: 1.4, color: cream, fontWeight: FontWeight.w700),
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
    final theme = Theme.of(context);
    final pal = BookPalette.of(context);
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
                final total = cat.stories.length + cat.sunnah.length + cat.prophets.length;
                return ListView(
                  key: const Key('sahaba.hub'),
                  padding: const EdgeInsets.only(bottom: DesignTokens.spaceXl),
                  children: [
                    const StoryOfDayCard(),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: DesignTokens.spaceLg),
                      child: ContinueReadingCard(catalog: cat, onOpen: (it) => openSahabaItem(context, cat, it)),
                    ),
                    Padding(
                      padding: const EdgeInsets.fromLTRB(DesignTokens.spaceLg, DesignTokens.spaceMd, DesignTokens.spaceLg, 0),
                      child: Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Text(l.sahabaLibrary, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                          const Spacer(),
                          Text(
                            l.sahabaLibraryCount(context.num(cat.groups.length), context.num(total)),
                            style: theme.textTheme.bodySmall?.copyWith(color: pal.muted),
                          ),
                        ],
                      ),
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: DesignTokens.spaceLg),
                      child: SahabaShelf(
                        catalog: cat,
                        onOpen: (g) => Navigator.of(context).push(
                          MaterialPageRoute<void>(builder: (_) => SahabaListScreen(catalog: cat, group: g)),
                        ),
                      ),
                    ),
                    if (saved.isNotEmpty) ...[
                      Padding(
                        padding: const EdgeInsets.fromLTRB(DesignTokens.spaceLg, DesignTokens.spaceMd, DesignTokens.spaceLg, 0),
                        child: Text(l.sahabaSaved, style: theme.textTheme.titleSmall),
                      ),
                      for (final it in saved) _StoryTile(catalog: cat, item: it, list: saved),
                    ],
                    Padding(
                      padding: const EdgeInsets.fromLTRB(DesignTokens.spaceLg, DesignTokens.spaceMd, DesignTokens.spaceLg, 0),
                      child: Text(
                        l.sahabaSourcesNote,
                        textAlign: TextAlign.center,
                        style: theme.textTheme.bodySmall?.copyWith(color: pal.muted),
                      ),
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
    if (g != null) return _contents(context, cat, g, all, ten);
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

  /// A door as a book: its cover with «ابدأ/أكمل القراءة», then the contents page with each story's
  /// page in the printed book, ✓ for the stories read and 🎧 for those with an episode.
  Widget _contents(BuildContext context, SahabaCatalog cat, SahabaGroup g, List<SahabaItem> items, TenHadith? ten) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final pal = BookPalette.of(context);
    final note = _groupNote(context, g.id);
    return Scaffold(
      appBar: AppBar(title: Text(g.title(context.isArabic))),
      bottomNavigationBar: const Column(mainAxisSize: MainAxisSize.min, children: [NarrationBar(), MiniPlayer()]),
      body: ReadableWidth(
        child: ListenableBuilder(
          listenable: context.services.settings,
          builder: (context, _) {
            final st = context.services.settings;
            final read = items.where((x) => st.storyRead(x.id)).length;
            final audio = items.where((x) => x.audio.isNotEmpty).length;
            final last = st.lastStory;
            final resume = items.where((x) => x.id == last).firstOrNull;
            final start = resume ?? items.where((x) => !st.storyRead(x.id)).firstOrNull ?? items.firstOrNull;
            return ListView(
              key: const Key('sahaba.list'),
              padding: const EdgeInsets.fromLTRB(DesignTokens.spaceLg, DesignTokens.spaceMd, DesignTokens.spaceLg, DesignTokens.spaceXl),
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    SizedBox(width: 104, height: 144, child: BookCover(group: g.id, title: g.title(context.isArabic))),
                    const SizedBox(width: DesignTokens.spaceMd),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            g.title(context.isArabic),
                            style: TextStyle(fontFamily: bookFont, fontSize: 22, height: 1.4, fontWeight: FontWeight.w700, color: pal.title),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            [
                              l.sahabaStoriesCount(context.num(items.length)),
                              if (audio > 0) l.sahabaAudioCount(context.num(audio)),
                            ].join(' · '),
                            style: theme.textTheme.bodySmall?.copyWith(color: pal.muted),
                          ),
                          Text(
                            l.sahabaReadOfTotal(context.num(read), context.num(items.length)),
                            style: theme.textTheme.bodySmall?.copyWith(color: doneGreen),
                          ),
                          const SizedBox(height: DesignTokens.spaceSm),
                          if (start != null)
                            FilledButton.icon(
                              key: const Key('sahaba.bookStart'),
                              style: FilledButton.styleFrom(backgroundColor: AppTheme.brand('gold'), foregroundColor: const Color(0xFF3B2410)),
                              icon: const RIcon(RIcons.openBook, size: 18, color: Color(0xFF3B2410)),
                              label: Text(resume != null || read > 0 ? l.sahabaContinue : l.sahabaStartReading),
                              onPressed: () => openSahabaItem(context, cat, start, list: items),
                            ),
                        ],
                      ),
                    ),
                  ],
                ),
                if (note != null)
                  Padding(
                    padding: const EdgeInsets.only(top: DesignTokens.spaceMd),
                    child: Text(note, style: theme.textTheme.bodySmall?.copyWith(color: pal.muted)),
                  ),
                if (ten != null)
                  Container(
                    key: const Key('sahaba.tenHadith'),
                    margin: const EdgeInsets.only(top: DesignTokens.spaceMd),
                    padding: const EdgeInsets.all(DesignTokens.spaceMd),
                    decoration: BoxDecoration(
                      color: pal.paper,
                      borderRadius: BorderRadius.circular(DesignTokens.radiusMd),
                      border: Border.all(color: pal.gold.withValues(alpha: 0.6)),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Text(ten.text, style: TextStyle(fontFamily: bookFont, fontSize: 18, height: 2.0, color: pal.ink)),
                        Divider(color: pal.line),
                        Text(ten.source, style: theme.textTheme.bodySmall?.copyWith(color: pal.muted)),
                      ],
                    ),
                  ),
                const SizedBox(height: DesignTokens.spaceMd),
                Container(
                  decoration: BoxDecoration(
                    gradient: RadialGradient(center: const Alignment(0, -0.3), radius: 1.2, colors: [pal.paper, pal.paperEdge]),
                    borderRadius: BorderRadius.circular(6),
                    border: Border.all(color: pal.gold, width: 1.6),
                  ),
                  padding: const EdgeInsets.fromLTRB(DesignTokens.spaceMd, DesignTokens.spaceMd, DesignTokens.spaceMd, DesignTokens.spaceSm),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      TitleBand(l.sahabaContents),
                      const SizedBox(height: DesignTokens.spaceXs),
                      Wrap(
                        alignment: WrapAlignment.center,
                        spacing: 4,
                        children: [
                          _Badge(icon: RIcons.openBook, label: l.sahabaBadgeRead, kind: 0),
                          _Badge(icon: RIcons.headphones, label: l.sahabaBadgeAudio, kind: 1),
                          _Badge(icon: RIcons.check, label: l.sahabaBadgeDone, kind: 2),
                        ],
                      ),
                      const SizedBox(height: DesignTokens.spaceXs),
                      for (final (i, it) in items.indexed) _tocRow(context, cat, it, i, items),
                    ],
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }

  Widget _tocRow(BuildContext context, SahabaCatalog cat, SahabaItem it, int i, List<SahabaItem> items) {
    final pal = BookPalette.of(context);
    final done = context.services.settings.storyRead(it.id);
    final page = it is SahabaStory ? it.page : null;
    return InkWell(
      key: Key('sahaba.item.${it.id}'),
      onTap: () => openSahabaItem(context, cat, it, list: items),
      child: Container(
        padding: const EdgeInsets.symmetric(vertical: 7),
        decoration: BoxDecoration(border: Border(bottom: BorderSide(color: pal.line.withValues(alpha: 0.5)))),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            SizedBox(
              width: 30,
              child: Text(
                context.num(i + 1),
                style: TextStyle(fontFamily: bookFont, fontWeight: FontWeight.w700, fontSize: 16, color: pal.gold),
              ),
            ),
            Flexible(
              flex: 6,
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    it.ar,
                    style: TextStyle(fontFamily: bookFont, fontSize: 17.5, height: 1.35, color: done ? pal.title : pal.ink),
                  ),
                  if (it.sub != null && it.sub!.isNotEmpty)
                    Text(it.sub!, maxLines: 1, overflow: TextOverflow.ellipsis, style: TextStyle(fontSize: 11.5, color: pal.muted)),
                ],
              ),
            ),
            const SizedBox(width: 6),
            const Expanded(flex: 2, child: DottedLeader()),
            const SizedBox(width: 6),
            if (it.audio.isNotEmpty) Padding(padding: const EdgeInsetsDirectional.only(end: 4), child: RIcon(RIcons.headphones, size: 14, color: pal.muted)),
            if (page != null) Text(context.num(page), style: TextStyle(fontFamily: bookFont, fontSize: 15, color: pal.ink)),
            SizedBox(
              width: 22,
              child: done ? const RIcon(RIcons.check, size: 16, color: doneGreen) : null,
            ),
          ],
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
  final _taps = <TapGestureRecognizer>[];
  PageController? _pager;
  List<List<BookChunk>> _pages = const [];
  Object? _pagesKey;
  int _page = 0;

  SahabaItem get item => widget.item;

  @override
  void initState() {
    super.initState();
    if (widget.startOnQuiz && quizVisible(item.quiz)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) _openQuiz();
      });
    }
  }

  @override
  void dispose() {
    _pager?.dispose();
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

  void _openQuiz() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          appBar: AppBar(title: Text(item.ar)),
          body: ReadableWidth(
            child: ListView(
              padding: const EdgeInsets.all(DesignTokens.spaceLg),
              children: [QuizView(key: ValueKey('quiz.${item.id}'), id: item.id, quiz: item.quiz!)],
            ),
          ),
        ),
      ),
    );
  }

  void _listen() {
    showModalBottomSheet<void>(
      context: context,
      showDragHandle: true,
      isScrollControlled: true,
      builder: (context) => SafeArea(
        child: Padding(
          padding: const EdgeInsets.fromLTRB(DesignTokens.spaceLg, 0, DesignTokens.spaceLg, DesignTokens.spaceLg),
          child: _ListenCard(item: item),
        ),
      ),
    );
  }

  /// The short source under each page: the book, volume and page (or the hadith's collector).
  String _footSource() {
    final it = item;
    if (it is SahabaStory) {
      final b = widget.catalog.books[it.book];
      return [
        if (b != null) b.ar,
        if (it.vol != null && it.vol!.isNotEmpty) context.l10n.sahabaVol(context.num(it.vol!)),
        if (it.page != null) context.l10n.sahabaPage(context.num(it.page!)),
      ].join(' · ');
    }
    if (it is SunnahStory) return it.attribution;
    return '';
  }

  void _turn(int to) {
    final p = _pager;
    if (p == null || !p.hasClients || to < 0 || to > _pages.length) return;
    p.animateToPage(to, duration: const Duration(milliseconds: 320), curve: Curves.easeOutCubic);
  }

  void _onPage(int i) {
    setState(() => _page = i);
    final st = context.services.settings;
    st.setStoryPage(item.id, i);
    if (i >= _pages.length && !st.storyRead(item.id)) st.setStoryRead(item.id, true);
  }

  Widget _chunk(BookChunk c, double size, BookPalette pal) {
    final notes = item is SahabaStory ? (item as SahabaStory).notes : const <String, String>{};
    final text = Text.rich(
      chunkSpan(c.raw, notes, bookDotColor(), _taps, _meaning),
      key: c.kind == ChunkKind.hadith ? const Key('sunnah.hadith') : null,
      textAlign: chunkAlign(c.kind),
      style: chunkStyle(c.kind, size, pal),
    );
    return Padding(
      padding: const EdgeInsets.only(bottom: chunkGap),
      child: c.kind == ChunkKind.hadith ? DecoratedBox(decoration: BoxDecoration(color: pal.gold.withValues(alpha: 0.10)), child: text) : text,
    );
  }

  Widget _footer(int i, BookPalette pal) {
    final l = context.l10n;
    final small = TextStyle(fontSize: 11.5, color: pal.muted);
    Widget arrow(String key, RIconData icon, String tip, int to, bool on) => Tooltip(
      message: tip,
      child: InkResponse(
        key: Key(key),
        radius: 18,
        onTap: on ? () => _turn(to) : null,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: RIcon(icon, size: 20, color: on ? pal.title : pal.line),
        ),
      ),
    );
    return Row(
      children: [
        arrow('sahaba.pagePrev', RIcons.chevron, l.sahabaPrevPage, i - 1, i > 0),
        Expanded(child: Text(_footSource(), maxLines: 1, overflow: TextOverflow.ellipsis, style: small)),
        Text(
          l.sahabaPageNofM(context.num(i + 1), context.num(_pages.length)),
          style: TextStyle(fontFamily: bookFont, fontSize: 15, color: pal.title),
        ),
        arrow('sahaba.pageNext', RIcons.chevronForward, l.sahabaNextPage, i + 1, true),
      ],
    );
  }

  /// After the last page: ✓ read, «اختبر نفسك», «استمع», the source and the next story in this book.
  Widget _endPage(BookPalette pal) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final st = context.services.settings;
    final next = _next;
    return BookPaper(
      key: const Key('sahaba.end'),
      child: ListView(
        padding: EdgeInsets.zero,
        children: [
          const SizedBox(height: DesignTokens.spaceLg),
          TitleBand(l.sahabaTheEnd),
          const SizedBox(height: DesignTokens.spaceSm),
          if (st.storyRead(item.id))
            Text(l.sahabaMarkedRead, textAlign: TextAlign.center, style: const TextStyle(color: doneGreen, fontWeight: FontWeight.w600)),
          const SizedBox(height: DesignTokens.spaceMd),
          if (quizVisible(item.quiz))
            Center(
              child: FilledButton.icon(
                key: const Key('sahaba.quizStart'),
                style: FilledButton.styleFrom(backgroundColor: AppTheme.brand('gold'), foregroundColor: const Color(0xFF3B2410)),
                icon: const RIcon(RIcons.help, size: 18, color: Color(0xFF3B2410)),
                label: Text('${l.sahabaQuiz} · ${l.sahabaQuizCount(context.num(item.quiz!.items.length))}'),
                onPressed: _openQuiz,
              ),
            ),
          const SizedBox(height: DesignTokens.spaceMd),
          _ListenCard(item: item),
          const SizedBox(height: DesignTokens.spaceSm),
          Row(
            children: [
              RIcon(RIcons.book, size: 16, color: pal.muted),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  item is SahabaStory ? _sourceLine(item as SahabaStory) : l.sahabaSunnahSource,
                  key: const Key('sahaba.sourceLine'),
                  style: theme.textTheme.bodySmall?.copyWith(color: pal.muted),
                ),
              ),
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
          if (item is SahabaStory && (item as SahabaStory).notes.isNotEmpty)
            Text(l.sahabaMeaningsHint, style: theme.textTheme.bodySmall?.copyWith(color: pal.muted)),
          const SizedBox(height: DesignTokens.spaceSm),
          _doneRow(),
          if (next != null) ...[
            const SizedBox(height: DesignTokens.spaceSm),
            Card(
              margin: EdgeInsets.zero,
              color: pal.paper,
              child: ListTile(
                key: const Key('sahaba.next'),
                leading: SizedBox(width: 22, height: 30, child: BookCover(group: next.group, title: '')),
                title: Text(next.ar, style: TextStyle(fontFamily: bookFont, fontSize: 18, color: pal.ink)),
                subtitle: Text(l.sahabaNextInBook, style: TextStyle(color: pal.muted)),
                trailing: const RIcon(RIcons.chevron, size: 18),
                onTap: () => Navigator.of(context).pushReplacement(
                  MaterialPageRoute<void>(
                    builder: (_) => SahabaStoryScreen(catalog: widget.catalog, item: next, list: widget.list),
                  ),
                ),
              ),
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final st = context.services.settings;
    final pal = BookPalette.of(context);
    return Scaffold(
      backgroundColor: pal.paperEdge,
      appBar: AppBar(
        title: Text(item.ar, maxLines: 1, overflow: TextOverflow.ellipsis),
        actions: [
          if (item.audio.isNotEmpty)
            IconButton(key: const Key('sahaba.listenBtn'), tooltip: l.sahabaListen, icon: const RIcon(RIcons.headphones), onPressed: _listen),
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
          builder: (context, _) => LayoutBuilder(
            builder: (context, box) {
              final size = 19.0 * st.storyScale;
              const pad = BookPaper.contentPadding;
              final w = box.maxWidth - pad.horizontal;
              final h = box.maxHeight - pad.vertical - BookPaper.footerHeight;
              final dir = Directionality.of(context);
              final scaler = MediaQuery.textScalerOf(context);
              final key = (w.round(), h.round(), size, dir, scaler);
              if (key != _pagesKey) {
                _pagesKey = key;
                _pages = paginate(
                  storyChunks(item, explainLabel: l.sahabaExplain, attribution: (s) => '${s.attribution} · ${s.grade}'),
                  width: w,
                  height: h,
                  style: (k) => chunkStyle(k, size, pal),
                  scaler: scaler,
                  direction: dir,
                );
                if (_pager == null) {
                  final saved = st.storyPage(item.id);
                  _page = saved < _pages.length ? saved : 0;
                  _pager = PageController(initialPage: _page);
                } else {
                  _page = _page.clamp(0, _pages.length);
                  final to = _page;
                  WidgetsBinding.instance.addPostFrameCallback((_) {
                    if (_pager?.hasClients ?? false) _pager!.jumpToPage(to);
                  });
                }
              }
              // Arabic book: the next page is on the left, so a swipe to the right turns it (the RTL PageView).
              return PageView.builder(
                key: const Key('sahaba.read'),
                controller: _pager,
                itemCount: _pages.length + 1,
                onPageChanged: _onPage,
                itemBuilder: (context, i) => i >= _pages.length
                    ? _endPage(pal)
                    : BookPaper(
                        key: Key('sahaba.page.$i'),
                        footer: _footer(i, pal),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.stretch,
                          children: [for (final c in _pages[i]) _chunk(c, size, pal)],
                        ),
                      ),
              );
            },
          ),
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
