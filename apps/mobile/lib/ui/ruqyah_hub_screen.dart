import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_services.dart';
import '../domain/kids.dart';
import '../domain/quran.dart';
import '../domain/ruqyah_section.dart';
import '../domain/text.dart';
import '../theme/app_theme.dart';
import '../theme/design_tokens.dart';
import 'adaptive.dart';
import 'adhkar_look.dart';
import 'audio_widgets.dart';
import 'l10n_ext.dart';
import 'r_icon.dart';
import 'ruqyah_screen.dart';
import 'stories_screen.dart' show NarrationBar;
import 'widgets.dart';

Future<RuqyahSection> loadRuqyahSection() async {
  final kids = await loadKids();
  return RuqyahSection.parse(await rootBundle.loadString('assets/content/ruqyah.v1.json'), kids);
}

void _open(BuildContext context, RuqyahPage p) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => RuqyahPageScreen(page: p)));

/// «الرقية الشرعية» (owner 2026-11-29): the short and the full ruqyah of Sheikh Khalid al-Habashi on top, read and
/// heard, then all his kinds, Ibn Baz's list, the scholars' books and the children's ruqyah.
class RuqyahHubScreen extends StatelessWidget {
  const RuqyahHubScreen({super.key, this.loader = loadRuqyahSection});
  final Future<RuqyahSection> Function() loader;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return AdhkarLook(
      child: Scaffold(
        appBar: AppBar(title: Text(l.ruqyahTitle)),
        bottomNavigationBar: const Column(mainAxisSize: MainAxisSize.min, children: [NarrationBar(), MiniPlayer()]),
        body: ReadableWidth(
          child: FutureBuilder<RuqyahSection>(
            future: loader(),
            builder: (context, snap) {
              final sec = snap.data;
              if (sec == null) return const Center(child: CircularProgressIndicator());
              return _Hub(sec: sec);
            },
          ),
        ),
      ),
    );
  }
}

class _Hub extends StatelessWidget {
  const _Hub({required this.sec});
  final RuqyahSection sec;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final q = context.services.content.quran;
    Widget header(String t) => Padding(
      padding: const EdgeInsets.fromLTRB(DesignTokens.spaceLg, DesignTokens.spaceLg, DesignTokens.spaceLg, 4),
      child: Text(t, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
    );
    Widget tile(String id, RIconData icon, String sub) {
      final p = sec.byId(id);
      if (p == null) return const SizedBox.shrink();
      return Card(
        margin: const EdgeInsets.symmetric(horizontal: DesignTokens.spaceLg, vertical: DesignTokens.spaceXs),
        child: ListTile(
          key: Key('ruqyahHub.$id'),
          leading: RIcon(icon, color: theme.colorScheme.primary, size: 28),
          title: Text(p.title, style: const TextStyle(fontWeight: FontWeight.w600)),
          subtitle: Text(sub),
          trailing: const RIcon(RIcons.chevron),
          onTap: () => _open(context, p),
        ),
      );
    }

    return ListView(
      key: const Key('ruqyahHub'),
      padding: const EdgeInsets.only(bottom: DesignTokens.spaceXl),
      children: [
        Card(
          key: const Key('ruqyahHub.evidence'),
          margin: const EdgeInsets.all(DesignTokens.spaceLg),
          child: Padding(
            padding: const EdgeInsets.all(DesignTokens.spaceLg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Text(l.ruqyahEvidence, style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.primary)),
                const SizedBox(height: DesignTokens.spaceSm),
                for (final e in sec.evidence)
                  switch (e) {
                    RuqyahQuran(:final range) => Padding(
                      padding: const EdgeInsets.only(bottom: DesignTokens.spaceSm),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(
                            '${context.services.content.renderMap.forDisplay(q.text(AyahRef(range.surah, range.from)))}'
                            ' ${ayahMarker(range.from)}',
                            textDirection: TextDirection.rtl,
                            textAlign: TextAlign.center,
                            style: AppTheme.quran(context, context.services.settings.quranFontSize * 0.9),
                          ),
                          Text(
                            l.ruqyahAyah(surahName(context, q.surah(range.surah)), context.num(range.from)),
                            textAlign: TextAlign.center,
                            style: theme.textTheme.bodySmall,
                          ),
                        ],
                      ),
                    ),
                    RuqyahDua(:final text, :final source) => Text(
                      '«$text» — $source',
                      textAlign: TextAlign.center,
                      style: theme.textTheme.bodyMedium,
                    ),
                    RuqyahNote(:final text) => Text(text),
                  },
              ],
            ),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: DesignTokens.spaceLg),
          child: Row(
            children: [
              for (final (i, id) in ['short', 'full'].indexed) ...[
                if (i > 0) const SizedBox(width: DesignTokens.spaceSm),
                if (sec.byId(id) case final p?) Expanded(child: _MainCard(page: p)),
              ],
            ],
          ),
        ),
        header(l.ruqyahTypes),
        Card(
          margin: const EdgeInsets.symmetric(horizontal: DesignTokens.spaceLg, vertical: DesignTokens.spaceXs),
          child: ListTile(
            key: const Key('ruqyahHub.types'),
            leading: RIcon(RIcons.headphones, color: theme.colorScheme.primary, size: 28),
            title: Text(l.ruqyahAllTypes, style: const TextStyle(fontWeight: FontWeight.w600)),
            subtitle: Text(l.ruqyahAllTypesSub(context.num(sec.habashiTypes.length))),
            trailing: const RIcon(RIcons.chevron),
            onTap: () => Navigator.of(
              context,
            ).push(MaterialPageRoute<void>(builder: (_) => RuqyahTypesScreen(sec: sec))),
          ),
        ),
        tile('ibn-baz', RIcons.shield, l.ruqyahIbnBazSub),
        header(l.ruqyahBooks),
        tile('jamia', RIcons.book, l.ruqyahJamiaSub),
        tile('sihr-steps', RIcons.list, l.ruqyahSihrSub),
        header(l.ruqyahKids),
        tile('kids-short', RIcons.kids, l.ruqyahKidsShortSub),
        tile('kids-full', RIcons.kids, l.ruqyahKidsFullSub),
      ],
    );
  }
}

