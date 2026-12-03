import 'dart:math' as math;
import 'dart:typed_data';
import 'dart:ui';

import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';

import '../theme/explain_theme.dart';

enum VectorStageMode { scaleIntro, tipToTail, basisSpan }

enum ArrowLineStyle { solid, dashed, dotted }

enum ArrowHeadStyle { sharpCodex, doubleChevron }

/// Synchronized state read by the Flutter overlay (chip list, knobs, portal banner).
class VectorStageSnapshot {
  const VectorStageSnapshot({
    required this.mode,
    required this.solved,
    required this.scalarC,
    required this.arrow1,
    required this.arrow2Tail,
    required this.arrow2Vec,
    required this.chained,
    required this.knobA,
    required this.knobB,
    required this.collapsedBasis,
    required this.portalLabel,
  });

  final VectorStageMode mode;
  final bool solved;
  final double scalarC;
  final Offset arrow1;
  final Offset arrow2Tail;
  final Offset arrow2Vec;
  final bool chained;
  final double knobA;
  final double knobB;
  final bool collapsedBasis;
  final String portalLabel;
}

/// Interactive Flame canvas powering all three Pretty Vector Arrow slides:
/// 1. `scaleIntro`: Stretch `c · [2, 1]` to hit Mācron's cacao pod at `(4, 2)`.
/// 2. `tipToTail`: Drag `arrow₂`'s tail onto `arrow₁`'s tip to reach `(5, 3)`.
/// 3. `basisSpan`: Tune knobs `(a, b)` over a live skewed span lattice to reach `(1, 3)`
///    (plus an optional collinear Collapse Test!).
class VectorArrowsGame extends FlameGame with DragCallbacks, TapCallbacks {
  VectorArrowsGame({
    required this.mode,
    required this.reducedMotion,
    required this.onPortalTriggered,
  }) {
    stateNotifier = ValueNotifier<VectorStageSnapshot>(_buildSnapshot());
  }

  final VectorStageMode mode;
  bool reducedMotion;
  final VoidCallback onPortalTriggered;

  late final ValueNotifier<VectorStageSnapshot> stateNotifier;

  // Logical state
  double _scalarC = 1.0;
  final Offset _baseScaleVec = const Offset(2, 1);
  final Offset _arrow1 = const Offset(3, 1);
  Offset _arrow2Tail = const Offset(0, 0);
  Offset _arrow2Vec = const Offset(2, 2);
  bool _chained = false;

  double _knobA = 0.5;
  double _knobB = -0.5;
  bool _collapsedBasis = false;

  bool _solved = false;
  double _clock = 0;
  bool _demoRunning = false;
  double _demoProgress = 0;

  // Drag tracking
  String? _activeDrag; // 'scaleTip', 'arrow2Tail', 'arrow2Tip', 'basisResult'

  // Pre-allocated scratch paints/paths for zero-alloc render loop
  final Path _scratchPath = Path();
  final Path _headPath = Path();
  final Float32List _dotBuffer = Float32List(128);
  final Paint _gridPaint = Paint()
    ..color = ExplainColors.stageGrid
    ..strokeWidth = 1.0;
  final Paint _axisPaint = Paint()
    ..color = ExplainColors.stageTeal.withValues(alpha: 0.55)
    ..strokeWidth = 1.6;
  final Paint _latticePaint = Paint()
    ..color = ExplainColors.stageTeal.withValues(alpha: 0.20)
    ..strokeWidth = 1.0;

  @override
  Color backgroundColor() => ExplainColors.stageCanvas;

  // World-to-screen mapping centered cleanly in the stage
  Offset _originPx() {
    return switch (mode) {
      VectorStageMode.scaleIntro => Offset(size.x * 0.24, size.y * 0.72),
      VectorStageMode.tipToTail => Offset(size.x * 0.18, size.y * 0.76),
      VectorStageMode.basisSpan => Offset(size.x * 0.46, size.y * 0.62),
    };
  }

