import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../theme/explain_theme.dart';

enum MacronMood { happy, curious, focused, puzzled }

enum TlatoaniMood { calm, smiling, intrigued, amused }

/// Canon-strict vector bust of Tlatoāni the axolotl:
/// - Warm pink smooth amphibian head (`#F39A9A`)
/// - 3 lateral feathery coral gills (`#EC6F7B`) on each side (never cat ears)
/// - Simple dark eyes, gentle calm smile, ZERO facial hair / mustache
/// - Cream & teal workshop tunic collar (no ceremonial crown on workbench)
class TlatoaniAvatar extends StatelessWidget {
  const TlatoaniAvatar({
    super.key,
    this.size = 48,
    this.mood = TlatoaniMood.calm,
    this.gillSway = 0.0,
  });

  final double size;
  final TlatoaniMood mood;
  final double gillSway;

  @override
  Widget build(BuildContext context) {
    final pal = ExplainPalette.of(context);
    return Semantics(
      label: 'Tlatoāni the axolotl',
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _TlatoaniPainter(
            mood: mood,
            gillSway: gillSway,
            badgeBg: pal.pill,
            badgeBorder: pal.border,
          ),
        ),
      ),
    );
  }
}

class _TlatoaniPainter extends CustomPainter {
  const _TlatoaniPainter({
    required this.mood,
    required this.gillSway,
    required this.badgeBg,
    required this.badgeBorder,
  });

  final TlatoaniMood mood;
  final double gillSway;
  final Color badgeBg;
  final Color badgeBorder;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.5;
    final cy = h * 0.48;

    // Soft badge backdrop
    canvas.drawCircle(
      Offset(cx, h * 0.5),
      w * 0.48,
      Paint()..color = badgeBg,
    );
    canvas.drawCircle(
      Offset(cx, h * 0.5),
      w * 0.48,
      Paint()
        ..color = badgeBorder
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3,
    );

    // Three lateral feathery coral gills per side (never upright mammal ears)
    final gillPaint = Paint()
      ..color = ExplainColors.gillCoral
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.068
      ..strokeCap = StrokeCap.round;

    final gillFeatherPaint = Paint()
      ..color = ExplainColors.gillCoral
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.036
      ..strokeCap = StrokeCap.round;

    for (final side in const [-1.0, 1.0]) {
      for (final angleDeg in const [-22.0, 2.0, 24.0]) {
        final rad = (angleDeg + gillSway * side) * math.pi / 180.0;
        final start =
            Offset(cx + side * w * 0.24, cy + math.sin(rad) * h * 0.14);
        final end = Offset(
          cx + side * (w * 0.43 - (angleDeg.abs() * 0.0007 * w)),
          cy + math.sin(rad) * h * 0.30,
        );
        canvas.drawLine(start, end, gillPaint);
        final mid = Offset.lerp(start, end, 0.65)!;
        canvas.drawLine(
          mid,
          Offset(mid.dx + side * w * 0.04, mid.dy - h * 0.055),
          gillFeatherPaint,
        );
      }
    }

    // Cream workshop tunic collar with subtle stepped teal accent
    final collarRect = Rect.fromCenter(
      center: Offset(cx, h * 0.84),
      width: w * 0.52,
      height: h * 0.28,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(collarRect, Radius.circular(w * 0.14)),
      Paint()..color = ExplainColors.tunicCream,
    );
    canvas.drawLine(
      Offset(cx - w * 0.16, h * 0.81),
      Offset(cx + w * 0.16, h * 0.81),
      Paint()
        ..color = ExplainColors.teal
        ..strokeWidth = w * 0.042
        ..strokeCap = StrokeCap.round,
    );

    // Broad rounded axolotl head (smooth pink amphibian skin)
    final headRect = Rect.fromCenter(
      center: Offset(cx, cy),
      width: w * 0.58,
      height: h * 0.48,
    );
    canvas.drawOval(headRect, Paint()..color = ExplainColors.axolotlPink);
    canvas.drawOval(
      headRect,
      Paint()
        ..color = ExplainColors.deepTeal.withValues(alpha: 0.22)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );

    // Expressive dark eyes (no facial hair, clean silhouette)
    final eyePaint = Paint()..color = ExplainColors.ink;
    final leftEye = Offset(cx - w * 0.115, cy - h * 0.03);
    final rightEye = Offset(cx + w * 0.115, cy - h * 0.03);
    final eyeR = w * 0.042;
    canvas.drawCircle(leftEye, eyeR, eyePaint);
    canvas.drawCircle(rightEye, eyeR, eyePaint);

    // Gentle highlight spec in eyes
    final specPaint = Paint()..color = ExplainColors.paper;
    canvas.drawCircle(
      leftEye + Offset(-eyeR * 0.25, -eyeR * 0.28),
      eyeR * 0.3,
      specPaint,
    );
    canvas.drawCircle(
      rightEye + Offset(-eyeR * 0.25, -eyeR * 0.28),
      eyeR * 0.3,
      specPaint,
    );

    // Soft calm smile
    final mouthPaint = Paint()
      ..color = ExplainColors.ink
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.032
      ..strokeCap = StrokeCap.round;
    final mouthPath = Path();
    if (mood == TlatoaniMood.intrigued) {
      mouthPath
        ..moveTo(cx - w * 0.06, cy + h * 0.095)
        ..quadraticBezierTo(cx, cy + h * 0.11, cx + w * 0.065, cy + h * 0.085);
    } else {
      mouthPath
        ..moveTo(cx - w * 0.085, cy + h * 0.075)
        ..quadraticBezierTo(
          cx,
          cy + (mood == TlatoaniMood.smiling ? h * 0.145 : h * 0.125),
          cx + w * 0.085,
          cy + h * 0.075,
        );
    }
    canvas.drawPath(mouthPath, mouthPaint);
  }

  @override
  bool shouldRepaint(covariant _TlatoaniPainter oldDelegate) =>
      oldDelegate.mood != mood ||
      oldDelegate.gillSway != gillSway ||
      oldDelegate.badgeBg != badgeBg;
}

/// Canon-strict vector desktop robot avatar for Mācron (`āi`):
/// - Compact rounded cream shell (`#E4D4B5`) + teal accents (`#276D69`)
/// - Dark inset screen face (`#102B2E`)
/// - Custom-painted cyan (`#62D6D1`) expressions (never font-dependent tofu)
/// - Single small antenna stem + glowing cyan orb
/// - Strictly NOT an axolotl
class MacronAvatar extends StatelessWidget {
  const MacronAvatar({
    super.key,
    this.size = 44,
    this.mood = MacronMood.happy,
    this.orbPulse = 0.0,
  });

  final double size;
  final MacronMood mood;
  final double orbPulse;

  @override
  Widget build(BuildContext context) {
    final pal = ExplainPalette.of(context);
    return Semantics(
      label: 'Mācron the āi desktop robot',
      child: SizedBox(
        width: size,
        height: size,
        child: CustomPaint(
          painter: _MacronPainter(
            mood: mood,
            orbPulse: orbPulse,
            badgeBg: pal.pill,
            badgeBorder: pal.border,
          ),
        ),
      ),
    );
  }
}

class _MacronPainter extends CustomPainter {
  const _MacronPainter({
    required this.mood,
    required this.orbPulse,
    required this.badgeBg,
    required this.badgeBorder,
  });

  final MacronMood mood;
  final double orbPulse;
  final Color badgeBg;
  final Color badgeBorder;

