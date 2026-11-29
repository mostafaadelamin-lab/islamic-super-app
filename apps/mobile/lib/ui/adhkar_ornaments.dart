import 'dart:math' as math;

import 'package:flutter/material.dart';

/// Ornamented adhkar themes (owner 2026-11-29 approved all five mockups). The owner's screenshots of another
/// app were a mood reference only: every pattern, ring and corner here is our own art, drawn from code.
/// The website draws the same shapes in apps/web/src/lib/adhkar-ornaments.ts.

enum OrnPattern { girih, petals, damask, arabesque, waves }

enum OrnRing { star, floral, lace, rosette, dots }

class AdhkarOrnament {
  const AdhkarOrnament({
    required this.pattern,
    required this.ring,
    required this.bgTop,
    required this.bgBottom,
    required this.pat,
    required this.patOpacity,
    required this.ink,
    required this.card,
    required this.cardBorder,
    required this.panelTop,
    required this.panelBottom,
    required this.panelInk,
    required this.o1,
    required this.o2,
    required this.o3,
    required this.o4,
    required this.accent,
    required this.button,
    required this.buttonInk,
    required this.tool,
    required this.toolInk,
    this.dark = false,
  });
  final OrnPattern pattern;
  final OrnRing ring;
  final Color bgTop, bgBottom, pat, ink, card, cardBorder, panelTop, panelBottom, panelInk;
  final double patOpacity;

  /// Ornament colours: line, fill, second fill, highlight.
  final Color o1, o2, o3, o4;
  final Color accent, button, buttonInk, tool, toolInk;
  final bool dark;

  static AdhkarOrnament? of(BuildContext context) =>
      context.dependOnInheritedWidgetOfExactType<AdhkarOrnamentScope>()?.ornament;
}

const adhkarOrnaments = <String, AdhkarOrnament>{
  // 1 ذهبي رملي (the default)
  'gold': AdhkarOrnament(
    pattern: OrnPattern.girih,
    ring: OrnRing.star,
    bgTop: Color(0xFFF6E9D3),
    bgBottom: Color(0xFFEBD3AE),
    pat: Color(0xFFA8742F),
    patOpacity: .16,
    ink: Color(0xFF3A2A16),
    card: Color(0xFFFFF8EC),
    cardBorder: Color(0xFFD9B57E),
    panelTop: Color(0xFFC98F45),
    panelBottom: Color(0xFFA66C2B),
    panelInk: Color(0xFFFFF6E6),
    o1: Color(0xFFF7DDB0),
    o2: Color(0xFFE3B26A),
    o3: Color(0xFFF7DDB0),
    o4: Color(0xFFFFFFFF),
    accent: Color(0xFFA66C2B),
    button: Color(0xFFFFF8EC),
    buttonInk: Color(0xFF5A3A12),
    tool: Color(0xFFFBEBD0),
    toolInk: Color(0xFF7A4F1C),
  ),
  // 2 لافندر وزهور
  'blossom': AdhkarOrnament(
    pattern: OrnPattern.petals,
    ring: OrnRing.floral,
    bgTop: Color(0xFFEFE9F7),
    bgBottom: Color(0xFFE3D8F0),
    pat: Color(0xFF8E6BB8),
    patOpacity: .10,
    ink: Color(0xFF2E2440),
    card: Color(0xFFFBF8FF),
    cardBorder: Color(0xFFCDB9E6),
    panelTop: Color(0xFFC79BD3),
    panelBottom: Color(0xFFB07CC4),
    panelInk: Color(0xFF2E1F3A),
    o1: Color(0xFF7C5A99),
    o2: Color(0xFFFFFFFF),
    o3: Color(0xFF6F8F72),
    o4: Color(0xFFE8C86A),
    accent: Color(0xFF8A5CB0),
    button: Color(0xFFFFFFFF),
    buttonInk: Color(0xFF4B2D63),
    tool: Color(0xFFEADFF6),
    toolInk: Color(0xFF5E3E80),
  ),
  // 3 مرجاني ناعم
  'coral': AdhkarOrnament(
    pattern: OrnPattern.damask,
    ring: OrnRing.lace,
    bgTop: Color(0xFFFBF4EA),
    bgBottom: Color(0xFFF4E6D6),
    pat: Color(0xFFC4664F),
    patOpacity: .12,
    ink: Color(0xFF3B2620),
    card: Color(0xFFFFFBF6),
    cardBorder: Color(0xFFE9B9A6),
    panelTop: Color(0xFFD98572),
    panelBottom: Color(0xFFBF6650),
    panelInk: Color(0xFFFFF4EF),
    o1: Color(0xFFFFE7DE),
    o2: Color(0xFFF6C0AE),
    o3: Color(0xFFFFE7DE),
    o4: Color(0xFFFFFFFF),
    accent: Color(0xFFB4553F),
    button: Color(0xFFFFFBF6),
    buttonInk: Color(0xFF7A3322),
    tool: Color(0xFFF8E1D6),
    toolInk: Color(0xFF93442F),
  ),
  // 4 كحلي مزخرف
  'indigo': AdhkarOrnament(
    pattern: OrnPattern.arabesque,
    ring: OrnRing.rosette,
    bgTop: Color(0xFF15263F),
    bgBottom: Color(0xFF0E1B2E),
    pat: Color(0xFF7FA6D6),
    patOpacity: .13,
    ink: Color(0xFFF1F4FA),
    card: Color(0xFF1B3050),
    cardBorder: Color(0xFF3F6290),
    panelTop: Color(0xFF123056),
    panelBottom: Color(0xFF0B2140),
    panelInk: Color(0xFFF1F4FA),
    o1: Color(0xFFE6C36A),
    o2: Color(0xFF2FA39A),
    o3: Color(0xFFD2566E),
    o4: Color(0xFFF3E6BD),
    accent: Color(0xFFE6C36A),
    button: Color(0xFFF4F1E8),
    buttonInk: Color(0xFF12284A),
    tool: Color(0xFF223B60),
    toolInk: Color(0xFFE6C36A),
    dark: true,
  ),
  // 5 فيروزي هادئ
  'teal': AdhkarOrnament(
    pattern: OrnPattern.waves,
    ring: OrnRing.dots,
    bgTop: Color(0xFF1D5C55),
    bgBottom: Color(0xFF134540),
    pat: Color(0xFFBFE9DF),
    patOpacity: .10,
    ink: Color(0xFFF2FBF8),
    card: Color(0xFF226A61),
    cardBorder: Color(0xFF4E9C90),
    panelTop: Color(0xFF2B8A7C),
    panelBottom: Color(0xFF1C6B60),
    panelInk: Color(0xFFF2FBF8),
    o1: Color(0xFFE8FFF8),
    o2: Color(0xFFBFE9DF),
    o3: Color(0xFFE8FFF8),
    o4: Color(0xFFFFFFFF),
    accent: Color(0xFF7FE0C8),
    button: Color(0xFFF2FBF8),
    buttonInk: Color(0xFF16514A),
    tool: Color(0xFF2A7569),
    toolInk: Color(0xFFE8FFF8),
    dark: true,
  ),
};

