import 'dart:math' as math;

import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';

import '../theme/explain_theme.dart';

class CapstoneSnapshot {
  const CapstoneSnapshot({
    required this.promptIndex,
    required this.triedPrompt,
    required this.resetAfterPrompt,
    required this.solved,
    required this.topToken,
  });

  final int promptIndex; // 0: Blank, 1: Pirate, 2: French few-shot, 3: Haiku
  final bool triedPrompt;
  final bool resetAfterPrompt;
  final bool solved;
  final String topToken;
}

/// Slide 15: The Grand Click Capstone!
/// Visually unites:
/// - Locked glass case of FROZEN BRONZE SLOW WEIGHTS (carved during training)
/// - Glowing cyan MAGNETIC FAST-WEIGHT SAND poured by the prompt (KV cache)
/// - Live next-token Markov probabilities shifting dramatically — and snapping
///   cleanly back when you "Reset Chat (Blow Sand Away)" without touching a single bronze gear!
class PromptSteeringCapstoneGame extends FlameGame with TapCallbacks {
  PromptSteeringCapstoneGame({
    required this.reducedMotion,
    required this.onPortalTriggered,
  }) {
    stateNotifier = ValueNotifier<CapstoneSnapshot>(_buildSnapshot());
  }

  bool reducedMotion;
  final VoidCallback onPortalTriggered;
  late final ValueNotifier<CapstoneSnapshot> stateNotifier;

  static const List<String> promptNames = <String>[
    'Blank (No Prompt)',
    '“Speak like a pirate!”',
    '“cat→chat, dog→”',
    '“Write a pond haiku”',
  ];

  static const List<List<(String, double)>> tokenDistributions =
      <List<(String, double)>>[
    <(String, double)>[('the', 0.36), ('hello', 0.25), ('once', 0.21), ('in', 0.18)],
    <(String, double)>[('Ahoy!', 0.76), ('Matey', 0.13), ('Arrr', 0.07), ('the', 0.04)],
    <(String, double)>[('chien', 0.88), ('chat', 0.06), ('le', 0.04), ('the', 0.02)],
    <(String, double)>[('quiet', 0.56), ('autumn', 0.26), ('frog', 0.12), ('water', 0.06)],
  ];

  int _promptIdx = 0;
  bool _triedPrompt = false;
  bool _resetAfterPrompt = false;
  bool _solved = false;
  double _sandLevel = 0.0;
  final List<double> _curProbs = <double>[0.36, 0.25, 0.21, 0.18];
  double _clock = 0;

  @override
  Color backgroundColor() => ExplainColors.stageCanvas;

  void selectPrompt(int idx) {
    _promptIdx = idx.clamp(0, promptNames.length - 1);
    if (_promptIdx > 0) {
      _triedPrompt = true;
    } else if (_triedPrompt) {
      _resetAfterPrompt = true;
      _solved = true;
    }
    if (reducedMotion) {
      _sandLevel = _promptIdx == 0 ? 0.0 : 1.0;
      for (var i = 0; i < 4; i++) {
        _curProbs[i] = tokenDistributions[_promptIdx][i].$2;
      }
    }
    stateNotifier.value = _buildSnapshot();
  }

  void runTlatoaniDemo() {
    _triedPrompt = true;
    _resetAfterPrompt = true;
    _promptIdx = 2; // French few-shot -> "chien" 88%!
    _solved = true;
    if (reducedMotion) {
      _sandLevel = 1.0;
      for (var i = 0; i < 4; i++) {
        _curProbs[i] = tokenDistributions[_promptIdx][i].$2;
      }
    }
    stateNotifier.value = _buildSnapshot();
  }

  CapstoneSnapshot _buildSnapshot() {
    return CapstoneSnapshot(
      promptIndex: _promptIdx,
      triedPrompt: _triedPrompt,
      resetAfterPrompt: _resetAfterPrompt,
      solved: _solved,
      topToken: tokenDistributions[_promptIdx].first.$1,
    );
  }

