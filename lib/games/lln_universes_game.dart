import 'dart:math' as math;

import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';

import '../theme/explain_theme.dart';

enum LlnLensMode { weakSnapshot, strongTunnel }

class LlnSnapshot {
  const LlnSnapshot({
    required this.nFlips,
    required this.lens,
    required this.insideBandCount,
    required this.heroMean,
    required this.seenWeak,
    required this.seenStrong,
    required this.solved,
  });

  final int nFlips;
  final LlnLensMode lens;
  final int insideBandCount;
  final double heroMean;
  final bool seenWeak;
  final bool seenStrong;
  final bool solved;
}

/// Slide 13: Pretty Interactive Weak vs. Strong Law of Large Numbers!
/// - 10 Parallel Universes tossing coins (running heads fraction from N=1..240).
/// - Weak Law Lens: vertical snapshot laser at N showing almost every universe
///   clustered inside 50% ± 7%.
/// - Strong Law Lens: isolates Universe #1's golden ribbon entering the glowing
///   horizontal Forever Tunnel and staying inside for good!
class LlnUniversesGame extends FlameGame with TapCallbacks {
  LlnUniversesGame({
    required this.reducedMotion,
    required this.onPortalTriggered,
  }) {
    _generateUniverses();
    stateNotifier = ValueNotifier<LlnSnapshot>(_buildSnapshot());
  }

  bool reducedMotion;
  final VoidCallback onPortalTriggered;
  late final ValueNotifier<LlnSnapshot> stateNotifier;

  static const int maxFlips = 240;
  static const int numUniverses = 10;
  static const double eps = 0.07;

  late final List<List<double>> _trajectories; // 10 x maxFlips running means
  double _currentN = 24.0;
  double _targetN = 24.0;
  LlnLensMode _lens = LlnLensMode.weakSnapshot;
  bool _seenWeak = true;
  bool _seenStrong = false;
  bool _solved = false;

  @override
  Color backgroundColor() => ExplainColors.stageCanvas;

  void _generateUniverses() {
    _trajectories = List<List<double>>.generate(numUniverses, (u) {
      final rng = math.Random(101 + u * 37);
      var heads = 0;
      final means = <double>[];
      for (var n = 1; n <= maxFlips; n++) {
        if (rng.nextBool()) heads++;
        means.add(heads / n);
      }
      return means;
    });
  }

  void addFlips(int delta) {
    _targetN = (_targetN + delta).clamp(10.0, maxFlips.toDouble());
    if (reducedMotion) _currentN = _targetN;
    _checkSolved();
    stateNotifier.value = _buildSnapshot();
  }

  void setLens(LlnLensMode mode) {
    _lens = mode;
    if (mode == LlnLensMode.weakSnapshot) _seenWeak = true;
    if (mode == LlnLensMode.strongTunnel) _seenStrong = true;
    _checkSolved();
    stateNotifier.value = _buildSnapshot();
  }

  void resetFlips() {
    _currentN = 16.0;
    _targetN = 16.0;
    _solved = false;
    stateNotifier.value = _buildSnapshot();
  }

  void runTlatoaniDemo() {
    _targetN = maxFlips.toDouble();
    if (reducedMotion) _currentN = _targetN;
    _seenWeak = true;
    _seenStrong = true;
    _lens = LlnLensMode.strongTunnel;
    _solved = true;
    stateNotifier.value = _buildSnapshot();
  }

  void _checkSolved() {
    if (_targetN >= 180 && _seenWeak && _seenStrong) {
      _solved = true;
    }
  }

  LlnSnapshot _buildSnapshot() {
    final idx = (_targetN.round() - 1).clamp(0, maxFlips - 1);
    var inside = 0;
    for (var u = 0; u < numUniverses; u++) {
      if ((_trajectories[u][idx] - 0.5).abs() <= eps) inside++;
    }
    return LlnSnapshot(
      nFlips: _targetN.round(),
      lens: _lens,
      insideBandCount: inside,
      heroMean: _trajectories[0][idx],
      seenWeak: _seenWeak,
      seenStrong: _seenStrong,
      solved: _solved,
    );
  }

  @override
  void update(double dt) {
    super.update(dt);
    if ((_targetN - _currentN).abs() > 0.2) {
      final a = reducedMotion ? 1.0 : 1.0 - math.exp(-5.0 * dt);
      _currentN += (_targetN - _currentN) * a;
    } else {
      _currentN = _targetN;
    }
  }