  double _unitPx() {
    final minDim = math.min(size.x, size.y);
    return switch (mode) {
      VectorStageMode.scaleIntro => (minDim / 5.4).clamp(38.0, 74.0),
      VectorStageMode.tipToTail => (minDim / 6.2).clamp(34.0, 68.0),
      VectorStageMode.basisSpan => (minDim / 7.2).clamp(30.0, 58.0),
    };
  }

  Offset _toScreen(Offset world) {
    final o = _originPx();
    final u = _unitPx();
    return Offset(o.dx + world.dx * u, o.dy - world.dy * u);
  }

  Offset _toWorld(Offset screen) {
    final o = _originPx();
    final u = _unitPx();
    return Offset((screen.dx - o.dx) / u, (o.dy - screen.dy) / u);
  }

  Offset get _basisU => const Offset(2, 1);
  Offset get _basisV =>
      _collapsedBasis ? const Offset(-1.0, -0.5) : const Offset(-1, 2);

  Offset get _targetWorld => switch (mode) {
        VectorStageMode.scaleIntro => const Offset(4, 2),
        VectorStageMode.tipToTail => const Offset(5, 3),
        VectorStageMode.basisSpan => const Offset(1, 3),
      };

  // --- External controls (WCAG 2.5.7 tap/stepper equivalents & "Watch Tlatoāni try") ---

  void setScalarC(double value) {
    _demoRunning = false;
    _scalarC = value.clamp(-1.0, 2.6);
    _checkSolved();
    _emitSnapshot();
  }

  void chainTipToTail() {
    _demoRunning = false;
    _arrow2Tail = _arrow1;
    _arrow2Vec = const Offset(2, 2);
    _chained = true;
    _checkSolved();
    _emitSnapshot();
  }

  void resetStage() {
    _demoRunning = false;
    _solved = false;
    _scalarC = 1.0;
    _arrow2Tail = Offset.zero;
    _arrow2Vec = const Offset(2, 2);
    _chained = false;
    _knobA = 0.5;
    _knobB = -0.5;
    _collapsedBasis = false;
    _emitSnapshot();
  }

  void setKnobs({double? a, double? b}) {
    _demoRunning = false;
    if (a != null) _knobA = a.clamp(-2.0, 2.0);
    if (b != null) _knobB = b.clamp(-2.0, 2.0);
    _checkSolved();
    _emitSnapshot();
  }

  void toggleCollapseBasis() {
    _collapsedBasis = !_collapsedBasis;
    _checkSolved();
    _emitSnapshot();
  }

  /// "Watch Tlatoāni try" accessible live demonstration.
  void runTlatoaniDemo() {
    _collapsedBasis = false;
    if (reducedMotion) {
      switch (mode) {
        case VectorStageMode.scaleIntro:
          _scalarC = 2.0;
        case VectorStageMode.tipToTail:
          _arrow2Tail = _arrow1;
          _arrow2Vec = const Offset(2, 2);
          _chained = true;
        case VectorStageMode.basisSpan:
          _knobA = 1.0;
          _knobB = 1.0;
      }
      _checkSolved();
      _emitSnapshot();
      return;
    }
    _demoRunning = true;
    _demoProgress = 0;
  }

  void _checkSolved() {
    switch (mode) {
      case VectorStageMode.scaleIntro:
        if ((_scalarC - 2.0).abs() <= 0.12) {
          _scalarC = 2.0;
          _solved = true;
        }
      case VectorStageMode.tipToTail:
        final tailDist = (_arrow2Tail - _arrow1).distance;
        final tipWorld = _arrow2Tail + _arrow2Vec;
        final targetDist = (tipWorld - _targetWorld).distance;
        if (tailDist <= 0.32) {
          _arrow2Tail = _arrow1;
          _chained = true;
        } else {
          _chained = false;
        }
        if (_chained && targetDist <= 0.30) {
          _arrow2Vec = const Offset(2, 2);
          _solved = true;
        }
      case VectorStageMode.basisSpan:
        if (!_collapsedBasis) {
          final sum = _basisU * _knobA + _basisV * _knobB;
          if ((sum - _targetWorld).distance <= 0.24) {
            _knobA = 1.0;
            _knobB = 1.0;
            _solved = true;
          }
        }
    }
  }

