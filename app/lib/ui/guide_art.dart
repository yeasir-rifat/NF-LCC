// Pictures for the five guide steps, drawn in a 350 x 340 box like the
// design (Guide.dc.html). Step 1 follows the design's SVG; steps 2..5 use
// the same palette and line style.
import 'dart:math' as math;

import 'package:flutter/material.dart';

import 'design.dart';

/// Labels drawn inside the pictures (localized by the caller).
class GuideArtLabels {
  final String flagLeaf, measureThis, ear, lowerLeaf, stem;
  final String sunBehind, leafInShade, whitePaper, zigzag, handSpan, auto;
  const GuideArtLabels({
    required this.flagLeaf,
    required this.measureThis,
    required this.ear,
    required this.lowerLeaf,
    required this.stem,
    required this.sunBehind,
    required this.leafInShade,
    required this.whitePaper,
    required this.zigzag,
    required this.handSpan,
    required this.auto,
  });
}

class GuideArt extends StatelessWidget {
  final int step; // 0..4
  final GuideArtLabels labels;
  final bool bangla;
  const GuideArt({super.key, required this.step, required this.labels, required this.bangla});

  @override
  Widget build(BuildContext context) => DecoratedBox(
        decoration: BoxDecoration(color: const Color(0xFFE9F2DC), borderRadius: BorderRadius.circular(28)),
        child: ClipRRect(
          borderRadius: BorderRadius.circular(28),
          child: FittedBox(
            child: SizedBox(
              width: 350,
              height: 340,
              child: CustomPaint(painter: _ArtPainter(step, labels, bangla)),
            ),
          ),
        ),
      );
}

// ---------- a small SVG path reader (M L H V C Q Z, absolute and relative) ----------

Path svgPath(String d) {
  final p = Path();
  final tok = RegExp(r'[MLHVCQZmlhvcqz]|-?\d*\.?\d+(?:e-?\d+)?').allMatches(d).map((m) => m.group(0)!).toList();
  var i = 0, cmd = 'M';
  var x = 0.0, y = 0.0, sx = 0.0, sy = 0.0;
  double n() => double.parse(tok[i++]);
  bool isNum() => i < tok.length && !RegExp(r'^[A-Za-z]$').hasMatch(tok[i]);
  while (i < tok.length) {
    if (!isNum()) cmd = tok[i++];
    final rel = cmd == cmd.toLowerCase();
    final ox = rel ? x : 0.0, oy = rel ? y : 0.0;
    switch (cmd.toUpperCase()) {
      case 'M':
        x = ox + n();
        y = oy + n();
        sx = x;
        sy = y;
        p.moveTo(x, y);
        cmd = rel ? 'l' : 'L';
      case 'L':
        x = ox + n();
        y = oy + n();
        p.lineTo(x, y);
      case 'H':
        x = ox + n();
        p.lineTo(x, y);
      case 'V':
        y = oy + n();
        p.lineTo(x, y);
      case 'C':
        final a = ox + n(), b = oy + n(), c = ox + n(), e = oy + n();
        x = ox + n();
        y = oy + n();
        p.cubicTo(a, b, c, e, x, y);
      case 'Q':
        final a = ox + n(), b = oy + n();
        x = ox + n();
        y = oy + n();
        p.quadraticBezierTo(a, b, x, y);
      case 'Z':
        p.close();
        x = sx;
        y = sy;
    }
  }
  return p;
}

// ---------- painter ----------

const _primary = Dl.primary;
const _lime = Dl.lime;

class _ArtPainter extends CustomPainter {
  final int step;
  final GuideArtLabels l;
  final bool bangla;
  _ArtPainter(this.step, this.l, this.bangla);

  Paint fill(Color c, [double o = 1]) => Paint()..color = c.withValues(alpha: o);
  Paint stroke(Color c, double w, {double o = 1}) => Paint()
    ..color = c.withValues(alpha: o)
    ..style = PaintingStyle.stroke
    ..strokeWidth = w
    ..strokeCap = StrokeCap.round
    ..strokeJoin = StrokeJoin.round;

  void text(Canvas c, String s, Offset center, double size, Color color, {bool bold = false}) {
    final tp = TextPainter(
      text: TextSpan(
          text: s,
          style: TextStyle(
              fontFamily: Dl.font,
              fontFamilyFallback: Dl.fontFallback,
              fontSize: size,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w400,
              color: color,
              height: 1.1)),
      textDirection: TextDirection.ltr,
      maxLines: 1,
    )..layout();
    tp.paint(c, center - Offset(tp.width / 2, tp.height / 2));
  }

