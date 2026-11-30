import 'dart:async';
import 'dart:math' as math;

import 'package:flutter/material.dart';
import 'package:flutter/rendering.dart';

import '../app_services.dart';
import '../data/printed_mushaf.dart';
import '../domain/mushaf_layout.dart';
import '../domain/quran.dart';
import '../domain/text.dart';
import '../theme/app_theme.dart';
import '../theme/design_tokens.dart';
import 'l10n_ext.dart';

/// Font sizing for one Mushaf page: one font size for the whole page, chosen
/// so that the widest line fits the width with a minimum word gap and the
/// glyphs fit the line height. Lines are then justified by distributing the
/// remaining width between the words (no wrapping, no scaling per line).
class MushafMetrics {
  MushafMetrics._();

  static const refSize = 100.0;

  /// Minimum gap between words, in em.
  static const minGapEm = 0.22;

  /// Width of the ayah-number marker, in em.
  static const markerEm = 1.15;

  static final Map<String, double> _widths = {};
  static double? _refHeight;

  static TextStyle style(double size, Color color) =>
      TextStyle(fontFamily: DesignTokens.fontQuran, fontSize: size, color: color, height: 1.0);

  static double _measure(String text) => _widths.putIfAbsent(text, () {
    final tp = TextPainter(
      text: TextSpan(text: text, style: style(refSize, const Color(0xFF000000))),
      textDirection: TextDirection.rtl,
      maxLines: 1,
    )..layout();
    _refHeight ??= tp.height;
    final w = tp.width;
    tp.dispose();
    return w;
  });

  static double get _heightAtRef {
    if (_refHeight == null) _measure('بِسْمِ');
    return _refHeight!;
  }

  /// Natural width at [refSize] of a line's display words.
  static double lineRefWidth(List<String> displayWords) {
    var w = 0.0;
    for (final s in displayWords) {
      w += _measure(s);
    }
    return w;
  }

  /// Largest font size at which a line of [refWidth] (at [refSize]) with
  /// [words] words and [markers] ayah markers fits [width].
  static double fitWidth(double width, double refWidth, int words, int markers) {
    final em = refWidth / refSize + markerEm * markers + minGapEm * math.max(0, words + markers - 1);
    return em <= 0 ? double.infinity : width / em;
  }

  /// Largest font size whose glyph box fits [lineHeight].
  static double fitHeight(double lineHeight) => lineHeight * 0.92 * refSize / _heightAtRef;

  /// Line height needed by [font] (the inverse of [fitHeight]).
  static double lineHeightFor(double font) => font * _heightAtRef / (0.92 * refSize);
}

/// Font sizing for a page drawn with its own King Fahd Complex page font (printed look).
class PrintedMetrics {
  PrintedMetrics._();
  static const refSize = 100.0;
  static final Map<String, double> _widths = {};
  static final Map<String, double> _heights = {};

  /// [family] = the page's font family (Madina QCF v2 or tajweed QCF v4: their glyph widths differ).
  static TextStyle style(String family, double size, Color color) =>
      TextStyle(fontFamily: family, fontSize: size, color: color, height: 1.0);

  static double _measure(String family, String text) => _widths.putIfAbsent('$family|$text', () {
    final tp = TextPainter(
      text: TextSpan(text: text, style: style(family, refSize, const Color(0xFF000000))),
      textDirection: TextDirection.rtl,
      maxLines: 1,
    )..layout();
    _heights[family] ??= tp.height;
    final w = tp.width;
    tp.dispose();
    return w;
  });

  static double _height(String family) {
    if (!_heights.containsKey(family)) _measure(family, '\uFC41');
    return _heights[family]!;
  }

  /// Largest size at which a line of [words] fits [width] with a small gap between words.
  static double fitWidth(String family, double width, List<PrintedWord> words) {
    var w = 0.0;
    for (final x in words) {
      w += _measure(family, x.glyph);
    }
    final em = w / refSize + 0.08 * math.max(0, words.length - 1);
    return em <= 0 ? double.infinity : width / em;
  }

  static double fitHeight(String family, double lineHeight) => lineHeight * 0.95 * refSize / _height(family);
  static double lineHeightFor(String family, double font) => font * _height(family) / (0.95 * refSize);
}

