import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';

import '../theme/explain_theme.dart';

enum ClockViewMode { skewedWallClock, lamportLogical, gitMerkleDag }

class LamportDagSnapshot {
  const LamportDagSnapshot({
    required this.mode,
    required this.solved,
    required this.caption,
  });

  final ClockViewMode mode;
  final bool solved;
  final String caption;
}

/// Slide 16 (Bonus Chapter): No Continuous Time for Agents -> Lamport Clocks & Git DAG!
/// 1. Skewed Wall Clock: Tlatoāni sends at 10:00:05, Mācron's clock says 09:59:59 (impossible!)
/// 2. Lamport Logical Clock (`C = max + 1`): causal arrows fix ordering cleanly (`T2 → M3`)!
/// 3. Git Commit Merkle DAG: parent commit SHAs unify concurrent branches into a golden Merge!
class LamportGitDagGame extends FlameGame with TapCallbacks {
  LamportGitDagGame({
    required this.reducedMotion,
    required this.onPortalTriggered,
  }) {
    stateNotifier = ValueNotifier<LamportDagSnapshot>(_buildSnapshot());
  }

  bool reducedMotion;
  final VoidCallback onPortalTriggered;
  late final ValueNotifier<LamportDagSnapshot> stateNotifier;

  ClockViewMode _mode = ClockViewMode.skewedWallClock;
  bool _solved = false;

  @override
  Color backgroundColor() => ExplainColors.stageCanvas;

  void setMode(ClockViewMode mode) {
    _mode = mode;
    if (mode == ClockViewMode.gitMerkleDag) {
      _solved = true;
    }
    stateNotifier.value = _buildSnapshot();
  }

  void runTlatoaniDemo() {
    setMode(ClockViewMode.gitMerkleDag);
  }

  LamportDagSnapshot _buildSnapshot() {
    final cap = switch (_mode) {
      ClockViewMode.skewedWallClock =>
        'WALL-CLOCK BUG: Mācron’s drifting clock claims the message arrived BEFORE Tlatoāni sent it!',
      ClockViewMode.lamportLogical =>
        'LAMPORT CLOCK (a → b ⇒ C(a) < C(b)): Receiving T2 bumps Mācron to max(1, 2) + 1 = 3!',
      ClockViewMode.gitMerkleDag =>
        'GIT MERKLE DAG: Merge commit 9f4c hashes BOTH parent commits (a1b2 + e7d0) — cryptographic causality!',
    };
    return LamportDagSnapshot(
      mode: _mode,
      solved: _solved,
      caption: cap,
    );
  }

