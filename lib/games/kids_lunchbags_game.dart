import 'dart:math' as math;

import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';

import '../theme/explain_theme.dart';

enum KidsLunchStage { separate, allNinePairs, nameTagsCollapsed }

class KidsLunchSnapshot {
  const KidsLunchSnapshot({
    required this.stage,
    required this.pairCount,
    required this.solved,
  });

  final KidsLunchStage stage;
  final int pairCount;
  final bool solved;
}

/// Interactive Flame warm-up before 3D Spreadsheets:
/// 3 Kids (Mācron, Covi, Tlatoāni) × 3 Lunchbags = 9 possible pairs in a bigger 2D space,
/// then flipping on Name Tags collapses all 9 pairs straight to the 3 matching intersections!
class KidsLunchbagsGame extends FlameGame with TapCallbacks {
  KidsLunchbagsGame({
    required this.reducedMotion,
    required this.onPortalTriggered,
  }) {
    stateNotifier = ValueNotifier<KidsLunchSnapshot>(_build());
  }

  bool reducedMotion;
  final VoidCallback onPortalTriggered;

  late final ValueNotifier<KidsLunchSnapshot> stateNotifier;

  static const List<String> kids = <String>['Mācron', 'Covi', 'Tlatoāni'];
  static const List<String> bags = <String>['Bag A', 'Bag B', 'Bag C'];
  static const List<String> bagNames = <String>['Mācron', 'Covi', 'Tlatoāni'];
  static const List<String> snacks = <String>['⚡ Batteries', '🥑 Toast', '🍫 Cacao'];

  KidsLunchStage _stage = KidsLunchStage.separate;
  double _collapseT = 0.0; // 0 = all 9 bright, 1 = collapsed to 3 matches
  double _gridAppearT = 0.0; // 0 = separate lists, 1 = 3x3 cross-product grid
  double _clock = 0.0;

  @override
  Color backgroundColor() => ExplainColors.stageCanvas;

  void setStage(KidsLunchStage stage) {
    _stage = stage;
    if (reducedMotion) {
      _gridAppearT = stage == KidsLunchStage.separate ? 0.0 : 1.0;
      _collapseT = stage == KidsLunchStage.nameTagsCollapsed ? 1.0 : 0.0;
    }
    stateNotifier.value = _build();
  }

  void runTlatoaniDemo() {
    setStage(KidsLunchStage.nameTagsCollapsed);
  }

  KidsLunchSnapshot _build() {
    final count = switch (_stage) {
      KidsLunchStage.separate => 0,
      KidsLunchStage.allNinePairs => 9,
      KidsLunchStage.nameTagsCollapsed => 3,
    };
    return KidsLunchSnapshot(
      stage: _stage,
      pairCount: count,
      solved: _stage == KidsLunchStage.nameTagsCollapsed,
    );
  }

  @override
  void update(double dt) {
    super.update(dt);
    _clock += dt;
    final targetGrid = _stage == KidsLunchStage.separate ? 0.0 : 1.0;
    final targetCollapse =
        _stage == KidsLunchStage.nameTagsCollapsed ? 1.0 : 0.0;
    final a = reducedMotion ? 1.0 : 1.0 - math.exp(-7.5 * dt);
    _gridAppearT += (targetGrid - _gridAppearT) * a;
    _collapseT += (targetCollapse - _collapseT) * a;
  }

