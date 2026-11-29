/// «الصحابة والقصص» (owner 2026-11-29, under «افهم دينك»): stories of the Companions, the Ten promised
/// Paradise, the Mothers of the Believers and women Companions, the Successors, the Prophets, the
/// Prophet's life in brief and stories from the Sunnah.
/// Every text is copied word for word from a published book (never written by us); the book, volume and
/// page are shown under each story. Built by tools/sahaba_build.py into assets/content/sahaba.v1.json.
library;

import 'dart:convert';

class SahabaGroup {
  const SahabaGroup(this.id, this.ar, this.en);
  final String id;
  final String ar;
  final String en;
  String title(bool arabic) => arabic ? ar : en;
}

class SahabaBook {
  const SahabaBook({required this.ar, required this.author, required this.publisher, required this.en, required this.url});
  final String ar;
  final String author;
  final String publisher;
  final String en;
  final String url;
}

/// One episode about the story from a lesson series already in «افهم دينك» («استمع»).
class SahabaAudio {
  const SahabaAudio({
    required this.series,
    required this.n,
    required this.url,
    required this.seconds,
    required this.title,
    required this.seriesTitle,
    required this.sheikh,
  });
  final String series;
  final int n;
  final String url;
  final int seconds;
  final String title;
  final String seriesTitle;
  final String sheikh;

  static SahabaAudio? tryParse(Object? j) {
    if (j is! Map) return null;
    final u = j['u'], series = j['series'], n = j['n'];
    if (u is! String || series is! String || n is! int) return null;
    return SahabaAudio(
      series: series,
      n: n,
      url: u,
      seconds: (j['s'] as num?)?.toInt() ?? 0,
      title: j['t'] as String? ?? '',
      seriesTitle: j['sa'] as String? ?? '',
      sheikh: j['by'] as String? ?? '',
    );
  }
}

class QuizItem {
  const QuizItem({required this.question, required this.options, required this.answer, required this.proof});
  final String question;
  final List<String> options;
  final int answer;

  /// The sentence of the story itself that holds the answer (verbatim).
  final String proof;
}

/// Three questions after a story. [approved]: the owner reviewed them (until then they are hidden).
class Quiz {
  const Quiz(this.items, {required this.approved});
  final List<QuizItem> items;
  final bool approved;

  static Quiz? tryParse(Object? j) {
    if (j is! Map || j['items'] is! List) return null;
    final items = <QuizItem>[];
    for (final q in j['items'] as List) {
      if (q is! Map) continue;
      final o = q['o'];
      if (q['q'] is! String || o is! List || q['a'] is! int) continue;
      items.add(
        QuizItem(
          question: q['q'] as String,
          options: [for (final x in o) '$x'],
          answer: q['a'] as int,
          proof: q['proof'] as String? ?? '',
        ),
      );
    }
    return items.isEmpty ? null : Quiz(items, approved: j['review'] == 'approved');
  }
}

/// A paragraph: text with `{page.n}` markers right after a word explained in the book's footnotes.
class SahabaPara {
  const SahabaPara(this.text);
  final String text;
  static final marker = RegExp(r'\{(\d+\.\d+)\}');
  String get plain => text.replaceAll(marker, '');
}

/// A kind of story; its badges in the lists: 📖 read (all), 🎧 listen (with [audio]), ✓ done.
abstract class SahabaItem {
  String get id;
  String get group;
  String get ar;
  String? get sub;
  List<SahabaAudio> get audio;
  Quiz? get quiz;
}

class SahabaStory implements SahabaItem {
  const SahabaStory({
    required this.id,
    required this.group,
    required this.ar,
    required this.sub,
    required this.book,
    required this.vol,
    required this.page,
    required this.url,
    required this.minutes,
    required this.paras,
    required this.notes,
    required this.audio,
    required this.quiz,
  });
  @override
  final String id;
  @override
  final String group;
  @override
  final String ar;
  @override
  final String? sub;
  final String book;
  final String? vol;
  final int? page;
  final String url;
  final int minutes;
  final List<SahabaPara> paras;

  /// Word meanings from the book's own footnotes, by marker ("page.n").
  final Map<String, String> notes;
  @override
  final List<SahabaAudio> audio;
  @override
  final Quiz? quiz;

  static SahabaStory? tryParse(Object? j) {
    if (j is! Map) return null;
    final id = j['id'], ar = j['ar'], paras = j['paras'];
    if (id is! String || ar is! String || paras is! List) return null;
    final notes = j['notes'];
    return SahabaStory(
      id: id,
      group: j['group'] as String? ?? '',
      ar: ar,
      sub: j['sub'] as String?,
      book: j['book'] as String? ?? '',
      vol: j['vol']?.toString(),
      page: (j['page'] as num?)?.toInt(),
      url: j['url'] as String? ?? '',
      minutes: (j['minutes'] as num?)?.toInt() ?? 1,
      paras: [
        for (final p in paras)
          if (p is Map && p['t'] is String) SahabaPara(p['t'] as String),
      ],
      notes: notes is Map ? {for (final e in notes.entries) '${e.key}': '${e.value}'} : const {},
      audio: [if (j['audio'] is List) ...(j['audio'] as List).map(SahabaAudio.tryParse).whereType<SahabaAudio>()],
      quiz: Quiz.tryParse(j['quiz']),
    );
  }
}

/// A story from the Sunnah: the hadith as published by HadeethEnc, with its simplified explanation.
class SunnahStory implements SahabaItem {
  const SunnahStory({
    required this.id,
    required this.ar,
    required this.hadith,
    required this.attribution,
    required this.grade,
    required this.explanation,
    required this.url,
    required this.audio,
    required this.quiz,
  });
  @override
  final String id;
  @override
  String get group => 'sunnah';
  @override
  final String ar;
  @override
  String? get sub => attribution;
  final String hadith;
  final String attribution;
  final String grade;
  final String explanation;
  final String url;
  @override
  final List<SahabaAudio> audio;
  @override
  final Quiz? quiz;

