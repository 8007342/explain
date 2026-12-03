import 'package:flutter/material.dart';

import '../theme/explain_theme.dart';

/// Draws Mācron's canonical `āi` glyph directly from `macron.dev/public/favicon.svg`.
///
/// Original SVG coordinates inside 64x64 viewBox:
///   macron: M15 16 h20
///   a stem: M35 29 v20
///   a bowl: M35 34 c-2-8-19-8-19 5 s17 12 19 4
///   i stem: M48 32 v17
///   i orb : cx=48, cy=22, r=3 (#62d6d1)
/// Normalized to cap-height H (38 SVG units from y=13.5..51.5).
class AiGlyphPainter extends CustomPainter {
  const AiGlyphPainter({
    this.strokeColor = ExplainColors.paper,
    this.orbColor = ExplainColors.cyanGlow,
    this.glowOrb = true,
  });

  final Color strokeColor;
  final Color orbColor;
  final bool glowOrb;

  @override
  void paint(Canvas canvas, Size size) {
    // Glyph bounding span in SVG space is x:[13.5..50.5] (37u), y:[13.5..51.5] (38u).
    final scale = (size.height / 38.0).clamp(0.1, 10.0);
    final ox = (size.width - 37.0 * scale) / 2.0 - 13.5 * scale;
    final oy = (size.height - 38.0 * scale) / 2.0 - 13.5 * scale;

    Offset p(double x, double y) => Offset(ox + x * scale, oy + y * scale);

    final strokePaint = Paint()
      ..color = strokeColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = 5.0 * scale
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final path = Path()
      // Macron bar
      ..moveTo(p(15, 16).dx, p(15, 16).dy)
      ..lineTo(p(35, 16).dx, p(35, 16).dy)
      // `a` vertical stem
      ..moveTo(p(35, 29).dx, p(35, 29).dy)
      ..lineTo(p(35, 49).dx, p(35, 49).dy)
      // `a` single-story rounded bowl (relative cubic + smooth S cubic)
      ..moveTo(p(35, 34).dx, p(35, 34).dy)
      ..cubicTo(
        p(33, 26).dx,
        p(33, 26).dy,
        p(16, 26).dx,
        p(16, 26).dy,
        p(16, 39).dx,
        p(16, 39).dy,
      )
      ..cubicTo(
        p(16, 52).dx,
        p(16, 52).dy,
        p(33, 51).dx,
        p(33, 51).dy,
        p(35, 43).dx,
        p(35, 43).dy,
      )
      // `i` stem
      ..moveTo(p(48, 32).dx, p(48, 32).dy)
      ..lineTo(p(48, 49).dx, p(48, 49).dy);

    canvas.drawPath(path, strokePaint);

    final orbCenter = p(48, 22);
    if (glowOrb) {
      canvas.drawCircle(
        orbCenter,
        5.8 * scale,
        Paint()..color = orbColor.withValues(alpha: 0.24),
      );
    }
    canvas.drawCircle(orbCenter, 3.2 * scale, Paint()..color = orbColor);
  }

  @override
  bool shouldRepaint(covariant AiGlyphPainter oldDelegate) {
    return oldDelegate.strokeColor != strokeColor ||
        oldDelegate.orbColor != orbColor ||
        oldDelegate.glowOrb != glowOrb;
  }
}

/// Standalone `āi` squircle badge (matches `macron.dev/public/favicon.svg`).
class AiBadgeMark extends StatelessWidget {
  const AiBadgeMark({super.key, this.size = 36});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      padding: EdgeInsets.all(size * 0.16),
      decoration: BoxDecoration(
        color: ExplainColors.ink,
        borderRadius: BorderRadius.circular(size * 0.25),
      ),
      child: const CustomPaint(painter: AiGlyphPainter()),
    );
  }
}

/// Punchy `EXPL[āi]N` wordmark embedding Mācron's `āi` glyph between bold uppercase
/// `EXPL` and `N` with tailored optical kerning and high contrast.
class ExplainLogo extends StatelessWidget {
  const ExplainLogo({
    super.key,
    this.capHeight = 22,
    this.darkSurface = false,
    this.showDomainTag = false,
    this.onTap,
  });

  final double capHeight;
  final bool darkSurface;
  final bool showDomainTag;
  final VoidCallback? onTap;

  @override
  Widget build(BuildContext context) {
    final letterColor = darkSurface ? ExplainColors.paper : ExplainColors.ink;
    final letterStyle = TextStyle(
      fontFamilyFallback: ExplainTypography.sansFallback,
      fontSize: capHeight * 1.18,
      fontWeight: FontWeight.w800,
      height: 1.0,
      letterSpacing: -capHeight * 0.03,
      color: letterColor,
    );

    final pillHeight = capHeight * 1.32;
    final pillWidth = capHeight * 1.38;

    final wordmark = Semantics(
      label: 'EXPLāiN',
      button: onTap != null,
      child: Row(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // Tight custom kerning on `EXPL` so `L` hugs the glowing `āi` pill.
          Text('EXP', style: letterStyle),
          Transform.translate(
            offset: Offset(-capHeight * 0.04, 0),
            child: Text('L', style: letterStyle),
          ),
          SizedBox(width: capHeight * 0.07),
          Container(
            width: pillWidth,
            height: pillHeight,
            padding: EdgeInsets.symmetric(
              horizontal: capHeight * 0.17,
              vertical: capHeight * 0.14,
            ),
            decoration: BoxDecoration(
              color: darkSurface
                  ? ExplainColors.stageRecess
                  : ExplainColors.ink,
              borderRadius: BorderRadius.circular(pillHeight * 0.26),
              border: Border.all(
                color: darkSurface
                    ? ExplainColors.cyanGlow.withValues(alpha: 0.45)
                    : ExplainColors.teal.withValues(alpha: 0.35),
                width: 1.2,
              ),
              boxShadow: [
                BoxShadow(
                  color: ExplainColors.ink.withValues(alpha: 0.14),
                  blurRadius: 8,
                  offset: const Offset(0, 2),
                ),
              ],
            ),
            child: const CustomPaint(painter: AiGlyphPainter()),
          ),
          SizedBox(width: capHeight * 0.09),
          Text('N', style: letterStyle),
          if (showDomainTag) ...[
            SizedBox(width: capHeight * 0.35),
            Text(
              '.tlatoani.net',
              style: ExplainTypography.body(
                size: capHeight * 0.56,
                color: darkSurface
                    ? ExplainColors.stageMuted
                    : ExplainColors.mutedSage,
              ),
            ),
          ],
        ],
      ),
    );

    if (onTap == null) return wordmark;
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(10),
      child: Padding(
        padding: const EdgeInsets.symmetric(horizontal: 6, vertical: 4),
        child: wordmark,
      ),
    );
  }
}
