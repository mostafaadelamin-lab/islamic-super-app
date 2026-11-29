import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../app_services.dart';
import '../domain/adhkar.dart';
import '../domain/nasheeds.dart';
import '../theme/design_tokens.dart';
import 'custom_adhkar.dart';
import 'dhikr_audio.dart';
import 'dhikr_reminders_screen.dart';
import 'dhikr_hadith.dart';
import 'dhikr_tools.dart';
import 'drive_mode_screen.dart';
import 'hisn_screen.dart';
import 'l10n_ext.dart';
import 'prayer_model.dart';
import 'adaptive.dart';
import 'r_icon.dart';
import 'ruqyah_hub_screen.dart';
import 'ruqyah_screen.dart';
import 'tasbih_screen.dart';
import 'adhkar_audio.dart';
import 'adhkar_look.dart';
import 'adhkar_ornaments.dart';
import 'shell_back.dart';

/// Morning from Fajr until Asr, evening otherwise (by the user's prayer times; morning if none).
AdhkarSession adhkarSessionNow(BuildContext context) {
  final s = context.services;
  final today = PrayerView.compute(s).today;
  if (today == null) return AdhkarSession.morning;
  final now = s.clock().toUtc();
  final fajr = today.day.utc['fajr']!;
  final asr = today.day.utc['asr']!;
  return !now.isBefore(fajr) && now.isBefore(asr) ? AdhkarSession.morning : AdhkarSession.evening;
}

