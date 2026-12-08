import 'package:flutter/material.dart';

/// Design tokens from the DLCC design system (v0.2, light theme).
/// Screens move to this theme one by one; see [dlccLightTheme].
class Dl {
  // Base
  static const ink = Color(0xFF12261B);
  static const ink2 = Color(0xFF3F5046);
  static const muted = Color(0xFF5C6B61);
  static const ground = Color(0xFFF5F4EE);
  static const surface = Color(0xFFFFFFFF);
  static const line = Color(0xFFE3E1D6);
  static const track = Color(0xFFECEAE0);

  // Brand
  static const primary = Color(0xFF1F5A33);
  static const tint = Color(0xFFE4EFD9);
  static const lime = Color(0xFFC8E86B);
  static const limeSoft = Color(0xFFF1F8D8);
  static const leaf = Color(0xFF4E8A2A);
  static const leafSoft = Color(0xFFDCEFA6);
  static const brandStrips = [Color(0xFFC9DE6A), Color(0xFF8DB83C), Color(0xFF4E8A2A), Color(0xFF245A1E)];

  // Status
  static const act = Color(0xFF9A5B0B);
  static const actSoft = Color(0xFFFBEBCF);
  static const actInk = Color(0xFF6E3F05);
  static const amber = Color(0xFFE8A33B);
  static const error = Color(0xFFB3261E);
  static const errorSoft = Color(0xFFFBE4E1);
  static const errorInk = Color(0xFF8C1D18);
  static const warnOnDark = Color(0xFFFFB4A2);

  // Radius
  static const rBadge = 6.0, rLeafCard = 10.0, rList = 14.0, rChoice = 16.0, rCard = 20.0;

  /// English text uses Lato; Bangla glyphs fall back to Kalpurush.
  static const font = 'Lato';
  static const fontFallback = ['Kalpurush'];
}

ThemeData dlccLightTheme() {
  final base = ThemeData(
    brightness: Brightness.light,
    useMaterial3: true,
    fontFamily: Dl.font,
    fontFamilyFallback: Dl.fontFallback,
    colorScheme: ColorScheme.fromSeed(
      seedColor: Dl.primary,
      primary: Dl.primary,
      onPrimary: Colors.white,
      surface: Dl.surface,
      onSurface: Dl.ink,
    ),
    scaffoldBackgroundColor: Dl.ground,
  );
  return base.copyWith(
    textTheme: base.textTheme.apply(bodyColor: Dl.ink, displayColor: Dl.ink),
  );
}

/// White card with a hairline border, radius 20.
class DlCard extends StatelessWidget {
  final Widget child;
  final EdgeInsets padding;
  const DlCard({super.key, required this.child, this.padding = const EdgeInsets.all(18)});

  @override
  Widget build(BuildContext context) => Container(
        padding: padding,
        decoration: BoxDecoration(
          color: Dl.surface,
          borderRadius: BorderRadius.circular(Dl.rCard),
          border: Border.all(color: Dl.line),
        ),
        child: child,
      );
}

/// The app logo: the same mark as the launcher icon, no background.
class DlLogo extends StatelessWidget {
  final double size;
  const DlLogo({super.key, this.size = 36});

  @override
  Widget build(BuildContext context) =>
      Image.asset('assets/brand/dlcc_mark.png', width: size, height: size, filterQuality: FilterQuality.medium);
}

/// Field icon: a quadrilateral plot with one furrow line (design system "জমি").
class FieldIcon extends StatelessWidget {
  final double size;
  final Color? color;
  final double stroke;
  const FieldIcon({super.key, this.size = 24, this.color, this.stroke = 1.75});

  @override
  Widget build(BuildContext context) => CustomPaint(
        size: Size.square(size),
        painter: _FieldPainter(color ?? IconTheme.of(context).color ?? Dl.ink, stroke),
      );
}

class _FieldPainter extends CustomPainter {
  final Color color;
  final double stroke;
  _FieldPainter(this.color, this.stroke);

  @override
  void paint(Canvas canvas, Size size) {
    final s = size.width / 24;
    final p = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = stroke * s
      ..strokeJoin = StrokeJoin.round
      ..strokeCap = StrokeCap.round;
    final plot = Path()
      ..moveTo(6.5 * s, 4.5 * s)
      ..lineTo(18.5 * s, 4.5 * s)
      ..lineTo(20.5 * s, 19.5 * s)
      ..lineTo(4.5 * s, 19.5 * s)
      ..close();
    canvas.drawPath(plot, p);
    canvas.drawLine(Offset(5.5 * s, 12 * s), Offset(19.5 * s, 12 * s), p);
  }

  @override
  bool shouldRepaint(_FieldPainter old) => old.color != color || old.stroke != stroke;
}

/// Text style from size and line height in px, as written in the design.
/// Names the font itself: buttons and painters do not inherit the theme's.
TextStyle dlTs(double size, double lineHeight, {FontWeight weight = FontWeight.w400, Color color = Dl.ink}) =>
    TextStyle(
      fontFamily: Dl.font,
      fontFamilyFallback: Dl.fontFallback,
      fontSize: size,
      height: lineHeight / size,
      fontWeight: weight,
      color: color,
    );

