import 'package:flame/game.dart';
import 'package:flutter/material.dart';

import '../data/curriculum.dart';
import '../games/kids_lunchbags_game.dart';
import '../games/lamport_git_dag_game.dart';
import '../games/linear_algebra_game.dart';
import '../games/lln_universes_game.dart';
import '../games/markov_islands_game.dart';
import '../games/neural_char_game.dart';
import '../games/neural_scale_game.dart';
import '../games/prompt_steering_capstone_game.dart';
import '../games/sql_planes_3d_game.dart';
import '../games/unit_sphere_astrolabe_game.dart';
import '../games/vector_arrows_game.dart';
import '../theme/explain_theme.dart';

/// Full-height zero-scroll Flame stage host powering ALL 16 playable slides!
/// Expands cleanly inside 100vw × 100vh with:
/// - `Expanded` Flame canvas ("Inside Mācron's Screen")
/// - Floating golden Concept-as-Portal trigger once solved (zero layout jump!)
/// - Compact single-band symbolic control dock underneath
class PlayableStageHost extends StatefulWidget {
  const PlayableStageHost({
    super.key,
    required this.slide,
    required this.reducedMotion,
    required this.hasNextSlide,
    required this.onSolvedChanged,
    required this.onAdvanceViaPortal,
    required this.onRestartStory,
    required this.onOpenNotes,
  });

  final ExplainSlide slide;
  final bool reducedMotion;
  final bool hasNextSlide;
  final ValueChanged<bool> onSolvedChanged;
  final VoidCallback onAdvanceViaPortal;
  final VoidCallback onRestartStory;
  final VoidCallback onOpenNotes;

  @override
  State<PlayableStageHost> createState() => _PlayableStageHostState();
}

class _PlayableStageHostState extends State<PlayableStageHost> {
  LinearAlgebraGame? _linearGame;
  VectorArrowsGame? _vectorGame;
  NeuralCharGame? _neuralCharGame;
  NeuralScaleGame? _neuralScaleGame;
  KidsLunchbagsGame? _kidsGame;
  SqlPlanes3dGame? _sqlGame;
  UnitSphereAstrolabeGame? _sphereGame;
  LlnUniversesGame? _llnGame;
  MarkovIslandsGame? _markovGame;
  PromptSteeringCapstoneGame? _capstoneGame;
  LamportGitDagGame? _lamportGame;
  bool _reportedSolved = false;

  @override
  void initState() {
    super.initState();
    _initGame();
  }