/// The Adhkar tab (owner 2026-11-29): a clean index. On top the morning / evening adhkar (the one that
/// fits the time marked «الآن»), then one big card per part: Hisn al-Muslim (which holds the daily adhkar
/// and the duas), the tasbih, ruqyah, ruqyah for children, adhkar alerts and listening; then driving mode.
class AdhkarScreen extends StatelessWidget {
  const AdhkarScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final now = adhkarSessionNow(context);
    void push(Widget w) => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => w));
    Widget header(String text) => Padding(
      padding: const EdgeInsets.fromLTRB(
        DesignTokens.spaceLg,
        DesignTokens.spaceLg,
        DesignTokens.spaceLg,
        DesignTokens.spaceXs,
      ),
      child: Text(
        text,
        style: theme.textTheme.titleMedium?.copyWith(color: scheme.primary, fontWeight: FontWeight.w700),
      ),
    );
    Widget iconBox(RIconData icon) => Container(
      width: 48,
      height: 48,
      decoration: BoxDecoration(color: scheme.primaryContainer, borderRadius: BorderRadius.circular(14)),
      alignment: Alignment.center,
      child: RIcon(icon, color: scheme.primary, size: 26),
    );
    Widget card(String id, RIconData icon, String title, String sub, VoidCallback onTap, {Widget? extra}) => Card(
      key: Key('adhkarHub.$id'),
      margin: EdgeInsets.zero,
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: onTap,
        child: Padding(
          padding: const EdgeInsets.all(DesignTokens.spaceMd),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              iconBox(icon),
              const SizedBox(height: DesignTokens.spaceSm),
              Text(title, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 15.5)),
              const SizedBox(height: 2),
              Text(sub, style: theme.textTheme.bodySmall, maxLines: 3, overflow: TextOverflow.ellipsis),
              if (extra != null) extra,
            ],
          ),
        ),
      ),
    );
    Widget sessionButton(AdhkarSession sess) {
      final on = sess == now;
      final morning = sess == AdhkarSession.morning;
      return Expanded(
        child: FilledButton.icon(
          key: Key('adhkarHub.${sess.name}'),
          style: FilledButton.styleFrom(
            // onPrimary/primary keeps the label readable in dark mode too (primary is light there).
            backgroundColor: scheme.onPrimary,
            foregroundColor: scheme.primary,
            minimumSize: const Size.fromHeight(48),
            side: on ? const BorderSide(color: Colors.white, width: 3) : null,
            padding: const EdgeInsets.symmetric(horizontal: 8),
          ),
          icon: RIcon(morning ? RIcons.sunHigh : RIcons.moon, size: 20),
          label: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Flexible(
                child: Text(
                  morning ? l.adhkarMorningTitle : l.adhkarEveningTitle,
                  overflow: TextOverflow.ellipsis,
                  style: const TextStyle(fontWeight: FontWeight.w700),
                ),
              ),
              if (on) ...[
                const SizedBox(width: 6),
                Container(
                  key: const Key('adhkarHub.now'),
                  padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 1),
                  decoration: BoxDecoration(color: scheme.primary, borderRadius: BorderRadius.circular(99)),
                  child: Text(l.adhkarHubNow, style: TextStyle(color: scheme.onPrimary, fontSize: 11)),
                ),
              ],
            ],
          ),
          onPressed: () => push(AdhkarSessionScreen(initial: sess)),
        ),
      );
    }

    final hero = Container(
      key: const Key('adhkarHub.sessions'),
      margin: const EdgeInsets.fromLTRB(DesignTokens.spaceLg, DesignTokens.spaceSm, DesignTokens.spaceLg, 0),
      padding: const EdgeInsets.all(DesignTokens.spaceLg),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: AlignmentDirectional.topStart,
          end: AlignmentDirectional.bottomEnd,
          colors: [scheme.primary, Color.lerp(scheme.primary, Colors.black, .3)!],
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            l.adhkarHubMorningEvening,
            style: theme.textTheme.titleLarge?.copyWith(color: Colors.white, fontWeight: FontWeight.w700),
          ),
          const SizedBox(height: 4),
          Text(l.adhkarHubSessionsSub, style: theme.textTheme.bodySmall?.copyWith(color: Colors.white70)),
          const SizedBox(height: DesignTokens.spaceMd),
          Row(
            children: [
              sessionButton(AdhkarSession.morning),
              const SizedBox(width: DesignTokens.spaceSm),
              sessionButton(AdhkarSession.evening),
            ],
          ),
        ],
      ),
    );
    final listenButtons = Padding(
      padding: const EdgeInsets.only(top: DesignTokens.spaceSm),
      child: Wrap(
        spacing: DesignTokens.spaceXs,
        runSpacing: DesignTokens.spaceXs,
        children: [
          for (final (a, title) in [(AdhkarAudio.morning, l.adhkarMorning), (AdhkarAudio.evening, l.adhkarEvening)])
            ActionChip(
              key: Key('adhkarAudio.${a.name}'),
              avatar: const RIcon(RIcons.playCircle, size: 18),
              label: Text(title),
              materialTapTargetSize: MaterialTapTargetSize.padded,
              // Owner 2026-11-27: the recording plays inside the adhkar page itself.
              onPressed: () => push(
                AdhkarSessionScreen(
                  initial: a == AdhkarAudio.morning ? AdhkarSession.morning : AdhkarSession.evening,
                  listen: true,
                ),
              ),
            ),
        ],
      ),
    );
    final cards = <Widget>[
      card('hisn', RIcons.hisn, l.adhkarHisn, l.adhkarHubHisnSub, () => push(const HisnScreen())),
      card('tasbih', RIcons.beads, l.tasbihTitle, l.adhkarHubTasbihSub, () => push(const TasbihScreen())),
      card('ruqyah', RIcons.shield, l.ruqyahTitle, l.adhkarHubRuqyahSub, () => push(const RuqyahHubScreen())),
      card(
        'ruqyahKids',
        RIcons.kids,
        l.ruqyahKidsTitle,
        l.adhkarHubRuqyahKidsSub,
        () => push(const RuqyahScreen(kids: true)),
      ),
      // «تنبيهات الأذكار» one tap from the Adhkar tab (owner 2026-11-22).
      card('dhikrReminders', RIcons.alarm, l.dhikrRemTitle, l.dhikrRemEnable, () => push(const DhikrRemindersScreen())),
      card(
        'listen',
        RIcons.headphones,
        l.adhkarListenHeader,
        l.adhkarAlafasy,
        () => push(AdhkarSessionScreen(initial: now, listen: true)),
        extra: listenButtons,
      ),
    ];
    return Scaffold(
      appBar: AppBar(leading: shellBackButton(context), title: Text(l.navAdhkar)),
      body: ReadableWidth(
        child: ListView(
          key: const Key('adhkarHub'),
          padding: const EdgeInsets.only(bottom: DesignTokens.spaceXl),
          children: [
            hero,
            Padding(
              padding: const EdgeInsets.fromLTRB(DesignTokens.spaceLg, DesignTokens.spaceMd, DesignTokens.spaceLg, 0),
              child: LayoutBuilder(
                builder: (context, c) {
                  final cols = c.maxWidth >= 640 ? 3 : 2;
                  final w = (c.maxWidth - DesignTokens.spaceSm * (cols - 1)) / cols;
                  return Wrap(
                    spacing: DesignTokens.spaceSm,
                    runSpacing: DesignTokens.spaceSm,
                    children: [for (final x in cards) SizedBox(width: w, child: x)],
                  );
                },
              ),
            ),
            header(l.driveTitle),
            for (final (sess, icon, title) in [
              (AdhkarSession.morning, RIcons.sunHigh, l.adhkarMorningTitle),
              (AdhkarSession.evening, RIcons.moon, l.adhkarEveningTitle),
            ])
              Card(
                key: Key('adhkarDrive.${sess.name}'),
                margin: const EdgeInsets.symmetric(horizontal: DesignTokens.spaceLg, vertical: DesignTokens.spaceXs),
                child: ListTile(
                  leading: RIcon(RIcons.car, color: scheme.primary, size: 28),
                  title: Text('${l.driveOpen} · $title', style: const TextStyle(fontWeight: FontWeight.w600)),
                  subtitle: Text(l.driveOpenSub),
                  trailing: RIcon(icon),
                  onTap: () => openDriveMode(context, sess),
                ),
              ),
          ],
        ),
      ),
    );
  }
}

