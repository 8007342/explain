import 'package:flame/game.dart';
import 'package:flutter/material.dart';

import '../data/curriculum.dart';
import '../games/sql_planes_3d_game.dart';
import '../games/unit_sphere_astrolabe_game.dart';
import '../games/vector_arrows_game.dart';
import '../theme/explain_theme.dart';
import 'companions.dart';

/// Hosts the active slide's interactive Flame stage framed inside a workshop bezel,
/// synchronized with accessible Flutter controls, live readouts, and the
/// Concept-as-Portal progression trigger (zero generic "Next" button!).
class PlayableStageHost extends StatefulWidget {
  const PlayableStageHost({
    super.key,
    required this.slide,
    required this.reducedMotion,
    required this.hasNextSlide,
    required this.onSolvedChanged,
    required this.onAdvanceViaPortal,
    required this.onOpenNotes,
  });

  final ExplainSlide slide;
  final bool reducedMotion;
  final bool hasNextSlide;
  final ValueChanged<bool> onSolvedChanged;
  final VoidCallback onAdvanceViaPortal;
  final VoidCallback onOpenNotes;

  @override
  State<PlayableStageHost> createState() => _PlayableStageHostState();
}

class _PlayableStageHostState extends State<PlayableStageHost> {
  VectorArrowsGame? _vectorGame;
  SqlPlanes3dGame? _sqlGame;
  UnitSphereAstrolabeGame? _sphereGame;
  bool _reportedSolved = false;

  @override
  void initState() {
    super.initState();
    _initGameForSlide();
  }

