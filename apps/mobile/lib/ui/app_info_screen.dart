import 'package:flutter/material.dart';

import 'package:url_launcher/url_launcher.dart';

import '../app_services.dart';
import 'about_screen.dart';
import 'contact_screen.dart';
import 'help_screen.dart';
import 'in_app_doc_screen.dart';
import 'l10n_ext.dart';
import 'onboarding_screen.dart';
import 'r_icon.dart';
import 'widgets.dart';
import 'adaptive.dart';

/// «التطبيق»: about, privacy, sources and proof, contact, FAQ, share and rate. Owner 2026-11-28: its own
/// entry in «المزيد» under the settings, so the settings screen holds only settings.
class AppInfoScreen extends StatelessWidget {
  const AppInfoScreen({super.key});

  void _push(BuildContext context, Widget page) =>
      Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => page));

  @override
  Widget build(BuildContext context) {
    final s = context.services;
    final l = context.l10n;
    final links = s.content.links;
    final store = links.storeFor(Theme.of(context).platform);
    return Scaffold(
      appBar: AppBar(title: Text(l.settingsAppSection)),
      body: ReadableWidth(
        child: ListView(
          key: const Key('appInfoList'),
          children: [
            SectionCard(
              children: [
                ListTile(
                  key: const Key('tourTile'),
                  contentPadding: EdgeInsets.zero,
                  leading: const RIcon(RIcons.info),
                  title: Text(l.settingsTour),
                  trailing: const RIcon(RIcons.chevronForward),
                  onTap: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (c) => OnboardingScreen(replay: true, onDone: () => Navigator.of(c).pop()),
                    ),
                  ),
                ),
                ListTile(
                  key: const Key('shareTile'),
                  contentPadding: EdgeInsets.zero,
                  leading: const RIcon(RIcons.share),
                  title: Text(l.helpShareApp),
                  onTap: () => s.sharer.shareText(shareAppText(l, links)),
                ),
                if (store != null)
                  ListTile(
                    key: const Key('rateTile'),
                    contentPadding: EdgeInsets.zero,
                    leading: const RIcon(RIcons.star),
                    title: Text(l.helpRate),
                    trailing: const RIcon(RIcons.chevronForward),
                    onTap: () => launchUrl(Uri.parse(store), mode: LaunchMode.externalApplication),
                  ),
                ListTile(
                  key: const Key('contactTile'),
                  contentPadding: EdgeInsets.zero,
                  leading: const RIcon(RIcons.mail),
                  title: Text(l.helpContact),
                  trailing: const RIcon(RIcons.chevronForward),
                  onTap: () => _push(context, const ContactScreen()),
                ),
                ListTile(
                  key: const Key('suggestTile'),
                  contentPadding: EdgeInsets.zero,
                  leading: const RIcon(RIcons.bulb),
                  title: Text(l.settingsSuggest),
                  trailing: const RIcon(RIcons.chevronForward),
                  onTap: () => _push(context, ContactScreen(initialTitle: l.settingsSuggestTitle)),
                ),
                ListTile(
                  key: const Key('faqTile'),
                  contentPadding: EdgeInsets.zero,
                  leading: const RIcon(RIcons.help),
                  title: Text(l.helpFaq),
                  trailing: const RIcon(RIcons.chevronForward),
                  onTap: () => _push(context, const HelpScreen()),
                ),
                ListTile(
                  key: const Key('aboutTile'),
                  contentPadding: EdgeInsets.zero,
                  leading: const RIcon(RIcons.info),
                  title: Text(l.settingsAbout),
                  subtitle: Text(l.aboutVersion(context.num(AboutScreen.appVersion))),
                  trailing: const RIcon(RIcons.chevronForward),
                  onTap: () => _push(context, const AboutScreen()),
                ),
                ListTile(
                  key: const Key('sourcesTile'),
                  contentPadding: EdgeInsets.zero,
                  leading: const RIcon(RIcons.book),
                  title: Text(l.aboutProofTitle),
                  trailing: const RIcon(RIcons.chevronForward),
                  // Owner 2026-11-28: the sources and proof page sits in this list too, opened inside the app.
                  onTap: () => _push(
                    context,
                    InAppDocScreen(title: l.aboutProofTitle, asset: InAppDocScreen.sourcesAsset, anchor: 'proof'),
                  ),
                ),
                ListTile(
                  key: const Key('privacyTile'),
                  contentPadding: EdgeInsets.zero,
                  leading: const RIcon(RIcons.shield),
                  title: Text(l.settingsPrivacy),
                  trailing: const RIcon(RIcons.chevronForward),
                  // Owner 2026-11-27: opens inside the app (the website's own page, bundled).
                  onTap: () =>
                      _push(context, InAppDocScreen(title: l.settingsPrivacy, asset: InAppDocScreen.privacyAsset)),
                ),
                ListTile(
                  key: const Key('ourAppsTile'),
                  contentPadding: EdgeInsets.zero,
                  leading: const RIcon(RIcons.list),
                  title: Text(l.settingsOurApps),
                  subtitle: Text(l.settingsOurAppsSoon),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
