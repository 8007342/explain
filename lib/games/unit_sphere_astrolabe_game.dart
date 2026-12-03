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
}

class _SphereArrowItem {
  _SphereArrowItem({
    required this.label,
    required this.noiseDir,
    required this.dial1Match,
    required this.dial2Match,
    required this.dial3Match,
    required this.hueColor,
  })  : currentPos = noiseDir,
        targetPos = noiseDir,
        velocity = const _Vec3(0, 0, 0);

  final String label;
  final _Vec3 noiseDir;
  final int dial1Match; // 0..3 matching dial1Stops
  final int dial2Match; // 0..3 matching dial2Stops
  final int dial3Match; // 0..3 matching dial3Stops
  final Color hueColor;

  _Vec3 currentPos;
  _Vec3 targetPos;
  _Vec3 velocity;
}

class AstrolabeSnapshot {
  const AstrolabeSnapshot({
    required this.dial1Idx,
    required this.dial2Idx,
    required this.dial3Idx,
    required this.zoom,
    required this.contradictionMode,
    required this.alignedCount,
    required this.hopsToKayak,
    required this.nearestNeighbors,
    required this.solved,
  });

  final int dial1Idx;
  final int dial2Idx;
  final int dial3Idx;
  final double zoom;
  final bool contradictionMode;
  final int alignedCount;
  final int hopsToKayak;
  final String nearestNeighbors;
  final bool solved;
}

