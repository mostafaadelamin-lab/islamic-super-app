import 'package:flutter/material.dart';

import '../app_services.dart';
import '../domain/kids_learn.dart';
import '../domain/sahaba.dart';
import '../theme/app_theme.dart';
import '../theme/design_tokens.dart';
import 'adaptive.dart';
import 'kids_learn_screen.dart' show KidsBookScreen, loadKidsLearn;
import 'l10n_ext.dart';
import 'r_icon.dart';
import 'sahaba_screen.dart';

/// «ركن الأبطال» books: the shelf's picture books about the Companions and the Prophet's life
/// (pages already hosted with the book shelf).
const heroBookIds = [10123, 10124, 12884, 19605, 10986, 19607, 13041, 13048, 11033];

/// Stories with a quiz the children can play (the Ten first, then the Sunnah).
List<SahabaItem> kidsQuizItems(SahabaCatalog c) => [
  for (final x in [...c.inGroup('ten'), ...c.inGroup('sunnah')])
    if (quizVisible(x.quiz)) x,
];

/// «ركن الأبطال» in «علّم طفلك» (owner 2026-11-29): picture books, a quiz with stars, and the
/// Companions' cards collected by answering all three questions.
class KidsHeroesScreen extends StatelessWidget {
  const KidsHeroesScreen({super.key, this.books = loadKidsLearn});
  final Future<KidsLearnContent> Function() books;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return DefaultTabController(
      length: 3,
      child: Scaffold(
        appBar: AppBar(
          title: Text(l.kidsHeroes),
          bottom: TabBar(
            tabs: [
              Tab(key: const Key('heroes.tab.books'), text: l.kidsHeroesBooks),
              Tab(key: const Key('heroes.tab.quiz'), text: l.kidsHeroesQuiz),
              Tab(key: const Key('heroes.tab.cards'), text: l.kidsHeroesCards),
            ],
          ),
        ),
        body: ReadableWidth(
          child: FutureBuilder<SahabaCatalog>(
            future: loadSahaba(),
            builder: (context, snap) {
              final c = snap.data;
              if (c == null) return const Center(child: CircularProgressIndicator());
              return ListenableBuilder(
                listenable: context.services.settings,
                builder: (context, _) =>
                    TabBarView(children: [_HeroBooks(loader: books), _HeroQuizList(catalog: c), _HeroCards(catalog: c)]),
              );
            },
          ),
        ),
      ),
    );
  }
}

class _HeroBooks extends StatefulWidget {
  const _HeroBooks({required this.loader});
  final Future<KidsLearnContent> Function() loader;

  @override
  State<_HeroBooks> createState() => _HeroBooksState();
}

class _HeroBooksState extends State<_HeroBooks> {
  late final Future<KidsLearnContent> _future = widget.loader();

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    return FutureBuilder<KidsLearnContent>(
      future: _future,
      builder: (context, snap) {
        final k = snap.data;
        if (k == null) return const Center(child: CircularProgressIndicator());
        final books = [
          for (final id in heroBookIds) ...k.books.where((b) => b.id == id),
        ];
        return GridView.extent(
          key: const Key('heroes.books'),
          maxCrossAxisExtent: 170,
          childAspectRatio: 0.58,
          padding: const EdgeInsets.all(DesignTokens.spaceMd),
          children: [
            for (final b in books)
              InkWell(
                key: Key('heroes.book.${b.id}'),
                borderRadius: BorderRadius.circular(10),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(builder: (_) => KidsBookScreen(book: b, base: k.booksBase)),
                ),
                child: Padding(
                  padding: const EdgeInsets.all(DesignTokens.spaceXs),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(8),
                          child: Image.asset(
                            b.cover,
                            width: double.infinity,
                            fit: BoxFit.cover,
                            errorBuilder: (_, _, _) => Container(color: Theme.of(context).colorScheme.surfaceContainerHighest),
                          ),
                        ),
                      ),
                      const SizedBox(height: 4),
                      Text(b.title, maxLines: 2, overflow: TextOverflow.ellipsis, style: const TextStyle(fontSize: 13, height: 1.25)),
                      Text(l.kidsLearnPages(context.num(b.pages)), style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
              ),
          ],
        );
      },
    );
  }
}

class _Stars extends StatelessWidget {
  const _Stars(this.n, {this.size = 18});
  final int n;
  final double size;

  @override
  Widget build(BuildContext context) => Row(
    mainAxisSize: MainAxisSize.min,
    children: [
      for (var k = 0; k < 3; k++)
        RIcon(RIcons.star, size: size, color: k < n ? AppTheme.brand('gold') : Theme.of(context).disabledColor),
    ],
  );
}

