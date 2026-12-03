import 'dart:math' as math;

import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';

import '../theme/explain_theme.dart';

enum LinearAlgebraMode {
  preservation,
  matrixWarp,
  matrixChain,
  tensorsLadder,
}

class LinearAlgebraSnapshot {
  const LinearAlgebraSnapshot({
    required this.mode,
    required this.solved,
    required this.stretch,
    required this.bendyWarp,
    required this.triedLinear,
    required this.triedBendy,
    required this.col1,
    required this.col2,
    required this.chainStage,
    required this.flippedOrder,
    required this.tensorRank,
    required this.tensorLayer,
    required this.tensorHead,
    required this.portalLabel,
  });

  final LinearAlgebraMode mode;
  final bool solved;
  final double stretch;
  final bool bendyWarp;
  final bool triedLinear;
  final bool triedBendy;
  final Offset col1;
  final Offset col2;
  final int chainStage; // 0: start, 1: A, 2: B(A), 3: Fused B·A!
  final bool flippedOrder;
  final int tensorRank; // 0..3 (0D, 1D, 2D, 3D/4D)
  final int tensorLayer; // 0..2
  final int tensorHead; // 0..2
  final String portalLabel;
}

/// Interactive Flame canvas powering ALL 4 slides of Act 1 (Linear Algebra Roots):
/// 1. `preservation`: Straight lines stay straight & zero stays pinned vs. Bendy Warp.
/// 2. `matrixWarp`: Drag East & North basis arrows to build a 2×2 matrix machine.
/// 3. `matrixChain`: Run Machine A, then Machine B, then fuse into ONE combined matrix `B·A`.
/// 4. `tensorsLadder`: Climb 0D Dot -> 1D Arrow -> 2D Matrix -> 3D/4D Orbitable Tensor Cube.
class LinearAlgebraGame extends FlameGame with DragCallbacks, TapCallbacks {
  LinearAlgebraGame({
    required this.mode,
    required this.reducedMotion,
    required this.onPortalTriggered,
  }) {
    stateNotifier = ValueNotifier<LinearAlgebraSnapshot>(_buildSnapshot());
  }

  final LinearAlgebraMode mode;
  bool reducedMotion;
  final VoidCallback onPortalTriggered;

  late final ValueNotifier<LinearAlgebraSnapshot> stateNotifier;

  // Mode 1: Linear Preservation
  double _stretch = 1.0;
  bool _bendyWarp = false;
  bool _triedLinear = false;
  bool _triedBendy = false;

  // Mode 2: Matrix Grid Warp (columns of 2x2 matrix)
  Offset _col1 = const Offset(1.0, 0.0);
  Offset _col2 = const Offset(0.0, 1.0);
  String? _dragCol; // 'col1' or 'col2'

  // Mode 3: Matrix Chain (A = rotate 90°, B = stretch X*1.55, Y*0.85)
  int _chainStage = 0; // 0=identity, 1=A, 2=B after A, 3=fused B*A!
  bool _flippedOrder = false;
  Offset _curC1 = const Offset(1, 0);
  Offset _curC2 = const Offset(0, 1);
  Offset _targetC1 = const Offset(1, 0);
  Offset _targetC2 = const Offset(0, 1);

  // Mode 4: Tensors Ladder
  int _tensorRank = 0; // 0=Scalar, 1=Vector, 2=Matrix, 3=Tensor
  final Set<int> _visitedRanks = <int>{0};
  int _tensorLayer = 0;
  int _tensorHead = 0;
  double _yaw = -0.58;
  double _pitch = 0.44;
  double _targetYaw = -0.58;
  double _targetPitch = 0.44;

  bool _solved = false;
  double _clock = 0;

  @override
  Color backgroundColor() => ExplainColors.stageCanvas;

  // --- Controls ---

  void setStretch(double value) {
    _bendyWarp = false;
    _stretch = value.clamp(0.4, 2.0);
    if ((_stretch - 1.0).abs() > 0.18) {
      _triedLinear = true;
    }
    _checkSolved();
    _emit();
  }