  @override
  void onTapDown(TapDownEvent event) {
    final nextIdx = (_mode.index + 1) % ClockViewMode.values.length;
    setMode(ClockViewMode.values[nextIdx]);
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    if (size.x <= 0 || size.y <= 0) return;

    final topY = size.y * 0.34;
    final botY = size.y * 0.68;
    final leftX = size.x * 0.14;
    final rightX = size.x * 0.88;

    // Two Agent Lanes: Tlatoāni (top) & Mācron (bottom)
    canvas.drawLine(
      Offset(leftX, topY),
      Offset(rightX, topY),
      Paint()
        ..color = ExplainColors.axolotlPink.withValues(alpha: 0.45)
        ..strokeWidth = 2.5,
    );
    canvas.drawLine(
      Offset(leftX, botY),
      Offset(rightX, botY),
      Paint()
        ..color = ExplainColors.cyanGlow.withValues(alpha: 0.45)
        ..strokeWidth = 2.5,
    );

    _drawText(canvas, 'TLATOĀNI\n(Agent A)', Offset(leftX - 54, topY), ExplainColors.axolotlPink, 11.5);
    _drawText(canvas, 'MĀCRON\n(Agent B)', Offset(leftX - 54, botY), ExplainColors.cyanGlow, 11.5);

    final t1 = Offset(size.x * 0.24, topY);
    final t2 = Offset(size.x * 0.46, topY);
    final t3 = Offset(size.x * 0.72, topY);

    final m1 = Offset(size.x * 0.28, botY);
    final m2 = Offset(size.x * 0.58, botY);
    final mergePos = Offset(size.x * 0.82, (topY + botY) * 0.5);

    // Causal Message Arrow from t2 -> m2!
    final msgColor = _mode == ClockViewMode.skewedWallClock
        ? ExplainColors.stageCoral
        : ExplainColors.stageGold;
    canvas.drawLine(
      t2,
      m2,
      Paint()
        ..color = msgColor
        ..strokeWidth = 3.0
        ..strokeCap = StrokeCap.round,
    );
    _drawText(
      canvas,
      _mode == ClockViewMode.skewedWallClock
          ? 'TIME TRAVEL BUG?! (10:00:05 → 09:59:59)'
          : _mode == ClockViewMode.lamportLogical
              ? 'msg carries C=2  →  max(1,2)+1 = 3'
              : 'parent link a1b2 → e7d0',
      Offset.lerp(t2, m2, 0.5)! + const Offset(10, -14),
      msgColor,
      11,
    );

    // Git Merge Commit Edges when in Git DAG mode!
    if (_mode == ClockViewMode.gitMerkleDag) {
      final mergePaint = Paint()
        ..color = ExplainColors.stageGold
        ..strokeWidth = 3.2;
      canvas.drawLine(t3, mergePos, mergePaint);
      canvas.drawLine(m2, mergePos, mergePaint);
      _drawNode(
        canvas,
        mergePos,
        'MERGE\nsha:9f4c',
        ExplainColors.stageGold,
        radius: 30,
      );
    }

    // Event Nodes with mode-specific labels!
    final labels = switch (_mode) {
      ClockViewMode.skewedWallClock => <String>[
          '10:00:01',
          '10:00:05\nSEND',
          '10:00:09',
          '09:59:55',
          '09:59:59\nRECV!',
        ],
      ClockViewMode.lamportLogical => <String>[
          'C = 1',
          'C = 2\nSEND',
          'C = 3\n(a ∥ b)',
          'C = 1',
          'C = 3\nRECV ✓',
        ],
      ClockViewMode.gitMerkleDag => <String>[
          'sha:00a1\ninit',
          'sha:a1b2\nbranch A',
          'sha:c3d4\nwork A',
          'sha:b9e1\ninit',
          'sha:e7d0\nwork B',
        ],
    };

    _drawNode(canvas, t1, labels[0], ExplainColors.axolotlPink);
    _drawNode(canvas, t2, labels[1], ExplainColors.axolotlPink);
    _drawNode(canvas, t3, labels[2], ExplainColors.axolotlPink);
    _drawNode(canvas, m1, labels[3], ExplainColors.cyanGlow);
    _drawNode(
      canvas,
      m2,
      labels[4],
      _mode == ClockViewMode.skewedWallClock
          ? ExplainColors.stageCoral
          : ExplainColors.cyanGlow,
    );

    _drawText(
      canvas,
      _buildSnapshot().caption,
      Offset(size.x * 0.5, size.y - 22),
      _mode == ClockViewMode.skewedWallClock
          ? ExplainColors.stageCoral
          : ExplainColors.stageGold,
      11.5,
    );
  }

  void _drawNode(
    Canvas canvas,
    Offset center,
    String text,
    Color color, {
    double radius = 26,
  }) {
    canvas.drawCircle(
      center,
      radius + 5,
      Paint()..color = color.withValues(alpha: 0.16),
    );
    canvas.drawCircle(center, radius, Paint()..color = ExplainColors.stageRecess);
    canvas.drawCircle(
      center,
      radius,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.2,
    );
    _drawText(canvas, text, center, ExplainColors.stageInk, 10.2);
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
          height: 1.15,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout();
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
  }
}
