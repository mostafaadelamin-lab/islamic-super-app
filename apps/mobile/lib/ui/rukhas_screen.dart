import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app_services.dart';
import '../data/car_browser.dart' show CarBrowser, rukhasEpisode;
import '../domain/rukhas.dart';
import '../domain/stories.dart';
import '../theme/design_tokens.dart';
import 'adaptive.dart';
import 'audio_widgets.dart';
import 'l10n_ext.dart';
import 'library_screen.dart' show PlayTile;
import 'r_icon.dart';
import 'stories_screen.dart' show NarrationBar;
import 'travel_screen.dart' show TravelerScreen;

/// The player series of the fatwas' recordings (saved copies and places are kept under it).
const rukhasSeries = CarBrowser.rukhasSeries;

Future<Rukhas> loadRukhas() async => Rukhas.parse(await rootBundle.loadString(Rukhas.asset));

/// Icons named in the content file (content/rukhas/rukhas.src.json).
RIconData rukhasIcon(String name) => switch (name) {
  'plane' => RIcons.plane,
  'mosque' => RIcons.mosque,
  'moon' => RIcons.moon,
  'book' => RIcons.openBook,
  'half' => RIcons.hourglass,
  'join' => RIcons.joinArrow,
  'road' => RIcons.road,
  'sock' => RIcons.sock,
  'cup' => RIcons.cup,
  'car' => RIcons.car,
  'jum' => RIcons.calendarCheck,
  'bed' => RIcons.bed,
  'hand' => RIcons.hand,
  'rain' => RIcons.rain,
  'band' => RIcons.bandage,
  'shield' => RIcons.shield,
  'drop' => RIcons.drop,
  'star' => RIcons.star,
  _ => RIcons.book,
};

/// The recordings of a topic, in order (the next one plays when one ends).
List<Episode> topicPlaylist(RukhsaTopic t) => [for (final f in t.withAudio) rukhasEpisode(t, f)];

Widget _bottomPlayers() => const Column(mainAxisSize: MainAxisSize.min, children: [NarrationBar(), MiniPlayer()]);

/// Loads the content once and shows [builder]; a spinner meanwhile.
class _RukhasLoader extends StatefulWidget {
  const _RukhasLoader({required this.loader, required this.builder});
  final Future<Rukhas> Function() loader;
  final Widget Function(BuildContext context, Rukhas r) builder;

  @override
  State<_RukhasLoader> createState() => _RukhasLoaderState();
}

class _RukhasLoaderState extends State<_RukhasLoader> {
  late final Future<Rukhas> _future = widget.loader();

  @override
  Widget build(BuildContext context) => FutureBuilder<Rukhas>(
    future: _future,
    builder: (context, snap) {
      final r = snap.data;
      if (r == null) return const Center(child: CircularProgressIndicator());
      return widget.builder(context, r);
    },
  );
}