  /// White (or coloured) pill with a label, width fitted to the text.
  void chip(Canvas c, String s, Offset center,
      {Color bg = Colors.white, Color fg = const Color(0xFF5C6B61), double size = 13, bool bold = false}) {
    final tp = TextPainter(
      text: TextSpan(
          text: s,
          style: TextStyle(
              fontFamily: Dl.font,
              fontFamilyFallback: Dl.fontFallback,
              fontSize: size,
              fontWeight: bold ? FontWeight.w700 : FontWeight.w400)),
      textDirection: TextDirection.ltr,
    )..layout();
    final w = tp.width + 24, h = size + 15;
    c.drawRRect(RRect.fromRectAndRadius(Rect.fromCenter(center: center, width: w, height: h), Radius.circular(h / 2)),
        fill(bg, 0.95));
    text(c, s, center, size, fg, bold: bold);
  }

  void ground(Canvas c) {
    c.drawPath(svgPath('M0 304h350v36H0z'), fill(const Color(0xFFCBD9AE)));
    c.drawLine(const Offset(0, 304), const Offset(350, 304), stroke(const Color(0xFFAFC28A), 2));
  }

  /// Rice ear along a curve: pairs of grains.
  void ear(Canvas c, List<(double, double, double)> grains) {
    for (final (x, y, r) in grains) {
      c.save();
      c.translate(x, y);
      c.rotate(r * math.pi / 180);
      final o = Rect.fromCenter(center: Offset.zero, width: 5.2, height: 10.4);
      c.drawOval(o, fill(const Color(0xFFD9C46A)));
      c.drawOval(o, stroke(const Color(0xFFA8913A), 0.8));
      c.restore();
    }
  }

  @override
  void paint(Canvas c, Size size) {
    switch (step) {
      case 0:
        _plant(c);
      case 1:
        _shade(c);
      case 2:
        _paper(c);
      case 3:
        _field(c);
      default:
        _steady(c);
    }
  }

  // Step 1: the plant with the flag leaf marked (from the design).
  void _plant(Canvas c) {
    ground(c);
    for (final (d, col) in [
      ('M182 292 C150 270 105 250 52 236 C100 246 148 258 184 278 Z', const Color(0xFFA9C47A)),
      ('M182 252 C215 225 255 205 306 196 C258 212 220 232 186 264 Z', const Color(0xFFA9C47A)),
      ('M181 205 C160 182 128 160 80 146 C126 158 162 174 185 196 Z', const Color(0xFF93B565)),
    ]) {
      c.drawPath(svgPath(d), fill(col, 0.9));
    }
    c.drawPath(svgPath('M182 306 C181 250 181 180 182 112'), stroke(const Color(0xFF7E9C48), 7));
    for (final y in [278.0, 238.0, 196.0, 150.0]) {
      c.drawLine(Offset(176, y), Offset(188, y), stroke(const Color(0xFF5F7A33), 2));
    }
    c.drawPath(svgPath('M182 112 C185 80 198 48 226 28'), stroke(const Color(0xFFA8913A), 2.5));
    final grains = <(double, double, double)>[];
    for (final (cx, cy) in [
      (177.2, 103.5), (179.2, 94.0), (181.8, 84.7), (185.1, 75.6), (189.2, 66.8), (194.0, 58.3), (199.6, 50.4), //
      (206.0, 42.9), (213.3, 36.0),
    ]) {
      grains
        ..add((cx, cy, -15))
        ..add((cx - 6.3, cy + 3, -15))
        ..add((cx + 12.6, cy, 55))
        ..add((cx + 18.9, cy + 3, 55));
    }
    grains.add((229, 26, 60));
    ear(c, grains);
    final flag = svgPath('M181 152 C160 124 130 90 92 52 C126 80 160 112 186 140 Z');
    c.drawPath(flag, stroke(_lime, 10, o: 0.9));
    c.drawPath(flag, fill(const Color(0xFF2F7A2A)));
    c.drawPath(flag, stroke(_primary, 1.5));
    c.drawPath(svgPath('M182 146 C158 118 128 86 96 56'), stroke(const Color(0xFF7DB04A), 1.2));
    // Callout.
    c.drawLine(const Offset(104, 188), const Offset(144, 108), stroke(_primary, 2));
    c.drawCircle(const Offset(144, 108), 3.5, fill(_primary));
    c.drawRRect(RRect.fromLTRBR(14, 188, 132, 232, const Radius.circular(22)), fill(_primary));
    text(c, l.flagLeaf, const Offset(73, 202), 15, Colors.white, bold: true);
    text(c, l.measureThis, const Offset(73, 220), 12, _lime);
    chip(c, l.ear, const Offset(277, 45), fg: Dl.ink2, size: 14, bold: true);
    c.drawLine(const Offset(246, 45), const Offset(232, 40), stroke(Dl.muted, 1.5));
    chip(c, l.lowerLeaf, const Offset(284, 172));
    c.drawLine(const Offset(238, 172), const Offset(224, 214), stroke(Dl.muted, 1.2));
    chip(c, l.stem, const Offset(227, 275));
    c.drawLine(const Offset(196, 275), const Offset(187, 275), stroke(Dl.muted, 1.2));
  }