/// A phone held sideways: wider than tall and short. Its Mushaf page takes the
/// whole width and scrolls down (tablets keep the whole page on screen).
bool isLandscapePhone(Size s) => s.width > s.height && s.height <= 600;

/// One Madinah Mushaf page drawn from mushaf-lines.v1.json: 15 lines (8 on
/// pages 1–2), surah title bands, basmala lines and ayah markers, inside a
/// gold frame on paper. Every word is a canonical word from quran.v1.json; the
/// display glyph map (quran-render.json) is applied only to the drawn string.
class MushafPageView extends StatelessWidget {
  const MushafPageView({
    super.key,
    required this.page,
    this.selected,
    this.playing,
    this.onAyahTap,
    this.onBackgroundTap,
    this.immersive = false,
  });

  final int page;

  /// Full-screen reading: a tap on the words only brings the controls back
  /// (an ayah number still opens the ayah); a phone held sideways gets a
  /// width-filling page that scrolls down.
  final bool immersive;
  final AyahRef? selected;
  final AyahRef? playing;
  final ValueChanged<AyahRef>? onAyahTap;
  final VoidCallback? onBackgroundTap;

  /// Smallest line height before the page scrolls instead of shrinking.
  static const minLineHeight = 16.0;
  static const headerHeight = 26.0;
  static const footerHeight = 24.0;
  static const outerPad = 6.0;
  static const framePad = 10.0;

  /// Opacity of the selected / playing ayah highlight (drawn behind the text).
  static const highlightAlpha = 0.75;

  @override
  Widget build(BuildContext context) =>
      // The page measures its words itself and picks one font size so every line fits the width.
      // The phone's own text size (Android font size / iOS Dynamic Type) would make the drawn words
      // wider than measured and cut the first and last words off (owner, realme C21-Y, 2026-11-24),
      // so the page ignores it: the whole page is scaled as one picture, the text never changes.
      MediaQuery.withNoTextScaling(child: Builder(builder: _page));

  Widget _page(BuildContext context) {
    final s = context.services;
    if (!s.settings.mushafPrinted) return _build(context, null);
    final pm = PrintedMushaf.of(tajweed: s.settings.mushafTajweed);
    return ListenableBuilder(
      listenable: pm,
      builder: (context, _) {
        if (!pm.isReady(page)) {
          // Until the page font is here (first time online), the page shows in the standard font.
          unawaited(pm.ensure(page));
          return _build(context, null);
        }
        return _build(context, pm.layout!.page(page), pm.familyOf(page));
      },
    );
  }

