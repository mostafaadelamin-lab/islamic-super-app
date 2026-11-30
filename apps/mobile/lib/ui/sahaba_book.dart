import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../app_services.dart';
import '../domain/sahaba.dart';
import '../theme/app_theme.dart';
import '../theme/design_tokens.dart';
import 'l10n_ext.dart';
import 'r_icon.dart';

/// «الصحابة والقصص» as books (owner 2026-11-30, «اكنه كتاب»): the shelf of the seven doors, the
/// framed cream page in a book face (Amiri), and the page splitting used by the reader.

const bookFont = 'Amiri';

/// Paper and ink of a book page: cream paper by day, dark paper at night.
class BookPalette {
  const BookPalette._(this.paper, this.paperEdge, this.ink, this.gold, this.title, this.muted, this.line);
  final Color paper, paperEdge, ink, gold, title, muted, line;

  static BookPalette of(BuildContext context) => Theme.of(context).brightness == Brightness.dark
      ? const BookPalette._(
          Color(0xFF2A2118), Color(0xFF1E1711), Color(0xFFEFE3C8), Color(0xFFD9B25E), Color(0xFFE9CF9A),
          Color(0xFFB8A27E), Color(0xFF5A4630),
        )
      : const BookPalette._(
          Color(0xFFFBF5E6), Color(0xFFEAD9B5), Color(0xFF3B2410), Color(0xFFB8862F), Color(0xFF5E3A1A),
          Color(0xFF7A5A36), Color(0xFFD9C39A),
        );
}

/// Each door has its own cover colour (spine shade, face).
const _coverColors = <String, (Color, Color)>{
  'ten': (Color(0xFF4A200E), Color(0xFF7A3B1E)),
  'sahaba': (Color(0xFF173327), Color(0xFF2F5A46)),
  'women': (Color(0xFF46182A), Color(0xFF7A2F4A)),
  'tabiin': (Color(0xFF182C40), Color(0xFF30506E)),
  'prophets': (Color(0xFF3E330E), Color(0xFF6B5A1E)),
  'seerah': (Color(0xFF341E0A), Color(0xFF5E3A1A)),
  'sunnah': (Color(0xFF22253F), Color(0xFF41456E)),
};
(Color, Color) coverColors(String group) => _coverColors[group] ?? (const Color(0xFF341E0A), const Color(0xFF5E3A1A));

const _cream = Color(0xFFF3E9D2);
const _goldLight = Color(0xFFD9B25E);
const doneGreen = Color(0xFF2E6B3A);

/// A book cover: spine shade on both edges, a thin gold frame, the title in the book face.
class BookCover extends StatelessWidget {
  const BookCover({super.key, required this.group, required this.title, this.count, this.big = false});
  final String group;
  final String title;
  final String? count;
  final bool big;

  @override
  Widget build(BuildContext context) {
    final (spine, face) = coverColors(group);
    return Container(
      decoration: BoxDecoration(
        borderRadius: const BorderRadiusDirectional.horizontal(start: Radius.circular(3), end: Radius.circular(7)).resolve(Directionality.of(context)),
        gradient: LinearGradient(colors: [spine, face, face, spine], stops: const [0, 0.14, 0.86, 1]),
        boxShadow: const [BoxShadow(color: Color(0x553B2410), blurRadius: 10, offset: Offset(0, 6))],
      ),
      child: Stack(
        fit: StackFit.expand,
        children: [
          Positioned.fill(
            child: Container(
              margin: const EdgeInsets.symmetric(horizontal: 8, vertical: 6),
              decoration: BoxDecoration(
                border: Border.all(color: _goldLight.withValues(alpha: 0.6)),
                borderRadius: BorderRadius.circular(3),
              ),
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                const RIcon(RIcons.star, color: _goldLight, size: 12),
                const SizedBox(height: 2),
                Text(
                  title,
                  textAlign: TextAlign.center,
                  maxLines: 3,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    fontFamily: bookFont,
                    color: _cream,
                    fontWeight: FontWeight.w700,
                    fontSize: big ? 26 : 16,
                    height: 1.35,
                  ),
                ),
              ],
            ),
          ),
          if (count != null)
            Positioned(
              bottom: 10,
              left: 0,
              right: 0,
              child: Text(
                count!,
                textAlign: TextAlign.center,
                style: TextStyle(color: _cream.withValues(alpha: 0.8), fontSize: 10.5),
              ),
            ),
        ],
      ),
    );
  }
}

