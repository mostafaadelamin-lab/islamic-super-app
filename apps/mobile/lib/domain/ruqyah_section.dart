/// «الرقية الشرعية» section (owner 2026-11-29). Built by tools/ruqyah_build.py into
/// assets/content/ruqyah.v1.json: Sheikh Khalid al-Habashi's ruqyah types (his recordings, and for five of
/// them the text the owner transcribed), al-Qahtani's «الرقية الجامعة», Ibn Baz's steps for treating sihr and
/// the kids' short ruqyah. Ibn Baz's list and the kids' full ruqyah stay in kids.v1.json. Quran passages are
/// references only (the text is read from quran.v1.json, KFGQPC).
library;

import 'dart:convert';

import 'kids.dart';

class RuqyahPage {
  const RuqyahPage({
    required this.id,
    required this.title,
    required this.ruqyah,
    this.group,
    this.source,
    this.audio,
    this.audioBy,
    this.habashi = false,
  });
  final String id;
  final String title;

  /// "main", "ayn-sihr", "suwar" or "topics" for the sheikh's types; null for the books and the kids.
  final String? group;
  final String? source;
  final Ruqyah ruqyah;

  /// Its recording (streamed, or saved for offline listening).
  final KidsEpisode? audio;
  final String? audioBy;

  /// One of Sheikh al-Habashi's types (his choice of verses and his voice).
  final bool habashi;

  bool get hasText => ruqyah.items.isNotEmpty;
}

class RuqyahSection {
  const RuqyahSection({required this.evidence, required this.groups, required this.pages});

  /// Isra 82 and «لا بأس بالرقى ما لم يكن فيه شرك» (Muslim 2200).
  final List<RuqyahItem> evidence;

  /// (id, title) of the groups of the sheikh's types, after "main".
  final List<(String, String)> groups;
  final List<RuqyahPage> pages;

  RuqyahPage? byId(String id) {
    for (final p in pages) {
      if (p.id == id) return p;
    }
    return null;
  }

  List<RuqyahPage> get habashiTypes => [
    for (final p in pages)
      if (p.habashi) p,
  ];

  static KidsEpisode? _audio(String id, Object? a) {
    if (a is! Map<String, dynamic>) return null;
    return KidsEpisode(
      id: 'ruqyah-$id',
      title: id,
      url: a['url'] as String,
      bytes: a['bytes'] as int?,
      seconds: a['seconds'] as int?,
    );
  }

  static RuqyahPage _page(Map<String, dynamic> p, {bool habashi = false}) => RuqyahPage(
    id: p['id'] as String,
    title: p['title'] as String,
    group: p['group'] as String?,
    source: p['src'] as String?,
    ruqyah: Ruqyah(KidsContent.ruqyahItems((p['items'] as List?) ?? const [])),
    audio: _audio(p['id'] as String, p['audio']),
    audioBy: (p['audio'] as Map<String, dynamic>?)?['by'] as String?,
    habashi: habashi,
  );

  /// [kids] supplies Ibn Baz's list (with Mishary Alafasy's full recording) and the kids' full ruqyah.
  static RuqyahSection parse(String raw, KidsContent kids) {
    final j = jsonDecode(raw) as Map<String, dynamic>;
    final made = (j['madeAudio'] as Map<String, dynamic>?) ?? const {};
    final books = [for (final b in j['books'] as List) _page(b as Map<String, dynamic>)];
    return RuqyahSection(
      evidence: KidsContent.ruqyahItems(j['evidence'] as List),
      groups: [
        for (final g in j['groups'] as List)
          ((g as Map<String, dynamic>)['id'] as String, g['title'] as String),
      ],
      pages: [
        for (final t in j['types'] as List) _page(t as Map<String, dynamic>, habashi: true),
        RuqyahPage(
          id: 'ibn-baz',
          title: 'رقية ابن باز',
          source: 'سماحة الشيخ عبد العزيز بن باز، مجموع الفتاوى ٦/٣٦٨',
          ruqyah: kids.ruqyah,
          audio: _audio('ibn-baz', made['ibnbaz']),
          audioBy: (made['ibnbaz'] as Map<String, dynamic>?)?['by'] as String?,
        ),
        ...books,
        _page(((j['kids'] as Map<String, dynamic>)['short']) as Map<String, dynamic>),
        RuqyahPage(
          id: 'kids-full',
          title: 'رقية الأطفال الكاملة',
          ruqyah: kids.ruqyahKids,
          audio: _audio('kids-full', made['kids-full']),
          audioBy: (made['kids-full'] as Map<String, dynamic>?)?['by'] as String?,
        ),
      ],
    );
  }
}