  @override
  void onTapDown(TapDownEvent event) {
    if (_stage == KidsLunchStage.nameTagsCollapsed) {
      onPortalTriggered();
    } else if (_stage == KidsLunchStage.separate) {
      setStage(KidsLunchStage.allNinePairs);
    } else {
      setStage(KidsLunchStage.nameTagsCollapsed);
    }
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    if (size.x <= 0 || size.y <= 0) return;

    final cellW = (size.x * 0.19).clamp(96.0, 156.0);
    final cellH = (size.y * 0.19).clamp(54.0, 82.0);
    final gap = 10.0;
    final gridW = 3 * cellW + 2 * gap;
    final gridH = 3 * cellH + 2 * gap;

    final leftX = size.x * 0.5 - gridW * 0.5 + 48;
    final topY = size.y * 0.5 - gridH * 0.5 + 24;

    final showTags = _stage == KidsLunchStage.nameTagsCollapsed;

    // Top headers: 3 Lunchbags
    for (var c = 0; c < 3; c++) {
      final rect = Rect.fromLTWH(
        leftX + c * (cellW + gap),
        topY - cellH * 0.85,
        cellW,
        cellH * 0.68,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(10)),
        Paint()..color = ExplainColors.axolotlPink.withValues(alpha: 0.24),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(10)),
        Paint()
          ..color = ExplainColors.axolotlPink
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
      );
      _paintText(
        canvas,
        showTags ? '🏷️ ${bagNames[c]}' : '🛍️ ${bags[c]} (?)',
        rect.center,
        ExplainColors.stageInk,
        13,
      );
    }

    // Left headers: 3 Kids
    for (var r = 0; r < 3; r++) {
      final rect = Rect.fromLTWH(
        leftX - 118,
        topY + r * (cellH + gap),
        104,
        cellH,
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(10)),
        Paint()..color = ExplainColors.teal.withValues(alpha: 0.35),
      );
      canvas.drawRRect(
        RRect.fromRectAndRadius(rect, const Radius.circular(10)),
        Paint()
          ..color = ExplainColors.cyanGlow
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.6,
      );
      _paintText(canvas, kids[r], rect.center, ExplainColors.stageInk, 13.5);
    }

    // 3 × 3 = 9 Pairing Cells!
    if (_gridAppearT > 0.02) {
      final pulse =
          reducedMotion ? 1.0 : 0.90 + 0.10 * math.sin(_clock * 4.5);

      for (var r = 0; r < 3; r++) {
        for (var c = 0; c < 3; c++) {
          final isMatch = r == c;
          final alpha = isMatch
              ? _gridAppearT
              : _gridAppearT * (1.0 - 0.86 * _collapseT);
          final scale = isMatch ? 1.0 : (1.0 - 0.18 * _collapseT);

          final baseRect = Rect.fromLTWH(
            leftX + c * (cellW + gap),
            topY + r * (cellH + gap),
            cellW,
            cellH,
          );
          final rect = Rect.fromCenter(
            center: baseRect.center,
            width: baseRect.width * scale,
            height: baseRect.height * scale,
          );

          final fill = (isMatch && _collapseT > 0.4)
              ? ExplainColors.stageGold.withValues(alpha: 0.32 * alpha * pulse)
              : ExplainColors.stageTeal.withValues(alpha: 0.18 * alpha);
          final border = (isMatch && _collapseT > 0.4)
              ? ExplainColors.stageGold.withValues(alpha: alpha)
              : ExplainColors.stageTeal.withValues(alpha: 0.65 * alpha);

          canvas.drawRRect(
            RRect.fromRectAndRadius(rect, const Radius.circular(10)),
            Paint()..color = fill,
          );
          canvas.drawRRect(
            RRect.fromRectAndRadius(rect, const Radius.circular(10)),
            Paint()
              ..color = border
              ..style = PaintingStyle.stroke
              ..strokeWidth = (isMatch && _collapseT > 0.4) ? 2.6 : 1.2,
          );

          if (alpha > 0.25) {
            final label = (isMatch && _collapseT > 0.5)
                ? '${kids[r]} ✓\n${snacks[c]}'
                : '${kids[r]} + ${bags[c]}';
            _paintText(
              canvas,
              label,
              rect.center,
              (isMatch && _collapseT > 0.5)
                  ? ExplainColors.stageGold
                  : ExplainColors.stageInk.withValues(alpha: alpha),
              12,
            );
          }
        }
      }
    } else {
      _paintText(
        canvas,
        'Tap "Show All 9 Pairs" (or tap right here!) to cross 3 Kids × 3 Lunchbags',
        Offset(leftX + gridW * 0.5, topY + gridH * 0.5),
        ExplainColors.stageMuted,
        13.5,
      );
    }
  }

  void _paintText(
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
          height: 1.2,
        ),
      ),
      textAlign: TextAlign.center,
      textDirection: TextDirection.ltr,
    )..layout(maxWidth: 260);
    tp.paint(canvas, center - Offset(tp.width / 2, tp.height / 2));
  }
}