  @override
  void didUpdateWidget(covariant PlayableStageHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.slide.id != widget.slide.id) {
      _disposeGames();
      _reportedSolved = false;
      _initGameForSlide();
    } else if (oldWidget.reducedMotion != widget.reducedMotion) {
      _vectorGame?.reducedMotion = widget.reducedMotion;
      _sqlGame?.reducedMotion = widget.reducedMotion;
      _sphereGame?.reducedMotion = widget.reducedMotion;
    }
  }

  void _initGameForSlide() {
    switch (widget.slide.stageKind) {
      case SlideStageKind.vectorScaleIntro:
        _vectorGame = VectorArrowsGame(
          mode: VectorStageMode.scaleIntro,
          reducedMotion: widget.reducedMotion,
          onPortalTriggered: _handlePortal,
        );
        _vectorGame!.stateNotifier.addListener(_onVectorChange);
      case SlideStageKind.vectorTipToTail:
        _vectorGame = VectorArrowsGame(
          mode: VectorStageMode.tipToTail,
          reducedMotion: widget.reducedMotion,
          onPortalTriggered: _handlePortal,
        );
        _vectorGame!.stateNotifier.addListener(_onVectorChange);
      case SlideStageKind.vectorBasisSpan:
        _vectorGame = VectorArrowsGame(
          mode: VectorStageMode.basisSpan,
          reducedMotion: widget.reducedMotion,
          onPortalTriggered: _handlePortal,
        );
        _vectorGame!.stateNotifier.addListener(_onVectorChange);
      case SlideStageKind.sqlPlanes3d:
        _sqlGame = SqlPlanes3dGame(
          reducedMotion: widget.reducedMotion,
          onPortalTriggered: _handlePortal,
        );
        _sqlGame!.stateNotifier.addListener(_onSqlChange);
      case SlideStageKind.unitSphereAstrolabe:
        _sphereGame = UnitSphereAstrolabeGame(
          reducedMotion: widget.reducedMotion,
          onPortalTriggered: _handlePortal,
        );
        _sphereGame!.stateNotifier.addListener(_onSphereChange);
      case SlideStageKind.roadmapPreview:
        break;
    }
  }

  void _onVectorChange() {
    final s = _vectorGame?.stateNotifier.value;
    if (s != null && s.solved && !_reportedSolved) {
      _reportedSolved = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onSolvedChanged(true);
      });
    }
  }

  void _onSqlChange() {
    final s = _sqlGame?.stateNotifier.value;
    if (s != null && s.solved && !_reportedSolved) {
      _reportedSolved = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onSolvedChanged(true);
      });
    }
  }

  void _onSphereChange() {
    final s = _sphereGame?.stateNotifier.value;
    if (s != null && s.solved && !_reportedSolved) {
      _reportedSolved = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onSolvedChanged(true);
      });
    }
  }

  void _handlePortal() {
    if (widget.hasNextSlide) {
      widget.onAdvanceViaPortal();
    }
  }

  void _disposeGames() {
    _vectorGame?.stateNotifier.removeListener(_onVectorChange);
    _sqlGame?.stateNotifier.removeListener(_onSqlChange);
    _sphereGame?.stateNotifier.removeListener(_onSphereChange);
    _vectorGame = null;
    _sqlGame = null;
    _sphereGame = null;
  }

  @override
  void dispose() {
    _disposeGames();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pal = ExplainPalette.of(context);
    if (widget.slide.stageKind == SlideStageKind.roadmapPreview) {
      return _buildRoadmapPreviewCard(pal);
    }

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: pal.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: pal.border),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: pal.isDark ? 0.25 : 0.06),
            blurRadius: 24,
            offset: const Offset(0, 12),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          // Dark `#102B2E` "Inside Mācron's Screen" Flame Stage
          ClipRRect(
            borderRadius: BorderRadius.circular(10),
            child: SizedBox(
              height: 360,
              child: Stack(
                children: [
                  Positioned.fill(child: _buildFlameWidget()),
                  Positioned(
                    top: 10,
                    left: 10,
                    child: _stageHudBadge(),
                  ),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: _buildWatchTlatoaniPill(),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 12),
          _buildInteractiveControlStrip(pal),
        ],
      ),
    );
  }

  Widget _buildFlameWidget() {
    if (_vectorGame != null) {
      return GameWidget<VectorArrowsGame>(
        key: ValueKey<String>('vec-${widget.slide.id}'),
        game: _vectorGame!,
      );
    }
    if (_sqlGame != null) {
      return GameWidget<SqlPlanes3dGame>(
        key: ValueKey<String>('sql-${widget.slide.id}'),
        game: _sqlGame!,
      );
    }
    if (_sphereGame != null) {
      return GameWidget<UnitSphereAstrolabeGame>(
        key: ValueKey<String>('sphere-${widget.slide.id}'),
        game: _sphereGame!,
      );
    }
    return const SizedBox.shrink();
  }

  Widget _stageHudBadge() {
    final text = switch (widget.slide.stageKind) {
      SlideStageKind.vectorScaleIntro => 'DRAG TIP OR SLIDE c  ·  TARGET (4, 2)',
      SlideStageKind.vectorTipToTail =>
        'DRAG PINK TAIL TO CYAN TIP  ·  TARGET (5, 3)',
      SlideStageKind.vectorBasisSpan => 'TUNE KNOBS (a, b)  ·  TARGET (1, 3)',
      SlideStageKind.sqlPlanes3d => 'DRAG TO ORBIT 3D  ·  RUN SQL PIPELINE',
      SlideStageKind.unitSphereAstrolabe =>
        'DRAG TO ORBIT GLOBE  ·  STEER TO KAYAK',
      SlideStageKind.roadmapPreview => '',
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: ExplainColors.stageRecess.withValues(alpha: 0.86),
        borderRadius: BorderRadius.circular(999),
        border: Border.all(color: ExplainColors.stageGrid),
      ),
      child: Text(
        text,
        style: ExplainTypography.mono(
          size: 11,
          color: ExplainColors.stageTeal,
          tabular: false,
        ),
      ),
    );
  }

  Widget _buildWatchTlatoaniPill() {
    return Tooltip(
      message: 'Watch Tlatoāni demonstrate this concept live',
      child: TextButton.icon(
        onPressed: () {
          _vectorGame?.runTlatoaniDemo();
          _sqlGame?.runTlatoaniDemo();
          _sphereGame?.runTlatoaniDemo();
        },
        style: TextButton.styleFrom(
          backgroundColor: ExplainColors.stageRecess.withValues(alpha: 0.88),
          foregroundColor: ExplainColors.stageInk,
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 8),
          side: BorderSide(
            color: ExplainColors.axolotlPink.withValues(alpha: 0.55),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
        ),
        icon: const Icon(
          Icons.auto_fix_high,
          size: 15,
          color: ExplainColors.axolotlPink,
        ),
        label: const Text(
          'Watch Tlatoāni try',
          style: TextStyle(fontSize: 12, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Widget _buildInteractiveControlStrip(ExplainPalette pal) {
    if (_vectorGame != null) {
      return ValueListenableBuilder<VectorStageSnapshot>(
        valueListenable: _vectorGame!.stateNotifier,
        builder: (context, snap, _) => _buildVectorControls(pal, snap),
      );
    }
    if (_sqlGame != null) {
      return ValueListenableBuilder<SqlPlanesSnapshot>(
        valueListenable: _sqlGame!.stateNotifier,
        builder: (context, snap, _) => _buildSqlControls(pal, snap),
      );
    }
    if (_sphereGame != null) {
      return ValueListenableBuilder<AstrolabeSnapshot>(
        valueListenable: _sphereGame!.stateNotifier,
        builder: (context, snap, _) => _buildSphereControls(pal, snap),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildVectorControls(ExplainPalette pal, VectorStageSnapshot snap) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        if (snap.mode == VectorStageMode.scaleIntro) ...[
          Row(
            children: [
              _vectorChip(
                'c · [2, 1] = [${(2 * snap.scalarC).toStringAsFixed(1)}, ${(1 * snap.scalarC).toStringAsFixed(1)}]',
                pal.accentTeal,
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Slider(
                  value: snap.scalarC.clamp(-1.0, 2.5),
                  min: -1.0,
                  max: 2.5,
                  divisions: 35,
                  label: 'c = ${snap.scalarC.toStringAsFixed(1)}',
                  onChanged: _vectorGame!.setScalarC,
                ),
              ),
              Text(
                'c = ${snap.scalarC.toStringAsFixed(1)}',
                style: ExplainTypography.mono(size: 13, color: pal.ink),
              ),
            ],
          ),
        ] else if (snap.mode == VectorStageMode.tipToTail) ...[
          Wrap(
            spacing: 10,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text('Array:', style: ExplainTypography.eyebrow(color: pal.muted)),
              _vectorChip(
                'arrow₁ = [${snap.arrow1.dx.toStringAsFixed(1)}, ${snap.arrow1.dy.toStringAsFixed(1)}]',
                pal.accentTeal,
              ),
              _vectorChip(
                'arrow₂ = [${snap.arrow2Vec.dx.toStringAsFixed(1)}, ${snap.arrow2Vec.dy.toStringAsFixed(1)}]',
                pal.accentCoral,
              ),
              if (snap.chained)
                _vectorChip(
                  'sum = [${(snap.arrow1.dx + snap.arrow2Vec.dx).toStringAsFixed(1)}, ${(snap.arrow1.dy + snap.arrow2Vec.dy).toStringAsFixed(1)}]',
                  ExplainColors.stageGold,
                ),
              if (!snap.chained)
                FilledButton.tonalIcon(
                  onPressed: _vectorGame!.chainTipToTail,
                  icon: const Icon(Icons.link, size: 17),
                  label: const Text('Chain Tip-to-Tail'),
                )
              else
                OutlinedButton.icon(
                  onPressed: _vectorGame!.resetStage,
                  icon: const Icon(Icons.refresh, size: 16),
                  label: const Text('Unchain'),
                ),
            ],
          ),
        ] else ...[
          Wrap(
            spacing: 14,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              SizedBox(
                width: 220,
                child: Row(
                  children: [
                    Text(
                      'a = ${snap.knobA.toStringAsFixed(1)}',
                      style: ExplainTypography.mono(
                        size: 12.5,
                        color: pal.accentTeal,
                      ),
                    ),
                    Expanded(
                      child: Slider(
                        value: snap.knobA,
                        min: -2.0,
                        max: 2.0,
                        divisions: 40,
                        onChanged: (v) => _vectorGame!.setKnobs(a: v),
                      ),
                    ),
                  ],
                ),
              ),
              SizedBox(
                width: 220,
                child: Row(
                  children: [
                    Text(
                      'b = ${snap.knobB.toStringAsFixed(1)}',
                      style: ExplainTypography.mono(
                        size: 12.5,
                        color: pal.accentCoral,
                      ),
                    ),
                    Expanded(
                      child: Slider(
                        value: snap.knobB,
                        min: -2.0,
                        max: 2.0,
                        divisions: 40,
                        onChanged: (v) => _vectorGame!.setKnobs(b: v),
                      ),
                    ),
                  ],
                ),
              ),
              OutlinedButton.icon(
                onPressed: _vectorGame!.toggleCollapseBasis,
                icon: Icon(
                  snap.collapsedBasis ? Icons.unfold_more : Icons.compress,
                  size: 17,
                ),
                label: Text(
                  snap.collapsedBasis
                      ? 'Restore 2D Basis'
                      : 'Collapse Test (1D)',
                ),
              ),
            ],
          ),
        ],
        if (snap.solved && widget.hasNextSlide) ...[
          const SizedBox(height: 10),
          _buildPortalBanner(pal, snap.portalLabel),
        ],
      ],
    );
  }

  Widget _buildSqlControls(ExplainPalette pal, SqlPlanesSnapshot snap) {
    const stepLabels = <(SqlPlaneStep, String)>[
      (SqlPlaneStep.tableA, '1. FROM critters'),
      (SqlPlaneStep.tableAB, '2. + snacks plane'),
      (SqlPlaneStep.crossJoin, '3. CROSS JOIN (12)'),
      (SqlPlaneStep.innerJoin, '4. INNER JOIN (3)'),
      (SqlPlaneStep.whereFiltered, '5. WHERE spicy=false (2)'),
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: pal.codeSurface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(color: pal.border),
          ),
          child: Row(
            children: [
              Expanded(
                child: Text(
                  snap.sqlPreview,
                  style: ExplainTypography.mono(
                    size: 12.5,
                    color: pal.isDark ? ExplainColors.cyanGlow : pal.ink,
                  ),
                ),
              ),
              const SizedBox(width: 10),
              Container(
                padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                decoration: BoxDecoration(
                  color: ExplainColors.ink,
                  borderRadius: BorderRadius.circular(999),
                ),
                child: Text(
                  '${snap.survivingRows} rows',
                  style: ExplainTypography.mono(
                    size: 11.5,
                    color: ExplainColors.cyanGlow,
                  ),
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (final (step, label) in stepLabels)
              ChoiceChip(
                label: Text(label),
                selected: snap.step == step,
                selectedColor: pal.portalBg,
                labelStyle: TextStyle(
                  fontSize: 12.5,
                  fontWeight: FontWeight.w600,
                  color: snap.step == step ? pal.portalFg : pal.ink,
                ),
                onSelected: (_) => _sqlGame!.setStep(step),
              ),
            const SizedBox(width: 4),
            OutlinedButton(
              onPressed: () => _sqlGame!.setCameraPreset('iso'),
              child: const Text('Iso'),
            ),
            OutlinedButton(
              onPressed: () => _sqlGame!.setCameraPreset('top'),
              child: const Text('Top'),
            ),
            OutlinedButton(
              onPressed: () => _sqlGame!.setCameraPreset('side'),
              child: const Text('Side'),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Text(
          snap.hoveredSummary,
          style: ExplainTypography.body(size: 13.5, color: pal.muted),
        ),
        if (snap.solved && widget.hasNextSlide) ...[
          const SizedBox(height: 10),
          _buildPortalBanner(
            pal,
            'Cross the 2 matching rows into the Unit Sphere →',
          ),
        ],
      ],
    );
  }

  Widget _buildSphereControls(ExplainPalette pal, AstrolabeSnapshot snap) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Container(
          padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 10),
          decoration: BoxDecoration(
            color: snap.contradictionMode
                ? pal.accentCoral.withValues(alpha: 0.14)
                : pal.codeSurface,
            borderRadius: BorderRadius.circular(8),
            border: Border.all(
              color: snap.contradictionMode ? pal.accentCoral : pal.border,
            ),
          ),
          child: Wrap(
            spacing: 12,
            runSpacing: 6,
            alignment: WrapAlignment.spaceBetween,
            crossAxisAlignment: WrapCrossAlignment.center,
            children: [
              Text(
                snap.contradictionMode
                    ? 'Contradictory dials → Empty Intersection!  ${snap.nearestConcept}'
                    : 'Nearest vector on r=1 sphere: ${snap.nearestConcept}  (cos θ = ${snap.nearestCosine.toStringAsFixed(2)})',
                style: ExplainTypography.mono(
                  size: 12.5,
                  color: snap.contradictionMode
                      ? pal.accentCoral
                      : (pal.isDark ? ExplainColors.cyanGlow : pal.ink),
                ),
              ),
              OutlinedButton.icon(
                onPressed: _sphereGame!.toggleContradiction,
                icon: Icon(
                  snap.contradictionMode
                      ? Icons.healing
                      : Icons.warning_amber_rounded,
                  size: 16,
                  color: pal.accentCoral,
                ),
                label: Text(
                  snap.contradictionMode
                      ? 'Resolve Contradiction'
                      : 'Trigger Hallucination!',
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        // Three discrete, wildly unrelated AI-weight Concept Dials
        Wrap(
          spacing: 12,
          runSpacing: 10,
          children: [
            _dialColumn(
              pal: pal,
              title: 'DIAL 1 · WEIGHT #104',
              stops: UnitSphereAstrolabeGame.dial1Stops,
              selected: snap.vibeIndex,
              onSelect: (i) => _sphereGame!.setDials(vibe: i),
            ),
            _dialColumn(
              pal: pal,
              title: 'DIAL 2 · WEIGHT #287',
              stops: UnitSphereAstrolabeGame.dial2Stops,
              selected: snap.physicsIndex,
              onSelect: (i) => _sphereGame!.setDials(physics: i),
            ),
            _dialColumn(
              pal: pal,
              title: 'DIAL 3 · WEIGHT #719',
              stops: UnitSphereAstrolabeGame.dial3Stops,
              selected: snap.wordplayIndex,
              onSelect: (i) => _sphereGame!.setDials(wordplay: i),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            Text(
              'HORIZON-LOCKED ZOOM (~1/3 GLOBE KEPT IN VIEW):',
              style: ExplainTypography.eyebrow(color: pal.muted),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Slider(
                value: snap.zoom,
                min: 0.0,
                max: 1.0,
                onChanged: _sphereGame!.setZoom,
              ),
            ),
            Text(
              '${(snap.zoom * 100).round()}%',
              style: ExplainTypography.mono(size: 12.5, color: pal.ink),
            ),
          ],
        ),
        if (snap.solved && widget.hasNextSlide) ...[
          const SizedBox(height: 10),
          _buildPortalBanner(pal, 'Kayak unlocked! Explore Upcoming Chapters →'),
        ],
      ],
    );
  }

  Widget _dialColumn({
    required ExplainPalette pal,
    required String title,
    required List<String> stops,
    required int selected,
    required ValueChanged<int> onSelect,
  }) {
    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: pal.cardElevated,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: pal.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(title, style: ExplainTypography.eyebrow(color: pal.accentTeal)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            runSpacing: 6,
            children: [
              for (var i = 0; i < stops.length; i++)
                ChoiceChip(
                  label: Text(stops[i]),
                  selected: selected == i,
                  selectedColor: pal.portalBg,
                  labelStyle: TextStyle(
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                    color: selected == i ? pal.portalFg : pal.ink,
                  ),
                  onSelected: (_) => onSelect(i),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _vectorChip(String text, Color accent) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: accent.withValues(alpha: 0.50)),
      ),
      child: Text(
        text,
        style: ExplainTypography.mono(size: 12.5, color: accent),
      ),
    );
  }

  Widget _buildPortalBanner(ExplainPalette pal, String label) {
    return Material(
      color: pal.portalBg,
      borderRadius: BorderRadius.circular(10),
      child: InkWell(
        onTap: _handlePortal,
        borderRadius: BorderRadius.circular(10),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 13),
          child: Row(
            children: [
              const Icon(
                Icons.auto_awesome,
                color: ExplainColors.stageGold,
                size: 20,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  label,
                  style: ExplainTypography.body(
                    size: 14.5,
                    weight: FontWeight.w700,
                    color: pal.portalFg,
                    height: 1.25,
                  ),
                ),
              ),
              const Icon(
                Icons.arrow_forward_rounded,
                color: ExplainColors.cyanGlow,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildRoadmapPreviewCard(ExplainPalette pal) {
    return Container(
      padding: const EdgeInsets.all(22),
      decoration: BoxDecoration(
        color: pal.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: pal.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              const TlatoaniAvatar(size: 46, mood: TlatoaniMood.smiling),
              const SizedBox(width: 10),
              const MacronAvatar(size: 42, mood: MacronMood.focused),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'PLAYABLE FLAME STAGE IN PREPARATION',
                      style: ExplainTypography.eyebrow(color: pal.accentTeal),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      'Tlatoāni’s Notes, formal equations, misconception checks, and verified citations for this chapter are already live!',
                      style: ExplainTypography.body(size: 14.5, color: pal.ink),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          Wrap(
            spacing: 10,
            runSpacing: 8,
            children: [
              FilledButton.icon(
                onPressed: widget.onOpenNotes,
                icon: const Icon(Icons.menu_book_outlined, size: 18),
                label: const Text('Read Tlatoāni’s Notes & Citations'),
              ),
              if (widget.hasNextSlide)
                OutlinedButton.icon(
                  onPressed: widget.onAdvanceViaPortal,
                  icon: const Icon(Icons.explore_outlined, size: 18),
                  label: const Text('Peek Next Chapter'),
                ),
            ],
          ),
        ],
      ),
    );
  }
}