/// The library: the seven doors as books of one size on wooden shelves, with how much was read.
class SahabaShelf extends StatelessWidget {
  const SahabaShelf({super.key, required this.catalog, required this.onOpen});
  final SahabaCatalog catalog;
  final void Function(SahabaGroup g) onOpen;

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final st = context.services.settings;
    final ar = context.isArabic;
    final pal = BookPalette.of(context);
    final theme = Theme.of(context);
    return LayoutBuilder(
      builder: (context, box) {
        final perRow = (box.maxWidth / 150).floor().clamp(3, 7);
        const gap = 10.0;
        final w = (box.maxWidth - gap * (perRow - 1)) / perRow;
        Widget book(SahabaGroup g) {
          final items = catalog.inGroup(g.id);
          final audio = items.where((x) => x.audio.isNotEmpty).length;
          final read = items.where((x) => st.storyRead(x.id)).length;
          return SizedBox(
            width: w,
            child: InkWell(
              key: Key('sahaba.door.${g.id}'),
              borderRadius: BorderRadius.circular(6),
              onTap: () => onOpen(g),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  AspectRatio(
                    aspectRatio: 0.74,
                    child: BookCover(group: g.id, title: g.title(ar), count: l.sahabaStoriesCount(context.num(items.length))),
                  ),
                  const SizedBox(height: 6),
                  Row(
                    children: [
                      Flexible(
                        child: Text(
                          l.sahabaStoriesCount(context.num(items.length)),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: theme.textTheme.bodySmall?.copyWith(color: pal.muted, fontSize: 11),
                        ),
                      ),
                      if (audio > 0) ...[
                        const SizedBox(width: 6),
                        RIcon(RIcons.headphones, size: 11, color: pal.muted),
                        const SizedBox(width: 2),
                        Text(context.num(audio), style: theme.textTheme.bodySmall?.copyWith(color: pal.muted, fontSize: 11)),
                      ],
                    ],
                  ),
                  const SizedBox(height: 3),
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: LinearProgressIndicator(
                      value: items.isEmpty ? 0 : read / items.length,
                      minHeight: 4,
                      backgroundColor: pal.line.withValues(alpha: 0.6),
                      color: doneGreen,
                    ),
                  ),
                  const SizedBox(height: 2),
                  Text(
                    read > 0 ? l.sahabaShelfRead(context.num(read)) : l.sahabaShelfNotStarted,
                    style: theme.textTheme.bodySmall?.copyWith(color: doneGreen, fontSize: 11),
                  ),
                ],
              ),
            ),
          );
        }

        final groups = catalog.groups;
        return Column(
          key: const Key('sahaba.shelf'),
          children: [
            for (var i = 0; i < groups.length; i += perRow) ...[
              Padding(
                padding: const EdgeInsets.only(top: DesignTokens.spaceSm),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.center,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    for (final (k, g) in groups.skip(i).take(perRow).indexed) ...[
                      if (k > 0) const SizedBox(width: gap),
                      book(g),
                    ],
                  ],
                ),
              ),
              Container(
                height: 10,
                margin: const EdgeInsets.only(top: 4, bottom: DesignTokens.spaceSm),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(3),
                  gradient: const LinearGradient(
                    begin: Alignment.topCenter,
                    end: Alignment.bottomCenter,
                    colors: [Color(0xFFA8743D), Color(0xFF6B4320)],
                  ),
                  boxShadow: const [BoxShadow(color: Color(0x443B2410), blurRadius: 6, offset: Offset(0, 4))],
                ),
              ),
            ],
          ],
        );
      },
    );
  }
}

/// «أكمل القراءة»: the story read last, at the page it was left on.
class ContinueReadingCard extends StatelessWidget {
  const ContinueReadingCard({super.key, required this.catalog, required this.onOpen});
  final SahabaCatalog catalog;
  final void Function(SahabaItem item) onOpen;