  @override
  void paint(Canvas canvas, Size size) {
    final w = size.width;
    final h = size.height;
    final cx = w * 0.5;

    // Soft circular workshop badge
    canvas.drawCircle(
      Offset(cx, h * 0.5),
      w * 0.48,
      Paint()..color = badgeBg,
    );
    canvas.drawCircle(
      Offset(cx, h * 0.5),
      w * 0.48,
      Paint()
        ..color = badgeBorder
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.3,
    );

    // Single compact antenna stem + glowing cyan orb (echoing the `i` dot)
    final stemBase = Offset(cx + w * 0.08, h * 0.29);
    final orbPos = Offset(cx + w * 0.10, h * 0.15);
    canvas.drawLine(
      stemBase,
      orbPos,
      Paint()
        ..color = ExplainColors.teal
        ..strokeWidth = w * 0.045
        ..strokeCap = StrokeCap.round,
    );
    canvas.drawCircle(
      orbPos,
      w * (0.085 + 0.025 * orbPulse),
      Paint()..color = ExplainColors.cyanGlow.withValues(alpha: 0.26),
    );
    canvas.drawCircle(orbPos, w * 0.055, Paint()..color = ExplainColors.cyanGlow);
    canvas.drawCircle(
      orbPos,
      w * 0.055,
      Paint()
        ..color = ExplainColors.ink.withValues(alpha: 0.35)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.0,
    );

    // Compact rounded cream robotic shell
    final bodyRect = Rect.fromCenter(
      center: Offset(cx, h * 0.55),
      width: w * 0.60,
      height: h * 0.52,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(bodyRect, Radius.circular(w * 0.20)),
      Paint()..color = ExplainColors.macronShell,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(bodyRect, Radius.circular(w * 0.20)),
      Paint()
        ..color = ExplainColors.teal
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.4,
    );

    // Modular right arm stub with subtle teal accent
    final armPaint = Paint()
      ..color = ExplainColors.teal
      ..strokeWidth = w * 0.065
      ..strokeCap = StrokeCap.round;
    canvas.drawLine(
      Offset(cx + w * 0.29, h * 0.62),
      Offset(cx + w * 0.38, h * 0.54),
      armPaint,
    );
    canvas.drawLine(
      Offset(cx - w * 0.29, h * 0.62),
      Offset(cx - w * 0.36, h * 0.68),
      Paint()
        ..color = ExplainColors.macronShell
        ..strokeWidth = w * 0.065
        ..strokeCap = StrokeCap.round,
    );

    // Dark inset face display
    final screenRect = Rect.fromCenter(
      center: Offset(cx, h * 0.53),
      width: w * 0.44,
      height: h * 0.30,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(screenRect, Radius.circular(w * 0.11)),
      Paint()..color = ExplainColors.macronScreen,
    );

    // Cyan face indicators drawn cleanly with vector strokes (zero tofu!)
    final facePaint = Paint()
      ..color = ExplainColors.cyanGlow
      ..style = PaintingStyle.stroke
      ..strokeWidth = w * 0.042
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;
    final dotPaint = Paint()..color = ExplainColors.cyanGlow;

    final lx = cx - w * 0.11;
    final rx = cx + w * 0.11;
    final ey = h * 0.51;

    switch (mood) {
      case MacronMood.happy:
        canvas.drawCircle(Offset(lx, ey), w * 0.032, dotPaint);
        canvas.drawCircle(Offset(rx, ey), w * 0.032, dotPaint);
        final smile = Path()
          ..moveTo(cx - w * 0.055, ey + h * 0.035)
          ..quadraticBezierTo(
            cx,
            ey + h * 0.085,
            cx + w * 0.055,
            ey + h * 0.035,
          );
        canvas.drawPath(smile, facePaint);
      case MacronMood.curious:
        canvas.drawCircle(Offset(lx, ey), w * 0.034, dotPaint);
        canvas.drawCircle(Offset(rx, ey), w * 0.034, dotPaint);
        canvas.drawLine(
          Offset(cx - w * 0.045, ey + h * 0.055),
          Offset(cx + w * 0.045, ey + h * 0.055),
          facePaint,
        );
      case MacronMood.focused:
        final leftChevron = Path()
          ..moveTo(lx - w * 0.035, ey - h * 0.03)
          ..lineTo(lx + w * 0.025, ey)
          ..lineTo(lx - w * 0.035, ey + h * 0.03);
        final rightChevron = Path()
          ..moveTo(rx + w * 0.035, ey - h * 0.03)
          ..lineTo(rx - w * 0.025, ey)
          ..lineTo(rx + w * 0.035, ey + h * 0.03);
        canvas.drawPath(leftChevron, facePaint);
        canvas.drawPath(rightChevron, facePaint);
        canvas.drawLine(
          Offset(cx - w * 0.035, ey + h * 0.055),
          Offset(cx + w * 0.035, ey + h * 0.055),
          facePaint,
        );
      case MacronMood.puzzled:
        canvas.drawCircle(Offset(lx, ey), w * 0.032, dotPaint);
        canvas.drawCircle(Offset(rx, ey), w * 0.032, dotPaint);
        final q = Path()
          ..moveTo(cx - w * 0.03, ey - h * 0.01)
          ..quadraticBezierTo(
            cx + w * 0.04,
            ey - h * 0.04,
            cx,
            ey + h * 0.035,
          );
        canvas.drawPath(q, facePaint);
        canvas.drawCircle(Offset(cx, ey + h * 0.075), w * 0.018, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _MacronPainter oldDelegate) =>
      oldDelegate.mood != mood ||
      oldDelegate.orbPulse != orbPulse ||
      oldDelegate.badgeBg != badgeBg;
}

class DialogueTurn {
  const DialogueTurn({
    required this.isTlatoani,
    required this.line,
    this.stageDirection,
  });

  final bool isTlatoani;
  final String line;
  final String? stageDirection;
}

/// Always-present, gently animated Tlatoāni & Mācron companion widget on every page.
/// Tapping either companion gently nudges the learner with friendly, zero-shame,
/// playful first-person hints and questions tailored to the active slide!
class InteractiveHintGuides extends StatefulWidget {
  const InteractiveHintGuides({
    super.key,
    required this.slideId,
    required this.tlatoaniHints,
    required this.macronHints,
    required this.reducedMotion,
    required this.macronMood,
    required this.tlatoaniMood,
  });

  final String slideId;
  final List<String> tlatoaniHints;
  final List<String> macronHints;
  final bool reducedMotion;
  final MacronMood macronMood;
  final TlatoaniMood tlatoaniMood;

  @override
  State<InteractiveHintGuides> createState() => _InteractiveHintGuidesState();
}

class _InteractiveHintGuidesState extends State<InteractiveHintGuides>
    with SingleTickerProviderStateMixin {
  late final AnimationController _idleCtrl;
  bool? _lastSpeakerTlatoani;
  int _tlatoaniIdx = 0;
  int _macronIdx = 0;
  String? _activeHint;

  @override
  void initState() {
    super.initState();
    _idleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3400),
    );
    if (!widget.reducedMotion) {
      _idleCtrl.repeat(reverse: true);
    }
  }

