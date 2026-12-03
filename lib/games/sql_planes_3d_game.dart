import 'dart:math' as math;

import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';

import '../theme/explain_theme.dart';

class CritterRow {
  const CritterRow(this.name, this.snackId);
  final String name;
  final int snackId;
}

class SnackRow {
  const SnackRow(this.id, this.name, this.spicy);
  final int id;
  final String name;
  final bool spicy;
}

class SqlPlanesSnapshot {
  const SqlPlanesSnapshot({
    required this.morph,
    required this.stageIndex,
    required this.stageTitle,
    required this.survivingRows,
    required this.solved,
    required this.summary,
  });

  /// Smooth continuous slider 0.0 -> 1.0:
  /// 0.00 = Two Perpendicular Spreadsheets (Planes)
  /// 0.33 = 3D Cross-Product Volume (12 combinations)
  /// 0.67 = Intersection Projection (3 matching rows)
  /// 1.00 = Filtered Intersection (2 mild winning rows)
  final double morph;
  final int stageIndex; // 0..3
  final String stageTitle;
  final int survivingRows;
  final bool solved;
  final String summary;
}

class _Quad3D {
  _Quad3D({
    required this.corners,
    required this.fill,
    required this.stroke,
    required this.camZ,
    this.label,
    this.sublabel,
    this.labelColor = ExplainColors.stageInk,
    this.strokeWidth = 1.3,
  });

  final List<Offset> corners;
  final Color fill;
  final Color stroke;
  final double camZ;
  final String? label;
  final String? sublabel;
  final Color labelColor;
  final double strokeWidth;
}

/// Pure-Dart 3D-projected Flame visualizer for "Spreadsheets as 3D Planes":
/// Controlled by ONE smooth continuous slider (`0.0 -> 1.0`) gliding cleanly through:
///   0.00 -> Two Perpendicular Spreadsheet Planes
///   0.33 -> 3D Cross-Product Volume (12 floating cells)
///   0.67 -> Matching Intersection Projection (3 matches)
///   1.00 -> Filtered Intersection (`mild only` glass plane -> 2 golden rows!)
class SqlPlanes3dGame extends FlameGame with DragCallbacks, TapCallbacks {
  SqlPlanes3dGame({
    required this.reducedMotion,
    required this.onPortalTriggered,
  }) {
    stateNotifier = ValueNotifier<SqlPlanesSnapshot>(_buildSnapshot());
  }

  bool reducedMotion;
  final VoidCallback onPortalTriggered;

  static const List<CritterRow> critters = <CritterRow>[
    CritterRow('Mācron', 2),
    CritterRow('Axolotl', 1),
    CritterRow('Capybara', 2),
    CritterRow('Quetzal', 9),
  ];

  static const List<SnackRow> snacks = <SnackRow>[
    SnackRow(1, 'Tamal', true),
    SnackRow(2, 'Cacao', false),
    SnackRow(3, 'Nopal', false),
  ];

  late final ValueNotifier<SqlPlanesSnapshot> stateNotifier;

  double _morph = 0.0;
  double _targetMorph = 0.0;
  double _yaw = -0.68;
  double _pitch = 0.55;
  double _targetYaw = -0.68;
  double _targetPitch = 0.55;
  double _clock = 0;
  bool _demoRunning = false;

  Offset _portalScreenCenter = Offset.zero;

  @override
  Color backgroundColor() => ExplainColors.stageCanvas;

  void setMorph(double value) {
    _demoRunning = false;
    _targetMorph = value.clamp(0.0, 1.0);
    if (reducedMotion) _morph = _targetMorph;
    stateNotifier.value = _buildSnapshot();
  }

  void setCameraPreset(String preset) {
    switch (preset) {
      case 'top':
        _targetYaw = -0.08;
        _targetPitch = 1.24;
      case 'side':
        _targetYaw = -1.32;
        _targetPitch = 0.34;
      default:
        _targetYaw = -0.68;
        _targetPitch = 0.55;
    }
  }

  void runTlatoaniDemo() {
    if (reducedMotion) {
      _targetMorph = 1.0;
      _morph = 1.0;
      stateNotifier.value = _buildSnapshot();
      return;
    }
    _demoRunning = true;
    _targetMorph = 0.0;
    _morph = 0.0;
  }