  @override
  void didUpdateWidget(covariant PlayableStageHost oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.slide.id != widget.slide.id) {
      _disposeGames();
      _reportedSolved = false;
      _initGame();
    } else if (oldWidget.reducedMotion != widget.reducedMotion) {
      _linearGame?.reducedMotion = widget.reducedMotion;
      _vectorGame?.reducedMotion = widget.reducedMotion;
      _neuralCharGame?.reducedMotion = widget.reducedMotion;
      _neuralScaleGame?.reducedMotion = widget.reducedMotion;
      _kidsGame?.reducedMotion = widget.reducedMotion;
      _sqlGame?.reducedMotion = widget.reducedMotion;
      _sphereGame?.reducedMotion = widget.reducedMotion;
      _llnGame?.reducedMotion = widget.reducedMotion;
      _markovGame?.reducedMotion = widget.reducedMotion;
      _capstoneGame?.reducedMotion = widget.reducedMotion;
      _lamportGame?.reducedMotion = widget.reducedMotion;
    }
  }

  void _initGame() {
    switch (widget.slide.stageKind) {
      case SlideStageKind.linearPreservation:
        _linearGame = LinearAlgebraGame(
          mode: LinearAlgebraMode.preservation,
          reducedMotion: widget.reducedMotion,
          onPortalTriggered: _handlePortal,
        )..stateNotifier.addListener(_checkSolvedListener);
      case SlideStageKind.matrixGridWarp:
        _linearGame = LinearAlgebraGame(
          mode: LinearAlgebraMode.matrixWarp,
          reducedMotion: widget.reducedMotion,
          onPortalTriggered: _handlePortal,
        )..stateNotifier.addListener(_checkSolvedListener);
      case SlideStageKind.matrixChainOne:
        _linearGame = LinearAlgebraGame(
          mode: LinearAlgebraMode.matrixChain,
          reducedMotion: widget.reducedMotion,
          onPortalTriggered: _handlePortal,
        )..stateNotifier.addListener(_checkSolvedListener);
      case SlideStageKind.tensorsLadder:
        _linearGame = LinearAlgebraGame(
          mode: LinearAlgebraMode.tensorsLadder,
          reducedMotion: widget.reducedMotion,
          onPortalTriggered: _handlePortal,
        )..stateNotifier.addListener(_checkSolvedListener);
      case SlideStageKind.vectorScaleIntro:
        _vectorGame = VectorArrowsGame(
          mode: VectorStageMode.scaleIntro,
          reducedMotion: widget.reducedMotion,
          onPortalTriggered: _handlePortal,
        )..stateNotifier.addListener(_checkSolvedListener);
      case SlideStageKind.vectorTipToTail:
        _vectorGame = VectorArrowsGame(
          mode: VectorStageMode.tipToTail,
          reducedMotion: widget.reducedMotion,
          onPortalTriggered: _handlePortal,
        )..stateNotifier.addListener(_checkSolvedListener);
      case SlideStageKind.vectorBasisSpan:
        _vectorGame = VectorArrowsGame(
          mode: VectorStageMode.basisSpan,
          reducedMotion: widget.reducedMotion,
          onPortalTriggered: _handlePortal,
        )..stateNotifier.addListener(_checkSolvedListener);
      case SlideStageKind.neuralCharGrid:
        _neuralCharGame = NeuralCharGame(
          reducedMotion: widget.reducedMotion,
          onPortalTriggered: _handlePortal,
        )..stateNotifier.addListener(_checkSolvedListener);
      case SlideStageKind.neuralScaleCascade:
        _neuralScaleGame = NeuralScaleGame(
          reducedMotion: widget.reducedMotion,
          onPortalTriggered: _handlePortal,
        )..stateNotifier.addListener(_checkSolvedListener);
      case SlideStageKind.kidsLunchbags:
        _kidsGame = KidsLunchbagsGame(
          reducedMotion: widget.reducedMotion,
          onPortalTriggered: _handlePortal,
        )..stateNotifier.addListener(_checkSolvedListener);
      case SlideStageKind.spreadsheetsPlanes3d:
        _sqlGame = SqlPlanes3dGame(
          reducedMotion: widget.reducedMotion,
          onPortalTriggered: _handlePortal,
        )..stateNotifier.addListener(_checkSolvedListener);
      case SlideStageKind.unitSphereAstrolabe:
        _sphereGame = UnitSphereAstrolabeGame(
          reducedMotion: widget.reducedMotion,
          onPortalTriggered: _handlePortal,
        )..stateNotifier.addListener(_checkSolvedListener);
      case SlideStageKind.llnUniverses:
        _llnGame = LlnUniversesGame(
          reducedMotion: widget.reducedMotion,
          onPortalTriggered: _handlePortal,
        )..stateNotifier.addListener(_checkSolvedListener);
      case SlideStageKind.markovIslands:
        _markovGame = MarkovIslandsGame(
          reducedMotion: widget.reducedMotion,
          onPortalTriggered: _handlePortal,
        )..stateNotifier.addListener(_checkSolvedListener);
      case SlideStageKind.promptSteeringCapstone:
        _capstoneGame = PromptSteeringCapstoneGame(
          reducedMotion: widget.reducedMotion,
          onPortalTriggered: _handlePortal,
        )..stateNotifier.addListener(_checkSolvedListener);
      case SlideStageKind.lamportGitDag:
        _lamportGame = LamportGitDagGame(
          reducedMotion: widget.reducedMotion,
          onPortalTriggered: _handlePortal,
        )..stateNotifier.addListener(_checkSolvedListener);
    }
  }

  void _checkSolvedListener() {
    final solved = (_linearGame?.stateNotifier.value.solved ?? false) ||
        (_vectorGame?.stateNotifier.value.solved ?? false) ||
        (_neuralCharGame?.stateNotifier.value.solved ?? false) ||
        (_neuralScaleGame?.stateNotifier.value.solved ?? false) ||
        (_kidsGame?.stateNotifier.value.solved ?? false) ||
        (_sqlGame?.stateNotifier.value.solved ?? false) ||
        (_sphereGame?.stateNotifier.value.solved ?? false) ||
        (_llnGame?.stateNotifier.value.solved ?? false) ||
        (_markovGame?.stateNotifier.value.solved ?? false) ||
        (_capstoneGame?.stateNotifier.value.solved ?? false) ||
        (_lamportGame?.stateNotifier.value.solved ?? false);
    if (solved && !_reportedSolved) {
      _reportedSolved = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) widget.onSolvedChanged(true);
      });
    }
  }

  void _handlePortal() {
    if (widget.hasNextSlide) {
      widget.onAdvanceViaPortal();
    } else {
      widget.onRestartStory();
    }
  }

  void _disposeGames() {
    _linearGame?.stateNotifier.removeListener(_checkSolvedListener);
    _vectorGame?.stateNotifier.removeListener(_checkSolvedListener);
    _neuralCharGame?.stateNotifier.removeListener(_checkSolvedListener);
    _neuralScaleGame?.stateNotifier.removeListener(_checkSolvedListener);
    _kidsGame?.stateNotifier.removeListener(_checkSolvedListener);
    _sqlGame?.stateNotifier.removeListener(_checkSolvedListener);
    _sphereGame?.stateNotifier.removeListener(_checkSolvedListener);
    _llnGame?.stateNotifier.removeListener(_checkSolvedListener);
    _markovGame?.stateNotifier.removeListener(_checkSolvedListener);
    _capstoneGame?.stateNotifier.removeListener(_checkSolvedListener);
    _lamportGame?.stateNotifier.removeListener(_checkSolvedListener);
    _linearGame = null;
    _vectorGame = null;
    _neuralCharGame = null;
    _neuralScaleGame = null;
    _kidsGame = null;
    _sqlGame = null;
    _sphereGame = null;
    _llnGame = null;
    _markovGame = null;
    _capstoneGame = null;
    _lamportGame = null;
  }

  @override
  void dispose() {
    _disposeGames();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final pal = ExplainPalette.of(context);

    return Container(
      padding: const EdgeInsets.all(8),
      decoration: BoxDecoration(
        color: pal.card,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: pal.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Expanded(
            child: ClipRRect(
              borderRadius: BorderRadius.circular(10),
              child: Stack(
                children: [
                  Positioned.fill(child: _buildFlameCanvas()),
                  Positioned(top: 10, left: 10, child: _stageHudBadge()),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: _buildWatchTlatoaniPill(),
                  ),
                  Positioned(
                    left: 16,
                    right: 16,
                    bottom: 12,
                    child: _buildFloatingPortalIfSolved(pal),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(height: 8),
          _buildCompactControlDock(pal),
        ],
      ),
    );
  }

  Widget _buildFlameCanvas() {
    if (_linearGame != null) {
      return GameWidget<LinearAlgebraGame>(
        key: ValueKey<String>('lin-${widget.slide.id}'),
        game: _linearGame!,
      );
    }
    if (_vectorGame != null) {
      return GameWidget<VectorArrowsGame>(
        key: ValueKey<String>('vec-${widget.slide.id}'),
        game: _vectorGame!,
      );
    }
    if (_neuralCharGame != null) {
      return GameWidget<NeuralCharGame>(
        key: ValueKey<String>('nchar-${widget.slide.id}'),
        game: _neuralCharGame!,
      );
    }
    if (_neuralScaleGame != null) {
      return GameWidget<NeuralScaleGame>(
        key: ValueKey<String>('nscale-${widget.slide.id}'),
        game: _neuralScaleGame!,
      );
    }
    if (_kidsGame != null) {
      return GameWidget<KidsLunchbagsGame>(
        key: ValueKey<String>('kids-${widget.slide.id}'),
        game: _kidsGame!,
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
    if (_llnGame != null) {
      return GameWidget<LlnUniversesGame>(
        key: ValueKey<String>('lln-${widget.slide.id}'),
        game: _llnGame!,
      );
    }
    if (_markovGame != null) {
      return GameWidget<MarkovIslandsGame>(
        key: ValueKey<String>('markov-${widget.slide.id}'),
        game: _markovGame!,
      );
    }
    if (_capstoneGame != null) {
      return GameWidget<PromptSteeringCapstoneGame>(
        key: ValueKey<String>('cap-${widget.slide.id}'),
        game: _capstoneGame!,
      );
    }
    if (_lamportGame != null) {
      return GameWidget<LamportGitDagGame>(
        key: ValueKey<String>('lamport-${widget.slide.id}'),
        game: _lamportGame!,
      );
    }
    return const SizedBox.shrink();
  }

  Widget _stageHudBadge() {
    final text = switch (widget.slide.stageKind) {
      SlideStageKind.linearPreservation =>
        'SLIDE LINEAR STRETCH, THEN TEST BENDY WARP',
      SlideStageKind.matrixGridWarp =>
        'DRAG EAST & NORTH ARROWS ONTO THE GOLD SQUARE',
      SlideStageKind.matrixChainOne =>
        'RUN MACHINE A → RUN MACHINE B → FUSE INTO ONE (B·A)',
      SlideStageKind.tensorsLadder =>
        'CLIMB 0D → 1D → 2D → 3D/4D TENSOR  ·  DRAG TO ORBIT',
      SlideStageKind.vectorScaleIntro => 'DRAG TIP OR SLIDE c TO (4, 2)',
      SlideStageKind.vectorTipToTail => 'HOOK PINK TAIL TO CYAN TIP → (5, 3)',
      SlideStageKind.vectorBasisSpan => 'TUNE KNOBS (a, b) TO (1, 3)',
      SlideStageKind.neuralCharGrid =>
        'TAP PIXELS · NUDGE WEIGHTS DOWNHILL (GRADIENT DESCENT)',
      SlideStageKind.neuralScaleCascade =>
        'FLIP "river bank" ↔ "money bank" TO SEE ABSTRACT NODES SHIFT',
      SlideStageKind.kidsLunchbags => '3 KIDS × 3 BAGS = 9  →  CHECK NAME TAGS!',
      SlideStageKind.spreadsheetsPlanes3d =>
        'GLIDE THE MORPH SLIDER  ·  DRAG TO ORBIT 3D',
      SlideStageKind.unitSphereAstrolabe =>
        '28 LIVE ARROWS FROM (0,0,0)  ·  TURN ORDER-BY DIALS!',
      SlideStageKind.llnUniverses =>
        '10 PARALLEL UNIVERSES  ·  COMPARE WEAK SNAPSHOT VS STRONG TUNNEL',
      SlideStageKind.markovIslands =>
        'READ STORIES → HOP TOKEN DICE → CRANK HISTORY TO k=5',
      SlideStageKind.promptSteeringCapstone =>
        'POUR PROMPT KV-SAND INTO FROZEN BRONZE WEIGHTS → THEN RESET CHAT',
      SlideStageKind.lamportGitDag =>
        'COMPARE SKEWED WALL CLOCKS → LAMPORT CLOCKS → GIT MERGE DAG',
    };

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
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
          _linearGame?.runTlatoaniDemo();
          _vectorGame?.runTlatoaniDemo();
          _neuralCharGame?.runTlatoaniDemo();
          _neuralScaleGame?.runTlatoaniDemo();
          _kidsGame?.runTlatoaniDemo();
          _sqlGame?.runTlatoaniDemo();
          _sphereGame?.runTlatoaniDemo();
          _llnGame?.runTlatoaniDemo();
          _markovGame?.runTlatoaniDemo();
          _capstoneGame?.runTlatoaniDemo();
          _lamportGame?.runTlatoaniDemo();
        },
        style: TextButton.styleFrom(
          backgroundColor: ExplainColors.stageRecess.withValues(alpha: 0.88),
          foregroundColor: ExplainColors.stageInk,
          padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 6),
          side: BorderSide(
            color: ExplainColors.axolotlPink.withValues(alpha: 0.55),
          ),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(999),
          ),
        ),
        icon: const Icon(
          Icons.auto_fix_high,
          size: 14,
          color: ExplainColors.axolotlPink,
        ),
        label: const Text(
          'Watch Tlatoāni try',
          style: TextStyle(fontSize: 11.5, fontWeight: FontWeight.w600),
        ),
      ),
    );
  }

  Widget _buildFloatingPortalIfSolved(ExplainPalette pal) {
    Widget portalChip(String label) {
      return Center(
        child: Material(
          color: ExplainColors.stageGold,
          elevation: 8,
          borderRadius: BorderRadius.circular(999),
          child: InkWell(
            onTap: _handlePortal,
            borderRadius: BorderRadius.circular(999),
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 10),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  const Icon(
                    Icons.auto_awesome,
                    size: 18,
                    color: ExplainColors.stageRecess,
                  ),
                  const SizedBox(width: 8),
                  Flexible(
                    child: Text(
                      label,
                      overflow: TextOverflow.ellipsis,
                      style: ExplainTypography.body(
                        size: 13.5,
                        weight: FontWeight.w800,
                        color: ExplainColors.stageRecess,
                        height: 1.2,
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Icon(
                    widget.hasNextSlide
                        ? Icons.arrow_forward_rounded
                        : Icons.replay_rounded,
                    size: 18,
                    color: ExplainColors.stageRecess,
                  ),
                ],
              ),
            ),
          ),
        ),
      );
    }

    if (_linearGame != null) {
      return ValueListenableBuilder<LinearAlgebraSnapshot>(
        valueListenable: _linearGame!.stateNotifier,
        builder: (_, s, _) =>
            s.solved ? portalChip(s.portalLabel) : const SizedBox.shrink(),
      );
    }
    if (_vectorGame != null) {
      return ValueListenableBuilder<VectorStageSnapshot>(
        valueListenable: _vectorGame!.stateNotifier,
        builder: (_, s, _) =>
            s.solved ? portalChip(s.portalLabel) : const SizedBox.shrink(),
      );
    }
    if (_neuralCharGame != null) {
      return ValueListenableBuilder<NeuralCharSnapshot>(
        valueListenable: _neuralCharGame!.stateNotifier,
        builder: (_, s, _) => s.solved
            ? portalChip('Letter recognized! Scale up to Words & Abstract Nodes →')
            : const SizedBox.shrink(),
      );
    }
    if (_neuralScaleGame != null) {
      return ValueListenableBuilder<NeuralScaleSnapshot>(
        valueListenable: _neuralScaleGame!.stateNotifier,
        builder: (_, s, _) => s.solved
            ? portalChip('Abstract nodes lit! Meet 3 Kids × 3 Lunchbags →')
            : const SizedBox.shrink(),
      );
    }
    if (_kidsGame != null) {
      return ValueListenableBuilder<KidsLunchSnapshot>(
        valueListenable: _kidsGame!.stateNotifier,
        builder: (_, s, _) => s.solved
            ? portalChip('3 matches found! Scale up to 3D Spreadsheets →')
            : const SizedBox.shrink(),
      );
    }
    if (_sqlGame != null) {
      return ValueListenableBuilder<SqlPlanesSnapshot>(
        valueListenable: _sqlGame!.stateNotifier,
        builder: (_, s, _) => s.solved
            ? portalChip('2 rows survived! Enter the Noisy Unit Sphere →')
            : const SizedBox.shrink(),
      );
    }
    if (_sphereGame != null) {
      return ValueListenableBuilder<AstrolabeSnapshot>(
        valueListenable: _sphereGame!.stateNotifier,
        builder: (_, s, _) => s.solved
            ? portalChip('Kayak is 2 hops away! Explore Large Numbers →')
            : const SizedBox.shrink(),
      );
    }
    if (_llnGame != null) {
      return ValueListenableBuilder<LlnSnapshot>(
        valueListenable: _llnGame!.stateNotifier,
        builder: (_, s, _) => s.solved
            ? portalChip('Tunnel locked! Turn counts into Markov Chains →')
            : const SizedBox.shrink(),
      );
    }
    if (_markovGame != null) {
      return ValueListenableBuilder<MarkovIslandsSnapshot>(
        valueListenable: _markovGame!.stateNotifier,
        builder: (_, s, _) => s.solved
            ? portalChip('Drawers exploded! See The Grand Click (Prompts) →')
            : const SizedBox.shrink(),
      );
    }
    if (_capstoneGame != null) {
      return ValueListenableBuilder<CapstoneSnapshot>(
        valueListenable: _capstoneGame!.stateNotifier,
        builder: (_, s, _) => s.solved
            ? portalChip('Inference clicked! Visit Bonus: Lamport Clocks →')
            : const SizedBox.shrink(),
      );
    }
    if (_lamportGame != null) {
      return ValueListenableBuilder<LamportDagSnapshot>(
        valueListenable: _lamportGame!.stateNotifier,
        builder: (_, s, _) => s.solved
            ? portalChip('All 16 slides complete! Replay from Slide 1 ↺')
            : const SizedBox.shrink(),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildCompactControlDock(ExplainPalette pal) {
    if (_linearGame != null) {
      return ValueListenableBuilder<LinearAlgebraSnapshot>(
        valueListenable: _linearGame!.stateNotifier,
        builder: (_, snap, _) => _buildLinearControls(pal, snap),
      );
    }
    if (_vectorGame != null) {
      return ValueListenableBuilder<VectorStageSnapshot>(
        valueListenable: _vectorGame!.stateNotifier,
        builder: (_, snap, _) => _buildVectorControls(pal, snap),
      );
    }
    if (_neuralCharGame != null) {
      return ValueListenableBuilder<NeuralCharSnapshot>(
        valueListenable: _neuralCharGame!.stateNotifier,
        builder: (_, snap, _) => _buildNeuralCharControls(pal, snap),
      );
    }
    if (_neuralScaleGame != null) {
      return ValueListenableBuilder<NeuralScaleSnapshot>(
        valueListenable: _neuralScaleGame!.stateNotifier,
        builder: (_, snap, _) => _buildNeuralScaleControls(pal, snap),
      );
    }
    if (_kidsGame != null) {
      return ValueListenableBuilder<KidsLunchSnapshot>(
        valueListenable: _kidsGame!.stateNotifier,
        builder: (_, snap, _) => _buildKidsControls(pal, snap),
      );
    }
    if (_sqlGame != null) {
      return ValueListenableBuilder<SqlPlanesSnapshot>(
        valueListenable: _sqlGame!.stateNotifier,
        builder: (_, snap, _) => _buildSpreadsheetSliderControls(pal, snap),
      );
    }
    if (_sphereGame != null) {
      return ValueListenableBuilder<AstrolabeSnapshot>(
        valueListenable: _sphereGame!.stateNotifier,
        builder: (_, snap, _) => _buildSphereControls(pal, snap),
      );
    }
    if (_llnGame != null) {
      return ValueListenableBuilder<LlnSnapshot>(
        valueListenable: _llnGame!.stateNotifier,
        builder: (_, snap, _) => _buildLlnControls(pal, snap),
      );
    }
    if (_markovGame != null) {
      return ValueListenableBuilder<MarkovIslandsSnapshot>(
        valueListenable: _markovGame!.stateNotifier,
        builder: (_, snap, _) => _buildMarkovControls(pal, snap),
      );
    }
    if (_capstoneGame != null) {
      return ValueListenableBuilder<CapstoneSnapshot>(
        valueListenable: _capstoneGame!.stateNotifier,
        builder: (_, snap, _) => _buildCapstoneControls(pal, snap),
      );
    }
    if (_lamportGame != null) {
      return ValueListenableBuilder<LamportDagSnapshot>(
        valueListenable: _lamportGame!.stateNotifier,
        builder: (_, snap, _) => _buildLamportControls(pal, snap),
      );
    }
    return const SizedBox.shrink();
  }

  Widget _buildLinearControls(ExplainPalette pal, LinearAlgebraSnapshot snap) {
    switch (snap.mode) {
      case LinearAlgebraMode.preservation:
        return Row(
          children: [
            _pill(
              snap.bendyWarp ? 'BENDY (NOT LINEAR!)' : 'STRAIGHT (LINEAR ✓)',
              snap.bendyWarp ? pal.accentCoral : pal.accentTeal,
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Slider(
                value: snap.stretch,
                min: 0.4,
                max: 2.0,
                onChanged: _linearGame!.setStretch,
              ),
            ),
            const SizedBox(width: 8),
            FilledButton.tonalIcon(
              onPressed: _linearGame!.toggleBendyWarp,
              icon: Icon(
                snap.bendyWarp ? Icons.straighten : Icons.waves,
                size: 16,
              ),
              label: Text(
                snap.bendyWarp ? 'Back to Linear' : 'Try Bendy Warp!',
              ),
            ),
          ],
        );
      case LinearAlgebraMode.matrixWarp:
        return Wrap(
          spacing: 10,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            _pill(
              'Matrix = [ ${snap.col1.dx.toStringAsFixed(1)}  ${snap.col2.dx.toStringAsFixed(1)} ; ${snap.col1.dy.toStringAsFixed(1)}  ${snap.col2.dy.toStringAsFixed(1)} ]',
              pal.accentTeal,
            ),
            OutlinedButton(
              onPressed: () => _linearGame!.applyMatrixPreset(
                const Offset(1, 0),
                const Offset(0, 1),
              ),
              child: const Text('Reset 1×1'),
            ),
            OutlinedButton(
              onPressed: () => _linearGame!.applyMatrixPreset(
                const Offset(1, 0.5),
                const Offset(0.5, 1),
              ),
              child: const Text('Shear'),
            ),
            FilledButton.tonal(
              onPressed: () => _linearGame!.applyMatrixPreset(
                const Offset(2, 0),
                const Offset(0, 2),
              ),
              child: const Text('Double Size (2×2 Target)'),
            ),
          ],
        );
      case LinearAlgebraMode.matrixChain:
        return Wrap(
          spacing: 8,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            ChoiceChip(
              label: const Text('0. Start'),
              selected: snap.chainStage == 0,
              onSelected: (_) => _linearGame!.setChainStage(0),
            ),
            ChoiceChip(
              label: Text(
                snap.flippedOrder ? '1. Stretch (B)' : '1. Rotate 90° (A)',
              ),
              selected: snap.chainStage == 1,
              onSelected: (_) => _linearGame!.setChainStage(1),
            ),
            ChoiceChip(
              label: Text(
                snap.flippedOrder
                    ? '2. Then Rotate A(B)'
                    : '2. Then Stretch B(A)',
              ),
              selected: snap.chainStage == 2,
              onSelected: (_) => _linearGame!.setChainStage(2),
            ),
            ChoiceChip(
              label: Text(
                snap.flippedOrder
                    ? '3. ONE Matrix (A·B)!'
                    : '3. ONE Matrix (B·A)!',
              ),
              selected: snap.chainStage == 3,
              selectedColor: pal.portalBg,
              labelStyle: TextStyle(
                fontWeight: FontWeight.w700,
                color: snap.chainStage == 3 ? pal.portalFg : pal.ink,
              ),
              onSelected: (_) => _linearGame!.setChainStage(3),
            ),
            OutlinedButton.icon(
              onPressed: _linearGame!.toggleFlippedOrder,
              icon: const Icon(Icons.swap_horiz, size: 16),
              label: Text(snap.flippedOrder ? 'Order: A·B' : 'Flip Order (A·B)'),
            ),
          ],
        );
      case LinearAlgebraMode.tensorsLadder:
        const ranks = <String>['0D Dot', '1D Arrow', '2D Matrix', '3D/4D Tensor'];
        return Wrap(
          spacing: 8,
          runSpacing: 6,
          crossAxisAlignment: WrapCrossAlignment.center,
          children: [
            for (var r = 0; r < ranks.length; r++)
              ChoiceChip(
                label: Text(ranks[r]),
                selected: snap.tensorRank == r,
                selectedColor: pal.portalBg,
                labelStyle: TextStyle(
                  fontWeight: FontWeight.w600,
                  color: snap.tensorRank == r ? pal.portalFg : pal.ink,
                ),
                onSelected: (_) => _linearGame!.setTensorRank(r),
              ),
            if (snap.tensorRank == 3) ...[
              const SizedBox(width: 6),
              OutlinedButton(
                onPressed: () => _linearGame!
                    .setTensorSelectors(layer: (snap.tensorLayer + 1) % 3),
                child: Text('Layer ${snap.tensorLayer + 1}/3'),
              ),
              OutlinedButton(
                onPressed: () => _linearGame!
                    .setTensorSelectors(head: (snap.tensorHead + 1) % 3),
                child: Text('Head ${snap.tensorHead + 1}/3'),
              ),
            ],
          ],
        );
    }
  }

  Widget _buildVectorControls(ExplainPalette pal, VectorStageSnapshot snap) {
    if (snap.mode == VectorStageMode.scaleIntro) {
      return Row(
        children: [
          _pill(
            'c·[2, 1] = [${(2 * snap.scalarC).toStringAsFixed(1)}, ${(1 * snap.scalarC).toStringAsFixed(1)}]',
            pal.accentTeal,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Slider(
              value: snap.scalarC.clamp(-1.0, 2.5),
              min: -1.0,
              max: 2.5,
              divisions: 35,
              onChanged: _vectorGame!.setScalarC,
            ),
          ),
          Text(
            'c = ${snap.scalarC.toStringAsFixed(1)}',
            style: ExplainTypography.mono(size: 13, color: pal.ink),
          ),
        ],
      );
    } else if (snap.mode == VectorStageMode.tipToTail) {
      return Wrap(
        spacing: 8,
        runSpacing: 6,
        crossAxisAlignment: WrapCrossAlignment.center,
        children: [
          _pill('arrow₁ = [3.0, 1.0]', pal.accentTeal),
          _pill(
            'arrow₂ = [${snap.arrow2Vec.dx.toStringAsFixed(1)}, ${snap.arrow2Vec.dy.toStringAsFixed(1)}]',
            pal.accentCoral,
          ),
          if (snap.chained)
            _pill(
              'sum = [${(snap.arrow1.dx + snap.arrow2Vec.dx).toStringAsFixed(1)}, ${(snap.arrow1.dy + snap.arrow2Vec.dy).toStringAsFixed(1)}]',
              ExplainColors.stageGold,
            ),
          if (!snap.chained)
            FilledButton.tonalIcon(
              onPressed: _vectorGame!.chainTipToTail,
              icon: const Icon(Icons.link, size: 16),
              label: const Text('Chain Tip-to-Tail'),
            )
          else
            OutlinedButton.icon(
              onPressed: _vectorGame!.resetStage,
              icon: const Icon(Icons.refresh, size: 15),
              label: const Text('Unchain'),
            ),
        ],
      );
    } else {
      return Row(
        children: [
          Text(
            'a=${snap.knobA.toStringAsFixed(1)}',
            style: ExplainTypography.mono(size: 12.5, color: pal.accentTeal),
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
          Text(
            'b=${snap.knobB.toStringAsFixed(1)}',
            style: ExplainTypography.mono(size: 12.5, color: pal.accentCoral),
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
          OutlinedButton.icon(
            onPressed: _vectorGame!.toggleCollapseBasis,
            icon: Icon(
              snap.collapsedBasis ? Icons.unfold_more : Icons.compress,
              size: 16,
            ),
            label: Text(snap.collapsedBasis ? 'Restore 2D' : 'Collapse 1D'),
          ),
        ],
      );
    }
  }

  Widget _buildNeuralCharControls(ExplainPalette pal, NeuralCharSnapshot snap) {
    return Wrap(
      spacing: 8,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (final letter in NeuralCharGame.labels)
          ChoiceChip(
            label: Text('Draw "$letter"'),
            selected: snap.activePreset == letter,
            onSelected: (_) => _neuralCharGame!.loadPreset(letter),
          ),
        FilledButton.tonalIcon(
          onPressed: _neuralCharGame!.nudgeWeightsDownhill,
          icon: const Icon(Icons.trending_down, size: 16),
          label: Text('Nudge Weights (Step ${snap.trainSteps}/5)'),
        ),
        OutlinedButton(
          onPressed: _neuralCharGame!.toggleRelu,
          child: Text(snap.reluEnabled ? 'ReLU Fold: ON ✓' : 'ReLU Fold: OFF'),
        ),
        _pill(
          'Guess: "${snap.predictedLabel}" (${(snap.confidence * 100).round()}%)',
          snap.solved ? ExplainColors.stageGold : pal.accentTeal,
        ),
      ],
    );
  }

  Widget _buildNeuralScaleControls(
    ExplainPalette pal,
    NeuralScaleSnapshot snap,
  ) {
    return Wrap(
      spacing: 8,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (var i = 0; i < NeuralScaleGame.phrases.length; i++)
          ChoiceChip(
            label: Text('"${NeuralScaleGame.phrases[i]}"'),
            selected: snap.phraseIndex == i,
            selectedColor: pal.portalBg,
            labelStyle: TextStyle(
              fontWeight: FontWeight.w700,
              color: snap.phraseIndex == i ? pal.portalFg : pal.ink,
            ),
            onSelected: (_) => _neuralScaleGame!.selectPhrase(i),
          ),
        const SizedBox(width: 4),
        _pill(snap.highlightStory, pal.accentTeal),
      ],
    );
  }

  Widget _buildKidsControls(ExplainPalette pal, KidsLunchSnapshot snap) {
    return Wrap(
      spacing: 8,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        ChoiceChip(
          label: const Text('1. Separate Lists'),
          selected: snap.stage == KidsLunchStage.separate,
          onSelected: (_) => _kidsGame!.setStage(KidsLunchStage.separate),
        ),
        ChoiceChip(
          label: const Text('2. Show All 9 Pairs (3 × 3)'),
          selected: snap.stage == KidsLunchStage.allNinePairs,
          onSelected: (_) => _kidsGame!.setStage(KidsLunchStage.allNinePairs),
        ),
        ChoiceChip(
          label: const Text('3. Check Name Tags! (Collapse → 3)'),
          selected: snap.stage == KidsLunchStage.nameTagsCollapsed,
          selectedColor: pal.portalBg,
          labelStyle: TextStyle(
            fontWeight: FontWeight.w700,
            color: snap.stage == KidsLunchStage.nameTagsCollapsed
                ? pal.portalFg
                : pal.ink,
          ),
          onSelected: (_) =>
              _kidsGame!.setStage(KidsLunchStage.nameTagsCollapsed),
        ),
        const SizedBox(width: 4),
        _pill(
          snap.pairCount == 0 ? '3 kids, 3 bags' : '${snap.pairCount} pairs',
          snap.solved ? ExplainColors.stageGold : pal.accentTeal,
        ),
      ],
    );
  }

  Widget _buildSpreadsheetSliderControls(
    ExplainPalette pal,
    SqlPlanesSnapshot snap,
  ) {
    const stops = <(double, String)>[
      (0.0, '1. Two Planes'),
      (0.33, '2. 3D Volume (12)'),
      (0.67, '3. Intersection (3)'),
      (1.0, '4. Filtered (2)'),
    ];

    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (final (val, label) in stops)
                Padding(
                  padding: const EdgeInsets.only(right: 6),
                  child: ChoiceChip(
                    label: Text(label, style: const TextStyle(fontSize: 11.5)),
                    selected: (snap.morph - val).abs() < 0.16,
                    selectedColor: pal.portalBg,
                    labelStyle: TextStyle(
                      fontWeight: FontWeight.w600,
                      color: (snap.morph - val).abs() < 0.16
                          ? pal.portalFg
                          : pal.ink,
                    ),
                    onSelected: (_) => _sqlGame!.setMorph(val),
                  ),
                ),
              const SizedBox(width: 6),
              _pill('${snap.survivingRows} rows', pal.accentTeal),
              const SizedBox(width: 6),
              TextButton(
                onPressed: () => _sqlGame!.setCameraPreset('iso'),
                child: const Text('Iso'),
              ),
              TextButton(
                onPressed: () => _sqlGame!.setCameraPreset('top'),
                child: const Text('Top'),
              ),
            ],
          ),
        ),
        Row(
          children: [
            Text(
              'MORPH SLIDER:',
              style: ExplainTypography.eyebrow(color: pal.muted),
            ),
            Expanded(
              child: Slider(
                value: snap.morph,
                min: 0.0,
                max: 1.0,
                onChanged: _sqlGame!.setMorph,
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildSphereControls(ExplainPalette pal, AstrolabeSnapshot snap) {
    return Column(
      mainAxisSize: MainAxisSize.min,
      children: [
        Row(
          children: [
            Expanded(
              child: _compactOrderDial(
                pal: pal,
                label: 'ORDER BY 1',
                stops: UnitSphereAstrolabeGame.dial1Stops,
                value: snap.dial1Idx,
                onChanged: (v) => _sphereGame!.setDials(d1: v),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _compactOrderDial(
                pal: pal,
                label: 'ORDER BY 2',
                stops: UnitSphereAstrolabeGame.dial2Stops,
                value: snap.dial2Idx,
                onChanged: (v) => _sphereGame!.setDials(d2: v),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: _compactOrderDial(
                pal: pal,
                label: 'ORDER BY 3',
                stops: UnitSphereAstrolabeGame.dial3Stops,
                value: snap.dial3Idx,
                onChanged: (v) => _sphereGame!.setDials(d3: v),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        Row(
          children: [
            Flexible(
              flex: 2,
              child: _pill(
                snap.contradictionMode
                    ? '0 matches · Hallucination!'
                    : 'Hops: ${snap.hopsToKayak} · ${snap.nearestNeighbors}',
                snap.contradictionMode ? pal.accentCoral : pal.accentTeal,
              ),
            ),
            const SizedBox(width: 10),
            Text('ZOOM:', style: ExplainTypography.eyebrow(color: pal.muted)),
            Expanded(
              flex: 1,
              child: Slider(
                value: snap.zoom,
                min: 0.0,
                max: 1.0,
                onChanged: _sphereGame!.setZoom,
              ),
            ),
            OutlinedButton.icon(
              onPressed: _sphereGame!.toggleContradiction,
              style: OutlinedButton.styleFrom(
                minimumSize: const Size(36, 36),
                padding: const EdgeInsets.symmetric(horizontal: 10),
              ),
              icon: Icon(
                snap.contradictionMode
                    ? Icons.healing
                    : Icons.warning_amber_rounded,
                size: 15,
                color: pal.accentCoral,
              ),
              label: Text(
                snap.contradictionMode ? 'Resolve' : 'Hallucinate!',
                style: const TextStyle(fontSize: 12),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildLlnControls(ExplainPalette pal, LlnSnapshot snap) {
    return Wrap(
      spacing: 8,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        FilledButton.tonalIcon(
          onPressed: () => _llnGame!.addFlips(60),
          icon: const Icon(Icons.casino_outlined, size: 16),
          label: Text('+60 Coin Flips (N = ${snap.nFlips})'),
        ),
        ChoiceChip(
          label: const Text('Weak Law (Snapshot)'),
          selected: snap.lens == LlnLensMode.weakSnapshot,
          selectedColor: pal.portalBg,
          labelStyle: TextStyle(
            fontWeight: FontWeight.w600,
            color: snap.lens == LlnLensMode.weakSnapshot
                ? pal.portalFg
                : pal.ink,
          ),
          onSelected: (_) => _llnGame!.setLens(LlnLensMode.weakSnapshot),
        ),
        ChoiceChip(
          label: const Text('Strong Law (Forever Tunnel)'),
          selected: snap.lens == LlnLensMode.strongTunnel,
          selectedColor: pal.portalBg,
          labelStyle: TextStyle(
            fontWeight: FontWeight.w600,
            color: snap.lens == LlnLensMode.strongTunnel
                ? pal.portalFg
                : pal.ink,
          ),
          onSelected: (_) => _llnGame!.setLens(LlnLensMode.strongTunnel),
        ),
        _pill(
          '${snap.insideBandCount}/10 inside band · U1=${(snap.heroMean * 100).toStringAsFixed(1)}%',
          pal.accentTeal,
        ),
      ],
    );
  }

  Widget _buildMarkovControls(ExplainPalette pal, MarkovIslandsSnapshot snap) {
    return Wrap(
      spacing: 8,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        OutlinedButton(
          onPressed: _markovGame!.readMoreStories,
          child: Text('Read Stories (${snap.storiesRead}/100)'),
        ),
        FilledButton.tonalIcon(
          onPressed: _markovGame!.hopNextToken,
          icon: const Icon(Icons.casino, size: 16),
          label: const Text('Hop Next Token 🎲'),
        ),
        for (final k in const <int>[1, 2, 5])
          ChoiceChip(
            label: Text('History k=$k'),
            selected: snap.historyK == k,
            selectedColor: k == 5 ? pal.accentCoral : pal.portalBg,
            labelStyle: TextStyle(
              fontWeight: FontWeight.w600,
              color: snap.historyK == k ? pal.portalFg : pal.ink,
            ),
            onSelected: (_) => _markovGame!.setHistoryK(k),
          ),
        _pill('“${snap.sentence}”', pal.accentTeal),
      ],
    );
  }

  Widget _buildCapstoneControls(ExplainPalette pal, CapstoneSnapshot snap) {
    return Wrap(
      spacing: 8,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        for (var i = 0; i < PromptSteeringCapstoneGame.promptNames.length; i++)
          ChoiceChip(
            label: Text(
              i == 0
                  ? 'Reset Chat (Blank)'
                  : PromptSteeringCapstoneGame.promptNames[i],
            ),
            selected: snap.promptIndex == i,
            selectedColor: pal.portalBg,
            labelStyle: TextStyle(
              fontWeight: FontWeight.w600,
              color: snap.promptIndex == i ? pal.portalFg : pal.ink,
            ),
            onSelected: (_) => _capstoneGame!.selectPrompt(i),
          ),
        _pill('Top Next Token: "${snap.topToken}"', ExplainColors.stageGold),
      ],
    );
  }

  Widget _buildLamportControls(ExplainPalette pal, LamportDagSnapshot snap) {
    return Wrap(
      spacing: 8,
      runSpacing: 6,
      crossAxisAlignment: WrapCrossAlignment.center,
      children: [
        ChoiceChip(
          label: const Text('1. Wall Clocks (Skewed!)'),
          selected: snap.mode == ClockViewMode.skewedWallClock,
          onSelected: (_) =>
              _lamportGame!.setMode(ClockViewMode.skewedWallClock),
        ),
        ChoiceChip(
          label: const Text('2. Lamport Clock (C = max + 1)'),
          selected: snap.mode == ClockViewMode.lamportLogical,
          onSelected: (_) =>
              _lamportGame!.setMode(ClockViewMode.lamportLogical),
        ),
        ChoiceChip(
          label: const Text('3. Git Merge Commit (Merkle DAG)'),
          selected: snap.mode == ClockViewMode.gitMerkleDag,
          selectedColor: pal.portalBg,
          labelStyle: TextStyle(
            fontWeight: FontWeight.w700,
            color: snap.mode == ClockViewMode.gitMerkleDag
                ? pal.portalFg
                : pal.ink,
          ),
          onSelected: (_) => _lamportGame!.setMode(ClockViewMode.gitMerkleDag),
        ),
      ],
    );
  }

  Widget _compactOrderDial({
    required ExplainPalette pal,
    required String label,
    required List<String> stops,
    required int value,
    required ValueChanged<int> onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
      decoration: BoxDecoration(
        color: pal.cardElevated,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: pal.border),
      ),
      child: Row(
        children: [
          Text(label, style: ExplainTypography.eyebrow(color: pal.accentTeal)),
          const SizedBox(width: 8),
          Expanded(
            child: DropdownButtonHideUnderline(
              child: DropdownButton<int>(
                value: value,
                isDense: true,
                isExpanded: true,
                dropdownColor: pal.cardElevated,
                style: ExplainTypography.body(
                  size: 12.5,
                  weight: FontWeight.w600,
                  color: pal.ink,
                ),
                items: [
                  for (var i = 0; i < stops.length; i++)
                    DropdownMenuItem<int>(
                      value: i,
                      child: Text(stops[i], overflow: TextOverflow.ellipsis),
                    ),
                ],
                onChanged: (v) {
                  if (v != null) onChanged(v);
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _pill(String text, Color accent) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
      decoration: BoxDecoration(
        color: accent.withValues(alpha: 0.14),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: accent.withValues(alpha: 0.50)),
      ),
      child: Text(
        text,
        overflow: TextOverflow.ellipsis,
        style: ExplainTypography.mono(size: 12, color: accent),
      ),
    );
  }
}