  Widget _build(BuildContext context, List<PrintedLine>? printed, [String family = '']) {
    final s = context.services;
    final q = s.content.quran;
    final layout = s.content.mushaf.page(page);
    // «المصحف المجوّد»: the tajweed fonts carry their own colours (black letters + rule colours), drawn as
    // published, so their page always stays on light paper, also in the dark themes.
    final tajweedPage = printed != null && family.startsWith('QCF4P');
    final paper = tajweedPage ? const Color(0xFFFBF6EA) : AppTheme.of(context, 'paper');
    final ink = tajweedPage ? const Color(0xFF141414) : AppTheme.of(context, 'paperInk');
    final frame = AppTheme.of(context, 'frame');
    final names = q.surahsOnPage(page).map((n) => q.surah(n).nameAr).join(' · ');
    final l = context.l10n;

    return Container(
      key: Key('mushafPage-$page'),
      color: AppTheme.of(context, 'surface2'),
      child: LayoutBuilder(
        builder: (context, c) {
          const chrome = 2 * outerPad + headerHeight + footerHeight + 2 * framePad + 8;
          final innerW = c.maxWidth - 2 * outerPad - 2 * framePad - 8;
          final words = [
            if (printed == null)
              for (final line in layout.lines)
                line.kind == MushafLineKind.text ? lineWords(q, line) : const <MushafWord>[],
          ];
          final display = [
            for (final w in words) [for (final x in w) s.content.renderMap.forDisplay(x.text)],
          ];
          final sideways = isLandscapePhone(Size(c.maxWidth, c.maxHeight));
          var lineH = math.max(minLineHeight, (c.maxHeight - chrome) / 15);
          var font = sideways ? double.infinity : MushafMetrics.fitHeight(lineH);
          for (var i = 0; i < words.length; i++) {
            if (words[i].isEmpty) continue;
            final markers = words[i].where((w) => w.endsAyah).length;
            final ref = MushafMetrics.lineRefWidth(display[i]);
            font = math.min(font, MushafMetrics.fitWidth(innerW * 0.985, ref, words[i].length, markers));
          }
          if (printed != null) {
            font = sideways ? double.infinity : PrintedMetrics.fitHeight(family, lineH);
            for (final pl in printed) {
              if (pl is PrintedText) {
                font = math.min(font, PrintedMetrics.fitWidth(family, innerW * 0.985, pl.words));
              }
            }
            if (layout.centered) font *= 0.94;
            if (sideways) {
              if (!font.isFinite) font = PrintedMetrics.fitHeight(family, lineH);
              lineH = PrintedMetrics.lineHeightFor(family, font) * 1.3;
            }
          } else if (layout.centered) {
            font *= 0.94;
          }
          if (printed == null && sideways) {
            if (!font.isFinite) font = MushafMetrics.fitHeight(lineH);
            lineH = MushafMetrics.lineHeightFor(font) * 1.45;
          }
          final totalH = math.max(c.maxHeight, lineH * 15 + chrome);
          final firstKeyed = <AyahRef>{};

          // Clearly visible on the cream page (owner, 2026-11-17): warm honey for the chosen ayah, a soft
          // green for the one being recited. Never red.
          final dark = Theme.of(context).brightness == Brightness.dark;
          Color? highlightOf(AyahRef r) => r == playing
              ? (dark ? const Color(0xFF2F6B5A) : const Color(0xFFB9E2CF)).withValues(alpha: highlightAlpha)
              : (r == selected
                    ? (dark ? const Color(0xFF8A6A1E) : const Color(0xFFF3C969)).withValues(alpha: highlightAlpha)
                    : null);

          // A text line is laid out twice with identical widgets: once as the
          // highlight layer (transparent glyphs, translucent boxes exactly one
          // line tall) and once as the text. The highlight layer of the whole
          // page is painted first, so a highlight never covers a letter or a
          // mark of this or a neighbouring line.
          Widget textLine(int i, {bool background = false}) {
            final ws = words[i];
            final children = <Widget>[];
            final style = MushafMetrics.style(font, background ? const Color(0x00000000) : ink);
            for (var k = 0; k < ws.length; k++) {
              final w = ws[k];
              final isFirst = !background && firstKeyed.add(w.ref);
              Widget word = Text(
                display[i][k],
                key: isFirst ? Key('pageAyah-${w.ref.surah}-${w.ref.ayah}') : null,
                textDirection: TextDirection.rtl,
                maxLines: 1,
                softWrap: false,
                style: style,
              );
              if (background) {
                final hl = highlightOf(w.ref);
                word = hl == null
                    ? Opacity(opacity: 0, child: word)
                    : Container(
                        key: Key('highlight-${w.ref.surah}-${w.ref.ayah}-$i-$k'),
                        height: lineH,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(color: hl, borderRadius: BorderRadius.circular(4)),
                        child: word,
                      );
              } else {
                // Tapping an ayah shows its options, in full screen too (owner 2026-11-15).
                word = MetaData(metaData: w.ref, behavior: HitTestBehavior.opaque, child: word);
              }
              if (layout.centered) {
                word = Padding(
                  padding: EdgeInsets.symmetric(horizontal: font * 0.15),
                  child: word,
                );
              }
              children.add(word);
              if (w.endsAyah) {
                final marker = AyahMarker(
                  number: w.ref.ayah,
                  size: font * MushafMetrics.markerEm,
                  color: frame,
                  ink: ink,
                );
                children.add(
                  background
                      ? Opacity(opacity: 0, child: marker)
                      : MetaData(metaData: w.ref, behavior: HitTestBehavior.opaque, child: marker),
                );
              }
            }
            if (layout.centered || ws.length < 2) {
              final row = Center(
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Row(mainAxisSize: MainAxisSize.min, children: children),
                ),
              );
              return background ? row : MergeSemantics(child: row);
            }
            final row = Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: children);
            return background ? row : MergeSemantics(child: row);
          }

          Widget line(int i) {
            final ml = layout.lines[i];
            return switch (ml.kind) {
              MushafLineKind.sura => SurahBand(surah: ml.surah, font: font, height: lineH),
              MushafLineKind.basmala => Center(
                key: Key('basmala-${ml.surah}'),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    s.content.renderMap.forDisplay(q.text(const AyahRef(1, 1))),
                    textDirection: TextDirection.rtl,
                    maxLines: 1,
                    style: MushafMetrics.style(font, ink),
                  ),
                ),
              ),
              MushafLineKind.text => textLine(i),
            };
          }

