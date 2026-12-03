import 'dart:math' as math;

import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';

import '../theme/explain_theme.dart';

class NeuralCharSnapshot {
  const NeuralCharSnapshot({
    required this.activePreset,
    required this.trainSteps,
    required this.reluEnabled,
    required this.predictedLabel,
    required this.confidence,
    required this.loss,
    required this.solved,
  });

  final String activePreset; // 'A', 'O', 'T'
  final int trainSteps; // 0..5
  final bool reluEnabled;
  final String predictedLabel;
  final double confidence;
  final double loss;
  final bool solved;
}

/// Slide 8: Playable 5×5 Single-Character Neural Network!
/// - Tap any pixel in the 5×5 grid to draw or load presets ('A', 'O', 'T').
/// - Watch 3 weighted 5×5 detector templates start noisy and sharpen with every
///   "Nudge Weights (Gradient Step)" click while a marble rolls down the loss hill!
/// - Toggle ReLU Paper-Fold ON/OFF to see negative interference suppressed.
class NeuralCharGame extends FlameGame with TapCallbacks {
  NeuralCharGame({
    required this.reducedMotion,
    required this.onPortalTriggered,
  }) {
    _resetWeights();
    _loadPreset('A', emit: false);
    stateNotifier = ValueNotifier<NeuralCharSnapshot>(_buildSnapshot());
  }

  bool reducedMotion;
  final VoidCallback onPortalTriggered;
  late final ValueNotifier<NeuralCharSnapshot> stateNotifier;

  static const List<String> labels = <String>['A', 'O', 'T'];

  static const Map<String, List<int>> templates = <String, List<int>>{
    'A': <int>[
      0, 1, 1, 1, 0,
      1, 0, 0, 0, 1,
      1, 1, 1, 1, 1,
      1, 0, 0, 0, 1,
      1, 0, 0, 0, 1,
    ],
    'O': <int>[
      0, 1, 1, 1, 0,
      1, 0, 0, 0, 1,
      1, 0, 0, 0, 1,
      1, 0, 0, 0, 1,
      0, 1, 1, 1, 0,
    ],
    'T': <int>[
      1, 1, 1, 1, 1,
      0, 0, 1, 0, 0,
      0, 0, 1, 0, 0,
      0, 0, 1, 0, 0,
      0, 0, 1, 0, 0,
    ],
  };

  late List<double> _pixels; // 25 cells: 0.0 or 1.0
  late List<List<double>> _weights; // 3 x 25 live weight matrices
  String _preset = 'A';
  int _trainSteps = 0;
  bool _reluEnabled = true;
  bool _solved = false;

  // Layout bounds cached for pixel click hit-testing
  Rect _pixelGridRect = Rect.zero;

  @override
  Color backgroundColor() => ExplainColors.stageCanvas;

  void _resetWeights() {
    // Deterministic gentle random-ish initial weights before training
    _weights = List<List<double>>.generate(3, (cls) {
      return List<double>.generate(25, (i) {
        final v = math.sin((cls + 1) * 13.7 + i * 2.9);
        return v * 0.25;
      });
    });
  }

  void loadPreset(String letter) => _loadPreset(letter, emit: true);

  void _loadPreset(String letter, {required bool emit}) {
    _preset = letter;
    final tpl = templates[letter]!;
    _pixels = tpl.map((e) => e.toDouble()).toList();
    if (emit) stateNotifier.value = _buildSnapshot();
  }

  void toggleRelu() {
    _reluEnabled = !_reluEnabled;
    stateNotifier.value = _buildSnapshot();
  }

  /// Performs one real gradient-descent step sharpening all 3 template detectors!
  void nudgeWeightsDownhill() {
    _trainSteps = (_trainSteps + 1).clamp(0, 6);
    const lr = 0.34;
    for (var c = 0; c < 3; c++) {
      final tpl = templates[labels[c]]!;
      for (var i = 0; i < 25; i++) {
        final targetW = tpl[i] == 1 ? 1.0 : -0.65;
        _weights[c][i] += (targetW - _weights[c][i]) * lr;
      }
    }
    final (_, conf, _) = _evaluate();
    if (_trainSteps >= 3 && _reluEnabled && conf >= 0.78) {
      _solved = true;
    }
    stateNotifier.value = _buildSnapshot();
  }

  void resetTraining() {
    _trainSteps = 0;
    _solved = false;
    _resetWeights();
    stateNotifier.value = _buildSnapshot();
  }

  void runTlatoaniDemo() {
    _reluEnabled = true;
    _loadPreset('A', emit: false);
    while (_trainSteps < 4) {
      nudgeWeightsDownhill();
    }
    _solved = true;
    stateNotifier.value = _buildSnapshot();
  }