/// One of the two big cards on top: read it, or play its recording right away.
class _MainCard extends StatelessWidget {
  const _MainCard({required this.page});
  final RuqyahPage page;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final scheme = Theme.of(context).colorScheme;
    final a = page.audio;
    return Card(
      key: Key('ruqyahHub.main.${page.id}'),
      color: scheme.primary,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _open(context, page),
        child: Padding(
          padding: const EdgeInsets.all(DesignTokens.spaceMd),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              RIcon(RIcons.shield, color: scheme.onPrimary, size: 30),
              const SizedBox(height: DesignTokens.spaceSm),
              Text(
                page.title,
                style: TextStyle(color: scheme.onPrimary, fontSize: 18, fontWeight: FontWeight.w700),
              ),
              const SizedBox(height: 4),
              Text(l.ruqyahMainSub, style: TextStyle(color: scheme.onPrimary.withValues(alpha: 0.85), fontSize: 12)),
              if (a?.minutes != null)
                Text(
                  l.ruqyahMinutes(context.num(a!.minutes!)),
                  style: TextStyle(color: scheme.onPrimary.withValues(alpha: 0.85), fontSize: 12),
                ),
              const SizedBox(height: DesignTokens.spaceSm),
              Row(
                children: [
                  RIcon(RIcons.book, color: scheme.onPrimary, size: 18),
                  const SizedBox(width: 4),
                  Text(l.ruqyahRead, style: TextStyle(color: scheme.onPrimary)),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }
}

/// All of Sheikh al-Habashi's kinds, by group; «مقروءة» marks the ones that have their text too.
class RuqyahTypesScreen extends StatelessWidget {
  const RuqyahTypesScreen({super.key, required this.sec});
  final RuqyahSection sec;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final types = sec.habashiTypes;
    final groups = [('main', l.ruqyahTitle), ...sec.groups];
    return AdhkarLook(
      child: Scaffold(
        appBar: AppBar(title: Text(l.ruqyahTypes)),
        bottomNavigationBar: const Column(mainAxisSize: MainAxisSize.min, children: [NarrationBar(), MiniPlayer()]),
        body: ReadableWidth(
          child: ListView(
            key: const Key('ruqyahTypes'),
            padding: const EdgeInsets.only(bottom: DesignTokens.spaceXl),
            children: [
              Padding(
                padding: const EdgeInsets.all(DesignTokens.spaceLg),
                child: Text(l.ruqyahHabashiPage, style: theme.textTheme.bodyMedium),
              ),
              for (final (gid, gtitle) in groups) ...[
                Padding(
                  padding: const EdgeInsets.fromLTRB(DesignTokens.spaceLg, DesignTokens.spaceMd, DesignTokens.spaceLg, 4),
                  child: Text(gtitle, style: theme.textTheme.titleMedium?.copyWith(fontWeight: FontWeight.w700)),
                ),
                for (final p in types)
                  if (p.group == gid)
                    Card(
                      margin: const EdgeInsets.symmetric(horizontal: DesignTokens.spaceLg, vertical: 3),
                      child: ListTile(
                        key: Key('ruqyahTypes.${p.id}'),
                        leading: RIcon(
                          p.audio != null ? RIcons.headphones : RIcons.book,
                          color: theme.colorScheme.primary,
                        ),
                        title: Text(p.title),
                        subtitle: Text(
                          [
                            if (p.audio != null && p.hasText)
                              l.ruqyahTextToo
                            else if (p.hasText)
                              l.ruqyahTextOnly
                            else
                              l.ruqyahAudioOnlyTag,
                            if (p.audio?.minutes != null) l.ruqyahMinutes(context.num(p.audio!.minutes!)),
                          ].join(' · '),
                        ),
                        trailing: const RIcon(RIcons.chevron),
                        onTap: () => _open(context, p),
                      ),
                    ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
