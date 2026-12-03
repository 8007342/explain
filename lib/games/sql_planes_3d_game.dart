import 'dart:math' as math;

import 'package:flame/events.dart';
import 'package:flame/game.dart';
import 'package:flutter/material.dart';

import '../theme/explain_theme.dart';

enum SqlPlaneStep {
  tableA,
  tableAB,
  crossJoin,
  innerJoin,
  whereFiltered,
}

class SqlPlanesSnapshot {
  const SqlPlanesSnapshot({
    required this.step,
    required this.survivingRows,
    required this.solved,
    required this.sqlPreview,
    required this.hoveredSummary,
  });

  final SqlPlaneStep step;
  final int survivingRows;
  final bool solved;
  final String sqlPreview;
  final String hoveredSummary;
}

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

/// Pure-Dart 3D-projected Flame visualizer for SQL Tables as Planes in 3D Space:
/// - Plane A (`critters`) along X
/// - Perpendicular Plane B (`snacks`) along Y
/// - Cartesian product (`CROSS JOIN`) sweeping 12 tiles
/// - `INNER JOIN` collapsing to the 3 matching intersection tiles
/// - `WHERE spicy = false` slicing plane carving out the 2 glowing portal tiles!
class SqlPlanes3dGame extends FlameGame with DragCallbacks, TapCallbacks {
  SqlPlanes3dGame({
    required this.reducedMotion,
    required this.onPortalTriggered,
  });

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

  final ValueNotifier<SqlPlanesSnapshot> stateNotifier =
      ValueNotifier<SqlPlanesSnapshot>(
    const SqlPlanesSnapshot(
      step: SqlPlaneStep.tableA,
      survivingRows: 4,
      solved: false,
      sqlPreview: 'SELECT * FROM critters',
      hoveredSummary: 'Drag anywhere to orbit the 3D tables!',
    ),
  );

  SqlPlaneStep _step = SqlPlaneStep.tableA;
  double _yaw = -0.68;
  double _pitch = 0.56;
  double _targetYaw = -0.68;
  double _targetPitch = 0.56;
  double _clock = 0;

  bool _demoRunning = false;
  double _demoTimer = 0;

  // Cached portal screen polygon center for tap-to-advance
  Offset _portalScreenCenter = Offset.zero;

  @override
  Color backgroundColor() => ExplainColors.stageCanvas;

  void setStep(SqlPlaneStep step) {
    _demoRunning = false;
    _step = step;
    _emit();
  }

  void setCameraPreset(String preset) {
    switch (preset) {
      case 'top':
        _targetYaw = -0.10;
        _targetPitch = 1.24;
      case 'side':
        _targetYaw = -1.32;
        _targetPitch = 0.34;
      default:
        _targetYaw = -0.68;
        _targetPitch = 0.56;
    }
  }

  void runTlatoaniDemo() {
    if (reducedMotion) {
      _step = SqlPlaneStep.whereFiltered;
      _emit();
      return;
    }
    _demoRunning = true;
    _demoTimer = 0;
    _step = SqlPlaneStep.tableA;
    _emit();
  }

  void _emit() {
    final (rows, sql, summary) = switch (_step) {
      SqlPlaneStep.tableA => (
          4,
          'SELECT * FROM critters',
          'Plane A holds 4 critters along X. Add the perpendicular snacks table next!',
        ),
      SqlPlaneStep.tableAB => (
          7,
          'FROM critters, snacks  (two perpendicular planes)',
          'Two finite planes meet at a corner. Extrude them with CROSS JOIN to see all 12 pairs!',
        ),
      SqlPlaneStep.crossJoin => (
          12,
          'SELECT * FROM critters CROSS JOIN snacks',
          '4 × 3 = 12 candidate pairs fill the grid! Now apply INNER JOIN to match snack keys.',
        ),
      SqlPlaneStep.innerJoin => (
          3,
          'FROM critters INNER JOIN snacks ON critters.snack = snacks.id',
          '9 mismatches vanish (including Quetzal & Nopal). 3 matches remain—now slice with WHERE!',
        ),
      SqlPlaneStep.whereFiltered => (
          2,
          'FROM critters INNER JOIN snacks ON critters.snack = snacks.id WHERE spicy = false',
          '2 golden tiles survived: (Mācron, Cacao) & (Capybara, Cacao). Tap them to step forward!',
        ),
    };

    stateNotifier.value = SqlPlanesSnapshot(
      step: _step,
      survivingRows: rows,
      solved: _step == SqlPlaneStep.whereFiltered,
      sqlPreview: sql,
      hoveredSummary: summary,
    );
  }