class AdhkarOrnamentScope extends InheritedWidget {
  const AdhkarOrnamentScope({super.key, required this.ornament, required super.child});
  final AdhkarOrnament ornament;

  @override
  bool updateShouldNotify(AdhkarOrnamentScope old) => old.ornament != ornament;
}

Paint _stroke(Color c, double w) => Paint()
  ..style = PaintingStyle.stroke
  ..strokeWidth = w
  ..color = c
  ..isAntiAlias = true;
Paint _fill(Color c) => Paint()
  ..color = c
  ..isAntiAlias = true;

/// Leaf / petal shape from (0,0) to (len,0).
Path _leaf(double len, double w) => Path()
  ..moveTo(0, 0)
  ..cubicTo(len * .27, -w, len * .73, -w, len, 0)
  ..cubicTo(len * .73, w, len * .27, w, 0, 0)
  ..close();

/// The page background: a repeating pattern of thin lines over the theme gradient.
class OrnamentPatternPainter extends CustomPainter {
  const OrnamentPatternPainter(this.kind, this.color, {this.scale = 1});
  final OrnPattern kind;
  final Color color;
  final double scale;

  double get _tile => switch (kind) {
    OrnPattern.girih => 90,
    OrnPattern.petals => 110,
    OrnPattern.damask => 70,
    OrnPattern.arabesque => 96,
    OrnPattern.waves => 60,
  };

  @override
  void paint(Canvas canvas, Size size) {
    final t = _tile * scale;
    canvas.save();
    canvas.clipRect(Offset.zero & size);
    for (var y = 0.0; y < size.height; y += t) {
      for (var x = 0.0; x < size.width; x += t) {
        canvas.save();
        canvas.translate(x, y);
        canvas.scale(scale);
        _tileAt(canvas);
        canvas.restore();
      }
    }
    canvas.restore();
  }