  @override
  Widget build(BuildContext context) {
    final st = context.services.settings;
    final id = st.lastStory;
    final item = id == null ? null : catalog.byId(id);
    if (item == null) return const SizedBox.shrink();
    final l = context.l10n;
    final pal = BookPalette.of(context);
    final (spine, face) = coverColors(item.group);
    return Card(
      margin: EdgeInsets.zero,
      color: pal.paper,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12), side: BorderSide(color: pal.line)),
      child: InkWell(
        key: const Key('sahaba.continue'),
        borderRadius: BorderRadius.circular(12),
        onTap: () => onOpen(item),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: DesignTokens.spaceMd, vertical: DesignTokens.spaceSm),
          child: Row(
            children: [
              Container(
                width: 26,
                height: 36,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(3),
                  gradient: LinearGradient(colors: [spine, face]),
                ),
              ),
              const SizedBox(width: DesignTokens.spaceSm),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(l.sahabaContinue, style: TextStyle(fontSize: 11.5, color: pal.muted)),
                    Text(
                      item.ar,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(fontFamily: bookFont, fontSize: 17, fontWeight: FontWeight.w700, color: pal.ink),
                    ),
                  ],
                ),
              ),
              Text(l.sahabaPageOf(context.num(st.storyPage(item.id) + 1)), style: TextStyle(fontSize: 12, color: pal.muted)),
            ],
          ),
        ),
      ),
    );
  }
}

/// A title between two dotted gold rules, as at the head of a book chapter.
class TitleBand extends StatelessWidget {
  const TitleBand(this.text, {super.key, this.size = 22});
  final String text;
  final double size;

  @override
  Widget build(BuildContext context) {
    final pal = BookPalette.of(context);
    Widget dots() => Expanded(child: CustomPaint(size: const Size(double.infinity, 10), painter: _DotsPainter(pal.gold)));
    return Row(
      children: [
        dots(),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: DesignTokens.spaceSm),
          child: Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(fontFamily: bookFont, fontWeight: FontWeight.w700, fontSize: size, color: pal.title, height: 1.4),
          ),
        ),
        dots(),
      ],
    );
  }
}

class _DotsPainter extends CustomPainter {
  _DotsPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = color;
    for (var x = 4.0; x < size.width; x += 12) {
      canvas.drawCircle(Offset(x, size.height / 2), 2, p);
    }
  }

  @override
  bool shouldRepaint(_DotsPainter old) => old.color != color;
}

/// The dotted leader between a contents entry and its page number.
class DottedLeader extends StatelessWidget {
  const DottedLeader({super.key});

  @override
  Widget build(BuildContext context) {
    final c = BookPalette.of(context).line;
    return CustomPaint(size: const Size(double.infinity, 4), painter: _LeaderPainter(c));
  }
}

class _LeaderPainter extends CustomPainter {
  _LeaderPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()..color = color;
    for (var x = 1.0; x < size.width; x += 5) {
      canvas.drawCircle(Offset(x, size.height / 2), 1.1, p);
    }
  }

  @override
  bool shouldRepaint(_LeaderPainter old) => old.color != color;
}

/// A sheet of paper with a double gold frame; [footer] sits on the bottom edge.
class BookPaper extends StatelessWidget {
  const BookPaper({super.key, required this.child, this.footer, this.padding = BookPaper.contentPadding});
  final Widget child;
  final Widget? footer;
  final EdgeInsets padding;

  /// Space between the paper's edge and the text (the frame sits inside it).
  static const contentPadding = EdgeInsets.fromLTRB(26, 24, 26, 12);
  static const footerHeight = 40.0;

  @override
  Widget build(BuildContext context) {
    final pal = BookPalette.of(context);
    return DecoratedBox(
      decoration: BoxDecoration(
        gradient: RadialGradient(center: const Alignment(0, -0.2), radius: 1.1, colors: [pal.paper, pal.paperEdge]),
      ),
      child: Stack(
        children: [
          Positioned.fill(
            child: Container(
              margin: const EdgeInsets.all(10),
              decoration: BoxDecoration(
                border: Border.all(color: pal.gold, width: 1.6),
                borderRadius: BorderRadius.circular(6),
              ),
              child: Container(
                margin: const EdgeInsets.all(3.5),
                decoration: BoxDecoration(
                  border: Border.all(color: pal.gold.withValues(alpha: 0.5)),
                  borderRadius: BorderRadius.circular(4),
                ),
              ),
            ),
          ),
          Column(
            children: [
              Expanded(child: Padding(padding: padding, child: child)),
              if (footer != null)
                SizedBox(
                  height: footerHeight,
                  child: Padding(padding: const EdgeInsets.fromLTRB(22, 0, 22, 14), child: footer),
                ),
            ],
          ),
        ],
      ),
    );
  }
}