  void toggleBendyWarp() {
    _bendyWarp = !_bendyWarp;
    if (_bendyWarp) {
      _triedBendy = true;
    } else {
      _triedLinear = true;
    }
    _checkSolved();
    _emit();
  }

  void applyMatrixPreset(Offset c1, Offset c2) {
    _col1 = c1;
    _col2 = c2;
    _checkSolved();
    _emit();
  }

  void setChainStage(int stage) {
    _chainStage = stage.clamp(0, 3);
    if (_chainStage == 3) {
      // Snap back to identity briefly so the user sees ONE single leap!
      if (!reducedMotion) {
        _curC1 = const Offset(1, 0);
        _curC2 = const Offset(0, 1);
      }
    }
    _updateChainTargets();
    _checkSolved();
    _emit();
  }

  void toggleFlippedOrder() {
    _flippedOrder = !_flippedOrder;
    _updateChainTargets();
    _emit();
  }

  void _updateChainTargets() {
    // Machine A: Rotate 90° CCW => [0, 1] and [-1, 0]
    // Machine B: Stretch X*1.6, Y*0.85 => [1.6, 0] and [0, 0.85]
    if (!_flippedOrder) {
      switch (_chainStage) {
        case 0:
          _targetC1 = const Offset(1, 0);
          _targetC2 = const Offset(0, 1);
        case 1: // After A (Rotate 90°)
          _targetC1 = const Offset(0, 1);
          _targetC2 = const Offset(-1, 0);
        case 2: // After B(A): stretch X*1.6, Y*0.85 of rotated vectors
        case 3: // Fused B*A in ONE jump!
          _targetC1 = const Offset(0, 0.85);
          _targetC2 = const Offset(-1.6, 0);
      }
    } else {
      // Flipped order: B first, then A! (Stretch then Rotate => DIFFERENT!)
      switch (_chainStage) {
        case 0:
          _targetC1 = const Offset(1, 0);
          _targetC2 = const Offset(0, 1);
        case 1: // After B (Stretch)
          _targetC1 = const Offset(1.6, 0);
          _targetC2 = const Offset(0, 0.85);
        case 2:
        case 3: // After A(B)
          _targetC1 = const Offset(0, 1.6);
          _targetC2 = const Offset(-0.85, 0);
      }
    }
  }

  void setTensorRank(int rank) {
    _tensorRank = rank.clamp(0, 3);
    _visitedRanks.add(_tensorRank);
    _checkSolved();
    _emit();
  }

  void setTensorSelectors({int? layer, int? head}) {
    if (layer != null) _tensorLayer = layer.clamp(0, 2);
    if (head != null) _tensorHead = head.clamp(0, 2);
    _emit();
  }

  void runTlatoaniDemo() {
    switch (mode) {
      case LinearAlgebraMode.preservation:
        _stretch = 1.65;
        _bendyWarp = false;
        _triedLinear = true;
        _triedBendy = true;
      case LinearAlgebraMode.matrixWarp:
        _col1 = const Offset(2.0, 0.0);
        _col2 = const Offset(0.0, 2.0);
      case LinearAlgebraMode.matrixChain:
        _flippedOrder = false;
        _chainStage = 3;
        _curC1 = const Offset(1, 0);
        _curC2 = const Offset(0, 1);
        _updateChainTargets();
        if (reducedMotion) {
          _curC1 = _targetC1;
          _curC2 = _targetC2;
        }
      case LinearAlgebraMode.tensorsLadder:
        _tensorRank = 3;
        _visitedRanks.addAll(const [0, 1, 2, 3]);
    }
    _checkSolved();
    _emit();
  }