  // Step 2: sun behind the farmer, the leaf in the body's shadow.
  void _shade(Canvas c) {
    ground(c);
    // Sun, top right.
    const sun = Offset(296, 60);
    c.drawCircle(sun, 22, fill(Dl.amber));
    for (var i = 0; i < 8; i++) {
      final a = i * math.pi / 4;
      c.drawLine(sun + Offset(math.cos(a), math.sin(a)) * 30, sun + Offset(math.cos(a), math.sin(a)) * 40,
          stroke(Dl.amber, 3));
    }
    chip(c, l.sunBehind, const Offset(290, 112), fg: Dl.actInk, bold: true);
    // Shadow on the ground and the air, falling to the left.
    c.drawPath(svgPath('M150 304 L40 304 L70 150 L150 120 Z'), fill(const Color(0xFF1F5A33), 0.12));
    // Farmer from behind: head, body, arm reaching to the leaf.
    c.drawCircle(const Offset(198, 118), 20, fill(const Color(0xFF5C6B61)));
    c.drawPath(svgPath('M172 150 C176 136 220 136 224 150 L232 304 L164 304 Z'), fill(const Color(0xFF3F5046)));
    c.drawPath(svgPath('M176 160 C150 176 130 190 112 196'), stroke(const Color(0xFF3F5046), 13));
    // Rice plant in the shadow, its leaf highlighted.
    c.drawPath(svgPath('M96 304 C95 270 95 240 96 200'), stroke(const Color(0xFF7E9C48), 5));
    final leaf = svgPath('M96 230 C84 206 70 180 52 150 C72 172 88 196 100 222 Z');
    c.drawPath(leaf, stroke(_lime, 8, o: 0.9));
    c.drawPath(leaf, fill(const Color(0xFF2F7A2A)));
    c.drawPath(leaf, stroke(_primary, 1.2));
    c.drawPath(svgPath('M96 270 C110 250 128 238 150 230 C130 242 114 256 98 280 Z'), fill(const Color(0xFFA9C47A)));
    chip(c, l.leafInShade, const Offset(70, 120), bg: _primary, fg: Colors.white, bold: true);
  }

  // Step 3: a sheet of white paper behind the leaf.
  void _paper(Canvas c) {
    ground(c);
    c.save();
    c.translate(175, 168);
    c.rotate(-0.08);
    final sheet = RRect.fromRectAndRadius(
        Rect.fromCenter(center: Offset.zero, width: 190, height: 230), const Radius.circular(8));
    c.drawRRect(sheet.shift(const Offset(4, 6)), fill(Colors.black, 0.08));
    c.drawRRect(sheet, fill(Colors.white));
    c.drawRRect(sheet, stroke(Dl.line, 1.5));
    // Faint ruled lines.
    for (var y = -80.0; y <= 90; y += 22) {
      c.drawLine(Offset(-80, y), Offset(80, y), stroke(const Color(0xFFE6ECF2), 1));
    }
    c.restore();
    // The leaf across the sheet, from the plant below.
    c.drawPath(svgPath('M150 304 C152 280 158 262 166 246'), stroke(const Color(0xFF7E9C48), 5));
    final leaf = svgPath('M164 250 C176 200 196 140 222 70 C214 136 196 196 172 254 Z');
    c.drawPath(leaf, stroke(_lime, 8, o: 0.9));
    c.drawPath(leaf, fill(const Color(0xFF2F7A2A)));
    c.drawPath(leaf, stroke(_primary, 1.2));
    c.drawPath(svgPath('M168 248 C182 196 200 140 220 76'), stroke(const Color(0xFF7DB04A), 1.2));
    // Fingers holding the sheet.
    for (final (x, y) in [(82.0, 120.0), (82.0, 140.0), (82.0, 160.0)]) {
      c.drawRRect(
          RRect.fromLTRBR(x - 20, y - 7, x + 6, y + 7, const Radius.circular(7)), fill(const Color(0xFFC99A74)));
    }
    chip(c, l.whitePaper, const Offset(272, 274), bg: _primary, fg: Colors.white, bold: true);
  }

