import 'package:flutter/material.dart';

import '../app_services.dart';
import '../theme/app_theme.dart';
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
            // Owner 2026-11-29: a distinct colour (hero colours + gold edge) so it is noticed.
            Padding(
              padding: const EdgeInsets.fromLTRB(12, 10, 12, 8),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  gradient: LinearGradient(
                    begin: AlignmentDirectional.topStart,
                    end: AlignmentDirectional.bottomEnd,
                    colors: [AppTheme.brand('heroTop'), AppTheme.brand('heroDeep')],
                  ),
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(color: AppTheme.brand('gold'), width: 2),
                ),
                child: Material(
                  type: MaterialType.transparency,
                  child: ListTile(
                    key: const Key('quran.tajweed'),
                    shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
                    leading: CircleAvatar(
                      backgroundColor: AppTheme.brand('gold'),
                      foregroundColor: AppTheme.brand('heroDeep'),
                      child: const RIcon(RIcons.headphones),
                    ),
                    title: Text(
                      l.quranTajweed,
                      style: TextStyle(color: AppTheme.brand('goldSoft'), fontWeight: FontWeight.w700),
                    ),
                    subtitle: Text(l.quranTajweedSub, style: const TextStyle(color: Colors.white)),
                    trailing: RIcon(RIcons.chevronForward, color: AppTheme.brand('gold')),
                    onTap: () => Navigator.of(
                      context,
                    ).push(MaterialPageRoute<void>(builder: (_) => const LessonsScreen(initialTopic: 'tajweed'))),
                  ),
                ),
              ),
            ),
            const Expanded(child: QuranIndexView(showTitle: false)),
          ],
        ),
      ),
    );
  }
}