  String _portalLabel() => switch (mode) {
        VectorStageMode.scaleIntro => 'Ride [4, 2] into Vector Addition →',
        VectorStageMode.tipToTail => 'Carry [5, 3] into Linear Span →',
        VectorStageMode.basisSpan => 'Enter 3D SQL Planes →',
      };

  VectorStageSnapshot _buildSnapshot() {
    return VectorStageSnapshot(
      mode: mode,
      solved: _solved,
      scalarC: _scalarC,
      arrow1: _arrow1,
      arrow2Tail: _arrow2Tail,
      arrow2Vec: _arrow2Vec,
      chained: _chained,
      knobA: _knobA,
      knobB: _knobB,
      collapsedBasis: _collapsedBasis,
      portalLabel: _portalLabel(),
    );
  }

  void _emitSnapshot() {
    stateNotifier.value = _buildSnapshot();
  }

  @override
  void update(double dt) {
    super.update(dt);
    _clock += dt;

    if (_demoRunning) {
      _demoProgress = (_demoProgress + dt * 0.72).clamp(0.0, 1.0);
      final t = 1 - math.pow(1 - _demoProgress, 3).toDouble();
      switch (mode) {
        case VectorStageMode.scaleIntro:
          _scalarC = lerpDouble(1.0, 2.0, t)!;
        case VectorStageMode.tipToTail:
          _arrow2Tail = Offset.lerp(Offset.zero, _arrow1, t)!;
          _arrow2Vec = const Offset(2, 2);
          _chained = t > 0.92;
        case VectorStageMode.basisSpan:
          _knobA = lerpDouble(0.5, 1.0, t)!;
          _knobB = lerpDouble(-0.5, 1.0, t)!;
      }
      if (_demoProgress >= 1.0) {
        _demoRunning = false;
        _checkSolved();
      }
      _emitSnapshot();
    }
  }

  // --- Pointer Interactions ---

  @override
  void onTapDown(TapDownEvent event) {
    final pos = Offset(event.localPosition.x, event.localPosition.y);
    final targetPx = _toScreen(_targetWorld);
    if (_solved && (pos - targetPx).distance <= 48) {
      onPortalTriggered();
      return;
    }

    // Single-tap assist for Scale intro (click along the ray)
    if (mode == VectorStageMode.scaleIntro) {
      final w = _toWorld(pos);
      final proj = (w.dx * _baseScaleVec.dx + w.dy * _baseScaleVec.dy) /
          (_baseScaleVec.dx * _baseScaleVec.dx +
              _baseScaleVec.dy * _baseScaleVec.dy);
      setScalarC((proj * 4).round() / 4.0);
    }
  }

  @override
  void onDragStart(DragStartEvent event) {
    super.onDragStart(event);
    _demoRunning = false;
    final pos = Offset(event.localPosition.x, event.localPosition.y);

    switch (mode) {
      case VectorStageMode.scaleIntro:
        final tipPx = _toScreen(_baseScaleVec * _scalarC);
        if ((pos - tipPx).distance <= 44) {
          _activeDrag = 'scaleTip';
        }
      case VectorStageMode.tipToTail:
        final tailPx = _toScreen(_arrow2Tail);
        final tipPx = _toScreen(_arrow2Tail + _arrow2Vec);
        if ((pos - tailPx).distance <= 44) {
          _activeDrag = 'arrow2Tail';
        } else if ((pos - tipPx).distance <= 44) {
          _activeDrag = 'arrow2Tip';
        }
      case VectorStageMode.basisSpan:
        final resPx = _toScreen(_basisU * _knobA + _basisV * _knobB);
        if ((pos - resPx).distance <= 46) {
          _activeDrag = 'basisResult';
        }
    }
  }