/// What a piece of text is on the page; a paragraph cut between two pages keeps its kind.
enum ChunkKind { title, sub, para, heading, quote, stars, hadith, small, label }

class BookChunk {
  const BookChunk(this.kind, this.raw);
  final ChunkKind kind;

  /// The text with its `{page.n}` meaning markers (they are not shown).
  final String raw;
  String get shown => raw.replaceAll(SahabaPara.marker, '');
  bool get splittable => kind == ChunkKind.para || kind == ChunkKind.hadith || kind == ChunkKind.quote;
}

/// The look of each kind of text on the page, for [size] = the body text size.
TextStyle chunkStyle(ChunkKind k, double size, BookPalette pal) {
  final body = TextStyle(fontFamily: bookFont, fontSize: size, height: 2.0, color: pal.ink);
  return switch (k) {
    ChunkKind.title => body.copyWith(fontSize: size * 1.25, fontWeight: FontWeight.w700, color: pal.title, height: 1.5),
    ChunkKind.sub => body.copyWith(fontSize: size * 0.8, color: pal.gold, height: 1.5),
    ChunkKind.heading || ChunkKind.label => body.copyWith(fontWeight: FontWeight.w700, color: pal.title),
    ChunkKind.para => body,
    ChunkKind.quote => body.copyWith(color: pal.title),
    ChunkKind.stars => body.copyWith(color: pal.gold),
    ChunkKind.hadith => body.copyWith(color: pal.title),
    ChunkKind.small => TextStyle(fontSize: size * 0.7, height: 1.6, color: pal.muted),
  };
}

TextAlign chunkAlign(ChunkKind k) => switch (k) {
  ChunkKind.para || ChunkKind.hadith => TextAlign.justify,
  ChunkKind.title || ChunkKind.sub || ChunkKind.quote || ChunkKind.stars => TextAlign.center,
  _ => TextAlign.start,
};

/// Space under each piece of text.
const chunkGap = 6.0;

/// The pieces of a story in reading order (the book's own title line is left out: the band shows it).
List<BookChunk> storyChunks(SahabaItem it, {required String explainLabel, required String Function(SunnahStory) attribution}) {
  final out = <BookChunk>[BookChunk(ChunkKind.title, it.ar)];
  if (it.sub != null && it.sub!.isNotEmpty && it is! SunnahStory) out.add(BookChunk(ChunkKind.sub, it.sub!));
  if (it is SahabaStory) {
    final skipFirst = it.paras.isNotEmpty &&
        !SahabaPara.marker.hasMatch(it.paras.first.text) &&
        _bare(it.paras.first.text).startsWith(_bare(it.ar).split(' ').first);
    for (final p in it.paras.skip(skipFirst ? 1 : 0)) {
      final t = p.text.trim();
      if (t.isEmpty) continue;
      final kind = t == '* * *'
          ? ChunkKind.stars
          : t.length < 60 && (t.startsWith('[') || t.endsWith(':')) && !t.contains('{')
          ? ChunkKind.heading
          : t.startsWith('"') && t.endsWith('"')
          ? ChunkKind.quote
          : ChunkKind.para;
      out.add(BookChunk(kind, kind == ChunkKind.stars ? '*   *   *' : t));
    }
  } else if (it is SunnahStory) {
    out.add(BookChunk(ChunkKind.hadith, it.hadith.trim()));
    out.add(BookChunk(ChunkKind.small, attribution(it)));
    out.add(BookChunk(ChunkKind.label, explainLabel));
    for (final p in it.explanation.split('\n')) {
      if (p.trim().isNotEmpty) out.add(BookChunk(ChunkKind.para, p.trim()));
    }
  }
  return out;
}

String _bare(String s) => s.replaceAll(RegExp('[ً-ْٰـ]'), '').replaceAll(RegExp('[أإآٱ]'), 'ا');