/// Morning or evening adhkar, one under the other, with a counter under every
/// item (persisted for the day).
class AdhkarSessionScreen extends StatefulWidget {
  const AdhkarSessionScreen({super.key, this.initial, this.listen = false});
  final AdhkarSession? initial;

  /// Start Alafasy's whole recording at once, in the page (from «استمع للأذكار» on the Adhkar tab).
  final bool listen;

  @override
  State<AdhkarSessionScreen> createState() => AdhkarScreenState();
}

class AdhkarScreenState extends State<AdhkarSessionScreen> {
  AdhkarSession? _session;

  /// The dhikr shown in the one-per-page view.
  int _at = 0;
  AdhkarSession get session => _session!;
  final _autoExit = AdhkarAutoExit();

  @override
  void dispose() {
    _autoExit.dispose();
    super.dispose();
  }

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _session ??= widget.initial ?? _defaultSession();
  }

  AdhkarSession _defaultSession() => adhkarSessionNow(context);

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final s = context.services;
    return StopDhikrAudioOnExit(
      child: AdhkarLook(
        child: Scaffold(
          appBar: AppBar(
            title: Text(session == AdhkarSession.morning ? l.adhkarMorningTitle : l.adhkarEveningTitle),
            actions: const [AdhkarSettingsButton()],
            // Owner 2026-11-26 (option 2): the tools as coloured squares with their names, in a row
            // under the title.
            bottom: PreferredSize(
              preferredSize: const Size.fromHeight(74),
              child: Padding(
                padding: const EdgeInsets.fromLTRB(DesignTokens.spaceMd, 0, DesignTokens.spaceMd, DesignTokens.spaceSm),
                child: Row(
                  children: [
                    for (final (i, w) in <Widget>[
                      TintedAction(
                        key: const Key('customDhikrAdd'),
                        tint: ActionTint.gold,
                        label: l.adhkarBarAdd,
                        tooltip: l.adhkarMineAdd,
                        icon: RIcons.plus,
                        onPressed: () => showCustomDhikrSheet(context, session),
                      ),
                      TintedAction(
                        key: const Key('adhkarDriveMode'),
                        tint: ActionTint.navy,
                        label: l.adhkarBarDrive,
                        tooltip: l.driveOpen,
                        icon: RIcons.car,
                        onPressed: () => openDriveMode(context, session),
                      ),
                      const AdhkarViewToggle(tinted: true),
                      TintedAction(
                        key: const Key('adhkarReminders'),
                        tint: ActionTint.soft,
                        label: l.adhkarBarAlarm,
                        tooltip: l.adhkarReminders,
                        icon: RIcons.alarm,
                        onPressed: () =>
                            showModalBottomSheet<void>(context: context, builder: (_) => const AdhkarRemindersSheet()),
                      ),
                      TintedAction(
                        key: const Key('adhkarReset'),
                        label: l.adhkarBarReset,
                        tooltip: l.adhkarReset,
                        icon: RIcons.reset,
                        onPressed: () => s.adhkar.reset(session),
                      ),
                    ].indexed) ...[if (i > 0) const SizedBox(width: DesignTokens.spaceSm), Expanded(child: w)],
                  ],
                ),
              ),
            ),
          ),
          bottomNavigationBar: const DriveBar(),
          body: ReadableWidth(
            child: ListenableBuilder(
              listenable: Listenable.merge([s.adhkar, s.settings]),
              builder: (context, _) {
                final p = s.adhkar.progress(session);
                _autoExit.update(
                  this.context,
                  complete: p.items.isNotEmpty && p.completedItems == p.items.length,
                  celebrate: session == AdhkarSession.morning ? l.adhkarDoneMorning : l.adhkarDoneEvening,
                  onAgain: () => s.adhkar.reset(session),
                );
                // Owner 2026-11-27: the whole recording plays here, and every dhikr's own recording can be
                // saved for listening without internet.
                final audioCards = <Widget>[
                  AlafasyListenCard(
                    key: ValueKey('alafasy-${session.name}'),
                    audio: session == AdhkarSession.morning ? AdhkarAudio.morning : AdhkarAudio.evening,
                    title: session == AdhkarSession.morning ? l.adhkarMorningTitle : l.adhkarEveningTitle,
                    autoStart: widget.listen && session == widget.initial,
                  ),
                  DhikrOfflineFor(
                    key: ValueKey('offline-${session.name}'),
                    group: 'adhkar-${session.name}',
                    pick: (m) => [for (final d in p.items) d.custom ? null : m.forDhikr(d.index)],
                  ),
                ];
                final header = <Widget>[
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      DesignTokens.spaceLg,
                      DesignTokens.spaceSm,
                      DesignTokens.spaceLg,
                      0,
                    ),
                    child: SegmentedButton<AdhkarSession>(
                      key: const Key('adhkarSession'),
                      segments: [
                        ButtonSegment(
                          value: AdhkarSession.morning,
                          icon: const RIcon(RIcons.sunHigh),
                          label: Text(l.adhkarMorning),
                        ),
                        ButtonSegment(
                          value: AdhkarSession.evening,
                          icon: const RIcon(RIcons.moon),
                          label: Text(l.adhkarEvening),
                        ),
                      ],
                      selected: {session},
                      onSelectionChanged: (v) => setState(() {
                        _session = v.single;
                        _at = 0;
                        _autoExit.restart();
                      }),
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.fromLTRB(
                      DesignTokens.spaceLg,
                      DesignTokens.spaceMd,
                      DesignTokens.spaceLg,
                      0,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          session == AdhkarSession.morning ? l.adhkarMorningTitle : l.adhkarEveningTitle,
                          style: Theme.of(context).textTheme.titleLarge,
                        ),
                        const SizedBox(height: DesignTokens.spaceXs),
                        Text(
                          l.adhkarProgress(context.num(p.completedItems), context.num(p.items.length)),
                          key: const Key('adhkarProgress'),
                        ),
                        const SizedBox(height: DesignTokens.spaceXs),
                        ClipRRect(
                          borderRadius: BorderRadius.circular(DesignTokens.radiusPill),
                          child: LinearProgressIndicator(value: p.fraction, minHeight: 6),
                        ),
                        const SizedBox(height: DesignTokens.spaceXs),
                        Text(l.adhkarTapToCount, style: Theme.of(context).textTheme.bodySmall),
                      ],
                    ),
                  ),
                ];
                if (s.settings.adhkarCards) {
                  // One dhikr per page (owner's choice, 2026-11-11): a bar with the overall progress on
                  // top, the dhikr, "listen to this dhikr", and a big counter that moves on when complete.
                  final n = p.items.length;
                  final pct = (p.fraction * 100).round();
                  // The listen and download cards scroll in the top part (at most 40% of the page), so the
                  // dhikr card keeps its room on small phones.
                  return LayoutBuilder(
                    builder: (context, box) => Column(
                      children: [
                        ConstrainedBox(
                          constraints: BoxConstraints(maxHeight: box.maxHeight * 0.4),
                          child: SingleChildScrollView(child: Column(children: [header.first, ...audioCards])),
                        ),
                        Padding(
                          padding: const EdgeInsets.fromLTRB(
                            DesignTokens.spaceLg,
                            DesignTokens.spaceMd,
                            DesignTokens.spaceLg,
                            0,
                          ),
                          child: Column(
                            children: [
                              ClipRRect(
                                borderRadius: BorderRadius.circular(DesignTokens.radiusPill),
                                child: LinearProgressIndicator(
                                  key: const Key('adhkarTopBar'),
                                  value: p.fraction,
                                  minHeight: 10,
                                ),
                              ),
                              const SizedBox(height: DesignTokens.spaceXs),
                              Row(
                                children: [
                                  Expanded(
                                    child: Text(
                                      l.adhkarItemOf(context.num(_at.clamp(0, n - 1) + 1), context.num(n)),
                                      key: const Key('adhkarItemOf'),
                                    ),
                                  ),
                                  Text(l.adhkarPercentDone(context.num(pct)), key: const Key('adhkarProgress')),
                                ],
                              ),
                            ],
                          ),
                        ),
                        Expanded(
                          child: CardPager(
                            resetKey: session,
                            count: n,
                            isDone: (i) => p.isDone(p.items[i]),
                            onIndex: (i) {
                              unawaited(DhikrPlayer.instance.stop());
                              setState(() => _at = i);
                            },
                            builder: (context, i) =>
                                _DhikrCard(dhikr: p.items[i], session: session, progress: p, big: true),
                          ),
                        ),
                      ],
                    ),
                  );
                }
                return ListView(
                  key: const Key('adhkarList'),
                  padding: const EdgeInsets.only(bottom: DesignTokens.spaceXl),
                  children: [
                    header.first,
                    ...audioCards,
                    ...header.skip(1),
                    for (final (i, d) in p.items.indexed) ...[
                      if (d.custom && (i == 0 || !p.items[i - 1].custom)) const CustomAdhkarHeader(),
                      _DhikrCard(dhikr: d, session: session, progress: p),
                    ],
                    AddCustomDhikrButton(session: session),
                  ],
                );
              },
            ),
          ),
        ),
      ),
    );
  }
}