class _HeroQuizList extends StatelessWidget {
  const _HeroQuizList({required this.catalog});
  final SahabaCatalog catalog;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final st = context.services.settings;
    final items = kidsQuizItems(catalog);
    final stars = items.fold<int>(0, (n, x) => n + st.quizBest(x.id));
    return ListView(
      key: const Key('heroes.quiz'),
      padding: const EdgeInsets.only(bottom: DesignTokens.spaceXl),
      children: [
        Padding(
          padding: const EdgeInsets.all(DesignTokens.spaceLg),
          child: Row(
            children: [
              RIcon(RIcons.star, color: AppTheme.brand('gold'), size: 28),
              const SizedBox(width: DesignTokens.spaceSm),
              Expanded(
                child: Text(
                  l.kidsHeroesStars(context.num(stars), context.num(items.length * 3)),
                  key: const Key('heroes.totalStars'),
                  style: Theme.of(context).textTheme.titleMedium,
                ),
              ),
            ],
          ),
        ),
        if (items.isEmpty)
          Padding(padding: const EdgeInsets.all(DesignTokens.spaceLg), child: Text(l.kidsHeroesSoon)),
        for (final x in items)
          Card(
            margin: const EdgeInsets.symmetric(horizontal: DesignTokens.spaceLg, vertical: 3),
            child: ListTile(
              key: Key('heroes.quiz.${x.id}'),
              title: Text(x.ar, style: const TextStyle(fontWeight: FontWeight.w700, fontSize: 17)),
              trailing: _Stars(st.quizBest(x.id)),
              onTap: () => Navigator.of(context).push(
                MaterialPageRoute<void>(
                  builder: (_) => Scaffold(
                    appBar: AppBar(title: Text(x.ar)),
                    body: ReadableWidth(
                      child: ListView(
                        padding: const EdgeInsets.all(DesignTokens.spaceLg),
                        children: [QuizView(id: x.id, quiz: x.quiz!, kids: true)],
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ),
      ],
    );
  }
}

/// «بطاقات الصحابة»: one card for each of the Ten, won with three stars in its quiz.
class _HeroCards extends StatelessWidget {
  const _HeroCards({required this.catalog});
  final SahabaCatalog catalog;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final st = context.services.settings;
    final ten = [for (final x in catalog.inGroup('ten')) if (quizVisible(x.quiz)) x];
    final won = ten.where((x) => st.quizBest(x.id) >= 3).length;
    const cream = Color(0xFFF3E9D2);
    return ListView(
      key: const Key('heroes.cards'),
      padding: const EdgeInsets.all(DesignTokens.spaceLg),
      children: [
        Text(l.kidsHeroesCardsNote(context.num(won), context.num(ten.length)), style: Theme.of(context).textTheme.bodyMedium),
        const SizedBox(height: DesignTokens.spaceMd),
        GridView.extent(
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          maxCrossAxisExtent: 200,
          childAspectRatio: 0.72,
          mainAxisSpacing: DesignTokens.spaceSm,
          crossAxisSpacing: DesignTokens.spaceSm,
          children: [
            for (final x in ten)
              if (st.quizBest(x.id) >= 3)
                Container(
                  key: Key('heroes.card.${x.id}'),
                  padding: const EdgeInsets.all(DesignTokens.spaceMd),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(DesignTokens.radiusLg),
                    border: Border.all(color: AppTheme.brand('gold'), width: 2),
                    gradient: const LinearGradient(
                      begin: Alignment.topCenter,
                      end: Alignment.bottomCenter,
                      colors: [Color(0xFF8A5A2B), Color(0xFF4E2F14)],
                    ),
                  ),
                  child: Column(
                    children: [
                      RIcon(RIcons.star, color: AppTheme.brand('gold'), size: 30),
                      const SizedBox(height: DesignTokens.spaceSm),
                      Text(
                        x.ar,
                        textAlign: TextAlign.center,
                        style: const TextStyle(color: cream, fontSize: 18, fontWeight: FontWeight.w700),
                      ),
                      if (x.sub != null)
                        Text(
                          x.sub!,
                          textAlign: TextAlign.center,
                          style: TextStyle(color: AppTheme.brand('gold'), fontSize: 13),
                        ),
                      const Spacer(),
                      Text(
                        x.quiz!.items.first.proof,
                        maxLines: 4,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.center,
                        style: TextStyle(color: cream.withValues(alpha: 0.85), fontSize: 12, height: 1.6),
                      ),
                    ],
                  ),
                )
              else
                Container(
                  key: Key('heroes.locked.${x.id}'),
                  padding: const EdgeInsets.all(DesignTokens.spaceMd),
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(DesignTokens.radiusLg),
                    color: Theme.of(context).colorScheme.surfaceContainerHighest,
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Text('؟', style: TextStyle(fontSize: 40, color: Theme.of(context).disabledColor)),
                      Text(x.ar, textAlign: TextAlign.center, style: const TextStyle(fontWeight: FontWeight.w600)),
                      const SizedBox(height: 4),
                      _Stars(st.quizBest(x.id), size: 14),
                      Text(l.kidsHeroesLocked, textAlign: TextAlign.center, style: Theme.of(context).textTheme.bodySmall),
                    ],
                  ),
                ),
          ],
        ),
      ],
    );
  }
}
