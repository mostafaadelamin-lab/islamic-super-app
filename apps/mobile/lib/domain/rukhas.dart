// «الرُّخَص الشرعية» (owner 2026-11-29): travel, prayer and fasting concessions.
//
// Every question, answer and footnote is Ibn Baz's fatwa copied verbatim from binbaz.org.sa
// (tools/rukhas_build.py); only the grouping into sections/topics and the topic titles are ours.
import 'dart:convert';

/// A piece of fatwa text: plain, a Quran quotation, a hadith, an honorific, or a footnote marker.
enum RunKind { plain, aaya, hadith, honorific, footnote }

class FatwaRun {
  const FatwaRun(this.kind, this.text, {this.footnote});
  final RunKind kind;
  final String text;

  /// Footnote number (only for [RunKind.footnote]).
  final int? footnote;

  factory FatwaRun.fromJson(Map<String, dynamic> j) {
    final k = j['k'] as String?;
    if (k == 'fn') return FatwaRun(RunKind.footnote, '', footnote: j['n'] as int);
    final kind = switch (k) {
      'aaya' => RunKind.aaya,
      'hadith' => RunKind.hadith,
      'hon' => RunKind.honorific,
      _ => RunKind.plain,
    };
    return FatwaRun(kind, j['t'] as String);
  }
}

List<FatwaRun> _runs(Object? list) => [for (final r in list as List) FatwaRun.fromJson(r as Map<String, dynamic>)];

/// The plain text of some runs (footnote markers left out).
String runsText(List<FatwaRun> runs) => runs.map((r) => r.text).join();

class Fatwa {
  const Fatwa({
    required this.id,
    required this.title,
    required this.question,
    required this.answer,
    required this.notes,
    required this.collection,
    required this.url,
    this.audio,
  });

  final int id;
  final String title;
  final List<FatwaRun> question;

  /// Paragraphs.
  final List<List<FatwaRun>> answer;

  /// Footnotes as on the page (references, «مجموع فتاوى ومقالات …»).
  final List<String> notes;

  /// The site's collection, e.g. «نور على الدرب».
  final String collection;
  final String url;

  /// The sheikh's own recording, when the site has one.
  final String? audio;

  factory Fatwa.fromJson(Map<String, dynamic> j) => Fatwa(
    id: j['id'] as int,
    title: j['title'] as String,
    question: _runs(j['question']),
    answer: [for (final p in j['answer'] as List) _runs(p)],
    notes: [for (final n in j['notes'] as List) n as String],
    collection: j['collection'] as String? ?? '',
    url: j['url'] as String,
    audio: j['audio'] as String?,
  );

  /// Text to share: question, answer and the link to the fatwa.
  String shareText() => [title, runsText(question), for (final p in answer) runsText(p), url].join('\n\n');
}

class RukhsaTopic {
  const RukhsaTopic({
    required this.id,
    required this.icon,
    required this.titleAr,
    required this.titleEn,
    required this.subAr,
    required this.subEn,
    required this.fatwas,
  });

  final String id;
  final String icon;
  final String titleAr;
  final String titleEn;
  final String subAr;
  final String subEn;
  final List<Fatwa> fatwas;

  String title(bool ar) => ar ? titleAr : titleEn;
  String sub(bool ar) => ar ? subAr : subEn;

  /// The fatwas that have the sheikh's recording (what the car can play).
  List<Fatwa> get withAudio => [
    for (final f in fatwas)
      if (f.audio != null) f,
  ];

  factory RukhsaTopic.fromJson(Map<String, dynamic> j) => RukhsaTopic(
    id: j['id'] as String,
    icon: j['icon'] as String,
    titleAr: j['titleAr'] as String,
    titleEn: j['titleEn'] as String,
    subAr: j['subAr'] as String,
    subEn: j['subEn'] as String,
    fatwas: [for (final f in j['fatwas'] as List) Fatwa.fromJson(f as Map<String, dynamic>)],
  );
}

class RukhsaSection {
  const RukhsaSection({
    required this.id,
    required this.icon,
    required this.titleAr,
    required this.titleEn,
    required this.subAr,
    required this.subEn,
    required this.topics,
  });

  final String id;
  final String icon;
  final String titleAr;
  final String titleEn;
  final String subAr;
  final String subEn;
  final List<RukhsaTopic> topics;

  String title(bool ar) => ar ? titleAr : titleEn;
  String sub(bool ar) => ar ? subAr : subEn;

  factory RukhsaSection.fromJson(Map<String, dynamic> j) => RukhsaSection(
    id: j['id'] as String,
    icon: j['icon'] as String,
    titleAr: j['titleAr'] as String,
    titleEn: j['titleEn'] as String,
    subAr: j['subAr'] as String,
    subEn: j['subEn'] as String,
    topics: [for (final t in j['topics'] as List) RukhsaTopic.fromJson(t as Map<String, dynamic>)],
  );
}

class Rukhas {
  const Rukhas({required this.sections, required this.sourceAr, required this.sourceEn, required this.sourceUrl});

  /// travel, prayer, fasting, then «general» (the intro page).
  final List<RukhsaSection> sections;
  final String sourceAr;
  final String sourceEn;
  final String sourceUrl;

  static const asset = 'assets/content/rukhas.v1.json';
  static const generalId = 'general';

  /// The sections shown as categories (the general one is the intro card).
  List<RukhsaSection> get categories => [
    for (final s in sections)
      if (s.id != generalId) s,
  ];

  RukhsaSection? get general => sections.where((s) => s.id == generalId).firstOrNull;

  RukhsaSection? section(String id) => sections.where((s) => s.id == id).firstOrNull;

  RukhsaTopic? topic(String id) {
    for (final s in sections) {
      for (final t in s.topics) {
        if (t.id == id) return t;
      }
    }
    return null;
  }

  RukhsaSection? sectionOf(String topicId) => sections.where((s) => s.topics.any((t) => t.id == topicId)).firstOrNull;

  /// The topic after [topicId] in reading order (across sections), or null at the end.
  RukhsaTopic? next(String topicId) {
    final all = [for (final s in sections) ...s.topics];
    final i = all.indexWhere((t) => t.id == topicId);
    return i < 0 || i + 1 >= all.length ? null : all[i + 1];
  }

  factory Rukhas.parse(String raw) {
    final j = jsonDecode(raw) as Map<String, dynamic>;
    final src = j['source'] as Map<String, dynamic>;
    return Rukhas(
      sections: [for (final s in j['sections'] as List) RukhsaSection.fromJson(s as Map<String, dynamic>)],
      sourceAr: src['nameAr'] as String,
      sourceEn: src['nameEn'] as String,
      sourceUrl: src['url'] as String,
    );
  }
}