  @override
  void onDragUpdate(DragUpdateEvent event) {
    if (_activeDrag == null) return;
    final pos = Offset(event.localEndPosition.x, event.localEndPosition.y);
    final w = _toWorld(pos);

    switch (_activeDrag) {
      case 'scaleTip':
        final denom = _baseScaleVec.dx * _baseScaleVec.dx +
            _baseScaleVec.dy * _baseScaleVec.dy;
        final proj = (w.dx * _baseScaleVec.dx + w.dy * _baseScaleVec.dy) / denom;
        _scalarC = proj.clamp(-1.0, 2.5);
      case 'arrow2Tail':
        _arrow2Tail = Offset(w.dx.clamp(-1.0, 5.0), w.dy.clamp(-1.0, 4.0));
        if ((_arrow2Tail - _arrow1).distance <= 0.35) {
          _arrow2Tail = _arrow1;
          _chained = true;
        } else {
          _chained = false;
        }
      case 'arrow2Tip':
        final raw = w - _arrow2Tail;
        _arrow2Vec = Offset(raw.dx.clamp(-2.0, 4.0), raw.dy.clamp(-2.0, 4.0));
      case 'basisResult':
        if (!_collapsedBasis) {
          // Solve [2 -1; 1 2] [a; b] = [w.dx; w.dy] => det = 5
          final a = (2 * w.dx + w.dy) / 5.0;
          final b = (-w.dx + 2 * w.dy) / 5.0;
          _knobA = a.clamp(-2.0, 2.0);
          _knobB = b.clamp(-2.0, 2.0);
        }
    }
    _checkSolved();
    _emitSnapshot();
  }

  @override
  void onDragEnd(DragEndEvent event) {
    super.onDragEnd(event);
    _activeDrag = null;
  }

  // --- Rendering ---

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    if (size.x <= 0 || size.y <= 0) return;

    _drawCoordinateGrid(canvas);

    switch (mode) {
      case VectorStageMode.scaleIntro:
        _renderScaleIntro(canvas);
      case VectorStageMode.tipToTail:
        _renderTipToTail(canvas);
      case VectorStageMode.basisSpan:
        _renderBasisSpan(canvas);
    }