  void _checkSolved() {
    switch (mode) {
      case LinearAlgebraMode.preservation:
        if (_triedLinear && _triedBendy) _solved = true;
      case LinearAlgebraMode.matrixWarp:
        if ((_col1 - const Offset(2, 0)).distance <= 0.25 &&
            (_col2 - const Offset(0, 2)).distance <= 0.25) {
          _col1 = const Offset(2, 0);
          _col2 = const Offset(0, 2);
          _solved = true;
        }
      case LinearAlgebraMode.matrixChain:
        if (_chainStage == 3) _solved = true;
      case LinearAlgebraMode.tensorsLadder:
        if (_tensorRank == 3) _solved = true;
    }
  }

  String _portalLabel() => switch (mode) {
        LinearAlgebraMode.preservation => 'Step into Matrices as Machines →',
        LinearAlgebraMode.matrixWarp => 'Chain Two Machines Together →',
        LinearAlgebraMode.matrixChain => 'Climb Up to Tensors →',
        LinearAlgebraMode.tensorsLadder => 'Enter Colorful Vector Arrows →',
      };

  LinearAlgebraSnapshot _buildSnapshot() {
    return LinearAlgebraSnapshot(
      mode: mode,
      solved: _solved,
      stretch: _stretch,
      bendyWarp: _bendyWarp,
      triedLinear: _triedLinear,
      triedBendy: _triedBendy,
      col1: _col1,
      col2: _col2,
      chainStage: _chainStage,
      flippedOrder: _flippedOrder,
      tensorRank: _tensorRank,
      tensorLayer: _tensorLayer,
      tensorHead: _tensorHead,
      portalLabel: _portalLabel(),
    );
  }

  void _emit() {
    stateNotifier.value = _buildSnapshot();
  }

  @override
  void update(double dt) {
    super.update(dt);
    _clock += dt;
    final alpha = reducedMotion ? 1.0 : 1.0 - math.exp(-7.5 * dt);

    if (mode == LinearAlgebraMode.matrixChain) {
      _curC1 = Offset.lerp(_curC1, _targetC1, alpha)!;
      _curC2 = Offset.lerp(_curC2, _targetC2, alpha)!;
    }
    if (mode == LinearAlgebraMode.tensorsLadder) {
      _yaw += (_targetYaw - _yaw) * alpha;
      _pitch += (_targetPitch - _pitch) * alpha;
    }
  }

  // --- Geometry Helpers ---

  Offset _centerPx() => Offset(size.x * 0.5, size.y * 0.52);

  double _unitPx() => (math.min(size.x, size.y) / 6.0).clamp(32.0, 68.0);

  Offset _toScreen(Offset w) {
    final c = _centerPx();
    final u = _unitPx();
    return Offset(c.dx + w.dx * u, c.dy - w.dy * u);
  }

  Offset _toWorld(Offset s) {
    final c = _centerPx();
    final u = _unitPx();
    return Offset((s.dx - c.dx) / u, (c.dy - s.dy) / u);
  }

  // --- Pointer Events ---

  @override
  void onDragStart(DragStartEvent event) {
    super.onDragStart(event);
    if (mode == LinearAlgebraMode.matrixWarp) {
      final p = Offset(event.localPosition.x, event.localPosition.y);
      if ((p - _toScreen(_col1)).distance <= 44) {
        _dragCol = 'col1';
      } else if ((p - _toScreen(_col2)).distance <= 44) {
        _dragCol = 'col2';
      }
    }
  }

  @override
  void onDragUpdate(DragUpdateEvent event) {
    if (mode == LinearAlgebraMode.matrixWarp && _dragCol != null) {
      final w = _toWorld(Offset(event.localEndPosition.x, event.localEndPosition.y));
      final snapped = Offset(
        (w.dx * 4).round() / 4.0,
        (w.dy * 4).round() / 4.0,
      );
      if (_dragCol == 'col1') {
        _col1 = Offset(snapped.dx.clamp(-2.5, 2.5), snapped.dy.clamp(-2.5, 2.5));
      } else {
        _col2 = Offset(snapped.dx.clamp(-2.5, 2.5), snapped.dy.clamp(-2.5, 2.5));
      }
      _checkSolved();
      _emit();
    } else if (mode == LinearAlgebraMode.tensorsLadder) {
      _targetYaw += event.localDelta.x * 0.008;
      _targetPitch = (_targetPitch + event.localDelta.y * 0.007).clamp(0.18, 1.15);
    }
  }