  @override
  void didUpdateWidget(covariant InteractiveHintGuides oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.slideId != widget.slideId) {
      _activeHint = null;
      _lastSpeakerTlatoani = null;
      _tlatoaniIdx = 0;
      _macronIdx = 0;
    }
    if (oldWidget.reducedMotion != widget.reducedMotion) {
      if (widget.reducedMotion) {
        _idleCtrl.stop();
        _idleCtrl.value = 0.0;
      } else {
        _idleCtrl.repeat(reverse: true);
      }
    }
  }

  @override
  void dispose() {
    _idleCtrl.dispose();
    super.dispose();
  }

  void _pokeTlatoani() {
    if (widget.tlatoaniHints.isEmpty) return;
    setState(() {
      _lastSpeakerTlatoani = true;
      _activeHint =
          widget.tlatoaniHints[_tlatoaniIdx % widget.tlatoaniHints.length];
      _tlatoaniIdx++;
    });
  }

  void _pokeMacron() {
    if (widget.macronHints.isEmpty) return;
    setState(() {
      _lastSpeakerTlatoani = false;
      _activeHint =
          widget.macronHints[_macronIdx % widget.macronHints.length];
      _macronIdx++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pal = ExplainPalette.of(context);

    return AnimatedBuilder(
      animation: _idleCtrl,
      builder: (context, _) {
        final phase = widget.reducedMotion ? 0.0 : _idleCtrl.value;
        final floatT = math.sin(phase * math.pi) * 2.5;
        final floatM = math.cos(phase * math.pi) * 2.5;
        final gillSway = widget.reducedMotion ? 0.0 : (phase - 0.5) * 5.0;

        return Container(
          padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
          decoration: BoxDecoration(
            color: pal.card,
            borderRadius: BorderRadius.circular(14),
            border: Border.all(
              color: _activeHint != null
                  ? pal.accentTeal.withValues(alpha: 0.65)
                  : pal.border,
            ),
          ),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              // Clickable animated Mācron
              Tooltip(
                message: 'Tap Mācron for a playful nudge!',
                child: InkWell(
                  key: const Key('hint-macron-button'),
                  onTap: _pokeMacron,
                  borderRadius: BorderRadius.circular(999),
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Transform.translate(
                      offset: Offset(0, -floatM),
                      child: MacronAvatar(
                        size: 50,
                        mood: _lastSpeakerTlatoani == false
                            ? MacronMood.happy
                            : widget.macronMood,
                        orbPulse: phase,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 8),
              // Clickable animated Tlatoāni
              Tooltip(
                message: 'Tap Tlatoāni for a friendly hint!',
                child: InkWell(
                  key: const Key('hint-tlatoani-button'),
                  onTap: _pokeTlatoani,
                  borderRadius: BorderRadius.circular(999),
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Transform.translate(
                      offset: Offset(0, -floatT),
                      child: TlatoaniAvatar(
                        size: 54,
                        mood: _lastSpeakerTlatoani == true
                            ? TlatoaniMood.smiling
                            : widget.tlatoaniMood,
                        gillSway: gillSway,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      _activeHint == null
                          ? 'HANGING OUT WITH YOU · TAP EITHER OF US FOR A FRIENDLY HINT!'
                          : (_lastSpeakerTlatoani == true
                              ? 'TLATOĀNI’S GENTLE NUDGE (TAP AGAIN FOR MORE)'
                              : 'MĀCRON SPEAKS UP (TAP AGAIN FOR MORE)'),
                      style: ExplainTypography.eyebrow(
                        color: _lastSpeakerTlatoani == true
                            ? pal.accentCoral
                            : pal.accentTeal,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      _activeHint ??
                          'Curious what to click next, or just want to chat? Tap Mācron or Tlatoāni anytime—zero pressure, always friendly!',
                      style: ExplainTypography.body(
                        size: 14,
                        color: pal.ink,
                        height: 1.45,
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}

/// Compact first-person conversation card for Tlatoāni & Mācron.
class CompanionDialogueStrip extends StatelessWidget {
  const CompanionDialogueStrip({
    super.key,
    required this.turns,
    this.macronMood = MacronMood.curious,
    this.tlatoaniMood = TlatoaniMood.calm,
  });

  final List<DialogueTurn> turns;
  final MacronMood macronMood;
  final TlatoaniMood tlatoaniMood;

  @override
  Widget build(BuildContext context) {
    final pal = ExplainPalette.of(context);
    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: pal.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: pal.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          for (var i = 0; i < turns.length; i++) ...[
            if (i > 0)
              Padding(
                padding: const EdgeInsets.symmetric(vertical: 10),
                child: Divider(height: 1, color: pal.border),
              ),
            _TurnRow(
              turn: turns[i],
              macronMood: macronMood,
              tlatoaniMood: tlatoaniMood,
            ),
          ],
        ],
      ),
    );
  }
}

class _TurnRow extends StatelessWidget {
  const _TurnRow({
    required this.turn,
    required this.macronMood,
    required this.tlatoaniMood,
  });

  final DialogueTurn turn;
  final MacronMood macronMood;
  final TlatoaniMood tlatoaniMood;

  @override
  Widget build(BuildContext context) {
    final pal = ExplainPalette.of(context);
    final name = turn.isTlatoani ? 'Tlatoāni' : 'Mācron';
    final badgeColor = turn.isTlatoani ? pal.accentCoral : pal.accentTeal;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (turn.isTlatoani)
          TlatoaniAvatar(size: 40, mood: tlatoaniMood)
        else
          MacronAvatar(size: 38, mood: macronMood),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Wrap(
                spacing: 8,
                crossAxisAlignment: WrapCrossAlignment.center,
                children: [
                  Text(
                    name,
                    style: ExplainTypography.body(
                      size: 13.5,
                      weight: FontWeight.w700,
                      color: badgeColor,
                      height: 1.3,
                    ),
                  ),
                  if (turn.stageDirection != null)
                    Text(
                      '(${turn.stageDirection})',
                      style: ExplainTypography.body(
                        size: 12.5,
                        color: pal.muted,
                        height: 1.3,
                      ).copyWith(fontStyle: FontStyle.italic),
                    ),
                ],
              ),
              const SizedBox(height: 3),
              Text(
                turn.line,
                style: ExplainTypography.body(
                  size: 14.5,
                  color: pal.ink,
                  height: 1.5,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}
