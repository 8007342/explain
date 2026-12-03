import 'dart:math' as math;

import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';

import '../theme/explain_theme.dart';

class MarkovIslandsSnapshot {
  const MarkovIslandsSnapshot({
    required this.storiesRead,
    required this.historyK,
    required this.drawerCountLabel,
    required this.sentence,
    required this.hopsDone,
    required this.solved,
  });

  final int storiesRead; // 0 -> 100
  final int historyK; // 1, 2, or 5 (explodes!)
  final String drawerCountLabel;
  final String sentence;
  final int hopsDone;
  final bool solved;
}

/// Slide 14: Glowing Markov Word-Island Hopper!
/// 1. Read 100 Stories -> LLN settles connecting bridge thicknesses into probabilities!
/// 2. Hop Next Token -> Mācron rolls weighted dice hopping island-to-island!
/// 3. Crank History k = 1 -> 2 -> 5 -> Watch lookup drawers explode to 1.56 × 10²⁸!
class MarkovIslandsGame extends FlameGame with TapCallbacks {
  MarkovIslandsGame({
    required this.reducedMotion,
    required this.onPortalTriggered,
  }) {
    stateNotifier = ValueNotifier<MarkovIslandsSnapshot>(_buildSnapshot());
  }

  bool reducedMotion;
  final VoidCallback onPortalTriggered;
  late final ValueNotifier<MarkovIslandsSnapshot> stateNotifier;

  // Islands: 0="The", 1="axolotl", 2="robot", 3="swims", 4="builds", 5="naps"
  static const List<String> islandNames = <String>[
    'The',
    'axolotl',
    'robot',
    'swims',
    'builds',
    'naps',
  ];

  // Normalized screen positions (0..1)
  static const List<Offset> islandRelPos = <Offset>[
    Offset(0.14, 0.52), // The
    Offset(0.45, 0.30), // axolotl
    Offset(0.45, 0.74), // robot
    Offset(0.79, 0.22), // swims
    Offset(0.82, 0.54), // builds
    Offset(0.78, 0.82), // naps
  ];

  // Directed edges: (from, to, settledProbability)
  static const List<(int, int, double)> edges = <(int, int, double)>[
    (0, 1, 0.62), // The -> axolotl
    (0, 2, 0.38), // The -> robot
    (1, 3, 0.72), // axolotl -> swims
    (1, 5, 0.28), // axolotl -> naps
    (2, 4, 0.76), // robot -> builds
    (2, 5, 0.24), // robot -> naps
  ];

  final math.Random _rng = math.Random(42);
  int _storiesRead = 0;
  int _historyK = 1;
  int _activeIsland = 0;
  int _prevIsland = 0;
  double _hopT = 1.0;
  int _hopsDone = 0;
  List<String> _tokens = <String>['The'];
  bool _solved = false;
  double _clock = 0;

  @override
  Color backgroundColor() => ExplainColors.stageCanvas;

  void readMoreStories() {
    _storiesRead = (_storiesRead + 50).clamp(0, 100);
    _checkSolved();
    stateNotifier.value = _buildSnapshot();
  }

  void hopNextToken() {
    if (_storiesRead == 0) _storiesRead = 50;
    final outgoing = edges.where((e) => e.$1 == _activeIsland).toList();
    if (outgoing.isEmpty) {
      // Loop back cleanly to "The" for a fresh roll!
      _prevIsland = _activeIsland;
      _activeIsland = 0;
      _tokens = <String>['The'];
      _hopT = reducedMotion ? 1.0 : 0.0;
      stateNotifier.value = _buildSnapshot();
      return;
    }

    // Weighted dice roll!
    final r = _rng.nextDouble();
    var acc = 0.0;
    var chosen = outgoing.last.$2;
    for (final e in outgoing) {
      final p = _storiesRead >= 100 ? e.$3 : 0.5;
      acc += p;
      if (r <= acc) {
        chosen = e.$2;
        break;
      }
    }

    _prevIsland = _activeIsland;
    _activeIsland = chosen;
    _hopT = reducedMotion ? 1.0 : 0.0;
    _hopsDone++;
    _tokens = <String>[..._tokens, islandNames[chosen]];
    _checkSolved();
    stateNotifier.value = _buildSnapshot();
  }

  void setHistoryK(int k) {
    _historyK = k;
    _checkSolved();
    stateNotifier.value = _buildSnapshot();
  }

  void runTlatoaniDemo() {
    _storiesRead = 100;
    _historyK = 5;
    _activeIsland = 3;
    _prevIsland = 1;
    _hopT = 1.0;
    _hopsDone = 2;
    _tokens = <String>['The', 'axolotl', 'swims'];
    _solved = true;
    stateNotifier.value = _buildSnapshot();
  }