          Widget printedLine(PrintedLine pl) => switch (pl) {
            PrintedBand(:final surah) => SurahBand(surah: surah, font: font, height: lineH),
            PrintedBasmala(:final surah) => Center(
              key: Key('basmala-$surah'),
              child: FittedBox(
                fit: BoxFit.scaleDown,
                child: Text(
                  s.content.renderMap.forDisplay(q.text(const AyahRef(1, 1))),
                  textDirection: TextDirection.rtl,
                  maxLines: 1,
                  style: MushafMetrics.style(font * 0.9, ink),
                ),
              ),
            ),
            PrintedText(:final words) => () {
              final style = PrintedMetrics.style(family, font, ink);
              final children = <Widget>[
                for (final w in words)
                  MetaData(
                    metaData: w.ref,
                    behavior: HitTestBehavior.opaque,
                    child: Container(
                      key: firstKeyed.add(w.ref) ? Key('pageAyah-${w.ref.surah}-${w.ref.ayah}') : null,
                      height: lineH,
                      alignment: Alignment.center,
                      decoration: highlightOf(w.ref) == null
                          ? null
                          : BoxDecoration(color: highlightOf(w.ref), borderRadius: BorderRadius.circular(3)),
                      child: Text(
                        w.glyph,
                        textDirection: TextDirection.rtl,
                        maxLines: 1,
                        softWrap: false,
                        style: style,
                      ),
                    ),
                  ),
              ];
              final row = layout.centered || words.length < 3
                  ? Center(
                      child: FittedBox(
                        fit: BoxFit.scaleDown,
                        child: Row(mainAxisSize: MainAxisSize.min, children: children),
                      ),
                    )
                  : Row(mainAxisAlignment: MainAxisAlignment.spaceBetween, children: children);
              return MergeSemantics(child: row);
            }(),
          };

          final lines = printed != null
              ? [
                  for (var i = 0; i < printed.length; i++)
                    SizedBox(key: Key('mushafLine-$page-$i'), height: lineH, child: printedLine(printed[i])),
                ]
              : [
                  for (var i = 0; i < layout.lines.length; i++)
                    SizedBox(key: Key('mushafLine-$page-$i'), height: lineH, child: line(i)),
                ];
          final highlighted = [for (final ws in words) ws.any((w) => highlightOf(w.ref) != null)];
          final highlightLayer = printed == null && highlighted.contains(true)
              ? IgnorePointer(
                  child: ExcludeSemantics(
                    child: Column(
                      key: const Key('mushafHighlightLayer'),
                      mainAxisAlignment: layout.centered ? MainAxisAlignment.center : MainAxisAlignment.start,
                      children: [
                        for (var i = 0; i < layout.lines.length; i++)
                          SizedBox(height: lineH, child: highlighted[i] ? textLine(i, background: true) : null),
                      ],
                    ),
                  ),
                )
              : null;