  void _tileAt(Canvas c) {
    final line = _stroke(color, 1.2);
    switch (kind) {
      case OrnPattern.girih:
        const m = Offset(45, 45);
        for (var q = 0; q < 2; q++) {
          c.save();
          c.translate(m.dx, m.dy);
          c.rotate(q * math.pi / 4);
          c.drawRect(const Rect.fromLTWH(-22, -22, 44, 44), line);
          c.restore();
        }
        c.drawCircle(m, 9, _stroke(color, 1));
        for (final p in const [Offset(0, 0), Offset(90, 0), Offset(0, 90), Offset(90, 90)]) {
          c.drawCircle(p, 6, _stroke(color, 1));
        }
        for (final (a, b) in const [
          (Offset(0, 45), Offset(14, 45)),
          (Offset(76, 45), Offset(90, 45)),
          (Offset(45, 0), Offset(45, 14)),
          (Offset(45, 76), Offset(45, 90)),
        ]) {
          c.drawLine(a, b, _stroke(color, 1));
        }
      case OrnPattern.petals:
        final f = _fill(color);
        for (final (x, y, r) in const [(10.0, 20.0, 30.0), (60.0, 70.0, -40.0), (85.0, 15.0, 110.0)]) {
          c.save();
          c.translate(x, y);
          c.rotate(r * math.pi / 180);
          c.drawPath(_leaf(30, 13), f);
          c.restore();
        }
        for (var p = 0; p < 5; p++) {
          c.save();
          c.translate(40, 40);
          c.rotate(p * 72 * math.pi / 180);
          c.drawOval(Rect.fromCenter(center: const Offset(0, -7), width: 10, height: 16), f);
          c.restore();
        }
      case OrnPattern.damask:
        const m = Offset(35, 35);
        for (var k = 0; k < 4; k++) {
          c.save();
          c.translate(m.dx, m.dy);
          c.rotate(k * math.pi / 2);
          c.drawPath(
            Path()
              ..moveTo(0, -29)
              ..cubicTo(11, -17, 11, -7, 0, 0)
              ..cubicTo(-11, -7, -11, -17, 0, -29),
            line,
          );
          c.restore();
        }
        for (final p in const [Offset(0, 0), Offset(70, 0), Offset(0, 70), Offset(70, 70)]) {
          c.drawCircle(p, 4, _fill(color));
        }
      case OrnPattern.arabesque:
        const m = Offset(48, 48);
        for (var k = 0; k < 8; k++) {
          c.save();
          c.translate(m.dx, m.dy);
          c.rotate(k * math.pi / 4);
          c.drawPath(
            Path()
              ..moveTo(0, -30)
              ..cubicTo(10, -20, 10, -10, 0, -4)
              ..cubicTo(-10, -10, -10, -20, 0, -30),
            _stroke(color, 1.1),
          );
          c.restore();
        }
        c.drawCircle(m, 34, _stroke(color, .8));
        for (final p in const [Offset(0, 0), Offset(96, 0), Offset(0, 96), Offset(96, 96)]) {
          c.drawCircle(p, 10, _stroke(color, 1));
        }
      case OrnPattern.waves:
        c.drawPath(
          Path()
            ..moveTo(0, 30)
            ..cubicTo(15, 15, 15, 15, 30, 30)
            ..cubicTo(45, 45, 45, 45, 60, 30),
          _stroke(color, 1.3),
        );
        c.drawCircle(const Offset(30, 30), 10, _stroke(color, 1));
        c.drawCircle(Offset.zero, 2.5, _fill(color));
        c.drawCircle(const Offset(60, 60), 2.5, _fill(color));
    }
  }

  @override
  bool shouldRepaint(OrnamentPatternPainter old) => old.kind != kind || old.color != color || old.scale != scale;
}

/// The ornamental ring around the counter, drawn in a 300×300 box scaled to the widget.
class OrnamentRingPainter extends CustomPainter {
  const OrnamentRingPainter(this.o);
  final AdhkarOrnament o;

