// «السفر والعربية» (owner 2026-11-29): the riding dua when the phone connects to the car, the traveller's
// notice, and the traveller's page the notice opens. Every religious text here is copied from its source
// (tools/travel_build.py): the duas from «حصن المسلم», the hadith from Sahih Muslim 686, the explanation
// from Ibn Baz's fatwas in «الرخص الشرعية». Only the screens' own words are ours.

import 'dart:async';

import 'package:flutter/foundation.dart' show TargetPlatform, defaultTargetPlatform;
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

import '../app_services.dart';
import '../data/travel.dart';
import '../domain/rukhas.dart';
import '../domain/travel.dart';
import '../theme/design_tokens.dart';
import 'adaptive.dart';
import 'audio_widgets.dart';
import 'l10n_ext.dart';
import 'library_screen.dart' show PlayTile;
import 'prayer_model.dart' show nearestCity;
import 'r_icon.dart';
import 'rukhas_screen.dart' show FatwaCard, loadRukhas, openTopic, rukhasIcon, topicPlaylist;
import 'stories_screen.dart' show NarrationBar;
import 'widgets.dart' show SectionCard;

Widget _players() => const Column(mainAxisSize: MainAxisSize.min, children: [NarrationBar(), MiniPlayer()]);

bool get _android => defaultTargetPlatform == TargetPlatform.android;
bool get _ios => defaultTargetPlatform == TargetPlatform.iOS;

/// Settings: «السفر والعربية». Both features are off until the user turns them on.
class TravelCarScreen extends StatefulWidget {
  const TravelCarScreen({super.key});

  @override
  State<TravelCarScreen> createState() => _TravelCarScreenState();
}

class _TravelCarScreenState extends State<TravelCarScreen> {
  TravelPermission? _perm;

  /// False when the phone gives only an approximate position: stations and ports need a precise one.
  bool _precise = true;

  @override
  void initState() {
    super.initState();
    unawaited(_refreshPermission());
  }

  Future<void> _refreshPermission() async {
    final t = context.services.travel;
    final st = context.services.settings;
    if (t == null || !(st.travelAlert || st.travelAirport)) return;
    final p = await t.permission();
    final precise = await t.precise();
    if (mounted) {
      setState(() {
        _perm = p;
        _precise = precise;
      });
    }
  }

  Future<void> _pickBluetooth() async {
    final s = context.services;
    final l = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final list = await s.carDua?.pairedDevices();
    if (!mounted) return;
    if (list == null) {
      messenger.showSnackBar(SnackBar(content: Text(l.travelCarBtDenied)));
      return;
    }
    if (list.isEmpty) {
      messenger.showSnackBar(SnackBar(content: Text(l.travelCarBtEmpty)));
      return;
    }
    final chosen = {...s.settings.carBluetooth.map((x) => x.split('|').last)};
    final picked = await showModalBottomSheet<Set<String>>(
      context: context,
      showDragHandle: true,
      builder: (context) => StatefulBuilder(
        builder: (context, setSheet) => SafeArea(
          child: ListView(
            shrinkWrap: true,
            children: [
              ListTile(title: Text(l.travelCarBt, style: Theme.of(context).textTheme.titleMedium)),
              for (final d in list)
                CheckboxListTile(
                  key: Key('bt-${d.split('|').last}'),
                  value: chosen.contains(d.split('|').last),
                  title: Text(d.split('|').first),
                  subtitle: Text(d.split('|').last, textDirection: TextDirection.ltr),
                  onChanged: (v) => setSheet(() {
                    final a = d.split('|').last;
                    v == true ? chosen.add(a) : chosen.remove(a);
                  }),
                ),
              Padding(
                padding: const EdgeInsets.all(DesignTokens.spaceMd),
                child: FilledButton(
                  onPressed: () => Navigator.of(context).pop(chosen),
                  child: Text(l.travelCarBtDone),
                ),
              ),
            ],
          ),
        ),
      ),
    );
    if (picked == null) return;
    await s.settings.setCarBluetooth([
      for (final d in list)
        if (picked.contains(d.split('|').last)) d,
    ]);
  }