  @override
  void onTapDown(TapDownEvent event) {
    addFlips(60);
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    if (size.x <= 0 || size.y <= 0) return;

    final left = 56.0;
    final right = size.x - 28.0;
    final top = 46.0;
    final bottom = size.y - 36.0;
    final plotW = right - left;
    final plotH = bottom - top;

    double xForN(double n) => left + (n / maxFlips) * plotW;
    double yForP(double p) => bottom - p.clamp(0.0, 1.0) * plotH;

    // 1. Axes & faint grid
    final gridPaint = Paint()
      ..color = ExplainColors.stageGrid.withValues(alpha: 0.45)
      ..strokeWidth = 1.0;
    for (final p in const [0.0, 0.25, 0.5, 0.75, 1.0]) {
      final y = yForP(p);
      canvas.drawLine(Offset(left, y), Offset(right, y), gridPaint);
      _drawText(
        canvas,
        '${(p * 100).round()}%',
        Offset(left - 24, y),
        p == 0.5 ? ExplainColors.stageGold : ExplainColors.stageMuted,
        10.5,
      );
    }

    // 2. Glowing horizontal Target Tunnel (50% ± eps)
    final tunnelTop = yForP(0.5 + eps);
    final tunnelBottom = yForP(0.5 - eps);
    final tunnelRect = Rect.fromLTRB(left, tunnelTop, right, tunnelBottom);
    final strongMode = _lens == LlnLensMode.strongTunnel;
    canvas.drawRect(
      tunnelRect,
      Paint()
        ..color = (strongMode ? ExplainColors.stageGold : ExplainColors.cyanGlow)
            .withValues(alpha: strongMode ? 0.16 : 0.09),
    );
    canvas.drawLine(
      Offset(left, tunnelTop),
      Offset(right, tunnelTop),
      Paint()
        ..color = (strongMode ? ExplainColors.stageGold : ExplainColors.stageTeal)
            .withValues(alpha: 0.55)
        ..strokeWidth = 1.2,
    );
    canvas.drawLine(
      Offset(left, tunnelBottom),
      Offset(right, tunnelBottom),
      Paint()
        ..color = (strongMode ? ExplainColors.stageGold : ExplainColors.stageTeal)
            .withValues(alpha: 0.55)
        ..strokeWidth = 1.2,
    );

    // True 50% mean line
    canvas.drawLine(
      Offset(left, yForP(0.5)),
      Offset(right, yForP(0.5)),
      Paint()
        ..color = ExplainColors.stageGold.withValues(alpha: 0.55)
        ..strokeWidth = 1.4,
    );

    // 3. Draw the 10 Parallel Universe Ribbons up to `_currentN`
    final count = _currentN.round().clamp(2, maxFlips);
    const palette = <Color>[
      ExplainColors.stageGold,
      ExplainColors.cyanGlow,
      ExplainColors.axolotlPink,
      ExplainColors.stageTeal,
      ExplainColors.stageCoral,
    ];

    for (var u = numUniverses - 1; u >= 0; u--) {
      final isHero = u == 0;
      final baseColor = palette[u % palette.length];
      final alpha = strongMode ? (isHero ? 0.98 : 0.14) : (isHero ? 0.95 : 0.55);
      final width = strongMode ? (isHero ? 3.2 : 1.1) : (isHero ? 2.4 : 1.5);

      final path = Path();
      for (var i = 0; i < count; i++) {
        final px = xForN((i + 1).toDouble());
        final py = yForP(_trajectories[u][i]);
        if (i == 0) {
          path.moveTo(px, py);
        } else {
          path.lineTo(px, py);
        }
      }
      canvas.drawPath(
        path,
        Paint()
          ..color = baseColor.withValues(alpha: alpha)
          ..style = PaintingStyle.stroke
          ..strokeWidth = width
          ..strokeCap = StrokeCap.round,
      );

      // Firefly tip dot at current N
      final tip = Offset(xForN(count.toDouble()), yForP(_trajectories[u][count - 1]));
      canvas.drawCircle(
        tip,
        isHero ? 5.5 : 3.5,
        Paint()..color = baseColor.withValues(alpha: alpha),
      );
    }

    // 4. Vertical Snapshot Laser for Weak Law Lens (or Tunnel label for Strong Law)
    final snapX = xForN(count.toDouble());
    if (!strongMode) {
      canvas.drawLine(
        Offset(snapX, top),
        Offset(snapX, bottom),
        Paint()
          ..color = ExplainColors.cyanGlow.withValues(alpha: 0.72)
          ..strokeWidth = 2.0,
      );
      _drawText(
        canvas,
        'WEAK LAW SNAPSHOT AT N = $count',
        Offset(snapX.clamp(left + 95, right - 95), top - 14),
        ExplainColors.cyanGlow,
        11,
      );
    } else {
      _drawText(
        canvas,
        'STRONG LAW FOREVER TUNNEL (50% ± 7%) — UNIVERSE #1 STAYS LOCKED INSIDE!',
        Offset((left + right) * 0.5, top - 14),
        ExplainColors.stageGold,
        11,
      );
    }

    _drawText(
      canvas,
      'Number of Coin Flips (N = 1 → $maxFlips)',
      Offset((left + right) * 0.5, bottom + 18),
      ExplainColors.stageMuted,
      11,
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