/// «الرُّخَص الشرعية»: intro card, the three categories and the general page, what was read last.
class RukhasScreen extends StatelessWidget {
  const RukhasScreen({super.key, this.loader = loadRukhas});
  final Future<Rukhas> Function() loader;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final ar = context.isArabic;
    final settings = context.services.settings;
    return Scaffold(
      appBar: AppBar(title: Text(l.rukhasTitle)),
      bottomNavigationBar: _bottomPlayers(),
      body: _RukhasLoader(
        loader: loader,
        builder: (context, r) {
          final theme = Theme.of(context);
          final scheme = theme.colorScheme;
          void openSection(RukhsaSection s) => Navigator.of(context).push(
            MaterialPageRoute<void>(
              builder: (_) => RukhasSectionScreen(rukhas: r, sectionId: s.id),
            ),
          );
          final general = r.general;
          final cats = [...r.categories, ?general];
          return ReadableWidth(
            child: ListView(
              key: const Key('rukhasList'),
              padding: const EdgeInsets.all(DesignTokens.spaceLg),
              children: [
                if (general != null && general.topics.isNotEmpty)
                  _IntroCard(
                    onTap: () => openTopic(context, r, general.topics.first),
                    title: l.rukhasIntroTitle,
                    body: l.rukhasIntroBody,
                    action: l.rukhasIntroOpen,
                  ),
                const SizedBox(height: DesignTokens.spaceMd),
                GridView.count(
                  crossAxisCount: 2,
                  shrinkWrap: true,
                  physics: const NeverScrollableScrollPhysics(),
                  mainAxisSpacing: DesignTokens.spaceSm,
                  crossAxisSpacing: DesignTokens.spaceSm,
                  childAspectRatio: 1.25,
                  children: [
                    for (final s in cats)
                      Card(
                        key: Key('rukhas.section-${s.id}'),
                        margin: EdgeInsets.zero,
                        child: InkWell(
                          borderRadius: BorderRadius.circular(DesignTokens.radiusLg),
                          onTap: () =>
                              s.id == Rukhas.generalId ? openTopic(context, r, s.topics.first) : openSection(s),
                          child: Padding(
                            padding: const EdgeInsets.all(DesignTokens.spaceMd),
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                RIconBadge(rukhasIcon(s.icon), size: 44),
                                const SizedBox(height: DesignTokens.spaceSm),
                                Text(
                                  s.title(ar),
                                  style: theme.textTheme.titleSmall?.copyWith(fontWeight: FontWeight.w700),
                                  maxLines: 2,
                                  overflow: TextOverflow.ellipsis,
                                ),
                                Text(
                                  s.id == Rukhas.generalId
                                      ? s.sub(ar)
                                      : l.rukhasTopicsCount(context.num(s.topics.length)),
                                  style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                // Owner 2026-11-29: the page the traveller's notice opens, and the travel duas.
                Card(
                  margin: const EdgeInsets.only(top: DesignTokens.spaceSm),
                  child: ListTile(
                    key: const Key('rukhas.traveler'),
                    leading: RIconBadge(rukhasIcon('plane')),
                    title: Text(l.travelerEntry),
                    subtitle: Text(l.travelerEntrySub),
                    trailing: const RIcon(RIcons.chevronForward),
                    onTap: () => Navigator.of(context).push(
                      MaterialPageRoute<void>(builder: (_) => TravelerScreen(rukhasLoader: () async => r)),
                    ),
                  ),
                ),
                ListenableBuilder(
                  listenable: settings,
                  builder: (context, _) {
                    final recent = [for (final id in settings.rukhasRecent) ?r.topic(id)];
                    if (recent.isEmpty) return const SizedBox.shrink();
                    return Column(
                      crossAxisAlignment: CrossAxisAlignment.stretch,
                      children: [
                        Padding(
                          padding: const EdgeInsets.fromLTRB(4, DesignTokens.spaceLg, 4, DesignTokens.spaceSm),
                          child: Text(
                            l.rukhasRecent,
                            style: theme.textTheme.titleSmall?.copyWith(color: scheme.onSurfaceVariant),
                          ),
                        ),
                        Card(
                          margin: EdgeInsets.zero,
                          child: Column(
                            children: [
                              for (final t in recent)
                                _TopicTile(
                                  topic: t,
                                  subtitle: r.sectionOf(t.id)?.title(ar),
                                  onTap: () => openTopic(context, r, t),
                                ),
                            ],
                          ),
                        ),
                      ],
                    );
                  },
                ),
                Padding(
                  padding: const EdgeInsets.only(top: DesignTokens.spaceLg),
                  child: Text(
                    l.rukhasVerbatim,
                    textAlign: TextAlign.center,
                    style: theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}

void openTopic(BuildContext context, Rukhas r, RukhsaTopic t) {
  context.services.settings.addRukhasRecent(t.id);
  Navigator.of(context).push(
    MaterialPageRoute<void>(
      builder: (_) => RukhasTopicScreen(rukhas: r, topicId: t.id),
    ),
  );
}

class _IntroCard extends StatelessWidget {
  const _IntroCard({required this.onTap, required this.title, required this.body, required this.action});
  final VoidCallback onTap;
  final String title;
  final String body;
  final String action;

  @override
  Widget build(BuildContext context) {
    final scheme = Theme.of(context).colorScheme;
    final text = Theme.of(context).textTheme;
    return Material(
      key: const Key('rukhas.intro'),
      borderRadius: BorderRadius.circular(DesignTokens.radiusLg),
      clipBehavior: Clip.antiAlias,
      child: Ink(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            begin: AlignmentDirectional.topStart,
            end: AlignmentDirectional.bottomEnd,
            colors: [scheme.primary, Color.lerp(scheme.primary, scheme.secondary, 0.55)!],
          ),
        ),
        child: InkWell(
          onTap: onTap,
          child: Padding(
            padding: const EdgeInsets.all(DesignTokens.spaceLg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: text.titleMedium?.copyWith(color: scheme.onPrimary, fontWeight: FontWeight.w700),
                ),
                const SizedBox(height: 4),
                Text(body, style: text.bodyMedium?.copyWith(color: scheme.onPrimary.withValues(alpha: 0.92))),
                const SizedBox(height: DesignTokens.spaceSm),
                Container(
                  padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 4),
                  decoration: BoxDecoration(
                    color: scheme.onPrimary.withValues(alpha: 0.16),
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Text(action, style: text.labelLarge?.copyWith(color: scheme.onPrimary)),
                      const SizedBox(width: 4),
                      RIcon(RIcons.chevronForward, size: 16, color: scheme.onPrimary),
                    ],
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _TopicTile extends StatelessWidget {
  const _TopicTile({required this.topic, required this.onTap, this.subtitle});
  final RukhsaTopic topic;
  final String? subtitle;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) => ListTile(
    key: Key('rukhas.topic-${topic.id}'),
    leading: RIconBadge(rukhasIcon(topic.icon)),
    title: Text(topic.title(context.isArabic)),
    subtitle: Text(subtitle ?? topic.sub(context.isArabic)),
    trailing: const RIcon(RIcons.chevronForward),
    onTap: onTap,
  );
}

/// One category's topics, with chips to switch category.
class RukhasSectionScreen extends StatefulWidget {
  const RukhasSectionScreen({super.key, required this.rukhas, required this.sectionId});
  final Rukhas rukhas;
  final String sectionId;

  @override
  State<RukhasSectionScreen> createState() => _RukhasSectionScreenState();
}

class _RukhasSectionScreenState extends State<RukhasSectionScreen> {
  late String _id = widget.sectionId;

  @override
  Widget build(BuildContext context) {
    final ar = context.isArabic;
    final r = widget.rukhas;
    final s = r.section(_id) ?? r.categories.first;
    return Scaffold(
      appBar: AppBar(title: Text(s.title(ar))),
      bottomNavigationBar: _bottomPlayers(),
      body: ReadableWidth(
        child: ListView(
          key: const Key('rukhasSection'),
          padding: const EdgeInsets.only(bottom: DesignTokens.spaceXl),
          children: [
            SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              padding: const EdgeInsets.symmetric(horizontal: DesignTokens.spaceLg, vertical: DesignTokens.spaceSm),
              child: Row(
                children: [
                  for (final c in r.sections)
                    Padding(
                      padding: const EdgeInsetsDirectional.only(end: DesignTokens.spaceSm),
                      child: ChoiceChip(
                        key: Key('rukhas.chip-${c.id}'),
                        label: Text(c.title(ar)),
                        selected: c.id == s.id,
                        onSelected: (_) => c.id == Rukhas.generalId
                            ? openTopic(context, r, c.topics.first)
                            : setState(() => _id = c.id),
                      ),
                    ),
                ],
              ),
            ),
            Card(
              margin: const EdgeInsets.symmetric(horizontal: DesignTokens.spaceLg),
              child: Column(
                children: [for (final t in s.topics) _TopicTile(topic: t, onTap: () => openTopic(context, r, t))],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// A topic: each fatwa in its own card (question, answer, footnotes, source) with the sheikh's recording
/// when the site has one, then the next topic.
class RukhasTopicScreen extends StatelessWidget {
  const RukhasTopicScreen({super.key, required this.rukhas, required this.topicId});
  final Rukhas rukhas;
  final String topicId;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final ar = context.isArabic;
    final t = rukhas.topic(topicId)!;
    final next = rukhas.next(topicId);
    final playlist = topicPlaylist(t);
    final theme = Theme.of(context);
    return Scaffold(
      appBar: AppBar(title: Text(t.title(ar))),
      bottomNavigationBar: _bottomPlayers(),
      body: ReadableWidth(
        child: ListenableBuilder(
          listenable: context.services.narration,
          builder: (context, _) => ListView(
            key: const Key('rukhasTopic'),
            padding: const EdgeInsets.fromLTRB(
              DesignTokens.spaceLg,
              DesignTokens.spaceSm,
              DesignTokens.spaceLg,
              DesignTokens.spaceXl,
            ),
            children: [
              Text(t.sub(ar), style: theme.textTheme.bodyMedium?.copyWith(color: theme.colorScheme.onSurfaceVariant)),
              const SizedBox(height: DesignTokens.spaceSm),
              for (final f in t.fatwas) FatwaCard(topic: t, fatwa: f, playlist: playlist),
              if (next != null)
                Card(
                  margin: const EdgeInsets.only(top: DesignTokens.spaceSm),
                  child: ListTile(
                    key: const Key('rukhas.next'),
                    leading: RIconBadge(rukhasIcon(next.icon)),
                    title: Text(l.rukhasNext(next.title(ar))),
                    subtitle: Text(rukhas.sectionOf(next.id)?.title(ar) ?? ''),
                    trailing: const RIcon(RIcons.chevronForward),
                    onTap: () {
                      context.services.settings.addRukhasRecent(next.id);
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute<void>(
                          builder: (_) => RukhasTopicScreen(rukhas: rukhas, topicId: next.id),
                        ),
                      );
                    },
                  ),
                ),
              Padding(
                padding: const EdgeInsets.only(top: DesignTokens.spaceLg),
                child: Text(
                  l.rukhasVerbatim,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// Fatwa text with its quotations styled (the words are the site's; nothing added or removed).
TextSpan fatwaSpan(BuildContext context, List<FatwaRun> runs, TextStyle base) {
  final scheme = Theme.of(context).colorScheme;
  return TextSpan(
    style: base,
    children: [
      for (final r in runs)
        switch (r.kind) {
          RunKind.plain => TextSpan(text: r.text),
          RunKind.aaya => TextSpan(
            text: r.text,
            style: TextStyle(color: scheme.primary, fontWeight: FontWeight.w600),
          ),
          RunKind.hadith => TextSpan(
            text: r.text,
            style: TextStyle(color: scheme.secondary, fontWeight: FontWeight.w600),
          ),
          RunKind.honorific => TextSpan(
            text: r.text,
            style: TextStyle(fontSize: (base.fontSize ?? 16) * 0.82),
          ),
          RunKind.footnote => WidgetSpan(
            alignment: PlaceholderAlignment.top,
            child: Text(
              '[${context.num(r.footnote!)}]',
              style: TextStyle(fontSize: (base.fontSize ?? 16) * 0.66, color: scheme.primary),
            ),
          ),
        },
    ],
  );
}

class FatwaCard extends StatelessWidget {
  const FatwaCard({super.key, required this.topic, required this.fatwa, required this.playlist});
  final RukhsaTopic topic;
  final Fatwa fatwa;
  final List<Episode> playlist;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final body = (theme.textTheme.bodyLarge ?? const TextStyle()).copyWith(height: 1.9);
    final muted = theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant);
    return Card(
      key: Key('fatwa-${fatwa.id}'),
      margin: const EdgeInsets.only(bottom: DesignTokens.spaceMd),
      child: Padding(
        padding: const EdgeInsets.all(DesignTokens.spaceLg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              fatwa.title,
              style: theme.textTheme.titleMedium?.copyWith(color: scheme.primary, fontWeight: FontWeight.w700),
            ),
            const SizedBox(height: DesignTokens.spaceSm),
            Text(l.rukhasQuestion, style: theme.textTheme.labelLarge?.copyWith(color: scheme.primary)),
            Text.rich(fatwaSpan(context, fatwa.question, body.copyWith(fontWeight: FontWeight.w600))),
            const SizedBox(height: DesignTokens.spaceSm),
            Text(l.rukhasAnswer, style: theme.textTheme.labelLarge?.copyWith(color: scheme.primary)),
            for (final p in fatwa.answer)
              Padding(
                padding: const EdgeInsets.only(bottom: DesignTokens.spaceSm),
                child: Text.rich(fatwaSpan(context, p, body)),
              ),
            if (fatwa.audio != null)
              PlayTile(
                key: Key('fatwa-${fatwa.id}-play'),
                series: rukhasSeries,
                episode: rukhasEpisode(topic, fatwa),
                title: l.rukhasListen,
                offline: true,
                playlist: playlist,
              ),
            if (fatwa.notes.isNotEmpty) ...[
              const Divider(),
              for (final (i, n) in fatwa.notes.indexed)
                Padding(
                  padding: const EdgeInsets.only(bottom: 2),
                  child: Text('[${context.num(i + 1)}] $n', style: muted),
                ),
            ],
            const Divider(),
            Row(
              children: [
                RIcon(RIcons.openBook, size: 16, color: scheme.onSurfaceVariant),
                const SizedBox(width: 6),
                Expanded(
                  child: Text(
                    fatwa.collection.isEmpty ? l.rukhasSourceName : '${l.rukhasSourceName} · ${fatwa.collection}',
                    style: muted,
                  ),
                ),
                IconButton(
                  key: Key('fatwa-${fatwa.id}-share'),
                  tooltip: l.rukhasShare,
                  icon: RIcon(RIcons.share, size: 20, color: scheme.primary),
                  onPressed: () => context.services.sharer.shareText(fatwa.shareText()),
                ),
                TextButton.icon(
                  key: Key('fatwa-${fatwa.id}-source'),
                  onPressed: () => launchUrl(Uri.parse(fatwa.url), mode: LaunchMode.externalApplication),
                  icon: const RIcon(RIcons.external, size: 16),
                  label: Text(l.rukhasSource),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