  (String, double, List<double>) _evaluate() {
    final rawScores = <double>[];
    for (var c = 0; c < 3; c++) {
      var dot = 0.0;
      for (var i = 0; i < 25; i++) {
        // Input pixel * weight, then ReLU hinge clips negative pixel interference!
        final prod = _pixels[i] * _weights[c][i];
        dot += _reluEnabled ? math.max(0.0, prod) : prod;
      }
      // Also softly subtract mismatched active weights
      var penalty = 0.0;
      for (var i = 0; i < 25; i++) {
        if (_pixels[i] == 1.0 && _weights[c][i] < 0) {
          penalty += _weights[c][i] * (_reluEnabled ? 0.85 : 0.25);
        }
      }
      rawScores.add(dot + penalty);
    }

    // Softmax into probabilities
    final maxS = rawScores.reduce(math.max);
    final exps = rawScores.map((s) => math.exp((s - maxS) * 0.75)).toList();
    final sum = exps.fold(0.0, (a, b) => a + b);
    final probs = exps.map((e) => e / sum).toList();

    var bestIdx = 0;
    for (var i = 1; i < probs.length; i++) {
      if (probs[i] > probs[bestIdx]) bestIdx = i;
    }
    return (labels[bestIdx], probs[bestIdx], probs);
  }

  NeuralCharSnapshot _buildSnapshot() {
    final (pred, conf, _) = _evaluate();
    final loss = (1.0 - conf).clamp(0.02, 0.98);
    return NeuralCharSnapshot(
      activePreset: _preset,
      trainSteps: _trainSteps,
      reluEnabled: _reluEnabled,
      predictedLabel: pred,
      confidence: conf,
      loss: loss,
      solved: _solved,
    );
  }