/// Screen header: plain back arrow and title. No background on the icon.
class DlHeader extends StatelessWidget {
  final String title;
  final String backLabel;
  final List<Widget> actions;
  const DlHeader({super.key, required this.title, required this.backLabel, this.actions = const []});

  @override
  Widget build(BuildContext context) => Padding(
        padding: const EdgeInsets.fromLTRB(4, 8, 12, 4),
        child: Row(children: [
          IconButton(
            tooltip: backLabel,
            onPressed: () => Navigator.maybePop(context),
            icon: const Icon(Icons.arrow_back, color: Dl.ink, size: 24),
            style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
          ),
          const SizedBox(width: 4),
          Expanded(child: Text(title, style: dlTs(21, 30, weight: FontWeight.w700))),
          ...actions,
        ]),
      );
}

/// 64px pill primary button.
class DlPrimaryButton extends StatelessWidget {
  final IconData? icon;

  /// Icon after the label (e.g. an arrow for "next").
  final IconData? trailingIcon;
  final String label;
  final VoidCallback? onTap;
  const DlPrimaryButton({super.key, this.icon, this.trailingIcon, required this.label, required this.onTap});

  @override
  Widget build(BuildContext context) {
    final enabled = onTap != null;
    final fg = enabled ? Colors.white : Dl.muted;
    return Semantics(
      button: true,
      enabled: enabled,
      child: Material(
        color: enabled ? Dl.primary : Dl.track,
        shape: const StadiumBorder(),
        child: InkWell(
          customBorder: const StadiumBorder(),
          onTap: onTap,
          child: SizedBox(
            height: 64,
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 20),
              child: Row(mainAxisAlignment: MainAxisAlignment.center, children: [
                if (icon != null) ...[Icon(icon, color: fg, size: 24), const SizedBox(width: 10)],
                // Shrinks instead of overflowing with long labels or large system text.
                Flexible(
                  child: FittedBox(
                    fit: BoxFit.scaleDown,
                    child: Text(label, style: dlTs(19, 26, weight: FontWeight.w700, color: fg)),
                  ),
                ),
                if (trailingIcon != null) ...[const SizedBox(width: 8), Icon(trailingIcon, color: fg, size: 24)],
              ]),
            ),
          ),
        ),
      ),
    );
  }
}

/// Small LCC scale (four olive panels) with a dashed limit mark and a
/// marker at [value]. Panels sit at LCC 2..5, so the bar spans 1.5..5.5.
/// Without [threshold] there is no limit mark.
class LccMiniBar extends StatelessWidget {
  final double value;
  final double? threshold;
  const LccMiniBar({super.key, required this.value, this.threshold});

  // LCC panel colours used on the history and result cards (design).
  static const panels = [Color(0xFF697A1A), Color(0xFF4C5C1E), Color(0xFF35411C), Color(0xFF1E2716)];
  static double _pos(double v) => ((v - 1.5) / 4).clamp(0.0, 1.0);

  @override
  Widget build(BuildContext context) => LayoutBuilder(builder: (context, c) {
        final w = c.maxWidth;
        return SizedBox(
          height: 14,
          child: Stack(clipBehavior: Clip.none, children: [
            Positioned(
              left: 0,
              right: 0,
              top: 4,
              height: 6,
              child: ClipRRect(
                borderRadius: BorderRadius.circular(3),
                child: Row(crossAxisAlignment: CrossAxisAlignment.stretch, children: [
                  for (var i = 0; i < 4; i++) ...[
                    if (i > 0) const SizedBox(width: 2),
                    Expanded(child: ColoredBox(color: panels[i])),
                  ],
                ]),
              ),
            ),
            if (threshold != null)
              Positioned(
                left: _pos(threshold!) * w,
                top: 1,
                width: 1,
                height: 12,
                child: const CustomPaint(painter: _VDash(Dl.act)),
              ),
            Positioned(
              left: _pos(value) * w - 0.75,
              top: 0,
              width: 1.5,
              height: 14,
              child: DecoratedBox(
                  decoration: BoxDecoration(
                color: Dl.ink,
                borderRadius: BorderRadius.circular(1),
                boxShadow: const [BoxShadow(color: Colors.white, spreadRadius: 1)],
              )),
            ),
          ]),
        );
      });
}

class _VDash extends CustomPainter {
  final Color color;
  const _VDash(this.color);

  @override
  void paint(Canvas canvas, Size size) {
    final p = Paint()
      ..color = color
      ..strokeWidth = 1;
    for (double y = 0; y < size.height; y += 4) {
      canvas.drawLine(Offset(0.5, y), Offset(0.5, y + 2 > size.height ? size.height : y + 2), p);
    }
  }

  @override
  bool shouldRepaint(_VDash old) => old.color != color;
}