  // Step 4: ten plants along a zigzag through the field.
  void _field(Canvas c) {
    c.drawRRect(RRect.fromLTRBR(20, 28, 330, 312, const Radius.circular(18)), fill(const Color(0xFFCBD9AE)));
    c.drawRRect(RRect.fromLTRBR(20, 28, 330, 312, const Radius.circular(18)), stroke(const Color(0xFFAFC28A), 3));
    // Rows of rice hills.
    for (var y = 48.0; y < 300; y += 24) {
      for (var x = 38.0; x < 320; x += 24) {
        c.drawLine(Offset(x, y + 5), Offset(x - 4, y - 5), stroke(const Color(0xFF93B565), 2));
        c.drawLine(Offset(x, y + 5), Offset(x + 4, y - 5), stroke(const Color(0xFF93B565), 2));
      }
    }
    final pts = [
      for (var i = 0; i < 10; i++) Offset(62 + i * 25.5, i.isEven ? 250.0 - i * 9 : 110.0 + i * 6),
    ];
    final path = Path()..moveTo(pts.first.dx, pts.first.dy);
    for (final p in pts.skip(1)) {
      path.lineTo(p.dx, p.dy);
    }
    // Dashed walk.
    for (final m in path.computeMetrics()) {
      for (var d = 0.0; d < m.length; d += 10) {
        c.drawPath(m.extractPath(d, d + 5), stroke(_primary, 2.2));
      }
    }
    for (var i = 0; i < pts.length; i++) {
      c.drawCircle(pts[i], 13, fill(_primary));
      c.drawCircle(pts[i], 13, stroke(_lime, 2));
      text(c, _num(i + 1), pts[i], 12, Colors.white, bold: true);
    }
    chip(c, l.zigzag, const Offset(175, 48), bg: Colors.white, fg: _primary, bold: true);
  }

  // Step 5: the phone held still, the leaf inside the guide frame.
  void _steady(Canvas c) {
    ground(c);
    // Leaf standing up behind the phone.
    c.drawPath(svgPath('M175 304 C175 250 176 200 178 150'), stroke(const Color(0xFF7E9C48), 5));
    // Phone.
    final phone = RRect.fromLTRBR(110, 40, 240, 290, const Radius.circular(22));
    c.drawRRect(phone.shift(const Offset(3, 5)), fill(Colors.black, 0.10));
    c.drawRRect(phone, fill(const Color(0xFF12261B)));
    final screen = RRect.fromLTRBR(118, 54, 232, 276, const Radius.circular(14));
    c.drawRRect(screen, fill(const Color(0xFF2A3A2C)));
    // Leaf on the screen.
    final leaf = svgPath('M168 270 C170 220 172 140 175 70 C182 140 184 220 186 270 Z');
    c.drawPath(leaf, fill(const Color(0xFF4E8A2A)));
    c.drawPath(svgPath('M177 268 C177 220 176 150 175 76'), stroke(const Color(0xFF8DB83C), 1.2));
    // Guide frame corners and the dashed colour box.
    final f = Rect.fromLTWH(150, 90, 50, 150);
    final cp = stroke(_lime, 3.5);
    for (final (o, dx, dy) in [
      (f.topLeft, 1.0, 1.0),
      (f.topRight, -1.0, 1.0),
      (f.bottomLeft, 1.0, -1.0),
      (f.bottomRight, -1.0, -1.0),
    ]) {
      c.drawLine(o, o + Offset(14 * dx, 0), cp);
      c.drawLine(o, o + Offset(0, 14 * dy), cp);
    }
    final box = Rect.fromCenter(center: f.center, width: 16, height: 50);
    for (final m in (Path()..addRRect(RRect.fromRectAndRadius(box, const Radius.circular(4)))).computeMetrics()) {
      for (var d = 0.0; d < m.length; d += 6) {
        c.drawPath(m.extractPath(d, d + 3), stroke(_lime, 1.5));
      }
    }
    // Hand span arrow beside the phone.
    c.drawLine(const Offset(272, 120), const Offset(272, 230), stroke(_primary, 2));
    for (final (y, s) in [(120.0, 1.0), (230.0, -1.0)]) {
      c.drawLine(Offset(272, y), Offset(266, y + 8 * s), stroke(_primary, 2));
      c.drawLine(Offset(272, y), Offset(278, y + 8 * s), stroke(_primary, 2));
    }
    chip(c, l.handSpan, const Offset(296, 176), fg: _primary, bold: true);
    chip(c, l.auto, const Offset(175, 316), bg: _primary, fg: Colors.white, bold: true);
  }

  String _num(int n) => bangla ? '$n'.split('').map((d) => '০১২৩৪৫৬৭৮৯'[int.parse(d)]).join() : '$n';

  @override
  bool shouldRepaint(_ArtPainter o) => o.step != step || o.bangla != bangla;
}