  @override
  void onTapDown(TapDownEvent event) {
    final p = Offset(event.localPosition.x, event.localPosition.y);
    if (_pixelGridRect.contains(p)) {
      final col = ((p.dx - _pixelGridRect.left) / (_pixelGridRect.width / 5))
          .floor()
          .clamp(0, 4);
      final row = ((p.dy - _pixelGridRect.top) / (_pixelGridRect.height / 5))
          .floor()
          .clamp(0, 4);
      final idx = row * 5 + col;
      _pixels[idx] = _pixels[idx] > 0.5 ? 0.0 : 1.0;
      stateNotifier.value = _buildSnapshot();
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    if (size.x <= 0 || size.y <= 0) return;

    final (pred, _, probs) = _evaluate();

    // 1. Left: Interactive 5x5 Pixel Drawing Grid
    final gridSide = math.min(size.y * 0.62, size.x * 0.26).clamp(130.0, 220.0);
    final gridLeft = size.x * 0.08;
    final gridTop = (size.y - gridSide) * 0.5 + 8;
    _pixelGridRect = Rect.fromLTWH(gridLeft, gridTop, gridSide, gridSide);

    final cell = gridSide / 5.0;
    for (var r = 0; r < 5; r++) {
      for (var c = 0; c < 5; c++) {
        final on = _pixels[r * 5 + c] > 0.5;
        final rect = Rect.fromLTWH(
          gridLeft + c * cell + 2,
          gridTop + r * cell + 2,
          cell - 4,
          cell - 4,
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(6)),
          Paint()
            ..color = on
                ? ExplainColors.cyanGlow
                : ExplainColors.stageRecess.withValues(alpha: 0.85),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(rect, const Radius.circular(6)),
          Paint()
            ..color = on ? ExplainColors.stageGold : ExplainColors.stageGrid
            ..style = PaintingStyle.stroke
            ..strokeWidth = on ? 1.5 : 1.0,
        );
      }
    }
    _drawText(
      canvas,
      'INPUT PIXELS (TAP TO DRAW!)',
      Offset(_pixelGridRect.center.dx, gridTop - 16),
      ExplainColors.stageTeal,
      11,
    );

    // 2. Center: 3 Weighted Detector Grids + ReLU Gate
    final midX = size.x * 0.48;
    final miniSide = (size.y * 0.20).clamp(48.0, 74.0);
    final spacing = miniSide + 18.0;
    final startY = size.y * 0.5 - spacing + 8;

    for (var cls = 0; cls < 3; cls++) {
      final cy = startY + cls * spacing;
      final miniRect = Rect.fromCenter(
        center: Offset(midX, cy),
        width: miniSide,
        height: miniSide,
      );

      // Connecting signal line from pixel grid to detector
      canvas.drawLine(
        Offset(_pixelGridRect.right + 8, _pixelGridRect.center.dy),
        Offset(miniRect.left - 12, cy),
        Paint()
          ..color = ExplainColors.stageTeal.withValues(alpha: 0.25 + probs[cls] * 0.65)
          ..strokeWidth = 1.5 + probs[cls] * 2.5,
      );

      // Draw 5x5 weight heatmap!
      final mCell = miniSide / 5.0;
      for (var r = 0; r < 5; r++) {
        for (var c = 0; c < 5; c++) {
          final w = _weights[cls][r * 5 + c];
          final cellRect = Rect.fromLTWH(
            miniRect.left + c * mCell + 0.8,
            miniRect.top + r * mCell + 0.8,
            mCell - 1.6,
            mCell - 1.6,
          );
          final color = w >= 0
              ? ExplainColors.cyanGlow.withValues(alpha: (w.abs() * 0.95).clamp(0.08, 0.95))
              : ExplainColors.stageCoral.withValues(alpha: (w.abs() * 0.75).clamp(0.08, 0.75));
          canvas.drawRect(cellRect, Paint()..color = color);
        }
      }
      canvas.drawRRect(
        RRect.fromRectAndRadius(miniRect, const Radius.circular(6)),
        Paint()
          ..color = labels[cls] == pred
              ? ExplainColors.stageGold
              : ExplainColors.stageGrid
          ..style = PaintingStyle.stroke
          ..strokeWidth = labels[cls] == pred ? 2.2 : 1.2,
      );
      _drawText(
        canvas,
        'W_${labels[cls]}',
        Offset(miniRect.left - 24, cy),
        ExplainColors.stageInk,
        11.5,
      );

      // Output line through ReLU gate to confidence bar
      final barLeft = size.x * 0.65;
      final barMaxW = (size.x * 0.25).clamp(110.0, 240.0);
      canvas.drawLine(
        Offset(miniRect.right + 8, cy),
        Offset(barLeft - 12, cy),
        Paint()
          ..color = (_reluEnabled ? ExplainColors.stageGold : ExplainColors.stageMuted)
              .withValues(alpha: 0.25 + probs[cls] * 0.7)
          ..strokeWidth = 1.5 + probs[cls] * 2.5,
      );

      // Confidence bar
      final bgBar = RRect.fromRectAndRadius(
        Rect.fromLTWH(barLeft, cy - 13, barMaxW, 26),
        const Radius.circular(8),
      );
      canvas.drawRRect(bgBar, Paint()..color = ExplainColors.stageRecess);

      final fillW = (barMaxW * probs[cls]).clamp(12.0, barMaxW);
      final isWinner = labels[cls] == pred;
      canvas.drawRRect(
        RRect.fromRectAndRadius(
          Rect.fromLTWH(barLeft, cy - 13, fillW, 26),
          const Radius.circular(8),
        ),
        Paint()
          ..color = isWinner
              ? ExplainColors.stageGold.withValues(alpha: 0.88)
              : ExplainColors.teal.withValues(alpha: 0.65),
      );
      _drawText(
        canvas,
        '${labels[cls]}  ${(probs[cls] * 100).round()}%',
        Offset(barLeft + barMaxW * 0.5, cy),
        isWinner ? ExplainColors.stageRecess : ExplainColors.stageInk,
        12.5,
      );
    }

    _drawText(
      canvas,
      _reluEnabled ? 'WEIGHTS + ReLU FOLD ✓' : 'WEIGHTS (NO ReLU!)',
      Offset(midX, startY - miniSide * 0.5 - 16),
      _reluEnabled ? ExplainColors.stageGold : ExplainColors.stageCoral,
      11,
    );

    // 3. Cute Loss Hill Marble at bottom-right showing Gradient Descent!
    final hillLeft = size.x * 0.65;
    final hillW = (size.x * 0.25).clamp(110.0, 240.0);
    final hillBottom = size.y - 26;
    final hillPath = Path();
    for (var s = 0; s <= 24; s++) {
      final t = s / 24.0;
      final x = hillLeft + t * hillW;
      final y = hillBottom - math.pow(1.0 - t, 1.8) * 34.0;
      if (s == 0) {
        hillPath.moveTo(x, y);
      } else {
        hillPath.lineTo(x, y);
      }
    }
    canvas.drawPath(
      hillPath,
      Paint()
        ..color = ExplainColors.axolotlPink.withValues(alpha: 0.75)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2,
    );
    final marbleT = (_trainSteps / 5.0).clamp(0.0, 1.0);
    final mx = hillLeft + marbleT * hillW;
    final my = hillBottom - math.pow(1.0 - marbleT, 1.8) * 34.0 - 6;
    canvas.drawCircle(Offset(mx, my), 6.5, Paint()..color = ExplainColors.stageGold);
    _drawText(
      canvas,
      'LOSS HILL · STEP $_trainSteps/5',
      Offset(hillLeft + hillW * 0.5, hillBottom + 11),
      ExplainColors.stageMuted,
      10,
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
          letterSpacing: 0.4,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
  }
}