  SqlPlanesSnapshot _buildSnapshot() {
    final m = _targetMorph;
    if (m < 0.18) {
      return SqlPlanesSnapshot(
        morph: m,
        stageIndex: 0,
        stageTitle: '1. Two Spreadsheet Planes',
        survivingRows: 7,
        solved: false,
        summary:
            'Two flat spreadsheets standing at 90°. Glide the slider right to sweep their 3D Volume!',
      );
    } else if (m < 0.52) {
      return SqlPlanesSnapshot(
        morph: m,
        stageIndex: 1,
        stageTitle: '2. 3D Cross-Product Volume',
        survivingRows: 12,
        solved: false,
        summary:
            'Crossing both planes fills a 3D volume of 4 × 3 = 12 candidate pairs! Keep gliding to collapse to Matches.',
      );
    } else if (m < 0.85) {
      return SqlPlanesSnapshot(
        morph: m,
        stageIndex: 2,
        stageTitle: '3. Matching Intersection',
        survivingRows: 3,
        solved: false,
        summary:
            'Where the spreadsheet IDs match, 12 pairs collapse to 3 glowing matches! Glide to 100% to filter.',
      );
    } else {
      return SqlPlanesSnapshot(
        morph: m,
        stageIndex: 3,
        stageTitle: '4. Filtered Intersection',
        survivingRows: 2,
        solved: true,
        summary:
            'The amber filter glass keeps only 2 mild winners: (Mācron, Cacao) & (Capybara, Cacao)!',
      );
    }
  }

  @override
  void update(double dt) {
    super.update(dt);
    _clock += dt;

    if (_demoRunning) {
      _targetMorph = (_targetMorph + dt * 0.42).clamp(0.0, 1.0);
      if (_targetMorph >= 1.0) {
        _demoRunning = false;
      }
      stateNotifier.value = _buildSnapshot();
    }

    final alpha = reducedMotion ? 1.0 : 1.0 - math.exp(-11.0 * dt);
    _morph += (_targetMorph - _morph) * alpha;
    _yaw += (_targetYaw - _yaw) * alpha;
    _pitch += (_targetPitch - _pitch) * alpha;
  }

  @override
  void onDragUpdate(DragUpdateEvent event) {
    _targetYaw += event.localDelta.x * 0.0085;
    _targetPitch = (_targetPitch + event.localDelta.y * 0.0075).clamp(0.22, 1.32);
  }

  @override
  void onTapDown(TapDownEvent event) {
    if (_targetMorph >= 0.85) {
      final pos = Offset(event.localPosition.x, event.localPosition.y);
      if ((pos - _portalScreenCenter).distance <= 120) {
        onPortalTriggered();
      }
    }
  }

  (Offset, double) _project(double wx, double wy, double wz) {
    final x = wx - 1.8;
    final y = wy - 1.3;
    final z = wz - 0.30;

    final cy = math.cos(_yaw);
    final sy = math.sin(_yaw);
    final x1 = x * cy - y * sy;
    final y1 = x * sy + y * cy;

    final cp = math.cos(_pitch);
    final sp = math.sin(_pitch);
    final y2 = y1 * cp - z * sp;
    final z2 = y1 * sp + z * cp;

    const focal = 12.0;
    final scale = focal / (focal - y2);
    final unit = (math.min(size.x, size.y) / 6.0).clamp(38.0, 74.0);
    final u = size.x * 0.5 + x1 * scale * unit;
    final v = size.y * 0.56 - z2 * scale * unit;
    return (Offset(u, v), y2);
  }

  _Quad3D _makeQuad(
    List<(double, double, double)> pts, {
    required Color fill,
    required Color stroke,
    String? label,
    String? sublabel,
    Color labelColor = ExplainColors.stageInk,
    double strokeWidth = 1.3,
  }) {
    final screenPts = <Offset>[];
    var zSum = 0.0;
    for (final (px, py, pz) in pts) {
      final (off, cz) = _project(px, py, pz);
      screenPts.add(off);
      zSum += cz;
    }
    return _Quad3D(
      corners: screenPts,
      fill: fill,
      stroke: stroke,
      camZ: zSum / pts.length,
      label: label,
      sublabel: sublabel,
      labelColor: labelColor,
      strokeWidth: strokeWidth,
    );
  }