/// Splits [chunks] into pages of [width] × [height]. A long paragraph is cut at the end of a line
/// (never leaving a single line on either page); the meaning markers stay with their word.
List<List<BookChunk>> paginate(
  List<BookChunk> chunks, {
  required double width,
  required double height,
  required TextStyle Function(ChunkKind) style,
  required TextScaler scaler,
  required TextDirection direction,
}) {
  final pages = <List<BookChunk>>[];
  var cur = <BookChunk>[];
  var left = height;
  void turn() {
    pages.add(cur);
    cur = <BookChunk>[];
    left = height;
  }

  for (final first in chunks) {
    var c = first;
    while (true) {
      final tp = TextPainter(
        text: TextSpan(text: c.shown, style: style(c.kind)),
        textAlign: chunkAlign(c.kind),
        textDirection: direction,
        textScaler: scaler,
      )..layout(maxWidth: width);
      final h = tp.height + chunkGap;
      if (h <= left) {
        cur.add(c);
        left -= h;
        tp.dispose();
        break;
      }
      final lines = tp.computeLineMetrics();
      var fit = 0;
      var top = 0.0;
      for (final m in lines) {
        if (top + m.height > left - chunkGap) break;
        top += m.height;
        fit++;
      }
      if (lines.length - fit < 2) fit = lines.length - 2;
      if (!c.splittable || fit < 2) {
        tp.dispose();
        if (cur.isEmpty) {
          // Taller than a whole page and cannot be cut: it gets a page of its own.
          cur.add(c);
          turn();
          break;
        }
        turn();
        continue;
      }
      var y = 0.0;
      for (var i = 0; i < fit - 1; i++) {
        y += lines[i].height;
      }
      final pos = tp.getPositionForOffset(Offset(width / 2, y + lines[fit - 1].height / 2));
      final end = tp.getLineBoundary(pos).end;
      tp.dispose();
      final (a, b) = splitRaw(c.raw, end);
      if (a.isEmpty || b.isEmpty) {
        cur.add(c);
        turn();
        break;
      }
      cur.add(BookChunk(c.kind, a));
      turn();
      c = BookChunk(c.kind, b);
    }
  }
  if (cur.isNotEmpty) pages.add(cur);
  return pages;
}

/// Cuts [raw] after [shownEnd] shown characters; a meaning marker right after the cut stays before it.
(String, String) splitRaw(String raw, int shownEnd) {
  var r = 0;
  var n = 0;
  while (r < raw.length && n < shownEnd) {
    final m = SahabaPara.marker.matchAsPrefix(raw, r);
    if (m != null) {
      r = m.end;
      continue;
    }
    r++;
    n++;
  }
  while (true) {
    final m = SahabaPara.marker.matchAsPrefix(raw, r);
    if (m == null) break;
    r = m.end;
  }
  return (raw.substring(0, r).trimRight(), raw.substring(r).trimLeft());
}

/// The spans of a piece of text: the word before each marker is dotted and opens its meaning.
InlineSpan chunkSpan(
  String raw,
  Map<String, String> notes,
  Color dotColor,
  List<TapGestureRecognizer> taps,
  void Function(String word, String meaning) onWord,
) {
  final spans = <InlineSpan>[];
  var at = 0;
  for (final m in SahabaPara.marker.allMatches(raw)) {
    final before = raw.substring(at, m.start);
    final meaning = notes[m.group(1)];
    final ws = before.lastIndexOf(RegExp(r'[\s"«(]'));
    final word = before.substring(ws + 1);
    spans.add(TextSpan(text: before.substring(0, ws + 1)));
    if (meaning == null || word.isEmpty) {
      spans.add(TextSpan(text: word));
    } else {
      final r = TapGestureRecognizer()..onTap = () => onWord(word, meaning);
      taps.add(r);
      spans.add(
        TextSpan(
          text: word,
          recognizer: r,
          style: TextStyle(
            decoration: TextDecoration.underline,
            decorationStyle: TextDecorationStyle.dotted,
            decorationColor: dotColor,
            decorationThickness: 2,
          ),
        ),
      );
    }
    at = m.end;
  }
  spans.add(TextSpan(text: raw.substring(at)));
  return TextSpan(children: spans);
}

/// Gold used for the dotted words, from the app theme.
Color bookDotColor() => AppTheme.brand('gold');
