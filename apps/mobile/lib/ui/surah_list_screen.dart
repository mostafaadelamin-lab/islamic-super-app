import 'package:flutter/material.dart';

import '../app_services.dart';
import 'l10n_ext.dart';
import 'page_reader_screen.dart';
import 'lessons_screen.dart';
import 'quran_index.dart';
import 'search_screen.dart';
import 'adaptive.dart';
import 'r_icon.dart';
import 'shell_back.dart';

class SurahListScreen extends StatefulWidget {
  const SurahListScreen({super.key});

  @override
  State<SurahListScreen> createState() => _SurahListScreenState();
}

class _SurahListScreenState extends State<SurahListScreen> {
  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return Scaffold(
      appBar: AppBar(
        leading: shellBackButton(context),
        title: Text(l.quranIndex),
        centerTitle: true,
        actions: [
          IconButton(
            tooltip: l.quranSearch,
            icon: const RIcon(RIcons.search),
            onPressed: () => Navigator.of(context).push(MaterialPageRoute<void>(builder: (_) => const SearchScreen())),
          ),
          IconButton(
            tooltip: l.quranOpenMushaf,
            icon: const RIcon(RIcons.book),
            onPressed: () {
              final s = context.services;
              final r = s.settings.lastRead;
              Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => PageReaderScreen(initialPage: r == null ? 1 : s.content.quran.pageOf(r)),
                ),
              );
            },
          ),
        ],
      ),
      // The index (Surahs / Quarters, grouped by juz); tapping a row opens the Mushaf page.
      // Owner 2026-11-28: «أحكام التلاوة والتجويد» above the index opens the adult tajweed lessons of «افهم دينك».
      body: ReadableWidth(
        child: Column(
          children: [
            ListTile(
              key: const Key('quran.tajweed'),
              dense: true,
              leading: const RIconBadge(RIcons.headphones),
              title: Text(l.quranTajweed),
              subtitle: Text(l.quranTajweedSub),
              trailing: const RIcon(RIcons.chevronForward),
              onTap: () => Navigator.of(
                context,
              ).push(MaterialPageRoute<void>(builder: (_) => const LessonsScreen(initialTopic: 'tajweed'))),
            ),
            const Divider(height: 1),
            const Expanded(child: QuranIndexView(showTitle: false)),
          ],
        ),
      ),
    );
  }
}