class _DhikrCard extends StatelessWidget {
  const _DhikrCard({required this.dhikr, required this.session, required this.progress, this.big = false});
  final bool big;
  final Dhikr dhikr;
  final AdhkarSession session;
  final AdhkarProgress progress;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final s = context.services;
    final scheme = Theme.of(context).colorScheme;
    final done = progress.isDone(dhikr);
    final remaining = progress.remaining(dhikr);
    // Owner 2026-11-29: the ornamented themes decorate the card corners and put the counter in a patterned
    // panel inside an ornamental ring.
    final orn = AdhkarOrnament.of(context);
    final counter = Center(
      child: Container(
        key: Key('dhikrCount-${dhikr.index}'),
        width: big ? 170 : 96,
        height: big ? 170 : 96,
        alignment: Alignment.center,
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: done ? scheme.primary : scheme.primaryContainer,
          border: Border.all(color: orn?.o2 ?? scheme.secondary.withValues(alpha: 0.6), width: orn == null ? 4 : 5),
          boxShadow: [
            BoxShadow(
              color: orn == null ? scheme.primary.withValues(alpha: 0.18) : Colors.black26,
              blurRadius: 12,
              offset: const Offset(0, 4),
            ),
          ],
        ),
        child: done
            ? RIcon(RIcons.check, size: big ? 64 : 40, color: scheme.onPrimary)
            : Column(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    context.num('${dhikr.meta.count - remaining}'),
                    style: TextStyle(
                      fontSize: big ? 52 : 30,
                      fontWeight: FontWeight.w700,
                      color: scheme.onPrimaryContainer,
                      height: 1.1,
                    ),
                  ),
                  Text(
                    '/ ${context.num('${dhikr.meta.count}')}',
                    style: TextStyle(fontSize: big ? 18 : 14, color: scheme.onPrimaryContainer),
                  ),
                ],
              ),
      ),
    );
    final card = Card(
      key: Key('dhikr-${dhikr.index}'),
      margin: const EdgeInsets.fromLTRB(DesignTokens.spaceLg, DesignTokens.spaceMd, DesignTokens.spaceLg, 0),
      color: done ? scheme.surfaceContainer : null,
      shape: dhikr.custom
          ? RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(DesignTokens.radiusLg),
              side: BorderSide(color: scheme.secondary, width: 2),
            )
          : null,
      clipBehavior: Clip.antiAlias,
      child: _withCorners(
        orn,
        Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            MergeSemantics(
              child: InkWell(
                key: Key('dhikrTap-${dhikr.index}'),
                onTap: done
                    ? null
                    : () {
                        HapticFeedback.selectionClick();
                        s.adhkar.tap(session, dhikr);
                      },
                child: Padding(
                  padding: const EdgeInsets.all(DesignTokens.spaceLg),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.stretch,
                    children: [
                      if (big && dhikr.custom)
                        const Align(alignment: AlignmentDirectional.centerStart, child: CustomAdhkarTag()),
                      if (big)
                        Padding(
                          padding: const EdgeInsets.only(bottom: DesignTokens.spaceSm),
                          child: Text(
                            l.adhkarRepeatTimes(context.num(dhikr.meta.count)),
                            style: Theme.of(context).textTheme.labelLarge?.copyWith(color: scheme.primary),
                          ),
                        ),
                      Text(
                        dhikrShown(dhikr.text, tashkeel: s.settings.adhkarTashkeel),
                        textDirection: TextDirection.rtl,
                        style: dhikrStyle(context, size: big ? 24 : 18),
                      ),
                      const SizedBox(height: DesignTokens.spaceSm),
                      if (!dhikr.custom)
                        DhikrAudioUrl(
                          pick: (m) => m.forDhikr(dhikr.index),
                          builder: (context, url) => Center(
                            child: DhikrListenButton(url: url, compact: !big),
                          ),
                        ),
                      const SizedBox(height: DesignTokens.spaceMd),
                      if (orn == null)
                        counter
                      else
                        // On a tablet the panel stays a centred medallion, not a wide band (owner 2026-11-29).
                        Center(
                          child: ConstrainedBox(
                            constraints: BoxConstraints(maxWidth: big ? 440 : 360),
                            child: OrnamentCounterPanel(ornament: orn, ringSize: big ? 290 : 150, child: counter),
                          ),
                        ),
                      const SizedBox(height: DesignTokens.spaceXs),
                      Text(
                        done ? l.adhkarDone : (big ? l.adhkarTapCounter : l.adhkarRemaining(context.num(remaining))),
                        textAlign: TextAlign.center,
                        style: Theme.of(context).textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
              ),
            ),
            Builder(
              builder: (context) {
                // A dhikr the user wrote is not from Hisn al-Muslim.
                final source = dhikr.custom
                    ? l.adhkarMine
                    : l.adhkarShareSourceSession(session == AdhkarSession.morning ? l.adhkarMorning : l.adhkarEvening);
                return Wrap(
                  alignment: WrapAlignment.end,
                  children: [
                    if (dhikr.custom)
                      CustomDhikrTools(dhikr: dhikr, session: session)
                    else
                      DhikrHadithButton(key: Key('dhikrHadith-${dhikr.index}'), pick: (m) => m.forDhikr(dhikr.index)),
                    CopyButton(text: dhikr.text, buttonKey: Key('dhikrCopy-${dhikr.index}')),
                    DhikrActions(
                      text: dhikr.text,
                      source: source,
                      where: '$source · ${context.num(progress.items.indexOf(dhikr) + 1)}',
                      keyPrefix: 'dhikr${dhikr.index}',
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
    return card;
  }
}

Widget _withCorners(AdhkarOrnament? orn, Widget child) =>
    orn == null ? child : OrnamentCorners(ornament: orn, child: child);

/// Copies [text] and confirms with a snackbar.
class CopyButton extends StatelessWidget {
  const CopyButton({super.key, required this.text, this.buttonKey});
  final String text;
  final Key? buttonKey;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return TextButton.icon(
      key: buttonKey,
      onPressed: () async {
        final messenger = ScaffoldMessenger.of(context);
        await Clipboard.setData(ClipboardData(text: text));
        messenger.showSnackBar(SnackBar(content: Text(l.adhkarCopied)));
      },
      icon: const RIcon(RIcons.copy, size: 18),
      label: Text(l.adhkarCopy),
    );
  }
}

/// Daily morning / evening adhkar notifications (times are local to the prayer city).
class AdhkarRemindersSheet extends StatelessWidget {
  const AdhkarRemindersSheet({super.key});

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final s = context.services;
    final settings = s.settings;
    return SafeArea(
      child: ListenableBuilder(
        listenable: settings,
        builder: (context, _) => Padding(
          padding: const EdgeInsets.all(DesignTokens.spaceLg),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(l.adhkarReminders, style: Theme.of(context).textTheme.titleMedium),
              for (final morning in [true, false])
                Builder(
                  builder: (context) {
                    final m = settings.adhkarReminder(morning);
                    return SwitchListTile(
                      key: Key(morning ? 'reminderMorning' : 'reminderEvening'),
                      contentPadding: EdgeInsets.zero,
                      title: Text(morning ? l.adhkarReminderMorning : l.adhkarReminderEvening),
                      subtitle: m == null
                          ? null
                          : Text(
                              context.num(
                                '${(m ~/ 60).toString().padLeft(2, '0')}:${(m % 60).toString().padLeft(2, '0')}',
                              ),
                            ),
                      value: m != null,
                      onChanged: (on) async {
                        if (!on) {
                          await settings.setAdhkarReminder(morning, null);
                        } else {
                          final t = await showTimePicker(
                            context: context,
                            initialTime: morning
                                ? const TimeOfDay(hour: 6, minute: 30)
                                : const TimeOfDay(hour: 17, minute: 0),
                          );
                          if (t == null) return;
                          await settings.setAdhkarReminder(morning, t.hour * 60 + t.minute);
                        }
                        await s.reminders.sync();
                      },
                    );
                  },
                ),
              // «تنبيهات الأذكار» (owner 2026-11-20): chosen adhkar every N minutes, said aloud.
              ListTile(
                key: const Key('openDhikrReminders'),
                contentPadding: EdgeInsets.zero,
                leading: const RIcon(RIcons.alarm),
                title: Text(l.dhikrRemTitle),
                subtitle: Text(l.dhikrRemEnable),
                trailing: const RIcon(RIcons.chevronForward),
                onTap: () {
                  Navigator.pop(context);
                  Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const DhikrRemindersScreen()));
                },
              ),
            ],
          ),
        ),
      ),
    );
  }
}
