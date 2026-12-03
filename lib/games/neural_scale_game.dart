import 'dart:math' as math;

import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';

import '../theme/explain_theme.dart';

class NeuralScaleSnapshot {
  const NeuralScaleSnapshot({
    required this.phraseIndex,
    required this.visitedCount,
    required this.solved,
    required this.highlightStory,
  });

  final int phraseIndex; // 0: river bank, 1: money bank, 2: tiny robot
  final int visitedCount;
  final bool solved;
  final String highlightStory;
}

/// Slide 9: Interactive Characters -> Words -> Sentence Context -> Abstract Nodes Cascade!
/// Lets readers flip between "river bank", "money bank", and "tiny robot" to watch
/// the EXACT SAME word "bank" light up completely different abstract concept nodes!
class NeuralScaleGame extends FlameGame with TapCallbacks {
  NeuralScaleGame({
    required this.reducedMotion,
    required this.onPortalTriggered,
  }) {
    stateNotifier = ValueNotifier<NeuralScaleSnapshot>(_buildSnapshot());
  }

  bool reducedMotion;
  final VoidCallback onPortalTriggered;
  late final ValueNotifier<NeuralScaleSnapshot> stateNotifier;

  static const List<String> phrases = <String>[
    'river bank',
    'money bank',
    'tiny robot',
  ];

  static const List<String> abstractNodes = <String>[
    '🌊 Water & Nature',
    '🏦 Finance & Vaults',
    '🤖 Helpful Agent',
    '📍 Physical Place',
  ];

  // Activation strengths (0..1) for each abstract node per phrase
  static const List<List<double>> activations = <List<double>>[
    <double>[0.96, 0.08, 0.12, 0.91], // river bank -> Water + Place!
    <double>[0.06, 0.97, 0.15, 0.86], // money bank -> Finance + Place!
    <double>[0.10, 0.12, 0.98, 0.24], // tiny robot -> Helpful Agent!
  ];

  int _phraseIndex = 0;
  final Set<int> _visited = <int>{0};
  final List<double> _currentActs = <double>[0.96, 0.08, 0.12, 0.91];
  bool _solved = false;
  double _clock = 0;

  @override
  Color backgroundColor() => ExplainColors.stageCanvas;

  void selectPhrase(int idx) {
    _phraseIndex = idx.clamp(0, phrases.length - 1);
    _visited.add(_phraseIndex);
    if (_visited.contains(0) && _visited.contains(1)) {
      _solved = true;
    }
    if (reducedMotion) {
      for (var i = 0; i < 4; i++) {
        _currentActs[i] = activations[_phraseIndex][i];
      }
    }
    stateNotifier.value = _buildSnapshot();
  }

  void runTlatoaniDemo() {
    _visited.addAll(const <int>[0, 1]);
    _phraseIndex = 1;
    _solved = true;
    for (var i = 0; i < 4; i++) {
      _currentActs[i] = activations[_phraseIndex][i];
    }
    stateNotifier.value = _buildSnapshot();
  }

  NeuralScaleSnapshot _buildSnapshot() {
    final story = switch (_phraseIndex) {
      0 =>
        'Same letters b-a-n-k — paired with "river", the network lights up Water & Nature!',
      1 =>
        'Flip just ONE word to "money" — now the exact same word "bank" lights up Finance & Vaults!',
      _ =>
        'Characters → Words → Context combine to light up the abstract "Helpful Agent" node!',
    };
    return NeuralScaleSnapshot(
      phraseIndex: _phraseIndex,
      visitedCount: _visited.length,
      solved: _solved,
      highlightStory: story,
    );
  }

  @override
  void update(double dt) {
    super.update(dt);
    _clock += dt;
    final a = reducedMotion ? 1.0 : 1.0 - math.exp(-7.5 * dt);
    final targets = activations[_phraseIndex];
    for (var i = 0; i < 4; i++) {
      _currentActs[i] += (targets[i] - _currentActs[i]) * a;
    }
  }