  Future<void> _toggleTravel(bool on) async {
    final t = context.services.travel;
    if (t == null) return;
    final l = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    if (!on) {
      await t.disable();
      return;
    }
    final p = await t.enable();
    if (!mounted) return;
    setState(() => _perm = p);
    if (p == TravelPermission.denied) messenger.showSnackBar(SnackBar(content: Text(l.travelCarDenied)));
    unawaited(t.check());
  }

  Future<void> _toggleAirport(bool on) async {
    final t = context.services.travel;
    if (t == null) return;
    final l = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    if (!on) {
      await t.disableAirport();
      return;
    }
    final p = await t.enableAirport();
    if (!mounted) return;
    setState(() => _perm = p);
    if (p == TravelPermission.denied) messenger.showSnackBar(SnackBar(content: Text(l.travelCarDenied)));
    unawaited(_refreshPermission());
    unawaited(t.check());
  }

  Future<void> _homeHere() async {
    final s = context.services;
    final l = context.l10n;
    final messenger = ScaffoldMessenger.of(context);
    final ok =
        await s.travel?.setHomeHere((lat, lng, ar) {
          final c = nearestCity(s.content.cities, lat, lng);
          return ar ? c.nameAr : c.nameEn;
        }) ??
        false;
    if (!mounted) return;
    messenger.showSnackBar(
      SnackBar(
        content: Text(ok ? l.travelCarHomeSet(s.travel!.homeName(context.isArabic)) : l.travelCarHomeHereFail),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final s = context.services;
    final l = context.l10n;
    final ar = context.isArabic;
    final theme = Theme.of(context);
    final small = theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant);
    final settings = s.settings;
    return Scaffold(
      appBar: AppBar(title: Text(l.travelCarTitle)),
      bottomNavigationBar: _players(),
      body: ReadableWidth(
        child: ListenableBuilder(
          listenable: Listenable.merge([settings, ?s.travel]),
          builder: (context, _) {
            final bt = settings.carBluetooth;
            return FutureBuilder<TravelContent>(
              future: s.travelDuas.load(),
              builder: (context, snap) {
                final c = snap.data;
                return ListView(
                  key: const Key('travelCarList'),
                  padding: const EdgeInsets.only(bottom: DesignTokens.spaceXl),
                  children: [
                    SectionCard(
                      title: l.travelCarCarHeader,
                      children: [
                        SwitchListTile(
                          key: const Key('travel.carDua'),
                          contentPadding: EdgeInsets.zero,
                          secondary: const RIcon(RIcons.car),
                          title: Text(l.travelCarCarDua),
                          subtitle: Text(l.travelCarCarDuaHint, style: small),
                          value: settings.carDua,
                          onChanged: settings.setCarDua,
                        ),
                        if (settings.carDua) ...[
                          ListTile(
                            contentPadding: EdgeInsets.zero,
                            title: Text(l.travelCarClip),
                            trailing: SegmentedButton<String>(
                              key: const Key('travel.clip'),
                              showSelectedIcon: false,
                              segments: [
                                for (final id in [TravelContent.rideId, TravelContent.travelId])
                                  ButtonSegment(value: id, label: Text(c?.dua(id)?.title(ar) ?? id)),
                              ],
                              selected: {settings.carDuaClip},
                              onSelectionChanged: (v) => settings.setCarDuaClip(v.single),
                            ),
                          ),
                          SwitchListTile(
                            key: const Key('travel.thenAdhkar'),
                            contentPadding: EdgeInsets.zero,
                            title: Text(l.travelCarThenAdhkar),
                            subtitle: Text(l.travelCarThenAdhkarHint, style: small),
                            value: settings.carDuaThenAdhkar,
                            onChanged: settings.setCarDuaThenAdhkar,
                          ),
                          if (_android)
                            ListTile(
                              key: const Key('travel.bt'),
                              contentPadding: EdgeInsets.zero,
                              leading: const RIcon(RIcons.headphones),
                              title: Text(l.travelCarBt),
                              subtitle: Text(
                                bt.isEmpty
                                    ? '${l.travelCarBtNone} · ${l.travelCarBtHint}'
                                    : '${bt.map((x) => x.split('|').first).join('، ')} · ${l.travelCarBtHint}',
                                style: small,
                              ),
                              trailing: const RIcon(RIcons.chevronForward),
                              onTap: _pickBluetooth,
                            ),
                          if (_ios) ...[
                            const Divider(),
                            Text(l.travelCarIosAutoHint, style: small),
                            const SizedBox(height: DesignTokens.spaceSm),
                            Text(l.travelCarIosSteps, style: theme.textTheme.bodyMedium?.copyWith(height: 1.8)),
                            Align(
                              alignment: AlignmentDirectional.centerStart,
                              child: TextButton.icon(
                                key: const Key('travel.shortcuts'),
                                onPressed: () => s.carDua?.openShortcuts(),
                                icon: const RIcon(RIcons.external, size: 18),
                                label: Text(l.travelCarOpenShortcuts),
                              ),
                            ),
                          ],
                        ],
                        if (c != null)
                          for (final d in c.duas)
                            ListTile(
                              key: Key('travel.dua-${d.id}'),
                              contentPadding: EdgeInsets.zero,
                              leading: const RIcon(RIcons.dua),
                              title: Text(d.title(ar)),
                              subtitle: Text(d.source(ar), style: small),
                              trailing: const RIcon(RIcons.chevronForward),
                              onTap: () => _openDua(context, d),
                            ),
                      ],
                    ),
                    SectionCard(
                      title: l.travelCarTravelHeader,
                      children: [
                        SwitchListTile(
                          key: const Key('travel.alert'),
                          contentPadding: EdgeInsets.zero,
                          secondary: const RIcon(RIcons.plane),
                          title: Text(l.travelCarTravelAlert),
                          subtitle: Text(
                            l.travelCarTravelAlertHint(context.num(c?.distanceKm ?? 80)),
                            style: small,
                          ),
                          value: settings.travelAlert,
                          onChanged: s.travel == null ? null : _toggleTravel,
                        ),
                        SwitchListTile(
                          key: const Key('travel.airport'),
                          contentPadding: EdgeInsets.zero,
                          secondary: const RIcon(RIcons.dua),
                          title: Text(l.travelCarAirport),
                          subtitle: Text(l.travelCarAirportHint, style: small),
                          value: settings.travelAirport,
                          onChanged: s.travel == null ? null : _toggleAirport,
                        ),
                        if (settings.travelAirport && !_precise && _perm != null && _perm != TravelPermission.denied)
                          ListTile(
                            key: const Key('travel.precise'),
                            contentPadding: EdgeInsets.zero,
                            leading: RIcon(RIcons.info, color: theme.colorScheme.error),
                            title: Text(l.travelAskPrecise, style: small),
                            trailing: TextButton(
                              onPressed: () async {
                                await s.travel?.openAppSettings();
                                await _refreshPermission();
                              },
                              child: Text(l.travelCarOpenSettings),
                            ),
                          ),
                        if ((settings.travelAlert || settings.travelAirport) && _perm == TravelPermission.whileUsing)
                          ListTile(
                            key: const Key('travel.always'),
                            contentPadding: EdgeInsets.zero,
                            leading: RIcon(RIcons.info, color: theme.colorScheme.error),
                            title: Text(l.travelCarAlways, style: small),
                            trailing: TextButton(
                              onPressed: () async {
                                await s.travel?.openAppSettings();
                                await _refreshPermission();
                              },
                              child: Text(l.travelCarOpenSettings),
                            ),
                          ),
                        if (s.travel != null) ...[
                          ListTile(
                            key: const Key('travel.home'),
                            contentPadding: EdgeInsets.zero,
                            leading: const RIcon(RIcons.location),
                            title: Text(l.travelCarHome),
                            subtitle: Text(l.travelCarHomeHint, style: small),
                            trailing: Text(
                              s.travel!.homeName(ar),
                              style: theme.textTheme.titleSmall?.copyWith(color: theme.colorScheme.primary),
                            ),
                          ),
                          ListTile(
                            key: const Key('travel.homeHere'),
                            contentPadding: EdgeInsets.zero,
                            leading: const RIcon(RIcons.myLocation),
                            title: Text(l.travelCarHomeHere),
                            trailing: const RIcon(RIcons.chevronForward),
                            onTap: _homeHere,
                          ),
                          if (s.travel!.lastKm case final km? when settings.travelAlert)
                            Text(
                              l.travelCarNow(context.num(roundKm(km)), s.travel!.homeName(ar)),
                              style: small,
                            ),
                        ],
                        ListTile(
                          key: const Key('travel.openTraveler'),
                          contentPadding: EdgeInsets.zero,
                          leading: const RIcon(RIcons.openBook),
                          title: Text(l.travelerEntry),
                          subtitle: Text(l.travelerEntrySub, style: small),
                          trailing: const RIcon(RIcons.chevronForward),
                          onTap: () => Navigator.of(
                            context,
                          ).push(MaterialPageRoute<void>(builder: (_) => const TravelerScreen())),
                        ),
                      ],
                    ),
                    Padding(
                      padding: const EdgeInsets.symmetric(horizontal: DesignTokens.spaceXl),
                      child: Text('🔒 ${l.travelCarPrivacy}', style: small, textAlign: TextAlign.center),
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

/// «أدعية الركوب والسفر» in the duas of the adhkar section (owner 2026-11-30): the three duas of «حصن المسلم»,
/// each with its recording, and the way to the car and airport settings.
class TravelDuasScreen extends StatelessWidget {
  const TravelDuasScreen({super.key});

  @override
  Widget build(BuildContext context) {
    final s = context.services;
    final ar = context.isArabic;
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(title: Text(l.carDuasTitle)),
      bottomNavigationBar: _players(),
      body: FutureBuilder<TravelContent>(
        future: s.travelDuas.load(),
        builder: (context, snap) {
          final c = snap.data;
          if (c == null) return const Center(child: CircularProgressIndicator());
          return ReadableWidth(
            child: ListView(
              key: const Key('travelDuas'),
              padding: const EdgeInsets.symmetric(vertical: DesignTokens.spaceSm),
              children: [
                for (final d in c.duas)
                  Card(
                    margin: const EdgeInsets.symmetric(
                      horizontal: DesignTokens.spaceLg,
                      vertical: DesignTokens.spaceXs,
                    ),
                    child: ListTile(
                      key: Key('travelDuas.${d.id}'),
                      leading: const RIcon(RIcons.dua),
                      title: Text(d.title(ar), style: const TextStyle(fontWeight: FontWeight.w600)),
                      subtitle: Text(d.source(ar)),
                      trailing: const RIcon(RIcons.playCircle),
                      onTap: () => _openDua(context, d),
                    ),
                  ),
                Card(
                  margin: const EdgeInsets.fromLTRB(
                    DesignTokens.spaceLg,
                    DesignTokens.spaceMd,
                    DesignTokens.spaceLg,
                    DesignTokens.spaceXs,
                  ),
                  color: Theme.of(context).colorScheme.primaryContainer,
                  child: ListTile(
                    key: const Key('travelDuas.settings'),
                    leading: const RIcon(RIcons.car),
                    title: Text(l.travelCarTitle, style: const TextStyle(fontWeight: FontWeight.w600)),
                    subtitle: Text(l.travelDuasSettingsSub),
                    trailing: const RIcon(RIcons.chevronForward),
                    onTap: () => Navigator.of(
                      context,
                    ).push(MaterialPageRoute<void>(builder: (_) => const TravelCarScreen())),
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

void _openDua(BuildContext context, TravelDua d) =>
    Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => DuaScreen(duaId: d.id)));

/// One dua: its text as «حصن المسلم» gives it, the source, and its recording.
class DuaScreen extends StatelessWidget {
  const DuaScreen({super.key, required this.duaId, this.autoplay = false});
  final String duaId;
  final bool autoplay;

  @override
  Widget build(BuildContext context) {
    final s = context.services;
    final ar = context.isArabic;
    final l = context.l10n;
    final theme = Theme.of(context);
    return FutureBuilder<TravelContent>(
      future: s.travelDuas.load(),
      builder: (context, snap) {
        final d = snap.data?.dua(duaId);
        return Scaffold(
          appBar: AppBar(title: Text(d?.title(ar) ?? '')),
          bottomNavigationBar: _players(),
          body: d == null
              ? const Center(child: CircularProgressIndicator())
              : ReadableWidth(
                  child: ListView(
                    key: Key('dua-${d.id}'),
                    padding: const EdgeInsets.all(DesignTokens.spaceLg),
                    children: [
                      Card(
                        margin: EdgeInsets.zero,
                        child: Padding(
                          padding: const EdgeInsets.all(DesignTokens.spaceLg),
                          child: Text(
                            d.text,
                            textAlign: TextAlign.center,
                            textDirection: TextDirection.rtl,
                            style: theme.textTheme.titleLarge?.copyWith(height: 2, fontWeight: FontWeight.w500),
                          ),
                        ),
                      ),
                      Padding(
                        padding: const EdgeInsets.symmetric(vertical: DesignTokens.spaceSm),
                        child: Text(
                          d.source(ar),
                          textAlign: TextAlign.center,
                          style: theme.textTheme.bodySmall?.copyWith(color: theme.colorScheme.onSurfaceVariant),
                        ),
                      ),
                      PlayTile(
                        key: Key('dua-${d.id}-play'),
                        series: TravelDuas.series,
                        episode: TravelDuas.episode(d),
                        title: l.duaListen,
                        remember: false,
                      ),
                    ],
                  ),
                ),
        );
      },
    );
  }
}

/// «رخص المسافر»: the hadith, Ibn Baz's simple explanation (with his recording), the travel topics of
/// «الرخص الشرعية» and the travel duas. The traveller's notice opens it.
class TravelerScreen extends StatelessWidget {
  const TravelerScreen({super.key, this.rukhasLoader = loadRukhas});
  final Future<Rukhas> Function() rukhasLoader;

  @override
  Widget build(BuildContext context) {
    final s = context.services;
    final l = context.l10n;
    final ar = context.isArabic;
    final theme = Theme.of(context);
    final scheme = theme.colorScheme;
    final body = (theme.textTheme.bodyLarge ?? const TextStyle()).copyWith(height: 1.9);
    final muted = theme.textTheme.bodySmall?.copyWith(color: scheme.onSurfaceVariant);
    return Scaffold(
      appBar: AppBar(title: Text(l.travelerTitle)),
      bottomNavigationBar: _players(),
      body: FutureBuilder<(TravelContent, Rukhas)>(
        future: Future.wait([s.travelDuas.load(), rukhasLoader()]).then((x) => (x[0] as TravelContent, x[1] as Rukhas)),
        builder: (context, snap) {
          final data = snap.data;
          if (data == null) return const Center(child: CircularProgressIndicator());
          final (c, r) = data;
          final km = s.travel?.lastKm;
          final away = km != null && km >= c.distanceKm;
          Widget header(String text) => Padding(
            padding: const EdgeInsets.fromLTRB(4, DesignTokens.spaceLg, 4, DesignTokens.spaceSm),
            child: Row(
              children: [
                RIcon(RIcons.openBook, size: 18, color: scheme.primary),
                const SizedBox(width: 6),
                Text(text, style: theme.textTheme.titleSmall?.copyWith(color: scheme.primary)),
              ],
            ),
          );
          return ListenableBuilder(
            listenable: s.narration,
            builder: (context, _) => ReadableWidth(
              child: ListView(
                key: const Key('travelerList'),
                padding: const EdgeInsets.all(DesignTokens.spaceLg),
                children: [
                  Card(
                    margin: EdgeInsets.zero,
                    color: scheme.primary,
                    child: Padding(
                      padding: const EdgeInsets.all(DesignTokens.spaceLg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            away ? l.travelerHero : l.travelerTitle,
                            style: theme.textTheme.titleLarge?.copyWith(color: scheme.onPrimary),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            away
                                ? l.travelerHeroAway(context.num(roundKm(km)), s.travel!.homeName(ar))
                                : l.travelerHeroIntro,
                            style: theme.textTheme.bodyMedium?.copyWith(color: scheme.onPrimary),
                          ),
                        ],
                      ),
                    ),
                  ),
                  header(l.travelerHadith),
                  Card(
                    key: const Key('traveler.hadith'),
                    margin: EdgeInsets.zero,
                    child: Padding(
                      padding: const EdgeInsets.all(DesignTokens.spaceLg),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.stretch,
                        children: [
                          Text(c.hadith, textDirection: TextDirection.rtl, style: body),
                          const SizedBox(height: DesignTokens.spaceSm),
                          Row(
                            children: [
                              Expanded(child: Text(ar ? c.hadithSourceAr : c.hadithSourceEn, style: muted)),
                              TextButton.icon(
                                onPressed: () =>
                                    launchUrl(Uri.parse(c.hadithUrl), mode: LaunchMode.externalApplication),
                                icon: const RIcon(RIcons.external, size: 16),
                                label: Text(l.rukhasSource),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                  ),
                  header(l.travelerExplain),
                  for (final id in c.explain)
                    if (_find(r, id) case (final t, final f)) FatwaCard(topic: t, fatwa: f, playlist: topicPlaylist(t)),
                  header(l.travelerTopics),
                  Card(
                    margin: EdgeInsets.zero,
                    child: Column(
                      children: [
                        for (final id in c.topics)
                          if (r.topic(id) case final t?)
                            ListTile(
                              key: Key('traveler.topic-$id'),
                              leading: RIconBadge(rukhasIcon(t.icon)),
                              title: Text(t.title(ar)),
                              subtitle: Text(t.sub(ar)),
                              trailing: const RIcon(RIcons.chevronForward),
                              onTap: () => openTopic(context, r, t),
                            ),
                      ],
                    ),
                  ),
                  header(l.travelerDuas),
                  Card(
                    margin: EdgeInsets.zero,
                    child: Column(
                      children: [
                        for (final d in c.duas)
                          ListTile(
                            key: Key('traveler.dua-${d.id}'),
                            leading: const RIconBadge(RIcons.dua),
                            title: Text(d.title(ar)),
                            subtitle: Text(d.source(ar)),
                            trailing: const RIcon(RIcons.chevronForward),
                            onTap: () => _openDua(context, d),
                          ),
                      ],
                    ),
                  ),
                  Padding(
                    padding: const EdgeInsets.only(top: DesignTokens.spaceLg),
                    child: Text(l.rukhasVerbatim, textAlign: TextAlign.center, style: muted),
                  ),
                ],
              ),
            ),
          );
        },
      ),
    );
  }

  /// The topic a fatwa sits in (its recording plays in that topic's list).
  static (RukhsaTopic, Fatwa)? _find(Rukhas r, int id) {
    for (final s in r.sections) {
      for (final t in s.topics) {
        for (final f in t.fatwas) {
          if (f.id == id) return (t, f);
        }
      }
    }
    return null;
  }
}