  @override
  void paint(Canvas canvas, Size size) {
    final s = math.min(size.width, size.height) / 300;
    canvas.save();
    canvas.translate(size.width / 2, size.height / 2);
    canvas.scale(s);
    Offset at(double a, double r) => Offset(math.cos(a) * r, math.sin(a) * r);
    void rot(double deg, void Function() draw) {
      canvas.save();
      canvas.rotate(deg * math.pi / 180);
      draw();
      canvas.restore();
    }

    switch (o.ring) {
      case OrnRing.star:
        for (var k = 0; k < 16; k++) {
          final a = k / 16 * 2 * math.pi, p = at(a, 128);
          canvas.save();
          canvas.translate(p.dx, p.dy);
          canvas.rotate(a);
          final r = Rect.fromCenter(center: Offset.zero, width: 30, height: 18);
          canvas.drawOval(r, _fill(o.o2));
          canvas.drawOval(r, _stroke(o.o1, 1.5));
          canvas.restore();
        }
        for (var q = 0; q < 2; q++) {
          rot(
            q * 45,
            () => canvas.drawRRect(
              RRect.fromRectAndRadius(const Rect.fromLTWH(-92, -92, 184, 184), const Radius.circular(10)),
              _stroke(o.o1, 2),
            ),
          );
        }
        for (var k = 0; k < 40; k++) {
          canvas.drawCircle(at(k / 40 * 2 * math.pi, 110), 1, _fill(o.o1));
        }
        for (var k = 0; k < 32; k++) {
          canvas.drawCircle(at(k / 32 * 2 * math.pi, 146), 2.6, _fill(o.o1));
        }
      case OrnRing.floral:
        canvas.drawCircle(Offset.zero, 118, _stroke(o.o3, 2));
        canvas.drawCircle(Offset.zero, 126, _stroke(o.o3.withValues(alpha: .6), 1));
        for (var k = 0; k < 28; k++) {
          final a = k / 28 * 2 * math.pi, p = at(a, 122 + (k.isOdd ? 12 : -12));
          canvas.save();
          canvas.translate(p.dx, p.dy);
          canvas.rotate(a + (k.isOdd ? 40 : -40) * math.pi / 180);
          canvas.drawPath(_leaf(22, 9), _fill(o.o3));
          canvas.restore();
        }
        for (var k = 0; k < 7; k++) {
          final a = k / 7 * 2 * math.pi + .2, p = at(a, 124);
          for (var q = 0; q < 5; q++) {
            canvas.save();
            canvas.translate(p.dx, p.dy);
            canvas.rotate((q * 72 + k * 10) * math.pi / 180);
            final r = Rect.fromCenter(center: const Offset(0, -8), width: 12, height: 18);
            canvas.drawOval(r, _fill(o.o2));
            canvas.drawOval(r, _stroke(o.o1, .8));
            canvas.restore();
          }
          canvas.drawCircle(p, 3.5, _fill(o.o4));
        }
      case OrnRing.lace:
        for (var k = 0; k < 24; k++) {
          final a = k / 24 * 2 * math.pi;
          final p = at(a, 132);
          canvas.save();
          canvas.translate(p.dx, p.dy);
          canvas.rotate(a + math.pi / 2);
          canvas.drawArc(Rect.fromCircle(center: Offset.zero, radius: 14), math.pi, math.pi, false, _stroke(o.o1, 1.6));
          canvas.restore();
          final q = at(a, 118);
          canvas.save();
          canvas.translate(q.dx, q.dy);
          canvas.rotate(a - math.pi / 2);
          canvas.drawPath(
            Path()
              ..moveTo(0, 6)
              ..lineTo(-5, -6)
              ..lineTo(0, -11)
              ..lineTo(5, -6)
              ..close(),
            _fill(o.o2),
          );
          canvas.restore();
        }
        for (final r in const [106.0, 142.0]) {
          for (var k = 0; k < 48; k++) {
            canvas.drawCircle(at(k / 48 * 2 * math.pi, r), 1.7, _fill(o.o1));
          }
        }
      case OrnRing.rosette:
        for (var k = 0; k < 12; k++) {
          rot(k * 30.0, () {
            final petal = Path()
              ..moveTo(0, -150)
              ..cubicTo(14, -132, 16, -116, 0, -100)
              ..cubicTo(-16, -116, -14, -132, 0, -150);
            canvas.drawPath(petal, _fill(k.isOdd ? o.o2 : o.o3));
            canvas.drawPath(petal, _stroke(o.o1, 1.2));
            canvas.drawPath(
              Path()
                ..moveTo(0, -138)
                ..cubicTo(6, -126, 6, -118, 0, -110)
                ..cubicTo(-6, -118, -6, -126, 0, -138),
              _fill(o.o4),
            );
          });
          rot(k * 30.0 + 15, () {
            canvas.drawCircle(const Offset(0, -118), 4, _fill(o.o1));
            canvas.drawPath(
              Path()
                ..moveTo(0, -112)
                ..lineTo(7, -100)
                ..lineTo(0, -94)
                ..lineTo(-7, -100)
                ..close(),
              _fill(o.o4),
            );
          });
        }
        canvas.drawCircle(Offset.zero, 100, _stroke(o.o1, 2));
      case OrnRing.dots:
        for (var k = 0; k < 18; k++) {
          canvas.drawCircle(at(k / 18 * 2 * math.pi, 120), 20, _stroke(o.o1, 1.4));
          canvas.drawCircle(at((k + .5) / 18 * 2 * math.pi, 146), 3.2, _stroke(o.o1, 1.2));
        }
        for (var k = 0; k < 60; k++) {
          canvas.drawCircle(at(k / 60 * 2 * math.pi, 102), .9, _fill(o.o1));
        }
    }
    canvas.restore();
  }