  @override
  void onTapDown(TapDownEvent event) {
    selectPhrase((_phraseIndex + 1) % phrases.length);
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    if (size.x <= 0 || size.y <= 0) return;

    final phrase = phrases[_phraseIndex];
    final words = phrase.split(' ');
    final chars = phrase.replaceAll(' ', '').split('');

    final x1 = size.x * 0.13; // Characters
    final x2 = size.x * 0.37; // Words
    final x3 = size.x * 0.59; // Sentence Context Mixer
    final x4 = size.x * 0.83; // Abstract Intermediate Nodes

    _drawHeader(canvas, '1. CHARACTERS', Offset(x1, 34));
    _drawHeader(canvas, '2. WORDS', Offset(x2, 34));
    _drawHeader(canvas, '3. CONTEXT', Offset(x3, 34));
    _drawHeader(canvas, '4. ABSTRACT NODES', Offset(x4, 34));

    final charPositions = <Offset>[];
    final charStep = ((size.y - 100) / math.max(1, chars.length)).clamp(20.0, 34.0);
    final charTop = size.y * 0.52 - (chars.length - 1) * charStep * 0.5;
    for (var i = 0; i < chars.length; i++) {
      charPositions.add(Offset(x1, charTop + i * charStep));
    }

    final wordPositions = <Offset>[
      Offset(x2, size.y * 0.38),
      Offset(x2, size.y * 0.66),
    ];

    final contextPos = Offset(x3, size.y * 0.52);

    final abstractPositions = <Offset>[];
    final absStep = ((size.y - 120) / 3.2).clamp(44.0, 74.0);
    final absTop = size.y * 0.52 - 1.5 * absStep;
    for (var i = 0; i < 4; i++) {
      abstractPositions.add(Offset(x4, absTop + i * absStep));
    }

    // Connections: Characters -> Words
    final firstWordLen = words[0].length;
    for (var i = 0; i < chars.length; i++) {
      final wPos = i < firstWordLen ? wordPositions[0] : wordPositions[1];
      canvas.drawLine(
        charPositions[i],
        wPos,
        Paint()
          ..color = (i < firstWordLen
                  ? ExplainColors.cyanGlow
                  : ExplainColors.axolotlPink)
              .withValues(alpha: 0.32)
          ..strokeWidth = 1.4,
      );
    }

    // Connections: Words -> Context Mixer (with animated pulse dot!)
    for (var w = 0; w < 2; w++) {
      final color = w == 0 ? ExplainColors.cyanGlow : ExplainColors.axolotlPink;
      canvas.drawLine(
        wordPositions[w],
        contextPos,
        Paint()
          ..color = color.withValues(alpha: 0.72)
          ..strokeWidth = 3.2,
      );
      if (!reducedMotion) {
        final t = (_clock * 0.65 + w * 0.5) % 1.0;
        final pulsePos = Offset.lerp(wordPositions[w], contextPos, t)!;
        canvas.drawCircle(pulsePos, 4.5, Paint()..color = color);
      }
    }

    // Connections: Context -> Abstract Concept Nodes
    for (var i = 0; i < 4; i++) {
      final act = _currentActs[i];
      final color = act > 0.5 ? ExplainColors.stageGold : ExplainColors.stageGrid;
      canvas.drawLine(
        contextPos,
        abstractPositions[i],
        Paint()
          ..color = color.withValues(alpha: 0.25 + act * 0.72)
          ..strokeWidth = 1.5 + act * 3.8,
      );
      if (!reducedMotion && act > 0.5) {
        final t = (_clock * 0.75 + i * 0.2) % 1.0;
        final pulsePos = Offset.lerp(contextPos, abstractPositions[i], t)!;
        canvas.drawCircle(pulsePos, 5.0, Paint()..color = ExplainColors.stageGold);
      }
    }

    // Draw Character Chips
    for (var i = 0; i < chars.length; i++) {
      final p = charPositions[i];
      final c = i < firstWordLen
          ? ExplainColors.cyanGlow
          : ExplainColors.axolotlPink;
      canvas.drawCircle(p, 11, Paint()..color = ExplainColors.stageRecess);
      canvas.drawCircle(
        p,
        11,
        Paint()
          ..color = c
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
      );
      _drawText(canvas, chars[i], p, ExplainColors.stageInk, 11);
    }

    // Draw Word Nodes
    for (var w = 0; w < 2; w++) {
      final rect = Rect.fromCenter(
        center: wordPositions[w],
        width: 102,
        height: 40,
      );
      final color = w == 0 ? ExplainColors.cyanGlow : ExplainColors.axolotlPink;
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(10)),
        Paint()..color = ExplainColors.stageCard,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(10)),
        Paint()
          ..color = color
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2,
      );
      _drawText(canvas, '"${words[w]}"', wordPositions[w], ExplainColors.stageInk, 13.5);
    }

    // Draw Sentence Context Orb
    canvas.drawCircle(
      contextPos,
      36,
      Paint()..color = ExplainColors.teal.withValues(alpha: 0.28),
    );
    canvas.drawCircle(
      contextPos,
      28,
      Paint()..color = ExplainColors.stageCard,
    );
    canvas.drawCircle(
      contextPos,
      28,
      Paint()
        ..color = ExplainColors.stageGold
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2,
    );
    _drawText(canvas, 'MIX', contextPos, ExplainColors.stageGold, 12.5);

    // Draw Abstract Intermediate Concept Nodes
    for (var i = 0; i < 4; i++) {
      final act = _currentActs[i];
      final lit = act > 0.55;
      final rect = Rect.fromCenter(
        center: abstractPositions[i],
        width: 164,
        height: 40,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(12)),
        Paint()
          ..color = lit
              ? ExplainColors.stageGold.withValues(alpha: 0.24 * act)
              : ExplainColors.stageRecess.withValues(alpha: 0.8),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(12)),
        Paint()
          ..color = lit ? ExplainColors.stageGold : ExplainColors.stageGrid
          ..style = PaintingStyle.stroke
          ..strokeWidth = lit ? 2.4 : 1.2,
      );
      _drawText(
        canvas,
        '${abstractNodes[i]}  ${(act * 100).round()}%',
        abstractPositions[i],
        lit ? ExplainColors.stageGold : ExplainColors.stageMuted,
        11.5,
      );
    }
  }

  void _drawHeader(Canvas canvas, String label, Offset pos) {
    _drawText(canvas, label, pos, ExplainColors.stageTeal, 10.5);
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