/// Interactive 3D Noisy Unit Sphere (`r = 1`) with Origin-to-Surface Arrows!
///
/// Key visual breakthrough requested by the user:
/// - The sphere starts PACKED AND NOISY (28 vectors across the globe).
/// - EVERY SINGLE DOT on the surface has its actual glowing arrow shooting from
///   the center `(0, 0, 0)` out to `r = 1`.
/// - Turning the 3 discrete unrelated `ORDER BY` dials physically SHUFFLES AND
///   SPRING-BOUNCES ALL 28 arrows around the sphere into a fresh proximity layout —
///   proving it is the exact same universe of arrows, simply re-ordered so `Kayak`
///   bounces right next to our starting vector (`2 hops away`!)!
/// - Horizon-Locked Grazing Zoom keeps ~1/3 of the curved globe framed overhead.
class UnitSphereAstrolabeGame extends FlameGame
    with DragCallbacks, TapCallbacks {
  UnitSphereAstrolabeGame({
    required this.reducedMotion,
    required this.onPortalTriggered,
  }) {
    _items = _createUniverse();
    _recomputeOrderByTargets(snapImmediately: true);
    stateNotifier = ValueNotifier<AstrolabeSnapshot>(_buildSnapshot());
  }

  bool reducedMotion;
  final VoidCallback onPortalTriggered;

  // Discrete, wildly unrelated AI-weight ORDER BY fields!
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

  late final List<_SphereArrowItem> _items;
  late final ValueNotifier<AstrolabeSnapshot> stateNotifier;

  // Start noisy / misaligned so the reader feels the chaos snap into order!
  int _dial1 = 3; // Can be folded
  int _dial2 = 2; // Survives a microwave
  int _dial3 = 3; // Starts a meeting
  double _zoom = 0.20;
  bool _contradiction = false;
  bool _solved = false;

  double _userYaw = 0.0;
  double _userPitch = 0.0;
  double _clock = 0.0;
  Offset _kayakScreenPos = Offset.zero;

  static const _Vec3 _starterAnchor = _Vec3(0.0, 0.14, 0.99);

  @override
  Color backgroundColor() => ExplainColors.stageCanvas;

  static List<_SphereArrowItem> _createUniverse() {
    // Deterministic Fibonacci-sphere noise distribution for 28 concepts
    const specs = <(String, int, int, int, Color)>[
      ('Kayak', 0, 0, 0, ExplainColors.stageGold),
      ('Canoe', 0, 0, 0, ExplainColors.cyanGlow),
      ('Paddle', 0, 0, 0, ExplainColors.cyanGlow),
      ('Raft', 0, 0, 0, ExplainColors.stageTeal),
      ('Avocado', 1, 1, 1, ExplainColors.axolotlPink),
      ('Lime', 1, 1, 1, ExplainColors.stageTeal),
      ('Mango', 1, 1, 1, ExplainColors.stageGold),
      ('Pebble', 1, 0, 1, ExplainColors.stageInk),
      ('Tax Form', 3, 3, 3, ExplainColors.stageCoral),
      ('Spreadsheet', 3, 3, 3, ExplainColors.stageCoral),
      ('Origami Crane', 3, 0, 1, ExplainColors.axolotlPink),
      ('Tuba', 2, 0, 2, ExplainColors.stageGold),
      ('Trumpet', 2, 0, 2, ExplainColors.stageTeal),
      ('Catapult', 0, 0, 2, ExplainColors.stageCoral),
      ('Llama', 0, 0, 2, ExplainColors.axolotlPink),
      ('Espresso', 1, 2, 3, ExplainColors.stageGold),
      ('Soup Mug', 2, 2, 1, ExplainColors.stageTeal),
      ('Ceramic Bowl', 2, 2, 2, ExplainColors.stageInk),
      ('Stapler', 1, 3, 3, ExplainColors.stageMuted),
      ('Filing Cabinet', 2, 3, 3, ExplainColors.stageCoral),
      ('Hammock', 0, 0, 1, ExplainColors.cyanGlow),
      ('Surfboard', 0, 0, 0, ExplainColors.cyanGlow),
      ('Toast', 1, 2, 1, ExplainColors.stageGold),
      ('USB Stick', 3, 3, 1, ExplainColors.stageTeal),
      ('Cactus', 1, 1, 2, ExplainColors.axolotlPink),
      ('Rubber Duck', 0, 2, 0, ExplainColors.stageGold),
      ('Accordion', 3, 0, 2, ExplainColors.axolotlPink),
      ('Compass', 0, 0, 1, ExplainColors.cyanGlow),
    ];

    final list = <_SphereArrowItem>[];
    final goldenAngle = math.pi * (3 - math.sqrt(5));
    for (var i = 0; i < specs.length; i++) {
      final (label, d1, d2, d3, color) = specs[i];
      // Spread uniformly across the sphere as initial noisy layout
      final y = 1.0 - (i / (specs.length - 1)) * 2.0;
      final r = math.sqrt(math.max(0.0, 1.0 - y * y));
      final theta = goldenAngle * i * 1.7 + 0.6;
      final dir = _Vec3(math.cos(theta) * r, y, math.sin(theta) * r).normalized();
      list.add(
        _SphereArrowItem(
          label: label,
          noiseDir: dir,
          dial1Match: d1,
          dial2Match: d2,
          dial3Match: d3,
          hueColor: color,
        ),
      );
    }
    return list;
  }

  void setDials({int? d1, int? d2, int? d3}) {
    _contradiction = false;
    if (d1 != null) _dial1 = d1.clamp(0, 3);
    if (d2 != null) _dial2 = d2.clamp(0, 3);
    if (d3 != null) _dial3 = d3.clamp(0, 3);
    _recomputeOrderByTargets(snapImmediately: reducedMotion);
    stateNotifier.value = _buildSnapshot();
  }

  void setZoom(double z) {
    _zoom = z.clamp(0.0, 1.0);
    stateNotifier.value = _buildSnapshot();
  }

  void toggleContradiction() {
    _contradiction = !_contradiction;
    _recomputeOrderByTargets(snapImmediately: reducedMotion);
    stateNotifier.value = _buildSnapshot();
  }

  void runTlatoaniDemo() {
    _contradiction = false;
    _dial1 = 0; // Fun on weekends
    _dial2 = 0; // Older than radio
    _dial3 = 0; // Floats on water -> Kayak & friends swarm right beside Starter!
    _zoom = 0.62;
    _recomputeOrderByTargets(snapImmediately: reducedMotion);
    stateNotifier.value = _buildSnapshot();
  }

  /// Re-orders ALL 28 arrows on the unit sphere according to `ORDER BY dial1, dial2, dial3`!
  /// Every arrow keeps its identity and physically swirls & bounces to its new band:
  /// - 3/3 matches cluster tightly right beside our front Starter Anchor!
  /// - 2/3 matches form the middle halo ring!
  /// - 1/3 matches form the outer equator!
  /// - 0/3 matches scatter onto the far hemisphere!
  void _recomputeOrderByTargets({required bool snapImmediately}) {
    final anchor = _starterAnchor.normalized();
    final up = const _Vec3(0, 1, 0);
    final right = up.cross(anchor).normalized();
    final trueUp = anchor.cross(right).normalized();

    // Group items by match score (3, 2, 1, 0) for crisp ORDER-BY concentric ordering
    final buckets = <int, List<int>>{3: [], 2: [], 1: [], 0: []};
    for (var i = 0; i < _items.length; i++) {
      final item = _items[i];
      var score = 0;
      if (!_contradiction) {
        if (item.dial1Match == _dial1) score++;
        if (item.dial2Match == _dial2) score++;
        if (item.dial3Match == _dial3) score++;
      }
      buckets[score]!.add(i);
    }

    for (final entry in buckets.entries) {
      final score = entry.key;
      final idxs = entry.value;
      for (var k = 0; k < idxs.length; k++) {
        final i = idxs[k];
        final item = _items[i];
        _Vec3 target;

        if (_contradiction) {
          // Contradictory dials push ALL real concepts away to the outer rim, leaving a barren center crater!
          final ang = (i / _items.length) * math.pi * 2 + 0.4;
          const polar = 1.25; // wide rim away from center
          target = (anchor * math.cos(polar) +
                  (right * math.cos(ang) + trueUp * math.sin(ang)) *
                      math.sin(polar))
              .normalized();
        } else {
          // Concentric proximity rings around our Starter Anchor!
          final polar = switch (score) {
            3 => 0.16 + 0.08 * (k / math.max(1, idxs.length)),
            2 => 0.48 + 0.12 * ((k % 3) / 3.0),
            1 => 0.92 + 0.16 * ((k % 4) / 4.0),
            _ => 1.55 + 0.32 * ((k % 5) / 5.0),
          };
          final az = (k / math.max(1, idxs.length)) * math.pi * 2 +
              (_dial1 * 0.7 + _dial2 * 1.1 + _dial3 * 0.5);
          target = (anchor * math.cos(polar) +
                  (right * math.cos(az) + trueUp * math.sin(az)) *
                      math.sin(polar))
              .normalized();
        }

        item.targetPos = target;
        if (snapImmediately) {
          item.currentPos = target;
          item.velocity = const _Vec3(0, 0, 0);
        } else {
          // Give a playful tangential swirl impulse so arrows visibly bounce!
          final swirl = item.currentPos.cross(anchor);
          item.velocity = item.velocity + swirl * 1.6;
        }
      }
    }

    if (!_contradiction && _dial1 == 0 && _dial2 == 0 && _dial3 == 0) {
      _solved = true;
    }
  }

  AstrolabeSnapshot _buildSnapshot() {
    var aligned = 0;
    final topLabels = <String>[];
    for (final it in _items) {
      var score = 0;
      if (!_contradiction) {
        if (it.dial1Match == _dial1) score++;
        if (it.dial2Match == _dial2) score++;
        if (it.dial3Match == _dial3) score++;
      }
      if (score == 3) {
        aligned++;
        if (topLabels.length < 4) topLabels.add(it.label);
      }
    }

    final kayakScore = _contradiction
        ? 0
        : ((_dial1 == 0 ? 1 : 0) + (_dial2 == 0 ? 1 : 0) + (_dial3 == 0 ? 1 : 0));
    final hops = switch (kayakScore) {
      3 => 2,
      2 => 5,
      1 => 11,
      _ => 19,
    };

    return AstrolabeSnapshot(
      dial1Idx: _dial1,
      dial2Idx: _dial2,
      dial3Idx: _dial3,
      zoom: _zoom,
      contradictionMode: _contradiction,
      alignedCount: aligned,
      hopsToKayak: hops,
      nearestNeighbors: _contradiction
          ? '0 real matches — Hallucination Crater!'
          : (topLabels.isEmpty
              ? 'Noisy cloud — keep tuning the 3 dials!'
              : topLabels.join(' · ')),
      solved: _solved,
    );
  }

  @override
  void update(double dt) {
    super.update(dt);
    _clock += dt;
    final clampedDt = dt.clamp(0.0, 0.04);

    // Underdamped spring physics so all 28 arrows physically shuffle & bounce!
    const stiffness = 28.0;
    const damping = 5.4;
    for (final item in _items) {
      if (reducedMotion) {
        item.currentPos = item.targetPos;
        item.velocity = const _Vec3(0, 0, 0);
        continue;
      }
      final disp = item.targetPos - item.currentPos;
      final acc = disp * stiffness - item.velocity * damping;
      item.velocity = item.velocity + acc * clampedDt;
      item.currentPos = (item.currentPos + item.velocity * clampedDt).normalized();
    }
  }

  @override
  void onDragUpdate(DragUpdateEvent event) {
    _userYaw = (_userYaw + event.localDelta.x * 0.0065).clamp(-1.1, 1.1);
    _userPitch = (_userPitch + event.localDelta.y * 0.0055).clamp(-0.6, 0.6);
  }

  @override
  void onTapDown(TapDownEvent event) {
    if (_solved) {
      final pos = Offset(event.localPosition.x, event.localPosition.y);
      if ((pos - _kayakScreenPos).distance <= 78) {
        onPortalTriggered();
      }
    }
  }

  (Offset, double, bool) _project(
    _Vec3 p,
    _Vec3 camPos,
    _Vec3 camRight,
    _Vec3 camUp,
    _Vec3 camForward,
    double focalPx,
    double centerY,
  ) {
    final rel = p - camPos;
    final z = rel.dot(camForward);
    final x = rel.dot(camRight);
    final y = rel.dot(camUp);
    final invZ = z > 0.1 ? focalPx / z : focalPx / 0.1;
    final sx = size.x * 0.5 + x * invZ;
    final sy = size.y * centerY - y * invZ;
    final front = p.dot(camPos) > 1.01;
    return (Offset(sx, sy), z, front);
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    if (size.x <= 0 || size.y <= 0) return;

    // 1. Horizon-Locked Grazing Camera (~1/3 curved sphere always visible!)
    final zEase = 1 - math.pow(1 - _zoom, 3).toDouble();
    final camDist = 3.05 + (1.46 - 3.05) * zEase;
    final focalPx = math.min(size.x, size.y) * (1.16 + 0.50 * zEase);

    var focus = _starterAnchor.normalized();
    if (_userYaw.abs() > 1e-4) {
      final cy = math.cos(_userYaw);
      final sy = math.sin(_userYaw);
      focus = _Vec3(
        focus.x * cy + focus.z * sy,
        focus.y,
        -focus.x * sy + focus.z * cy,
      ).normalized();
    }
    if (_userPitch.abs() > 1e-4) {
      final cp = math.cos(_userPitch);
      final sp = math.sin(_userPitch);
      focus = _Vec3(
        focus.x,
        focus.y * cp - focus.z * sp,
        focus.y * sp + focus.z * cp,
      ).normalized();
    }

    const worldUp = _Vec3(0, 1, 0);
    var camRight = worldUp.cross(focus);
    if (camRight.length < 0.05) camRight = const _Vec3(1, 0, 0).cross(focus);
    camRight = camRight.normalized();
    final camUp = focus.cross(camRight).normalized();

    final camDir = (focus - camUp * (0.24 * zEase)).normalized();
    final camPos = camDir * camDist;
    final lookTarget = focus * (0.34 * zEase) + camUp * (0.14 * zEase);
    final camForward = (lookTarget - camPos).normalized();
    final viewRight = camForward.cross(worldUp).length > 0.05
        ? camForward.cross(worldUp).normalized()
        : camRight;
    final viewUp = viewRight.cross(camForward).normalized();
    final centerY = 0.52 + 0.14 * zEase;

    // 2. Sphere silhouette & atmosphere
    final (originScreen, _, _) = _project(
      const _Vec3(0, 0, 0),
      camPos,
      viewRight,
      viewUp,
      camForward,
      focalPx,
      centerY,
    );
    final limbR = focalPx / math.sqrt(math.max(0.25, camDist * camDist - 1.0));
    final sphereRect = Rect.fromCircle(center: originScreen, radius: limbR);

    canvas.drawCircle(
      originScreen,
      limbR,
      Paint()
        ..shader = RadialGradient(
          center: const Alignment(-0.25, -0.35),
          radius: 1.0,
          colors: const <Color>[
            Color(0xFF1A4549),
            ExplainColors.stageCanvas,
            ExplainColors.stageRecess,
          ],
        ).createShader(sphereRect),
    );
    canvas.drawCircle(
      originScreen,
      limbR,
      Paint()
        ..color = (_solved ? ExplainColors.stageGold : ExplainColors.cyanGlow)
            .withValues(alpha: 0.72)
        ..style = PaintingStyle.stroke
        ..strokeWidth = _solved ? 2.6 : 1.5,
    );

    canvas.save();
    canvas.clipPath(Path()..addOval(sphereRect));

    // 3. Faint latitude/longitude grid
    final gridPaint = Paint()
      ..color = ExplainColors.stageTeal.withValues(alpha: 0.16)
      ..strokeWidth = 0.9;
    for (var m = 0; m < 6; m++) {
      final lon = m * math.pi / 6;
      Offset? prev;
      for (var s = 0; s <= 32; s++) {
        final lat = -math.pi + s * 2 * math.pi / 32;
        final p = _Vec3(
          math.cos(lat) * math.cos(lon),
          math.sin(lat),
          math.cos(lat) * math.sin(lon),
        );
        final (off, _, vis) = _project(
          p,
          camPos,
          viewRight,
          viewUp,
          camForward,
          focalPx,
          centerY,
        );
        if (prev != null && vis) canvas.drawLine(prev, off, gridPaint);
        prev = off;
      }
    }

    // 4. Depth-sort ALL 28 origin-to-surface arrows so back arrows draw behind front arrows!
    final projected = <(_SphereArrowItem, Offset, double, bool)>[];
    for (final it in _items) {
      final (pos, cz, vis) = _project(
        it.currentPos,
        camPos,
        viewRight,
        viewUp,
        camForward,
        focalPx,
        centerY,
      );
      projected.add((it, pos, cz, vis));
    }
    projected.sort((a, b) => b.$3.compareTo(a.$3));

    // Center origin core `(0, 0, 0)` where ALL 28 arrows originate!
    canvas.drawCircle(
      originScreen,
      5.5,
      Paint()..color = ExplainColors.stageInk.withValues(alpha: 0.85),
    );

    // Draw EVERY arrow from origin `(0, 0, 0)` out to its surface dot!
    for (final (it, tipPos, _, vis) in projected) {
      final isKayak = it.label == 'Kayak';
      if (isKayak) _kayakScreenPos = tipPos;

      final matchScore = _contradiction
          ? 0
          : ((it.dial1Match == _dial1 ? 1 : 0) +
              (it.dial2Match == _dial2 ? 1 : 0) +
              (it.dial3Match == _dial3 ? 1 : 0));
      final hot = matchScore == 3;

      final shaftAlpha = vis ? (hot ? 0.85 : 0.34) : 0.10;
      final strokeW = hot ? 2.4 : (vis ? 1.25 : 0.8);
      final arrowColor =
          (isKayak && _solved) ? ExplainColors.stageGold : it.hueColor;

      // Origin-to-surface arrow shaft!
      canvas.drawLine(
        originScreen,
        tipPos,
        Paint()
          ..color = arrowColor.withValues(alpha: shaftAlpha)
          ..strokeWidth = strokeW
          ..strokeCap = StrokeCap.round,
      );

      // Mini directional arrowhead right at the surface tip for front arrows
      final delta = tipPos - originScreen;
      if (vis && delta.distance > 14) {
        final ang = math.atan2(delta.dy, delta.dx);
        canvas.save();
        canvas.translate(tipPos.dx, tipPos.dy);
        canvas.rotate(ang);
        final headLen = hot ? 9.0 : 6.0;
        final headPath = Path()
          ..moveTo(0, 0)
          ..lineTo(-headLen, -headLen * 0.48)
          ..lineTo(-headLen * 0.72, 0)
          ..lineTo(-headLen, headLen * 0.48)
          ..close();
        canvas.drawPath(
          headPath,
          Paint()..color = arrowColor.withValues(alpha: hot ? 0.95 : 0.65),
        );
        canvas.restore();
      }

      // Surface dot
      final dotR = hot ? 5.2 : (vis ? 3.2 : 1.8);
      if (hot && vis) {
        canvas.drawCircle(
          tipPos,
          dotR + 6.5,
          Paint()..color = arrowColor.withValues(alpha: 0.22),
        );
      }
      canvas.drawCircle(
        tipPos,
        dotR,
        Paint()..color = arrowColor.withValues(alpha: vis ? 0.95 : 0.22),
      );

      // Label aligned neighbors + Kayak cleanly
      if (vis && (hot || isKayak || _zoom > 0.50)) {
        final tp = TextPainter(
          text: TextSpan(
            text: it.label,
            style: TextStyle(
              color: hot || isKayak
                  ? ExplainColors.stageInk
                  : ExplainColors.stageMuted,
              fontSize: hot || isKayak ? 11.5 : 9.8,
              fontWeight: hot || isKayak ? FontWeight.w700 : FontWeight.w500,
            ),
          ),
          textDirection: TextDirection.ltr,
        )..layout();
        tp.paint(canvas, tipPos + Offset(7, -tp.height / 2));
      }
    }

    // 5. Starter Anchor + Short-Hop Golden Path to Kayak when aligned!
    final (startPos, _, _) = _project(
      _starterAnchor.normalized(),
      camPos,
      viewRight,
      viewUp,
      camForward,
      focalPx,
      centerY,
    );

    if (_contradiction) {
      final pulse =
          reducedMotion ? 1.0 : 0.85 + 0.15 * math.sin(_clock * 6.5);
      canvas.drawCircle(
        startPos,
        36 * pulse,
        Paint()..color = ExplainColors.stageCoral.withValues(alpha: 0.16),
      );
      canvas.drawCircle(
        startPos,
        24,
        Paint()
          ..color = ExplainColors.stageCoral
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2,
      );
      final tp = TextPainter(
        text: const TextSpan(
          text: 'EMPTY CRATER\n(Hallucination!)',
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
      tp.paint(canvas, startPos - Offset(tp.width / 2, tp.height / 2));
    } else {
      // Starter beacon
      canvas.drawCircle(
        startPos,
        7.5,
        Paint()
          ..color = ExplainColors.stageGold
          ..style = PaintingStyle.stroke
          ..strokeWidth = 2.2,
      );
      if (_solved) {
        // Luminous 2-hop dashed bridge from Starter to Kayak!
        final mid = Offset.lerp(startPos, _kayakScreenPos, 0.5)! +
            const Offset(0, -10);
        final hopPaint = Paint()
          ..color = ExplainColors.stageGold
          ..strokeWidth = 2.4
          ..strokeCap = StrokeCap.round;
        canvas.drawLine(startPos, mid, hopPaint);
        canvas.drawLine(mid, _kayakScreenPos, hopPaint);
        canvas.drawCircle(mid, 4.0, Paint()..color = ExplainColors.stageGold);
      }
    }

    canvas.restore();
  }
}