  @override
  void onDragEnd(DragEndEvent event) {
    super.onDragEnd(event);
    _dragCol = null;
  }

  // --- Render ---

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    if (size.x <= 0 || size.y <= 0) return;

    switch (mode) {
      case LinearAlgebraMode.preservation:
        _renderPreservation(canvas);
      case LinearAlgebraMode.matrixWarp:
        _renderMatrixGrid(canvas, _col1, _col2, showTargetStencil: true);
      case LinearAlgebraMode.matrixChain:
        _renderMatrixGrid(canvas, _curC1, _curC2, showTargetStencil: false);
        _renderChainBadge(canvas);
      case LinearAlgebraMode.tensorsLadder:
        _renderTensorLadder(canvas);
    }
  }

  void _renderPreservation(Canvas canvas) {
    final bgGrid = Paint()
      ..color = ExplainColors.stageGrid.withValues(alpha: 0.45)
      ..strokeWidth = 1.0;

    // Reference faint static grid
    for (var i = -5; i <= 5; i++) {
      canvas.drawLine(
        _toScreen(Offset(i.toDouble(), -4)),
        _toScreen(Offset(i.toDouble(), 4)),
        bgGrid,
      );
      canvas.drawLine(
        _toScreen(Offset(-5, i.toDouble())),
        _toScreen(Offset(5, i.toDouble())),
        bgGrid,
      );
    }

    // Transform function: Linear (stretch + slight spin) vs Bendy Warp!
    final angle = (_stretch - 1.0) * 0.45;
    Offset mapPt(double x, double y) {
      if (!_bendyWarp) {
        final rx = x * math.cos(angle) - y * math.sin(angle);
        final ry = x * math.sin(angle) + y * math.cos(angle);
        return Offset(rx * _stretch, ry * (0.7 + 0.3 * _stretch));
      } else {
        // Non-linear jelly warp: curves lines AND unpins origin!
        final w = reducedMotion ? 0.55 : 0.45 + 0.15 * math.sin(_clock * 3.0);
        return Offset(
          x + 0.35 + math.sin(y * 1.1) * w,
          y + 0.25 + math.cos(x * 0.9) * w,
        );
      }
    }

    final activePaint = Paint()
      ..color = _bendyWarp ? ExplainColors.stageCoral : ExplainColors.cyanGlow
      ..strokeWidth = 2.0
      ..style = PaintingStyle.stroke;

    // Sample curves so Bendy Warp visibly curves while Linear stays ruler-straight!
    for (var i = -3; i <= 3; i++) {
      final hPath = Path();
      final vPath = Path();
      for (var s = 0; s <= 24; s++) {
        final t = -3.0 + s * 6.0 / 24.0;
        final hp = _toScreen(mapPt(t, i.toDouble()));
        final vp = _toScreen(mapPt(i.toDouble(), t));
        if (s == 0) {
          hPath.moveTo(hp.dx, hp.dy);
          vPath.moveTo(vp.dx, vp.dy);
        } else {
          hPath.lineTo(hp.dx, hp.dy);
          vPath.lineTo(vp.dx, vp.dy);
        }
      }
      canvas.drawPath(hPath, activePaint);
      canvas.drawPath(vPath, activePaint);
    }

    // Highlight 5 equally-spaced dots along y = x to prove spacing stays uniform!
    for (var k = -2; k <= 2; k++) {
      final pt = _toScreen(mapPt(k.toDouble(), k.toDouble()));
      canvas.drawCircle(
        pt,
        k == 0 ? 7.5 : 5.0,
        Paint()
          ..color = k == 0
              ? (_bendyWarp ? ExplainColors.stageCoral : ExplainColors.stageGold)
              : ExplainColors.axolotlPink,
      );
    }

    // Pinned zero cross at true (0,0)
    final zeroPx = _toScreen(Offset.zero);
    canvas.drawCircle(
      zeroPx,
      12,
      Paint()
        ..color = ExplainColors.stageGold
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );
    _drawLabel(
      canvas,
      _bendyWarp ? 'ZERO MOVED! (NOT LINEAR)' : 'ZERO PINNED AT (0, 0)',
      zeroPx + const Offset(0, 24),
      _bendyWarp ? ExplainColors.stageCoral : ExplainColors.stageGold,
    );
  }

  void _renderMatrixGrid(
    Canvas canvas,
    Offset c1,
    Offset c2, {
    required bool showTargetStencil,
  }) {
    final faint = Paint()
      ..color = ExplainColors.stageGrid.withValues(alpha: 0.42)
      ..strokeWidth = 1.0;

    for (var i = -5; i <= 5; i++) {
      canvas.drawLine(
        _toScreen(Offset(i.toDouble(), -4)),
        _toScreen(Offset(i.toDouble(), 4)),
        faint,
      );
      canvas.drawLine(
        _toScreen(Offset(-5, i.toDouble())),
        _toScreen(Offset(5, i.toDouble())),
        faint,
      );
    }

    // Transformed grid under matrix [c1, c2]
    final gridPaint = Paint()
      ..color = ExplainColors.stageTeal.withValues(alpha: 0.45)
      ..strokeWidth = 1.5;
    for (var i = -3; i <= 3; i++) {
      canvas.drawLine(
        _toScreen(c1 * i.toDouble() - c2 * 3),
        _toScreen(c1 * i.toDouble() + c2 * 3),
        gridPaint,
      );
      canvas.drawLine(
        _toScreen(c2 * i.toDouble() - c1 * 3),
        _toScreen(c2 * i.toDouble() + c1 * 3),
        gridPaint,
      );
    }

    // Shaded transformed unit square (area = det!)
    final o = _toScreen(Offset.zero);
    final p1 = _toScreen(c1);
    final p2 = _toScreen(c2);
    final p12 = _toScreen(c1 + c2);
    final sqPath = Path()
      ..moveTo(o.dx, o.dy)
      ..lineTo(p1.dx, p1.dy)
      ..lineTo(p12.dx, p12.dy)
      ..lineTo(p2.dx, p2.dy)
      ..close();
    canvas.drawPath(
      sqPath,
      Paint()..color = ExplainColors.cyanGlow.withValues(alpha: 0.16),
    );
    canvas.drawPath(
      sqPath,
      Paint()
        ..color = ExplainColors.stageGold.withValues(alpha: 0.85)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.0,
    );

    // Optional gold target stencil at (2,0) x (0,2)
    if (showTargetStencil) {
      final t1 = _toScreen(const Offset(2, 0));
      final t2 = _toScreen(const Offset(0, 2));
      final t12 = _toScreen(const Offset(2, 2));
      final stencil = Path()
        ..moveTo(o.dx, o.dy)
        ..lineTo(t1.dx, t1.dy)
        ..lineTo(t12.dx, t12.dy)
        ..lineTo(t2.dx, t2.dy)
        ..close();
      canvas.drawPath(
        stencil,
        Paint()
          ..color = ExplainColors.stageGold.withValues(alpha: _solved ? 0.95 : 0.55)
          ..style = PaintingStyle.stroke
          ..strokeWidth = _solved ? 3.0 : 2.0,
      );
      _drawLabel(
        canvas,
        _solved ? 'MATCHED!' : 'GOLD TARGET (2×2)',
        t12 + const Offset(0, -14),
        ExplainColors.stageGold,
      );
    }

    // Basis arrows: Cyan East (col1) & Pink North (col2)
    _drawSimpleArrow(canvas, o, p1, ExplainColors.cyanGlow, 5.0);
    _drawSimpleArrow(canvas, o, p2, ExplainColors.axolotlPink, 5.0);

    if (showTargetStencil) {
      _drawHandle(canvas, p1, ExplainColors.cyanGlow, 'EAST');
      _drawHandle(canvas, p2, ExplainColors.axolotlPink, 'NORTH');
    }
  }

  void _renderChainBadge(Canvas canvas) {
    final label = switch (_chainStage) {
      0 => 'START GRID  (Identity)',
      1 => _flippedOrder
          ? 'STEP 1: STRETCH ONLY  (B)'
          : 'STEP 1: ROTATE 90°  (A)',
      2 => _flippedOrder
          ? 'STEP 2: THEN ROTATE  A(B(x))'
          : 'STEP 2: THEN STRETCH  B(A(x))',
      _ => _flippedOrder
          ? 'ONE COMBINED MATRIX  (A · B)!'
          : 'ONE COMBINED MATRIX  (B · A) — EXACT SAME RESULT!',
    };
    _drawLabel(
      canvas,
      label,
      Offset(size.x * 0.5, size.y - 24),
      _chainStage == 3 ? ExplainColors.stageGold : ExplainColors.stageInk,
    );
  }

  void _renderTensorLadder(Canvas canvas) {
    final cx = size.x * 0.5;
    final cy = size.y * 0.54;
    final unit = (math.min(size.x, size.y) / 6.2).clamp(28.0, 56.0);

    Offset proj(double x, double y, double z) {
      final cyaw = math.cos(_yaw);
      final syaw = math.sin(_yaw);
      final x1 = x * cyaw - y * syaw;
      final y1 = x * syaw + y * cyaw;
      final cp = math.cos(_pitch);
      final sp = math.sin(_pitch);
      final y2 = y1 * cp - z * sp;
      final z2 = y1 * sp + z * cp;
      const f = 11.0;
      final s = f / (f - y2);
      return Offset(cx + x1 * s * unit, cy - z2 * s * unit);
    }

    if (_tensorRank == 0) {
      final p = Offset(cx, cy);
      canvas.drawCircle(
        p,
        28,
        Paint()..color = ExplainColors.cyanGlow.withValues(alpha: 0.22),
      );
      canvas.drawCircle(p, 14, Paint()..color = ExplainColors.cyanGlow);
      _drawLabel(canvas, '0D SCALAR · Just 1 number (e.g. 4.2)', Offset(cx, cy + 46), ExplainColors.stageInk);
    } else if (_tensorRank == 1) {
      for (var i = 0; i < 4; i++) {
        final p = Offset(cx + (i - 1.5) * 64, cy);
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: p, width: 52, height: 52),
            const Radius.circular(10),
          ),
          Paint()..color = ExplainColors.teal.withValues(alpha: 0.45),
        );
        canvas.drawRRect(
          RRect.fromRectAndRadius(
            Rect.fromCenter(center: p, width: 52, height: 52),
            const Radius.circular(10),
          ),
          Paint()
            ..color = ExplainColors.cyanGlow
            ..style = PaintingStyle.stroke
            ..strokeWidth = 2.0,
        );
        _drawLabel(canvas, '${(i + 1) * 2}', p, ExplainColors.stageInk);
      }
      _drawLabel(canvas, '1D VECTOR · A row of numbers [2, 4, 6, 8]', Offset(cx, cy + 54), ExplainColors.stageInk);
    } else if (_tensorRank == 2) {
      for (var r = 0; r < 3; r++) {
        for (var c = 0; c < 3; c++) {
          final p = Offset(cx + (c - 1) * 56, cy + (r - 1) * 56);
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(center: p, width: 48, height: 48),
              const Radius.circular(8),
            ),
            Paint()..color = ExplainColors.teal.withValues(alpha: 0.38),
          );
          canvas.drawRRect(
            RRect.fromRectAndRadius(
              Rect.fromCenter(center: p, width: 48, height: 48),
              const Radius.circular(8),
            ),
            Paint()
              ..color = ExplainColors.axolotlPink
              ..style = PaintingStyle.stroke
              ..strokeWidth = 1.6,
          );
          _drawLabel(canvas, '${r + 1},${c + 1}', p, ExplainColors.stageInk);
        }
      }
      _drawLabel(canvas, '2D MATRIX · A grid of rows × columns', Offset(cx, cy + 106), ExplainColors.stageInk);
    } else {
      // 3D/4D Orbitable Tensor Stack of glowing matrices!
      for (var layer = 0; layer < 3; layer++) {
        final isActiveLayer = layer == _tensorLayer;
        final z = (layer - 1) * 1.05;
        for (var r = 0; r < 3; r++) {
          for (var c = 0; c < 3; c++) {
            final x0 = (c - 1.5) * 0.9;
            final y0 = (r - 1.5) * 0.9;
            final corners = <Offset>[
              proj(x0, y0, z),
              proj(x0 + 0.82, y0, z),
              proj(x0 + 0.82, y0 + 0.82, z),
              proj(x0, y0 + 0.82, z),
            ];
            final path = Path()
              ..moveTo(corners[0].dx, corners[0].dy)
              ..lineTo(corners[1].dx, corners[1].dy)
              ..lineTo(corners[2].dx, corners[2].dy)
              ..lineTo(corners[3].dx, corners[3].dy)
              ..close();
            final highlightColor = _tensorHead == 0
                ? ExplainColors.cyanGlow
                : _tensorHead == 1
                    ? ExplainColors.axolotlPink
                    : ExplainColors.stageGold;
            canvas.drawPath(
              path,
              Paint()
                ..color = isActiveLayer
                    ? highlightColor.withValues(alpha: 0.34)
                    : ExplainColors.stageGrid.withValues(alpha: 0.22),
            );
            canvas.drawPath(
              path,
              Paint()
                ..color = isActiveLayer
                    ? highlightColor
                    : ExplainColors.stageTeal.withValues(alpha: 0.35)
                ..style = PaintingStyle.stroke
                ..strokeWidth = isActiveLayer ? 2.0 : 1.0,
            );
          }
        }
      }
      _drawLabel(
        canvas,
        'TENSOR · Matrix Stack [Layer ${_tensorLayer + 1}, Head ${_tensorHead + 1}] — Drag to orbit!',
        Offset(cx, size.y - 24),
        ExplainColors.stageGold,
      );
    }
  }

  void _drawSimpleArrow(
    Canvas canvas,
    Offset tail,
    Offset tip,
    Color color,
    double width,
  ) {
    final d = tip - tail;
    final len = d.distance;
    if (len < 4) return;
    final dir = d / len;
    const headLen = 16.0;
    final shaftEnd = tail + dir * math.max(0.0, len - headLen * 0.65);
    canvas.drawLine(
      tail,
      shaftEnd,
      Paint()
        ..color = color
        ..strokeWidth = width
        ..strokeCap = StrokeCap.round,
    );
    final angle = math.atan2(d.dy, d.dx);
    canvas.save();
    canvas.translate(tip.dx, tip.dy);
    canvas.rotate(angle);
    final p = Path()
      ..moveTo(0, 0)
      ..lineTo(-headLen, -8)
      ..lineTo(-headLen * 0.72, 0)
      ..lineTo(-headLen, 8)
      ..close();
    canvas.drawPath(p, Paint()..color = color);
    canvas.restore();
  }

  void _drawHandle(Canvas canvas, Offset pos, Color color, String tag) {
    canvas.drawCircle(pos, 15, Paint()..color = color.withValues(alpha: 0.24));
    canvas.drawCircle(pos, 7, Paint()..color = ExplainColors.stageCanvas);
    canvas.drawCircle(
      pos,
      7,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );
    _drawLabel(canvas, tag, pos + const Offset(0, -20), color);
  }

  void _drawLabel(Canvas canvas, String text, Offset center, Color color) {
    final tp = TextPainter(
      text: TextSpan(
        text: text,
        style: TextStyle(
          color: color,
          fontSize: 12,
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
