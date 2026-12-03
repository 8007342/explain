import 'dart:math' as math;

import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';

import '../theme/explain_theme.dart';

class _Vec3 {
  const _Vec3(this.x, this.y, this.z);
  final double x;
  final double y;
  final double z;

  double get length => math.sqrt(x * x + y * y + z * z);

  _Vec3 normalized() {
    final l = length;
    if (l < 1e-6) return const _Vec3(0, 0, 1);
    return _Vec3(x / l, y / l, z / l);
  }

  double dot(_Vec3 o) => x * o.x + y * o.y + z * o.z;

  _Vec3 cross(_Vec3 o) => _Vec3(
        y * o.z - z * o.y,
        z * o.x - x * o.z,
        x * o.y - y * o.x,
      );

  _Vec3 operator +(_Vec3 o) => _Vec3(x + o.x, y + o.y, z + o.z);
  _Vec3 operator -(_Vec3 o) => _Vec3(x - o.x, y - o.y, z - o.z);
  _Vec3 operator *(double s) => _Vec3(x * s, y * s, z * s);

  static _Vec3 slerp(_Vec3 a, _Vec3 b, double t) {
    final d = a.dot(b).clamp(-1.0, 1.0);
    final theta = math.acos(d);
    if (theta < 1e-4) return a;
    final sinT = math.sin(theta);
    final w1 = math.sin((1 - t) * theta) / sinT;
    final w2 = math.sin(t * theta) / sinT;
    return (a * w1 + b * w2).normalized();
  }
}

class SphereConceptNode {
  const SphereConceptNode({
    required this.label,
    required this.vibe,
    required this.physics,
    required this.wordplay,
  });

  final String label;
  final double vibe; // -1 tax work .. 0 cozy .. +1 fun/chaotic
  final double physics; // -1 liquid .. 0 pocket .. +1 heavy >1kg
  final double wordplay; // -1 one syllable .. 0 neutral .. +1 spelled with A

  _Vec3 get _unitVec => _Vec3(vibe, physics, 0.72 + wordplay * 0.65).normalized();
}

class AstrolabeSnapshot {
  const AstrolabeSnapshot({
    required this.vibeIndex,
    required this.physicsIndex,
    required this.wordplayIndex,
    required this.zoom,
    required this.contradictionMode,
    required this.nearestConcept,
    required this.nearestCosine,
    required this.solved,
  });

  final int vibeIndex; // 0: Tax work, 1: Cozy, 2: Fun on weekends
  final int physicsIndex; // 0: Liquid, 1: Fits in pocket, 2: Weighs > 1kg
  final int wordplayIndex; // 0: One syllable, 1: Quirky, 2: Spelled with 'A'
  final double zoom; // 0..1 (horizon-locked so ~1/3 globe stays visible!)
  final bool contradictionMode;
  final String nearestConcept;
  final double nearestCosine;
  final bool solved;
}