    _drawTargetAndPortal(canvas);
  }

  void _drawCoordinateGrid(Canvas canvas) {
    final o = _originPx();
    final u = _unitPx();

    for (var gx = -8; gx <= 12; gx++) {
      final x = o.dx + gx * u;
      if (x < 0 || x > size.x) continue;
      canvas.drawLine(
        Offset(x, 0),
        Offset(x, size.y),
        gx == 0 ? _axisPaint : _gridPaint,
      );
    }
    for (var gy = -6; gy <= 8; gy++) {
      final y = o.dy - gy * u;
      if (y < 0 || y > size.y) continue;
      canvas.drawLine(
        Offset(0, y),
        Offset(size.x, y),
        gy == 0 ? _axisPaint : _gridPaint,
      );
    }

    // Subtle origin dot
    canvas.drawCircle(o, 4.0, Paint()..color = ExplainColors.stageInk);
  }

  void _renderScaleIntro(Canvas canvas) {
    // Faint guide ray along (2, 1)
    final rayStart = _toScreen(_baseScaleVec * -1.2);
    final rayEnd = _toScreen(_baseScaleVec * 2.7);
    canvas.drawLine(
      rayStart,
      rayEnd,
      Paint()
        ..color = ExplainColors.stageTeal.withValues(alpha: 0.25)
        ..strokeWidth = 1.5,
    );

    // Ghost tiled unit copies `[2, 1]` along the ray when c > 1.05
    if (_scalarC > 1.05) {
      _drawStyledArrow(
        canvas,
        tail: _toScreen(Offset.zero),
        tip: _toScreen(_baseScaleVec),
        color: ExplainColors.stageMuted.withValues(alpha: 0.45),
        strokeWidth: 3.0,
        lineStyle: ArrowLineStyle.dotted,
        headStyle: ArrowHeadStyle.sharpCodex,
      );
    }

    final tipWorld = _baseScaleVec * _scalarC;
    final tipPx = _toScreen(tipWorld);

    // Primary cyan arrow
    _drawStyledArrow(
      canvas,
      tail: _toScreen(Offset.zero),
      tip: tipPx,
      color: _solved ? ExplainColors.stageGold : ExplainColors.cyanGlow,
      strokeWidth: 5.5,
      lineStyle: ArrowLineStyle.solid,
      headStyle: ArrowHeadStyle.sharpCodex,
    );

    // Interactive handle ring on tip
    _drawHandleRing(canvas, tipPx, ExplainColors.cyanGlow, label: 'DRAG');
  }

  void _renderTipToTail(Canvas canvas) {
    final oPx = _toScreen(Offset.zero);
    final a1TipPx = _toScreen(_arrow1);
    final a2TailPx = _toScreen(_arrow2Tail);
    final a2TipPx = _toScreen(_arrow2Tail + _arrow2Vec);

    // Ghost magnetic snap ring at arrow1's tip until chained
    if (!_chained) {
      final pulse = reducedMotion ? 1.0 : 0.75 + 0.25 * math.sin(_clock * 4.0);
      canvas.drawCircle(
        a1TipPx,
        18,
        Paint()
          ..color = ExplainColors.axolotlPink.withValues(alpha: 0.28 * pulse)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.0,
      );
    }

    // Arrow 1: thick solid cyan
    _drawStyledArrow(
      canvas,
      tail: oPx,
      tip: a1TipPx,
      color: ExplainColors.cyanGlow,
      strokeWidth: 6.0,
      lineStyle: ArrowLineStyle.solid,
      headStyle: ArrowHeadStyle.sharpCodex,
    );

    // Arrow 2: medium dashed axolotl pink
    _drawStyledArrow(
      canvas,
      tail: a2TailPx,
      tip: a2TipPx,
      color: ExplainColors.axolotlPink,
      strokeWidth: 4.5,
      lineStyle: ArrowLineStyle.dashed,
      headStyle: ArrowHeadStyle.sharpCodex,
    );

    // Resultant golden double-chevron arrow once chained!
    if (_chained) {
      _drawStyledArrow(
        canvas,
        tail: oPx,
        tip: a2TipPx,
        color: ExplainColors.stageGold,
        strokeWidth: 5.5,
        lineStyle: ArrowLineStyle.solid,
        headStyle: ArrowHeadStyle.doubleChevron,
      );
    }

    // Draggable tail ring on arrow 2
    _drawHandleRing(
      canvas,
      a2TailPx,
      ExplainColors.axolotlPink,
      label: _chained ? null : 'TAIL',
    );
  }

  void _renderBasisSpan(Canvas canvas) {
    // Draw live skewed span lattice for span{u, v}
    if (!_collapsedBasis) {
      _scratchPath.reset();
      for (var i = -4; i <= 4; i++) {
        final p1 = _toScreen(_basisU * i.toDouble() - _basisV * 4);
        final p2 = _toScreen(_basisU * i.toDouble() + _basisV * 4);
        _scratchPath
          ..moveTo(p1.dx, p1.dy)
          ..lineTo(p2.dx, p2.dy);
        final q1 = _toScreen(_basisV * i.toDouble() - _basisU * 4);
        final q2 = _toScreen(_basisV * i.toDouble() + _basisU * 4);
        _scratchPath
          ..moveTo(q1.dx, q1.dy)
          ..lineTo(q2.dx, q2.dy);
      }
      canvas.drawPath(_scratchPath, _latticePaint);
    } else {
      // Collapsed 1D line highlight
      final c1 = _toScreen(_basisU * -4);
      final c2 = _toScreen(_basisU * 4);
      canvas.drawLine(
        c1,
        c2,
        Paint()
          ..color = ExplainColors.stageCoral.withValues(alpha: 0.7)
          ..strokeWidth = 3.0,
      );
    }

    final oPx = _toScreen(Offset.zero);
    final scaledU = _basisU * _knobA;
    final scaledV = _basisV * _knobB;
    final sum = scaledU + scaledV;

    // Ghost unit basis arrows u and v
    _drawStyledArrow(
      canvas,
      tail: oPx,
      tip: _toScreen(_basisU),
      color: ExplainColors.cyanGlow.withValues(alpha: 0.35),
      strokeWidth: 3.0,
      lineStyle: ArrowLineStyle.dotted,
      headStyle: ArrowHeadStyle.sharpCodex,
    );
    _drawStyledArrow(
      canvas,
      tail: oPx,
      tip: _toScreen(_basisV),
      color: ExplainColors.axolotlPink.withValues(alpha: 0.35),
      strokeWidth: 3.0,
      lineStyle: ArrowLineStyle.dotted,
      headStyle: ArrowHeadStyle.sharpCodex,
    );

    // Active scaled component arrows chained tip-to-tail
    _drawStyledArrow(
      canvas,
      tail: oPx,
      tip: _toScreen(scaledU),
      color: ExplainColors.cyanGlow,
      strokeWidth: 5.0,
      lineStyle: ArrowLineStyle.solid,
      headStyle: ArrowHeadStyle.sharpCodex,
    );
    _drawStyledArrow(
      canvas,
      tail: _toScreen(scaledU),
      tip: _toScreen(sum),
      color: ExplainColors.axolotlPink,
      strokeWidth: 4.5,
      lineStyle: ArrowLineStyle.dashed,
      headStyle: ArrowHeadStyle.sharpCodex,
    );

    // Golden resultant combination arrow `a·u + b·v`
    _drawStyledArrow(
      canvas,
      tail: oPx,
      tip: _toScreen(sum),
      color: ExplainColors.stageGold,
      strokeWidth: 5.5,
      lineStyle: ArrowLineStyle.solid,
      headStyle: ArrowHeadStyle.doubleChevron,
    );

    _drawHandleRing(canvas, _toScreen(sum), ExplainColors.stageGold);
  }

  void _drawTargetAndPortal(Canvas canvas) {
    final targetPx = _toScreen(_targetWorld);
    final pulse = reducedMotion ? 1.0 : 0.85 + 0.15 * math.sin(_clock * 4.2);

    if (_solved) {
      // Concept-as-Portal: glowing golden doorway ring around the solved target!
      canvas.drawCircle(
        targetPx,
        34 * pulse,
        Paint()..color = ExplainColors.stageGold.withValues(alpha: 0.18),
      );
      canvas.drawCircle(
        targetPx,
        24,
        Paint()
          ..color = ExplainColors.stageGold
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.8,
      );
      _drawStar(canvas, targetPx, 12, ExplainColors.stageGold);
    } else {
      // Target star / cacao beacon
      canvas.drawCircle(
        targetPx,
        18 * pulse,
        Paint()
          ..color = ExplainColors.stageGold.withValues(alpha: 0.22)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8,
      );
      _drawStar(canvas, targetPx, 10, ExplainColors.stageGold);
    }
  }

  void _drawStar(Canvas canvas, Offset center, double radius, Color color) {
    _headPath.reset();
    for (var i = 0; i < 10; i++) {
      final r = i.isEven ? radius : radius * 0.45;
      final angle = -math.pi / 2 + i * math.pi / 5;
      final px = center.dx + math.cos(angle) * r;
      final py = center.dy + math.sin(angle) * r;
      if (i == 0) {
        _headPath.moveTo(px, py);
      } else {
        _headPath.lineTo(px, py);
      }
    }
    _headPath.close();
    canvas.drawPath(_headPath, Paint()..color = color);
  }

  void _drawHandleRing(
    Canvas canvas,
    Offset center,
    Color color, {
    String? label,
  }) {
    canvas.drawCircle(
      center,
      14,
      Paint()..color = color.withValues(alpha: 0.22),
    );
    canvas.drawCircle(
      center,
      7.5,
      Paint()
        ..color = ExplainColors.stageCanvas
        ..style = PaintingStyle.fill,
    );
    canvas.drawCircle(
      center,
      7.5,
      Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.5,
    );

    if (label != null) {
      final tp = TextPainter(
        text: TextSpan(
          text: label,
          style: TextStyle(
            color: color,
            fontSize: 10,
            fontWeight: FontWeight.w700,
            letterSpacing: 1.0,
          ),
        ),
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, center + Offset(-tp.width / 2, -26));
    }
  }

  /// Analytical crisp arrow rendering with trimmed shaft endpoints (zero shaft poking
  /// past the arrowhead) and zero per-frame allocations.
  void _drawStyledArrow(
    Canvas canvas, {
    required Offset tail,
    required Offset tip,
    required Color color,
    required double strokeWidth,
    required ArrowLineStyle lineStyle,
    required ArrowHeadStyle headStyle,
  }) {
    final delta = tip - tail;
    final length = delta.distance;
    if (length < 4.0) return;

    final dir = delta / length;
    final headLen = (strokeWidth * 3.0).clamp(11.0, 20.0);
    final headHalfW = headLen * 0.48;
    final shaftLen = math.max(0.0, length - headLen * 0.65);
    final shaftEnd = tail + dir * shaftLen;

    final shaftPaint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;

    if (shaftLen > 2.0) {
      switch (lineStyle) {
        case ArrowLineStyle.solid:
          canvas.drawLine(tail, shaftEnd, shaftPaint);
        case ArrowLineStyle.dashed:
          _scratchPath.reset();
          const dash = 11.0;
          const gap = 7.0;
          final phase = reducedMotion ? 0.0 : (_clock * 22.0) % (dash + gap);
          var d = phase - (dash + gap);
          while (d < shaftLen) {
            final start = math.max(0.0, d);
            final end = math.min(shaftLen, d + dash);
            if (end > start) {
              _scratchPath
                ..moveTo(tail.dx + dir.dx * start, tail.dy + dir.dy * start)
                ..lineTo(tail.dx + dir.dx * end, tail.dy + dir.dy * end);
            }
            d += dash + gap;
          }
          canvas.drawPath(_scratchPath, shaftPaint);
        case ArrowLineStyle.dotted:
          const step = 10.0;
          var count = 0;
          for (var d = 0.0; d < shaftLen && count < 64; d += step) {
            _dotBuffer[count * 2] = tail.dx + dir.dx * d;
            _dotBuffer[count * 2 + 1] = tail.dy + dir.dy * d;
            count++;
          }
          if (count > 0) {
            canvas.drawRawPoints(
              PointMode.points,
              Float32List.sublistView(_dotBuffer, 0, count * 2),
              shaftPaint,
            );
          }
      }
    }

    // Arrowhead
    final angle = math.atan2(delta.dy, delta.dx);
    canvas.save();
    canvas.translate(tip.dx, tip.dy);
    canvas.rotate(angle);

    _headPath
      ..reset()
      ..moveTo(0, 0)
      ..lineTo(-headLen, -headHalfW)
      ..lineTo(-headLen * 0.76, 0)
      ..lineTo(-headLen, headHalfW)
      ..close();

    canvas.drawPath(_headPath, Paint()..color = color);
    canvas.drawPath(
      _headPath,
      Paint()
        ..color = ExplainColors.stageCanvas.withValues(alpha: 0.65)
        ..style = PaintingStyle.stroke
        ..strokeWidth = 1.2,
    );

    if (headStyle == ArrowHeadStyle.doubleChevron) {
      final chevPaint = Paint()
        ..color = color
        ..style = PaintingStyle.stroke
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round
        ..strokeJoin = StrokeJoin.round;
      final chev = Path()
        ..moveTo(-headLen * 1.38, -headHalfW * 0.92)
        ..lineTo(-headLen * 0.88, 0)
        ..lineTo(-headLen * 1.38, headHalfW * 0.92);
      canvas.drawPath(chev, chevPaint);
    }

    canvas.restore();
  }
}