  int get minutes => ((hadith.length + explanation.length) / 900).ceil().clamp(1, 60);

  static SunnahStory? tryParse(Object? j) {
    if (j is! Map || j['id'] is! String || j['hadith'] is! String) return null;
    return SunnahStory(
      id: j['id'] as String,
      ar: j['ar'] as String? ?? '',
      hadith: j['hadith'] as String,
      attribution: j['attribution'] as String? ?? '',
      grade: j['grade'] as String? ?? '',
      explanation: j['explanation'] as String? ?? '',
      url: j['url'] as String? ?? '',
      audio: [if (j['audio'] is List) ...(j['audio'] as List).map(SahabaAudio.tryParse).whereType<SahabaAudio>()],
      quiz: Quiz.tryParse(j['quiz']),
    );
  }
}

/// A prophet: the Quranic story (verses of «قصص قرآنية») + Sheikh al-Sha'rawi's episodes.
class ProphetStory implements SahabaItem {
  const ProphetStory({required this.id, required this.ar, required this.story, required this.audio});
  @override
  final String id;
  @override
  String get group => 'prophets';
  @override
  final String ar;
  @override
  String? get sub => null;

  /// Id in the Quranic stories catalog.
  final String story;
  @override
  final List<SahabaAudio> audio;
  @override
  Quiz? get quiz => null;

  static ProphetStory? tryParse(Object? j) {
    if (j is! Map || j['id'] is! String || j['story'] is! String) return null;
    return ProphetStory(
      id: j['id'] as String,
      ar: j['ar'] as String? ?? '',
      story: j['story'] as String,
      audio: [if (j['audio'] is List) ...(j['audio'] as List).map(SahabaAudio.tryParse).whereType<SahabaAudio>()],
    );
  }
}

class TenHadith {
  const TenHadith(this.text, this.source, this.url);
  final String text;
  final String source;
  final String url;
}

class SahabaCatalog {
  const SahabaCatalog({
    required this.groups,
    required this.books,
    required this.stories,
    required this.sunnah,
    required this.prophets,
    this.tenHadith,
  });

  static const empty = SahabaCatalog(groups: [], books: {}, stories: [], sunnah: [], prophets: []);

  final List<SahabaGroup> groups;
  final Map<String, SahabaBook> books;
  final List<SahabaStory> stories;
  final List<SunnahStory> sunnah;
  final List<ProphetStory> prophets;
  final TenHadith? tenHadith;

  factory SahabaCatalog.parse(String raw) {
    final j = jsonDecode(raw);
    if (j is! Map) return empty;
    final books = <String, SahabaBook>{};
    final b = j['books'];
    if (b is Map) {
      for (final e in b.entries) {
        final v = e.value;
        if (v is! Map) continue;
        books['${e.key}'] = SahabaBook(
          ar: v['ar'] as String? ?? '',
          author: v['author'] as String? ?? '',
          publisher: v['publisher'] as String? ?? '',
          en: v['en'] as String? ?? '',
          url: v['url'] as String? ?? '',
        );
      }
    }
    final th = j['tenHadith'];
    return SahabaCatalog(
      groups: [
        if (j['groups'] is List)
          for (final g in j['groups'] as List)
            if (g is Map && g['id'] is String) SahabaGroup(g['id'] as String, g['ar'] as String? ?? '', g['en'] as String? ?? ''),
      ],
      books: books,
      stories: [if (j['stories'] is List) ...(j['stories'] as List).map(SahabaStory.tryParse).whereType<SahabaStory>()],
      sunnah: [if (j['sunnah'] is List) ...(j['sunnah'] as List).map(SunnahStory.tryParse).whereType<SunnahStory>()],
      prophets: [if (j['prophets'] is List) ...(j['prophets'] as List).map(ProphetStory.tryParse).whereType<ProphetStory>()],
      tenHadith: th is Map && th['text'] is String
          ? TenHadith(th['text'] as String, th['source'] as String? ?? '', th['url'] as String? ?? '')
          : null,
    );
  }

  List<SahabaItem> inGroup(String group) => switch (group) {
    'sunnah' => sunnah,
    'prophets' => prophets,
    _ => [for (final s in stories) if (s.group == group) s],
  };

  SahabaItem? byId(String id) {
    for (final s in stories) {
      if (s.id == id) return s;
    }
    for (final s in sunnah) {
      if (s.id == id) return s;
    }
    for (final s in prophets) {
      if (s.id == id) return s;
    }
    return null;
  }

  /// «قصة اليوم»: one readable story per calendar day, the same for everyone (Companions, women
  /// Companions, Successors and the Sunnah in turn).
  SahabaItem? ofDay(DateTime day) {
    final pool = <SahabaItem>[
      for (final s in stories)
        if (s.group != 'seerah') s,
      ...sunnah,
    ];
    if (pool.isEmpty) return null;
    final d = DateTime.utc(day.year, day.month, day.day).difference(DateTime.utc(2026)).inDays;
    // A step coprime with the pool size walks every story before repeating, mixing the doors.
    var step = 37;
    while (_gcd(step, pool.length) != 1) {
      step++;
    }
    return pool[(d * step) % pool.length];
  }

  /// Everything with a «استمع» episode, for driving mode / CarPlay (audio only).
  List<SahabaItem> get listenable => [
    for (final g in groups)
      for (final s in inGroup(g.id))
        if (s.audio.isNotEmpty) s,
  ];

  static int _gcd(int a, int b) => b == 0 ? a : _gcd(b, a % b);
}