/// Interactive 3D Unit Sphere (`r = 1`) + Abstract Concept Dials ("Tlatoāni's Astrolabe").
///
/// Features:
/// - Horizon-Locked Grazing Zoom: even at `zoom = 1.0`, the camera clamps at
///   `d_min = 1.42 R` and pitches smoothly so ~1/3 of the curved sphere horizon
///   remains framed overhead.
/// - Great-circle SLERP query trail leaving `Pebble` toward `Kayak`.
/// - Contradiction Mode showing empty-intersection Hallucination Territory!
class UnitSphereAstrolabeGame extends FlameGame
    with DragCallbacks, TapCallbacks {
  UnitSphereAstrolabeGame({
    required this.reducedMotion,
    required this.onPortalTriggered,
  }) {
    _recomputeTarget(pushTrail: false);
    _currentQuery = _targetQuery;
    stateNotifier = ValueNotifier<AstrolabeSnapshot>(_buildSnapshot());
  }

  bool reducedMotion;
  final VoidCallback onPortalTriggered;

  // Discrete, wildly unrelated feature stops — just like opaque AI weight features!
  static const List<String> dial1Stops = <String>[
    'Fun on weekends',
    "Spelled with 'A'",
    'Weighs > 1 kg',
    'Can be folded',
  ];
  static const List<String> dial2Stops = <String>[
    'Older than radio',
    'Smells faintly green',
    'Survives a microwave',
    'Used in spreadsheets',
  ];
  static const List<String> dial3Stops = <String>[
    'Floats on water',
    'Fits in a coat pocket',
    'Has a loud cousin',
    'Starts a meeting',
  ];

  // Each discrete unrelated stop contributes an independent directional pull on S²!
  static const List<_Vec3> _dial1Dirs = <_Vec3>[
    _Vec3(0.85, 0.42, 0.31), // Fun on weekends
    _Vec3(0.28, 0.15, 0.95), // Spelled with 'A'
    _Vec3(0.45, 0.88, 0.16), // Weighs > 1 kg
    _Vec3(-0.82, -0.18, 0.54), // Can be folded
  ];
  static const List<_Vec3> _dial2Dirs = <_Vec3>[
    _Vec3(0.55, 0.58, 0.60), // Older than radio
    _Vec3(0.22, -0.12, 0.97), // Smells faintly green
    _Vec3(-0.18, -0.84, 0.51), // Survives a microwave
    _Vec3(-0.91, 0.15, 0.38), // Used in spreadsheets
  ];
  static const List<_Vec3> _dial3Dirs = <_Vec3>[
    _Vec3(0.82, 0.45, 0.35), // Floats on water
    _Vec3(0.18, -0.22, 0.96), // Fits in a coat pocket
    _Vec3(0.52, 0.78, -0.35), // Has a loud cousin
    _Vec3(-0.88, -0.20, 0.43), // Starts a meeting
  ];

  static const List<SphereConceptNode> concepts = <SphereConceptNode>[
    SphereConceptNode(label: 'Pebble', vibe: 0.05, physics: 0.0, wordplay: -0.35),
    SphereConceptNode(label: 'Kayak', vibe: 0.96, physics: 0.95, wordplay: 0.96),
    SphereConceptNode(label: 'Llama', vibe: 0.72, physics: 0.85, wordplay: 0.78),
    SphereConceptNode(label: 'Tuba', vibe: 0.68, physics: 0.88, wordplay: 0.32),
    SphereConceptNode(label: 'Catapult', vibe: 0.95, physics: 0.98, wordplay: 0.45),
    SphereConceptNode(label: 'Avocado', vibe: 0.25, physics: 0.05, wordplay: 0.88),
    SphereConceptNode(label: 'Mango', vibe: 0.38, physics: 0.02, wordplay: 0.65),
    SphereConceptNode(label: 'Toast', vibe: -0.05, physics: -0.05, wordplay: -0.75),
    SphereConceptNode(label: 'USB Stick', vibe: -0.45, physics: 0.08, wordplay: -0.45),
    SphereConceptNode(label: 'Tax Form', vibe: -0.96, physics: -0.05, wordplay: 0.25),
    SphereConceptNode(label: 'Filing Cabinet', vibe: -0.92, physics: 0.94, wordplay: 0.15),
    SphereConceptNode(label: 'Stapler', vibe: -0.78, physics: 0.22, wordplay: 0.40),
    SphereConceptNode(label: 'Espresso', vibe: -0.25, physics: -0.92, wordplay: -0.15),
    SphereConceptNode(label: 'Soup', vibe: 0.15, physics: -0.94, wordplay: -0.85),
    SphereConceptNode(label: 'Puddle', vibe: 0.55, physics: -0.88, wordplay: -0.20),
    SphereConceptNode(label: 'Lava Lamp', vibe: 0.88, physics: -0.68, wordplay: 0.85),
  ];

  late final ValueNotifier<AstrolabeSnapshot> stateNotifier;

  int _vibeIdx = 1;
  int _physicsIdx = 2;
  int _wordplayIdx = 1;
  double _zoom = 0.15;
  bool _contradiction = false;

  _Vec3 _currentQuery = concepts.first._unitVec;
  _Vec3 _targetQuery = concepts.first._unitVec;
  final List<_Vec3> _trail = <_Vec3>[concepts.first._unitVec];

  double _userYawOffset = 0.0;
  double _userPitchOffset = 0.0;
  double _clock = 0.0;
  bool _solved = false;

  Offset _kayakScreenPos = Offset.zero;

  @override
  Color backgroundColor() => ExplainColors.stageCanvas;

  void setDials({int? vibe, int? physics, int? wordplay}) {
    _contradiction = false;
    if (vibe != null) _vibeIdx = vibe.clamp(0, 3);
    if (physics != null) _physicsIdx = physics.clamp(0, 3);
    if (wordplay != null) _wordplayIdx = wordplay.clamp(0, 3);
    _recomputeTarget(pushTrail: true);
    _emit();
  }

  void setZoom(double z) {
    _zoom = z.clamp(0.0, 1.0);
    _emit();
  }

  void toggleContradiction() {
    _contradiction = !_contradiction;
    if (_contradiction) {
      // Opposite Vibe (-1 & +1) cancels X to ~0, landing in barren crater!
      _targetQuery = const _Vec3(0.02, -0.58, -0.81).normalized();
      _trail.add(_targetQuery);
      if (_trail.length > 28) _trail.removeAt(0);
    } else {
      _recomputeTarget(pushTrail: true);
    }
    _emit();
  }

  void runTlatoaniDemo() {
    _contradiction = false;
    _vibeIdx = 0; // Fun on weekends
    _physicsIdx = 0; // Older than radio
    _wordplayIdx = 0; // Floats on water -> Kayak!
    _zoom = 0.72;
    _recomputeTarget(pushTrail: true);
    if (reducedMotion) {
      _currentQuery = _targetQuery;
    }
    _emit();
  }

  void _recomputeTarget({required bool pushTrail}) {
    final combined =
        _dial1Dirs[_vibeIdx] + _dial2Dirs[_physicsIdx] + _dial3Dirs[_wordplayIdx];
    _targetQuery = combined.normalized();

    if (pushTrail) {
      for (var k = 1; k <= 5; k++) {
        _trail.add(_Vec3.slerp(_currentQuery, _targetQuery, k / 5.0));
      }
      while (_trail.length > 36) {
        _trail.removeAt(0);
      }
    }

    if (!_contradiction &&
        _vibeIdx == 0 &&
        _physicsIdx == 0 &&
        _wordplayIdx == 0) {
      _solved = true;
    }
  }

  (String, double) _findNearest(_Vec3 q) {
    if (_contradiction) {
      return ('Phantom: Liquid Tax-Return Kayak', 0.31);
    }
    var bestLabel = concepts.first.label;
    var bestCos = -2.0;
    for (final c in concepts) {
      final dot = q.dot(c._unitVec);
      if (dot > bestCos) {
        bestCos = dot;
        bestLabel = c.label;
      }
    }
    return (bestLabel, bestCos);
  }

  AstrolabeSnapshot _buildSnapshot() {
    final (label, cosVal) = _findNearest(_targetQuery);
    return AstrolabeSnapshot(
      vibeIndex: _vibeIdx,
      physicsIndex: _physicsIdx,
      wordplayIndex: _wordplayIdx,
      zoom: _zoom,
      contradictionMode: _contradiction,
      nearestConcept: label,
      nearestCosine: cosVal,
      solved: _solved,
    );
  }

  void _emit() {
    stateNotifier.value = _buildSnapshot();
  }

  @override
  void update(double dt) {
    super.update(dt);
    _clock += dt;
    final t = reducedMotion ? 1.0 : (1.0 - math.exp(-7.5 * dt));
    _currentQuery = _Vec3.slerp(_currentQuery, _targetQuery, t);
  }

  @override
  void onDragUpdate(DragUpdateEvent event) {
    _userYawOffset = (_userYawOffset + event.localDelta.x * 0.006).clamp(-0.9, 0.9);
    _userPitchOffset =
        (_userPitchOffset + event.localDelta.y * 0.005).clamp(-0.55, 0.55);
  }

  @override
  void onTapDown(TapDownEvent event) {
    if (_solved) {
      final pos = Offset(event.localPosition.x, event.localPosition.y);
      if ((pos - _kayakScreenPos).distance <= 68) {
        onPortalTriggered();
      }
    }
  }

  // Horizon-Locked Grazing Camera Projection:
  // Keeps ~1/3 of the curved sphere silhouette visible at top even at zoom = 1.0!
  (Offset, double, bool) _projectOnSphere(
    _Vec3 p,
    _Vec3 camPos,
    _Vec3 camRight,
    _Vec3 camUp,
    _Vec3 camForward,
    double focalPx,
    double centerYOffset,
  ) {
    final rel = p - camPos;
    final z = rel.dot(camForward);
    final x = rel.dot(camRight);
    final y = rel.dot(camUp);
    final invZ = z > 0.1 ? focalPx / z : focalPx / 0.1;
    final sx = size.x * 0.5 + x * invZ;
    final sy = size.y * centerYOffset - y * invZ;
    // Exact unit-sphere horizon visibility condition: p · camPos > R² (= 1.0)
    final visible = p.dot(camPos) > 1.02;
    return (Offset(sx, sy), z, visible);
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    if (size.x <= 0 || size.y <= 0) return;

    // 1. Build Horizon-Locked Grazing Camera centered around `_currentQuery`
    final zEase = 1 - math.pow(1 - _zoom, 3).toDouble();
    final camDist = 3.10 + (1.44 - 3.10) * zEase; // never closer than 1.44 R!
    final focalPx = math.min(size.x, size.y) * (1.15 + 0.52 * zEase);

    // Apply small optional user orbit offset around current query direction
    var focusDir = _currentQuery;
    if (_userYawOffset.abs() > 1e-4) {
      final cy = math.cos(_userYawOffset);
      final sy = math.sin(_userYawOffset);
      focusDir = _Vec3(
        focusDir.x * cy + focusDir.z * sy,
        focusDir.y,
        -focusDir.x * sy + focusDir.z * cy,
      ).normalized();
    }
    if (_userPitchOffset.abs() > 1e-4) {
      final cp = math.cos(_userPitchOffset);
      final sp = math.sin(_userPitchOffset);
      focusDir = _Vec3(
        focusDir.x,
        focusDir.y * cp - focusDir.z * sp,
        focusDir.y * sp + focusDir.z * cp,
      ).normalized();
    }

    // Grazing tilt downwards slightly as zoom increases so the upper horizon stays ~1/3 from top
    final worldUp = const _Vec3(0, 1, 0);
    var camRight = worldUp.cross(focusDir);
    if (camRight.length < 0.05) {
      camRight = const _Vec3(1, 0, 0).cross(focusDir);
    }
    camRight = camRight.normalized();
    final camUp = focusDir.cross(camRight).normalized();

    final camDir = (focusDir - camUp * (0.24 * zEase)).normalized();
    final camPos = camDir * camDist;
    final lookTarget = (focusDir * (0.35 * zEase) + camUp * (0.14 * zEase));
    final camForward = (lookTarget - camPos).normalized();
    final viewRight = camForward.cross(worldUp).length > 0.05
        ? camForward.cross(worldUp).normalized()
        : camRight;
    final viewUp = viewRight.cross(camForward).normalized();
    final centerY = 0.52 + 0.14 * zEase;

    // 2. Sphere silhouette limb with radial depth shading (pure Canvas!)
    final (originScreen, originZ, _) = _projectOnSphere(
      const _Vec3(0, 0, 0),
      camPos,
      viewRight,
      viewUp,
      camForward,
      focalPx,
      centerY,
    );
    final limbRadius =
        focalPx / math.sqrt(math.max(0.25, camDist * camDist - 1.0));

    final sphereRect =
        Rect.fromCircle(center: originScreen, radius: limbRadius);
    canvas.drawCircle(
      originScreen,
      limbRadius,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.25, -0.35),
          radius: 1.0,
          colors: <Color>[
            const Color(0xFF194246),
            ExplainColors.stageCanvas,
            ExplainColors.stageRecess,
          ],
        ).createShader(sphereRect),
    );
    canvas.drawCircle(
      originScreen,
      limbRadius,
      Paint()
        ..color = (_solved ? ExplainColors.stageGold : ExplainColors.cyanGlow)
            .withValues(alpha: 0.65)
        ..style = PaintingStyle.stroke
        ..strokeWidth = _solved ? 2.6 : 1.6,
    );

    // Clip interior grid/bands cleanly to sphere limb
    canvas.save();
    canvas.clipPath(Path()..addOval(sphereRect));

    // 3. Geodesic latitude/longitude wireframe
    final frontGridPaint = Paint()
      ..color = ExplainColors.stageTeal.withValues(alpha: 0.22)
      ..strokeWidth = 1.0;
    final backGridPaint = Paint()
      ..color = ExplainColors.stageGrid.withValues(alpha: 0.16)
      ..strokeWidth = 0.8;

    for (var m = 0; m < 6; m++) {
      final lon = m * math.pi / 6.0;
      Offset? prev;
      bool prevVis = false;
      for (var step = 0; step <= 40; step++) {
        final lat = -math.pi + step * 2 * math.pi / 40.0;
        final p = _Vec3(
          math.cos(lat) * math.cos(lon),
          math.sin(lat),
          math.cos(lat) * math.sin(lon),
        );
        final (off, _, vis) = _projectOnSphere(
          p,
          camPos,
          viewRight,
          viewUp,
          camForward,
          focalPx,
          centerY,
        );
        if (prev != null) {
          canvas.drawLine(prev, off, (vis || prevVis) ? frontGridPaint : backGridPaint);
        }
        prev = off;
        prevVis = vis;
      }
    }

    for (var latDeg in const [-50.0, -25.0, 0.0, 25.0, 50.0]) {
      final lat = latDeg * math.pi / 180.0;
      Offset? prev;
      bool prevVis = false;
      for (var step = 0; step <= 44; step++) {
        final lon = step * 2 * math.pi / 44.0;
        final p = _Vec3(
          math.cos(lat) * math.cos(lon),
          math.sin(lat),
          math.cos(lat) * math.sin(lon),
        );
        final (off, _, vis) = _projectOnSphere(
          p,
          camPos,
          viewRight,
          viewUp,
          camForward,
          focalPx,
          centerY,
        );
        if (prev != null) {
          canvas.drawLine(prev, off, (vis || prevVis) ? frontGridPaint : backGridPaint);
        }
        prev = off;
        prevVis = vis;
      }
    }

    // 4. Great-circle SLERP trail from Pebble to current query
    if (_trail.length > 1) {
      final trailPaint = Paint()
        ..color = _contradiction
            ? ExplainColors.stageCoral.withValues(alpha: 0.78)
            : ExplainColors.stageGold.withValues(alpha: 0.75)
        ..strokeWidth = 2.6
        ..strokeCap = StrokeCap.round;
      for (var i = 1; i < _trail.length; i++) {
        final (p1, _, v1) = _projectOnSphere(
          _trail[i - 1],
          camPos,
          viewRight,
          viewUp,
          camForward,
          focalPx,
          centerY,
        );
        final (p2, _, v2) = _projectOnSphere(
          _trail[i],
          camPos,
          viewRight,
          viewUp,
          camForward,
          focalPx,
          centerY,
        );
        if (v1 || v2) {
          canvas.drawLine(p1, p2, trailPaint);
        }
      }
    }

    // 5. Internal query vector arrow piercing from center (0, 0, 0) to surface r = 1!
    final (qScreen, _, qVis) = _projectOnSphere(
      _currentQuery,
      camPos,
      viewRight,
      viewUp,
      camForward,
      focalPx,
      centerY,
    );
    if (originZ > 0.2) {
      canvas.drawCircle(
        originScreen,
        3.5,
        Paint()..color = ExplainColors.stageMuted.withValues(alpha: 0.65),
      );
      canvas.drawLine(
        originScreen,
        qScreen,
        Paint()
          ..color = (_contradiction
                  ? ExplainColors.stageCoral
                  : ExplainColors.cyanGlow)
              .withValues(alpha: qVis ? 0.9 : 0.35)
          ..strokeWidth = 3.2
          ..strokeCap = StrokeCap.round,
      );
    }

    // 6. Render Concept Stars on the sphere surface
    for (final c in concepts) {
      final u = c._unitVec;
      final (pos, _, vis) = _projectOnSphere(
        u,
        camPos,
        viewRight,
        viewUp,
        camForward,
        focalPx,
        centerY,
      );
      final sim = _currentQuery.dot(u);
      final isKayak = c.label == 'Kayak';
      if (isKayak) _kayakScreenPos = pos;

      if (!vis) {
        canvas.drawCircle(
          pos,
          2.2,
          Paint()..color = ExplainColors.stageMuted.withValues(alpha: 0.20),
        );
        continue;
      }

      final hot = !_contradiction && sim > 0.88;
      final dotColor = isKayak && _solved
          ? ExplainColors.stageGold
          : hot
              ? ExplainColors.cyanGlow
              : ExplainColors.stageInk.withValues(alpha: 0.72);
      final dotR = hot ? 6.0 : 3.8;

      if (hot || (isKayak && _solved)) {
        canvas.drawCircle(
          pos,
          dotR + 7.5,
          Paint()..color = dotColor.withValues(alpha: 0.22),
        );
      }
      canvas.drawCircle(pos, dotR, Paint()..color = dotColor);

      // Show labels crisply when zoomed or nearby
      if (hot || isKayak || c.label == 'Pebble' || _zoom > 0.35 || sim > 0.55) {
        final tp = TextPainter(
          text: TextSpan(
            text: c.label,
            style: TextStyle(
              color: hot || isKayak
                  ? ExplainColors.stageInk
                  : ExplainColors.stageMuted,
              fontSize: hot || isKayak ? 12.0 : 10.5,
              fontWeight: hot || isKayak ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, pos + Offset(8, -tp.height / 2));
      }
    }

    // 7. Query Tip Marker (or Hatched Hallucination Crater!)
    if (_contradiction) {
      final pulse =
          reducedMotion ? 1.0 : 0.82 + 0.18 * math.sin(_clock * 7.0);
      canvas.drawCircle(
        qScreen,
        24 * pulse,
        Paint()..color = ExplainColors.stageCoral.withValues(alpha: 0.20),
      );
      canvas.drawCircle(
        qScreen,
        16,
        Paint()
          ..color = ExplainColors.stageCoral
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.4,
      );
      final tp = TextPainter(
        text: const TextSpan(
          text: 'EMPTY INTERSECTION\n(Hallucination Crater!)',
          style: TextStyle(
            color: ExplainColors.stageCoral,
            fontSize: 10.5,
            fontWeight: FontWeight.w700,
            height: 1.2,
          ),
        ),
        textAlign: TextAlign.center,
        textDirection: TextDirection.ltr,
      )..layout();
      tp.paint(canvas, qScreen + Offset(-tp.width / 2, 20));
    } else {
      canvas.drawCircle(qScreen, 6.5, Paint()..color = ExplainColors.cyanGlow);
      canvas.drawCircle(
        qScreen,
        12.0,
        Paint()
          ..color = ExplainColors.cyanGlow.withValues(alpha: 0.45)
          ..style = PaintingStyle.stroke
          ..strokeWidth = 1.8,
      );
    }

    canvas.restore();
  }
}