  @override
  void update(double dt) {
    super.update(dt);
    _clock += dt;

    final alpha = reducedMotion ? 1.0 : 1.0 - math.exp(-12.0 * dt);
    _yaw += (_targetYaw - _yaw) * alpha;
    _pitch += (_targetPitch - _pitch) * alpha;

    if (_demoRunning) {
      _demoTimer += dt;
      final idx = (_demoTimer / 0.75).floor().clamp(0, 4);
      final target = SqlPlaneStep.values[idx];
      if (target != _step) {
        _step = target;
        _emit();
      }
      if (idx == 4) {
        _demoRunning = false;
      }
    }
  }

  @override
  void onDragUpdate(DragUpdateEvent event) {
    _targetYaw += event.localDelta.x * 0.0085;
    _targetPitch = (_targetPitch + event.localDelta.y * 0.0075).clamp(0.24, 1.32);
  }

  @override
  void onTapDown(TapDownEvent event) {
    if (_step == SqlPlaneStep.whereFiltered) {
      final pos = Offset(event.localPosition.x, event.localPosition.y);
      if ((pos - _portalScreenCenter).distance <= 115) {
        onPortalTriggered();
      }
    }
  }

  // Weak-perspective 3D projection: world (x, y, z) -> (screen Offset, camera Z)
  (Offset, double) _project(double wx, double wy, double wz) {
    // Center around (1.8, 1.3, 0.3)
    final x = wx - 1.8;
    final y = wy - 1.3;
    final z = wz - 0.25;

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
    final unit = (math.min(size.x, size.y) / 6.2).clamp(38.0, 74.0);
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

    final quads = <_Quad3D>[];

    // 1. Plane A: `critters` header strip along X (y = -0.95..-0.15, z = 0)
    for (var i = 0; i < critters.length; i++) {
      final c = critters[i];
      final hasMatch = snacks.any((s) => s.id == c.snackId);
      final dimmed = _step.index >= SqlPlaneStep.innerJoin.index && !hasMatch;
      quads.add(
        _makeQuad(
          <(double, double, double)>[
            (i + 0.05, -0.92, 0),
            (i + 0.95, -0.92, 0),
            (i + 0.95, -0.14, 0),
            (i + 0.05, -0.14, 0),
          ],
          fill: dimmed
              ? ExplainColors.stageGrid.withValues(alpha: 0.35)
              : ExplainColors.teal.withValues(alpha: 0.45),
          stroke: dimmed ? ExplainColors.stageGrid : ExplainColors.cyanGlow,
          label: c.name,
          sublabel: 'key=${c.snackId}',
          labelColor: dimmed ? ExplainColors.stageMuted : ExplainColors.stageInk,
        ),
      );
    }

    // 2. Plane B: perpendicular upright wall `snacks` along Y (x = -0.20, z = 0..0.95)
    if (_step.index >= SqlPlaneStep.tableAB.index) {
      for (var j = 0; j < snacks.length; j++) {
        final s = snacks[j];
        final hasMatch = critters.any((c) => c.snackId == s.id);
        final filteredOut =
            (_step == SqlPlaneStep.whereFiltered && s.spicy) ||
                (_step.index >= SqlPlaneStep.innerJoin.index && !hasMatch);
        quads.add(
          _makeQuad(
            <(double, double, double)>[
              (-0.22, j + 0.06, 0.0),
              (-0.22, j + 0.94, 0.0),
              (-0.22, j + 0.94, 0.96),
              (-0.22, j + 0.06, 0.96),
            ],
            fill: filteredOut
                ? ExplainColors.stageGrid.withValues(alpha: 0.25)
                : ExplainColors.axolotlPink.withValues(alpha: 0.34),
            stroke:
                filteredOut ? ExplainColors.stageGrid : ExplainColors.axolotlPink,
            label: s.name,
            sublabel: s.spicy ? 'id=${s.id} · spicy' : 'id=${s.id} · mild',
            labelColor:
                filteredOut ? ExplainColors.stageMuted : ExplainColors.stageInk,
          ),
        );
      }
    }

    // 3. Pre-split Cartesian / Join / WHERE cells (4 x 3 individual sub-tiles => zero Z-fighting!)
    var portalSumX = 0.0;
    var portalSumY = 0.0;
    var portalCount = 0;

    if (_step.index >= SqlPlaneStep.crossJoin.index) {
      final pulse =
          reducedMotion ? 1.0 : 0.88 + 0.12 * math.sin(_clock * 4.0);

      for (var i = 0; i < critters.length; i++) {
        for (var j = 0; j < snacks.length; j++) {
          final c = critters[i];
          final s = snacks[j];
          final isJoinMatch = c.snackId == s.id;
          final survivesWhere = isJoinMatch && !s.spicy;

          var zHeight = 0.0;
          Color fill;
          Color stroke;
          String? label;
          var strokeW = 1.1;

          if (_step == SqlPlaneStep.crossJoin) {
            fill = ExplainColors.stageTeal.withValues(alpha: 0.18);
            stroke = ExplainColors.stageTeal.withValues(alpha: 0.55);
            label = isJoinMatch ? 'match!' : '×';
          } else if (_step == SqlPlaneStep.innerJoin) {
            if (isJoinMatch) {
              zHeight = 0.42;
              fill = ExplainColors.cyanGlow.withValues(alpha: 0.36);
              stroke = ExplainColors.cyanGlow;
              label = '${c.name}\n+ ${s.name}';
              strokeW = 2.0;
            } else {
              zHeight = -0.18;
              fill = ExplainColors.stageGrid.withValues(alpha: 0.12);
              stroke = ExplainColors.stageGrid.withValues(alpha: 0.35);
            }
          } else {
            // WHERE spicy = false
            if (survivesWhere) {
              zHeight = 0.62;
              fill = ExplainColors.stageGold.withValues(alpha: 0.36 * pulse);
              stroke = ExplainColors.stageGold;
              label = '${c.name}\n+ ${s.name}';
              strokeW = 2.6;
            } else if (isJoinMatch) {
              zHeight = 0.05;
              fill = ExplainColors.stageCoral.withValues(alpha: 0.16);
              stroke = ExplainColors.stageCoral.withValues(alpha: 0.55);
              label = 'spicy!';
            } else {
              zHeight = -0.22;
              fill = ExplainColors.stageGrid.withValues(alpha: 0.08);
              stroke = ExplainColors.stageGrid.withValues(alpha: 0.25);
            }
          }

          final quad = _makeQuad(
            <(double, double, double)>[
              (i + 0.08, j + 0.08, zHeight),
              (i + 0.92, j + 0.08, zHeight),
              (i + 0.92, j + 0.92, zHeight),
              (i + 0.08, j + 0.92, zHeight),
            ],
            fill: fill,
            stroke: stroke,
            label: label,
            strokeWidth: strokeW,
          );
          quads.add(quad);

          if (_step == SqlPlaneStep.whereFiltered && survivesWhere) {
            final cx =
                quad.corners.fold(0.0, (a, b) => a + b.dx) / quad.corners.length;
            final cy =
                quad.corners.fold(0.0, (a, b) => a + b.dy) / quad.corners.length;
            portalSumX += cx;
            portalSumY += cy;
            portalCount++;
          }
        }
      }
    }

    // 4. Translucent amber WHERE slicing plane separating spicy (j=0) from mild (j>=1)
    if (_step == SqlPlaneStep.whereFiltered) {
      for (var i = 0; i < critters.length; i++) {
        quads.add(
          _makeQuad(
            <(double, double, double)>[
              (i.toDouble(), 1.0, -0.25),
              (i + 1.0, 1.0, -0.25),
              (i + 1.0, 1.0, 1.05),
              (i.toDouble(), 1.0, 1.05),
            ],
            fill: ExplainColors.stageGold.withValues(alpha: 0.14),
            stroke: ExplainColors.stageGold.withValues(alpha: 0.72),
            strokeWidth: 1.5,
          ),
        );
      }
    }

    if (portalCount > 0) {
      _portalScreenCenter =
          Offset(portalSumX / portalCount, portalSumY / portalCount);
    }

    // Painter's algorithm sort: back-to-front by camera depth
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