  void _checkSolved() {
    if (_hopsDone >= 1 && _historyK >= 5) {
      _solved = true;
    }
  }

  String _drawerLabel() => switch (_historyK) {
        1 => '50,000² = 2.5 Billion slots',
        2 => '50,000³ = 125 Trillion slots!',
        _ => '50,000⁶ = 1.56 × 10²⁸ DRAWERS (EXPLODED!)',
      };

  MarkovIslandsSnapshot _buildSnapshot() {
    return MarkovIslandsSnapshot(
      storiesRead: _storiesRead,
      historyK: _historyK,
      drawerCountLabel: _drawerLabel(),
      sentence: _tokens.join(' '),
      hopsDone: _hopsDone,
      solved: _solved,
    );
  }

  @override
  void update(double dt) {
    super.update(dt);
    _clock += dt;
    if (_hopT < 1.0) {
      _hopT = (_hopT + dt * 2.8).clamp(0.0, 1.0);
    }
  }

  @override
  void onTapDown(TapDownEvent event) {
    hopNextToken();
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    if (size.x <= 0 || size.y <= 0) return;

    Offset posOf(int idx) => Offset(
          islandRelPos[idx].dx * size.x,
          islandRelPos[idx].dy * size.y,
        );

    final settled = _storiesRead / 100.0;

    // 1. Draw probability bridges between islands
    for (final (from, to, prob) in edges) {
      final p1 = posOf(from);
      final p2 = posOf(to);
      final shownProb = 0.50 + (prob - 0.50) * settled;
      final width = 1.8 + shownProb * 6.0;
      final isHot = from == _activeIsland || (from == _prevIsland && to == _activeIsland);

      canvas.drawLine(
        p1,
        p2,
        Paint()
          ..color = (isHot ? ExplainColors.stageGold : ExplainColors.cyanGlow)
              .withValues(alpha: 0.28 + shownProb * 0.55)
          ..strokeWidth = width
          ..strokeCap = StrokeCap.round,
      );

      // Probability label at midpoint
      final mid = Offset.lerp(p1, p2, 0.52)! + const Offset(0, -10);
      _drawText(
        canvas,
        '${(shownProb * 100).round()}%',
        mid,
        isHot ? ExplainColors.stageGold : ExplainColors.stageTeal,
        11.5,
      );
    }

    // 2. Draw floating word islands
    for (var i = 0; i < islandNames.length; i++) {
      final p = posOf(i);
      final isHere = i == _activeIsland;
      final rect = Rect.fromCenter(center: p, width: 98, height: 42);
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(14)),
        Paint()
          ..color = isHere
              ? ExplainColors.stageGold.withValues(alpha: 0.26)
              : ExplainColors.stageCard,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(14)),
        Paint()
          ..color = isHere ? ExplainColors.stageGold : ExplainColors.cyanGlow
          ..style = PaintingStyle.stroke
          ..strokeWidth = isHere ? 2.8 : 1.6,
      );
      _drawText(
        canvas,
        '"${islandNames[i]}"',
        p,
        isHere ? ExplainColors.stageGold : ExplainColors.stageInk,
        13.5,
      );
    }

    // 3. Hopping Mācron spark!
    final start = posOf(_prevIsland);
    final end = posOf(_activeIsland);
    final sparkBase = Offset.lerp(start, end, _hopT)!;
    final arcLift = math.sin(_hopT * math.pi) * 26.0;
    final spark = sparkBase - Offset(0, arcLift);
    canvas.drawCircle(
      spark,
      14,
      Paint()..color = ExplainColors.cyanGlow.withValues(alpha: 0.28),
    );
    canvas.drawCircle(spark, 7, Paint()..color = ExplainColors.cyanGlow);

    // 4. Visual Lookup-Table Explosion Overlay when k = 5!
    if (_historyK >= 5) {
      final pulse =
          reducedMotion ? 1.0 : 0.85 + 0.15 * math.sin(_clock * 6.0);
      final box = Rect.fromLTWH(size.x * 0.25, 16, size.x * 0.50, 44);
      canvas.drawRRect(
        RRect.fromRectAndRadius(box, const Radius.circular(10)),
        Paint()..color = ExplainColors.stageCoral.withValues(alpha: 0.22 * pulse),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(box, const Radius.circular(10)),
        Paint()
          ..color = ExplainColors.stageCoral
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0,
      );
      _drawText(
        canvas,
        'LOOKUP TABLE EXPLODED! 50,000⁶ = 1.56 × 10²⁸ drawers — use Vector Geometry instead!',
        box.center,
        ExplainColors.stageCoral,
        11.5,
      );
    }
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