  @override
  void update(double dt) {
    super.update(dt);
    _clock += dt;
    final a = reducedMotion ? 1.0 : 1.0 - math.exp(-7.0 * dt);
    final targetSand = _promptIdx == 0 ? 0.0 : 1.0;
    _sandLevel += (targetSand - _sandLevel) * a;
    for (var i = 0; i < 4; i++) {
      _curProbs[i] += (tokenDistributions[_promptIdx][i].$2 - _curProbs[i]) * a;
    }
  }

  @override
  void onTapDown(TapDownEvent event) {
    selectPrompt((_promptIdx + 1) % promptNames.length);
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    if (size.x <= 0 || size.y <= 0) return;

    final midY = size.y * 0.52;

    // 1. Left Box: Active Prompt Tokens -> KV Sand Stream
    final leftBox = Rect.fromCenter(
      center: Offset(size.x * 0.16, midY),
      width: (size.x * 0.22).clamp(130.0, 210.0),
      height: 112,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(leftBox, const Radius.circular(12)),
      Paint()..color = ExplainColors.stageCard,
    );
    canvas.drawRRect(
      RRect.fromRectAndRadius(leftBox, const Radius.circular(12)),
      Paint()
        ..color = _promptIdx == 0
            ? ExplainColors.stageGrid
            : ExplainColors.cyanGlow
        ..style = PaintingStyle.stroke
        ..strokeWidth = _promptIdx == 0 ? 1.4 : 2.2,
    );
    _drawText(
      canvas,
      'PROMPT TOKENS',
      Offset(leftBox.center.dx, leftBox.top + 18),
      ExplainColors.stageTeal,
      10.5,
    );
    _drawText(
      canvas,
      promptNames[_promptIdx],
      Offset(leftBox.center.dx, leftBox.center.dy + 6),
      ExplainColors.stageInk,
      13,
    );

    // 2. Center Glass Case: FROZEN Bronze Base Weights + Swirling Cyan KV Sand!
    final caseBox = Rect.fromCenter(
      center: Offset(size.x * 0.49, midY),
      width: (size.x * 0.28).clamp(180.0, 290.0),
      height: (size.y * 0.62).clamp(160.0, 240.0),
    );

    // Cyan sand stream from Left Box into Center Case when prompt active
    if (_sandLevel > 0.05) {
      canvas.drawLine(
        Offset(leftBox.right, midY),
        Offset(caseBox.left, midY),
        Paint()
          ..color = ExplainColors.cyanGlow.withValues(alpha: 0.78 * _sandLevel)
          ..strokeWidth = 4.0,
      );
      if (!reducedMotion) {
        for (var k = 0; k < 4; k++) {
          final t = (_clock * 1.1 + k * 0.25) % 1.0;
          final px = leftBox.right + (caseBox.left - leftBox.right) * t;
          canvas.drawCircle(
            Offset(px, midY + math.sin(t * 9 + k) * 4),
            3.5,
            Paint()..color = ExplainColors.cyanGlow,
          );
        }
      }
    }

    // Glass case fill + swirling cyan fast-weight sand
    canvas.drawRRect(
      RRect.fromRectAndRadius(caseBox, const Radius.circular(14)),
      Paint()..color = ExplainColors.stageRecess,
    );
    if (_sandLevel > 0.04) {
      final sandH = caseBox.height * 0.42 * _sandLevel;
      final sandRect = Rect.fromLTWH(
        caseBox.left + 4,
        caseBox.bottom - sandH - 4,
        caseBox.width - 8,
        sandH,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(sandRect, const Radius.circular(10)),
        Paint()..color = ExplainColors.cyanGlow.withValues(alpha: 0.22 * _sandLevel),
      );
    }

    // Frozen Bronze Gears (NEVER mutate during inference!)
    final spin = reducedMotion ? 0.0 : _clock * 0.6;
    _drawGear(
      canvas,
      Offset(caseBox.center.dx - 34, caseBox.center.dy - 8),
      30,
      spin,
      const Color(0xFFD4A36A),
    );
    _drawGear(
      canvas,
      Offset(caseBox.center.dx + 30, caseBox.center.dy + 12),
      24,
      -spin * 1.25,
      const Color(0xFFC58C52),
    );

    canvas.drawRRect(
      RRect.fromRectAndRadius(caseBox, const Radius.circular(14)),
      Paint()
        ..color = const Color(0xFFD4A36A).withValues(alpha: 0.75)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );
    _drawText(
      canvas,
      '🔒 BASE WEIGHTS θ (100% FROZEN)',
      Offset(caseBox.center.dx, caseBox.top + 16),
      const Color(0xFFD4A36A),
      10.5,
    );
    _drawText(
      canvas,
      _sandLevel > 0.2
          ? '+ CYAN KV-SAND (TEMP FAST WEIGHTS)'
          : 'NO KV-SAND (BASELINE MODEL)',
      Offset(caseBox.center.dx, caseBox.bottom - 15),
      _sandLevel > 0.2 ? ExplainColors.cyanGlow : ExplainColors.stageMuted,
      10,
    );

    // 3. Right Zone: Live Steered Markov Next-Token Probabilities
    final barLeft = size.x * 0.70;
    final barW = (size.x * 0.24).clamp(130.0, 230.0);
    canvas.drawLine(
      Offset(caseBox.right, midY),
      Offset(barLeft - 10, midY),
      Paint()
        ..color = (_sandLevel > 0.2
                ? ExplainColors.stageGold
                : ExplainColors.stageTeal)
            .withValues(alpha: 0.75)
        ..strokeWidth = 3.0,
    );

    _drawText(
      canvas,
      'NEXT-TOKEN PROBABILITIES',
      Offset(barLeft + barW * 0.5, midY - 82),
      ExplainColors.stageGold,
      10.5,
    );

    final dist = tokenDistributions[_promptIdx];
    for (var i = 0; i < 4; i++) {
      final y = midY - 52 + i * 36.0;
      final prob = _curProbs[i];
      final bg = RRect.fromRectAndRadius(
        Rect.fromLTWH(barLeft, y - 12, barW, 24),
        const Radius.circular(7),
      );
      canvas.drawRRect(bg, Paint()..color = ExplainColors.stageRecess);
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(barLeft, y - 12, (barW * prob).clamp(14.0, barW), 24),
          const Radius.circular(7),
        ),
        Paint()
          ..color = i == 0
              ? ExplainColors.stageGold.withValues(alpha: 0.88)
              : ExplainColors.teal.withValues(alpha: 0.65),
      );
      _drawText(
        canvas,
        '"${dist[i].$1}"  ${(prob * 100).round()}%',
        Offset(barLeft + barW * 0.5, y),
        i == 0 ? ExplainColors.stageRecess : ExplainColors.stageInk,
        11.5,
      );
    }
  }

  void _drawGear(
    Canvas canvas,
    Offset center,
    double r,
    double angle,
    Color color,
  ) {
    final p = Path();
    const teeth = 10;
    for (var i = 0; i < teeth * 2; i++) {
      final a = angle + i * math.pi / teeth;
      final rad = i.isEven ? r : r * 0.78;
      final x = center.dx + math.cos(a) * rad;
      final y = center.dy + math.sin(a) * rad;
      if (i == 0) {
        p.moveTo(x, y);
      } else {
        p.lineTo(x, y);
      }
    }
    p.close();
    canvas.drawPath(p, Paint()..color = color.withValues(alpha: 0.28));
    canvas.drawPath(
      p,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );
    canvas.drawCircle(center, r * 0.28, Paint()..color = ExplainColors.stageRecess);
    canvas.drawCircle(
      center,
      r * 0.28,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.8,
    );
  }

  void _drawText(
    Canvas canvas,
    String text,
    Offset center,
    Color color,
    double fontSize,
  ) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: fontSize,
          fontWeight: FontWeight.w700,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
  }
}