  @override
  bool shouldRepaint(OrnamentRingPainter old) => old.o != o;
}

/// The corner flourish of the dhikr card (top-right; mirror it for the other corners).
class OrnamentCornerPainter extends CustomPainter {
  const OrnamentCornerPainter(this.o);
  final AdhkarOrnament o;

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 60;
    canvas.save();
    // Drawn for the top-left in a 60 box, then flipped to sit at the top-right.
    canvas.translate(size.width, 0);
    canvas.scale(-s, s);
    canvas.drawPath(
      Path()
        ..moveTo(4, 56)
        ..lineTo(4, 22)
        ..cubicTo(4, 12, 12, 4, 22, 4)
        ..lineTo(56, 4),
      _stroke(_line, 2),
    );
    canvas.drawPath(
      Path()
        ..moveTo(12, 56)
        ..lineTo(12, 26)
        ..cubicTo(12, 18, 18, 12, 26, 12)
        ..lineTo(56, 12),
      _stroke(_line.withValues(alpha: .6), 1),
    );
    final d = Path()
      ..moveTo(14, 14)
      ..lineTo(21, 7)
      ..lineTo(28, 14)
      ..lineTo(21, 21)
      ..close();
    canvas.drawPath(d, _fill(o.o2));
    canvas.drawPath(d, _stroke(_line, 1));
    canvas.restore();
  }

  /// On a light card the pale ornament colour would vanish: use the card border's darker tone there.
  Color get _line => o.dark ? o.o1 : o.accent;

  @override
  bool shouldRepaint(OrnamentCornerPainter old) => old.o != o;
}

/// Four corner flourishes over [child].
class OrnamentCorners extends StatelessWidget {
  const OrnamentCorners({super.key, required this.ornament, required this.child, this.size = 40});
  final AdhkarOrnament ornament;
  final Widget child;
  final double size;

  @override
  Widget build(BuildContext context) {
    Widget corner(double sx, double sy) => IgnorePointer(
      child: Transform.scale(
        scaleX: sx,
        scaleY: sy,
        child: CustomPaint(size: Size.square(size), painter: OrnamentCornerPainter(ornament)),
      ),
    );
    return Stack(
      children: [
        child,
        Positioned(top: 6, right: 6, child: corner(1, 1)),
        Positioned(top: 6, left: 6, child: corner(-1, 1)),
        Positioned(bottom: 6, right: 6, child: corner(1, -1)),
        Positioned(bottom: 6, left: 6, child: corner(-1, -1)),
      ],
    );
  }
}

/// The counter's panel: the theme's deeper gradient with its pattern and the ornamental ring around [child].
class OrnamentCounterPanel extends StatelessWidget {
  const OrnamentCounterPanel({super.key, required this.ornament, required this.child, required this.ringSize});
  final AdhkarOrnament ornament;
  final Widget child;
  final double ringSize;

  @override
  Widget build(BuildContext context) {
    final o = ornament;
    return Container(
      key: const Key('adhkarOrnamentPanel'),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(20),
        gradient: LinearGradient(
          begin: Alignment.topCenter,
          end: Alignment.bottomCenter,
          colors: [o.panelTop, o.panelBottom],
        ),
      ),
      clipBehavior: Clip.antiAlias,
      child: CustomPaint(
        painter: OrnamentPatternPainter(o.pattern, o.o1.withValues(alpha: .18), scale: .8),
        child: SizedBox(
          height: ringSize + 8,
          child: Center(
            child: CustomPaint(
              key: const Key('adhkarOrnamentRing'),
              painter: OrnamentRingPainter(o),
              child: SizedBox.square(
                dimension: ringSize,
                child: Center(child: child),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