          final pageBody = Directionality(
            textDirection: TextDirection.rtl,
            child: Padding(
              padding: const EdgeInsets.all(outerPad),
              child: Column(
                children: [
                  SizedBox(
                    height: headerHeight,
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: framePad),
                      child: Row(
                        children: [
                          Expanded(
                            child: Text(
                              names,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(color: ink, fontSize: 13, fontWeight: FontWeight.w600),
                            ),
                          ),
                          Directionality(
                            textDirection: Directionality.of(context),
                            child: Text(
                              l.quranJuz(context.num(q.juzOfPage(page))),
                              style: TextStyle(color: ink, fontSize: 13),
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  Expanded(
                    child: Container(
                      padding: const EdgeInsets.all(3),
                      decoration: BoxDecoration(
                        color: paper,
                        border: Border.all(color: frame, width: 2),
                        borderRadius: BorderRadius.circular(6),
                        boxShadow: const [BoxShadow(color: Color(0x22000000), blurRadius: 6, offset: Offset(0, 2))],
                      ),
                      child: Container(
                        padding: const EdgeInsets.symmetric(horizontal: framePad - 3, vertical: framePad - 3),
                        decoration: BoxDecoration(
                          border: Border.all(color: frame.withValues(alpha: 0.6), width: 0.8),
                          borderRadius: BorderRadius.circular(3),
                        ),
                        child: Stack(
                          fit: StackFit.expand,
                          children: [
                            ?highlightLayer,
                            Column(
                              mainAxisAlignment: layout.centered ? MainAxisAlignment.center : MainAxisAlignment.start,
                              children: lines,
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),
                  SizedBox(
                    height: footerHeight,
                    child: Center(
                      child: Directionality(
                        textDirection: Directionality.of(context),
                        child: Text(
                          l.quranPage(context.num(page)),
                          key: const Key('pageHeader'),
                          style: TextStyle(color: ink, fontSize: 12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          );

          return SingleChildScrollView(
            physics: const ClampingScrollPhysics(),
            child: SizedBox(
              height: totalH,
              child: _TapLayer(onAyahTap: onAyahTap, onBackgroundTap: onBackgroundTap, child: pageBody),
            ),
          );
        },
      ),
    );
  }
}

/// Finds the ayah under a tap by hit-testing for the MetaData around each word
/// (one gesture detector per page: words are not separate semantic buttons).
class _TapLayer extends StatefulWidget {
  const _TapLayer({required this.child, this.onAyahTap, this.onBackgroundTap});
  final Widget child;
  final ValueChanged<AyahRef>? onAyahTap;
  final VoidCallback? onBackgroundTap;

  @override
  State<_TapLayer> createState() => _TapLayerState();
}

class _TapLayerState extends State<_TapLayer> {
  final _key = GlobalKey();

  void _onTapUp(TapUpDetails d) {
    final box = _key.currentContext?.findRenderObject() as RenderBox?;
    if (box == null) return;
    final result = BoxHitTestResult();
    box.hitTest(result, position: box.globalToLocal(d.globalPosition));
    for (final e in result.path) {
      final t = e.target;
      if (t is RenderMetaData && t.metaData is AyahRef) {
        widget.onAyahTap?.call(t.metaData as AyahRef);
        return;
      }
    }
    widget.onBackgroundTap?.call();
  }

  @override
  Widget build(BuildContext context) => GestureDetector(
    behavior: HitTestBehavior.opaque,
    excludeFromSemantics: true,
    onTapUp: _onTapUp,
    child: KeyedSubtree(key: _key, child: widget.child),
  );
}

/// Ayah-end marker: a gold ring with the ayah number in Arabic-Indic digits.
class AyahMarker extends StatelessWidget {
  const AyahMarker({super.key, required this.number, required this.size, required this.color, required this.ink});
  final int number;
  final double size;
  final Color color;
  final Color ink;

  @override
  Widget build(BuildContext context) => SizedBox.square(
    dimension: size,
    child: CustomPaint(
      painter: _MarkerPainter(color),
      child: Padding(
        padding: EdgeInsets.all(size * 0.2),
        child: FittedBox(
          child: Text(
            toArabicIndic(number),
            textDirection: TextDirection.rtl,
            style: TextStyle(fontFamily: DesignTokens.fontUi, color: ink, fontWeight: FontWeight.w600, height: 1.1),
          ),
        ),
      ),
    ),
  );
}

class _MarkerPainter extends CustomPainter {
  _MarkerPainter(this.color);
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final c = size.center(Offset.zero);
    final r = size.shortestSide / 2;
    final stroke = Paint()
      ..style = PaintingStyle.stroke
      ..color = color
      ..strokeWidth = math.max(1, r * 0.09);
    canvas.drawCircle(c, r * 0.92, stroke);
    canvas.drawCircle(c, r * 0.74, stroke..strokeWidth = math.max(0.6, r * 0.05));
    // Eight small petals around the ring.
    final dot = Paint()..color = color;
    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4;
      canvas.drawCircle(c + Offset(math.cos(a), math.sin(a)) * r * 0.92, r * 0.08, dot);
    }
  }

  @override
  bool shouldRepaint(_MarkerPainter old) => old.color != color;
}

/// Surah title band: "سورة …" in an ornamented gold frame.
class SurahBand extends StatelessWidget {
  const SurahBand({super.key, required this.surah, required this.font, required this.height});
  final int surah;
  final double font;
  final double height;

  @override
  Widget build(BuildContext context) {
    final s = context.services.content.quran.surah(surah);
    final frame = AppTheme.of(context, 'frame');
    return Padding(
      key: Key('surahBanner-$surah'),
      padding: EdgeInsets.symmetric(vertical: height * 0.08),
      child: CustomPaint(
        painter: _BandPainter(frame, AppTheme.of(context, 'accentSoft')),
        child: Center(
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: height),
              child: Text(
                'سورة ${s.nameAr}',
                textDirection: TextDirection.rtl,
                maxLines: 1,
                style: TextStyle(
                  fontFamily: DesignTokens.fontQuran,
                  fontSize: math.max(10, font * 0.95),
                  height: 1.7,
                  color: AppTheme.of(context, 'paperInk'),
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _BandPainter extends CustomPainter {
  _BandPainter(this.frame, this.fill);
  final Color frame;
  final Color fill;

  @override
  void paint(Canvas canvas, Size size) {
    final r = RRect.fromRectAndRadius(Offset.zero & size, Radius.circular(size.height / 2));
    canvas.drawRRect(r, Paint()..color = fill);
    final p = Paint()
      ..style = PaintingStyle.stroke
      ..color = frame
      ..strokeWidth = 1.4;
    canvas.drawRRect(r, p);
    canvas.drawRRect(r.deflate(3), p..strokeWidth = 0.7);
    // Diamond ornaments at both ends.
    for (final x in [size.height * 0.55, size.width - size.height * 0.55]) {
      final c = Offset(x, size.height / 2);
      final d = size.height * 0.22;
      final path = Path()
        ..moveTo(c.dx, c.dy - d)
        ..lineTo(c.dx + d, c.dy)
        ..lineTo(c.dx, c.dy + d)
        ..lineTo(c.dx - d, c.dy)
        ..close();
      canvas.drawPath(path, Paint()..color = frame);
    }
  }

  @override
  bool shouldRepaint(_BandPainter old) => old.frame != frame || old.fill != fill;
}

/// Book-like page turn for a PageView: pages stay in place; the page being
/// turned swings about the spine (right edge in RTL) like a leaf, following the
/// finger, while the page under it is shaded.
class BookPage extends StatelessWidget {
  const BookPage({super.key, required this.index, required this.controller, required this.child, this.under});
  final int index;
  final PageController controller;
  final Widget child;

  /// The next page, drawn under this one while it turns (the page view paints later pages on top,
  /// so the uncovered page is painted here, beneath the leaf, and hidden in its own slot).
  final Widget? under;

  @override
  Widget build(BuildContext context) => LayoutBuilder(
    builder: (context, c) => AnimatedBuilder(
      animation: controller,
      builder: (context, child) {
        // One page view at a time (a second one can attach briefly while the layout changes).
        if (controller.positions.length != 1 || !controller.position.hasContentDimensions) return child!;
        final page = controller.page ?? controller.initialPage.toDouble();
        // d < 0: the page being turned away (the leaf, on top); d > 0: the page it uncovers, lying still
        // underneath. Like a paper Mushaf (owner, 2026-11-17): the leaf follows the finger, hinged on the
        // spine (the right edge in Arabic), so a swipe from left to right turns to the next page.
        final d = index - page;
        if (d.abs() >= 1 || d == 0) return child!;
        final rtl = Directionality.of(context) == TextDirection.rtl;
        // Cancel the PageView's own slide so that both pages stay put.
        final dx = d * c.maxWidth * (rtl ? 1 : -1);
        // The page underneath is drawn by the leaf (below it), so its own slot stays empty.
        if (d > 0) return const SizedBox.expand();
        final angle = -d * math.pi / 2 * 0.98;
        final m = Matrix4.identity()
          ..setEntry(3, 2, 0.0012)
          ..rotateY(rtl ? angle : -angle);
        return Transform.translate(
          offset: Offset(dx, 0),
          child: Stack(
            fit: StackFit.passthrough,
            children: [
              if (under != null) ...[
                under!,
                // Shaded while the leaf still covers it.
                Positioned.fill(
                  child: IgnorePointer(
                    child: ColoredBox(color: Colors.black.withValues(alpha: 0.16 * -d)),
                  ),
                ),
              ],
              Transform(alignment: rtl ? Alignment.centerRight : Alignment.centerLeft, transform: m, child: child),
            ],
          ),
        );
      },
      child: child,
    ),
  );
}