  @override
  void render(Canvas canvas) {
    super.render(canvas);
    if (size.x <= 0 || size.y <= 0) return;

    // Continuous smooth phase parameters from `_morph` in [0, 1]
    final volumeT = (_morph / 0.33).clamp(0.0, 1.0);
    final joinT = ((_morph - 0.33) / 0.34).clamp(0.0, 1.0);
    final filterT = ((_morph - 0.67) / 0.33).clamp(0.0, 1.0);

    final quads = <_Quad3D>[];

    // 1. Spreadsheet A (`Critters` plane along X)
    for (var i = 0; i < critters.length; i++) {
      final c = critters[i];
      final hasMatch = snacks.any((s) => s.id == c.snackId);
      final dim = hasMatch ? 0.0 : joinT * 0.7;
      quads.add(
        _makeQuad(
          <(double, double, double)>[
            (i + 0.05, -0.92, 0),
            (i + 0.95, -0.92, 0),
            (i + 0.95, -0.14, 0),
            (i + 0.05, -0.14, 0),
          ],
          fill: ExplainColors.teal.withValues(alpha: 0.44 * (1 - dim)),
          stroke: ExplainColors.cyanGlow.withValues(alpha: 1 - dim * 0.8),
          label: c.name,
          sublabel: 'snack #${c.snackId}',
          labelColor:
              ExplainColors.stageInk.withValues(alpha: 1 - dim * 0.7),
        ),
      );
    }

    // 2. Spreadsheet B (`Snacks` upright plane along Y)
    for (var j = 0; j < snacks.length; j++) {
      final s = snacks[j];
      final hasMatch = critters.any((c) => c.snackId == s.id);
      final dim = (!hasMatch ? joinT * 0.7 : 0.0) +
          (s.spicy ? filterT * 0.65 : 0.0);
      final d = dim.clamp(0.0, 0.78);
      quads.add(
        _makeQuad(
          <(double, double, double)>[
            (-0.22, j + 0.06, 0.0),
            (-0.22, j + 0.94, 0.0),
            (-0.22, j + 0.94, 0.96),
            (-0.22, j + 0.06, 0.96),
          ],
          fill: ExplainColors.axolotlPink.withValues(alpha: 0.34 * (1 - d)),
          stroke: ExplainColors.axolotlPink.withValues(alpha: 1 - d * 0.8),
          label: s.name,
          sublabel: s.spicy ? '#${s.id} · spicy' : '#${s.id} · mild',
          labelColor: ExplainColors.stageInk.withValues(alpha: 1 - d * 0.7),
        ),
      );
    }

    // 3. 3D Volume / Intersection / Filtered Tiles
    var portalX = 0.0;
    var portalY = 0.0;
    var portalCount = 0;

    if (volumeT > 0.03) {
      final pulse =
          reducedMotion ? 1.0 : 0.90 + 0.10 * math.sin(_clock * 4.2);

      for (var i = 0; i < critters.length; i++) {
        for (var j = 0; j < snacks.length; j++) {
          final c = critters[i];
          final s = snacks[j];
          final isMatch = c.snackId == s.id;
          final survives = isMatch && !s.spicy;

          // Smooth height & opacity morph!
          double zBase;
          double alpha;
          Color fillColor;
          Color strokeColor;
          String? label;
          double strokeW = 1.2;

          if (!isMatch) {
            // Puff up into 3D volume, then sink & fade during INNER JOIN
            zBase = 0.22 * volumeT * (1 - joinT) - 0.22 * joinT;
            alpha = volumeT * (1 - 0.86 * joinT);
            fillColor = ExplainColors.stageTeal.withValues(alpha: 0.20 * alpha);
            strokeColor = ExplainColors.stageTeal.withValues(alpha: 0.55 * alpha);
            label = joinT < 0.45 ? '×' : null;
          } else if (!survives) {
            // Matches INNER JOIN, then gets sliced out by WHERE spicy=false
            zBase = 0.22 * volumeT + 0.24 * joinT - 0.36 * filterT;
            alpha = volumeT * (1 - 0.65 * filterT);
            fillColor = Color.lerp(
              ExplainColors.cyanGlow.withValues(alpha: 0.34 * alpha),
              ExplainColors.stageCoral.withValues(alpha: 0.20 * alpha),
              filterT,
            )!;
            strokeColor = Color.lerp(
              ExplainColors.cyanGlow,
              ExplainColors.stageCoral,
              filterT,
            )!
                .withValues(alpha: alpha);
            label = filterT > 0.6 ? 'spicy!' : '${c.name}\n+ ${s.name}';
            strokeW = 1.8;
          } else {
            // Golden winner! Rises proudly above the plane
            zBase = 0.22 * volumeT + 0.24 * joinT + 0.24 * filterT;
            alpha = volumeT;
            fillColor = Color.lerp(
              ExplainColors.cyanGlow.withValues(alpha: 0.34 * alpha),
              ExplainColors.stageGold.withValues(alpha: 0.38 * alpha * pulse),
              filterT,
            )!;
            strokeColor = Color.lerp(
              ExplainColors.cyanGlow,
              ExplainColors.stageGold,
              filterT,
            )!;
            label = '${c.name}\n+ ${s.name}';
            strokeW = 1.8 + 1.0 * filterT;
          }

          final quad = _makeQuad(
            <(double, double, double)>[
              (i + 0.08, j + 0.08, zBase),
              (i + 0.92, j + 0.08, zBase),
              (i + 0.92, j + 0.92, zBase),
              (i + 0.08, j + 0.92, zBase),
            ],
            fill: fillColor,
            stroke: strokeColor,
            label: label,
            strokeWidth: strokeW,
          );
          quads.add(quad);

          if (survives && filterT > 0.5) {
            portalX +=
                quad.corners.fold(0.0, (a, b) => a + b.dx) / quad.corners.length;
            portalY +=
                quad.corners.fold(0.0, (a, b) => a + b.dy) / quad.corners.length;
            portalCount++;
          }
        }
      }
    }

    // 4. Translucent amber WHERE glass pane sliding in during filterT
    if (filterT > 0.04) {
      final yGlass = 0.0 + 1.0 * filterT;
      for (var i = 0; i < critters.length; i++) {
        quads.add(
          _makeQuad(
            <(double, double, double)>[
              (i.toDouble(), yGlass, -0.22),
              (i + 1.0, yGlass, -0.22),
              (i + 1.0, yGlass, 1.05),
              (i.toDouble(), yGlass, 1.05),
            ],
            fill: ExplainColors.stageGold.withValues(alpha: 0.14 * filterT),
            stroke: ExplainColors.stageGold.withValues(alpha: 0.78 * filterT),
            strokeWidth: 1.5,
          ),
        );
      }
    }

    if (portalCount > 0) {
      _portalScreenCenter = Offset(portalX / portalCount, portalY / portalCount);
    }

    quads.sort((a, b) => a.camZ.compareTo(b.camZ));

    final path = Path();
    for (final q in quads) {
      path
        ..reset()
        ..moveTo(q.corners[0].dx, q.corners[0].dy)
        ..lineTo(q.corners[1].dx, q.corners[1].dy)
        ..lineTo(q.corners[2].dx, q.corners[2].dy)
        ..lineTo(q.corners[3].dx, q.corners[3].dy)
        ..close();

      canvas.drawPath(path, Paint()..color = q.fill);
      canvas.drawPath(
        path,
        Paint()
          ..color = q.stroke
          ..style = PaintingStyle.stroke
          ..strokeWidth = q.strokeWidth,
      );

      if (q.label != null) {
        final cx = q.corners.fold(0.0, (a, b) => a + b.dx) / 4.0;
        final cy = q.corners.fold(0.0, (a, b) => a + b.dy) / 4.0;
        final text = q.sublabel != null ? '${q.label}\n${q.sublabel}' : q.label!;
        final tp = TextPainter(
          text: TextSpan(
            text: text,
            style: TextStyle(
              color: q.labelColor,
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              height: 1.2,
            ),
          ),
          textAlign: TextAlign.center,
          textDirection: TextDirection.ltr,
        )..layout(maxWidth: 94);
        tp.paint(canvas, Offset(cx - tp.width / 2, cy - tp.height / 2));
      }
    }
  }
}
