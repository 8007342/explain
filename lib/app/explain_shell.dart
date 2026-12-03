import 'dart:math' as math;

import 'package:flutter/gestures.dart';
import 'package:flutter/material.dart';

import '../data/curriculum.dart';
import '../theme/explain_theme.dart';
import '../utils/external_link.dart';
import '../widgets/companions.dart';
import '../widgets/explain_logo.dart';
import '../widgets/playable_stage_host.dart';
import '../widgets/tlatoani_notes_panel.dart';

const String kTlatoaniLinkedInUrl =
    'https://www.linkedin.com/in/luisdanielrangeltovar/';

/// Full-Screen Zero-Scroll Interactive Storybook Shell for EXPLāiN:
/// - Fits cleanly in 100vw × 100vh with ZERO vertical scrolling
/// - Large, simple, child-friendly Mācron & Tlatoāni story dialogue at the top
/// - Full-bleed `Expanded` Flame interactive stage in the center
/// - Gently animated clickable Tlatoāni & Mācron hint companions at bottom-left
///   (tapping either opens a warm, zero-shame floating speech bubble!)
/// - Permanent bottom-right gray watermark: "EXPLāiN by Tlatoāni" (LinkedIn link)
class ExplainShell extends StatefulWidget {
  const ExplainShell({
    super.key,
    required this.isDarkMode,
    required this.onToggleTheme,
  });

  final bool isDarkMode;
  final VoidCallback onToggleTheme;

  @override
  State<ExplainShell> createState() => _ExplainShellState();
}

class _ExplainShellState extends State<ExplainShell>
    with SingleTickerProviderStateMixin {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  int _currentIndex = 0;
  final Set<String> _solvedIds = <String>{};
  final Set<String> _visitedIds = <String>{kExplainCurriculum.first.id};
  bool _notesOpen = false;
  bool _manualReducedMotion = false;

  // Floating clickable hint state for Tlatoāni & Mācron
  late final AnimationController _idleCtrl;
  bool? _hintFromTlatoani;
  String? _activeHint;
  int _tlatoaniHintIdx = 0;
  int _macronHintIdx = 0;

  ExplainSlide get _slide => kExplainCurriculum[_currentIndex];

  @override
  void initState() {
    super.initState();
    _idleCtrl = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 3400),
    )..repeat(reverse: true);
  }

  @override
  void dispose() {
    _idleCtrl.dispose();
    super.dispose();
  }

  void _jumpToSlide(int index) {
    if (index < 0 || index >= kExplainCurriculum.length) return;
    setState(() {
      _currentIndex = index;
      _visitedIds.add(kExplainCurriculum[index].id);
      _activeHint = null;
      _hintFromTlatoani = null;
      _tlatoaniHintIdx = 0;
      _macronHintIdx = 0;
    });
  }

  void _openNotes(bool isWide) {
    if (isWide) {
      setState(() => _notesOpen = !_notesOpen);
    } else {
      _scaffoldKey.currentState?.openEndDrawer();
    }
  }

  void _pokeMacron() {
    if (_slide.macronHints.isEmpty) return;
    setState(() {
      _hintFromTlatoani = false;
      _activeHint =
          _slide.macronHints[_macronHintIdx % _slide.macronHints.length];
      _macronHintIdx++;
    });
  }

  void _pokeTlatoani() {
    if (_slide.tlatoaniHints.isEmpty) return;
    setState(() {
      _hintFromTlatoani = true;
      _activeHint =
          _slide.tlatoaniHints[_tlatoaniHintIdx % _slide.tlatoaniHints.length];
      _tlatoaniHintIdx++;
    });
  }

  @override
  Widget build(BuildContext context) {
    final pal = ExplainPalette.of(context);
    final screenW = MediaQuery.sizeOf(context).width;
    final isWide = screenW >= 1080;
    final systemReduce = MediaQuery.disableAnimationsOf(context);
    final reducedMotion = systemReduce || _manualReducedMotion;
    final isSolved = _solvedIds.contains(_slide.id);

    if (reducedMotion && _idleCtrl.isAnimating) {
      _idleCtrl.stop();
      _idleCtrl.value = 0.0;
    } else if (!reducedMotion && !_idleCtrl.isAnimating) {
      _idleCtrl.repeat(reverse: true);
    }

    return Scaffold(
      key: _scaffoldKey,
      backgroundColor: pal.bg,
      drawer: _buildCurriculumDrawer(pal),
      endDrawer: isWide
          ? null
          : Drawer(
              width: (screenW * 0.92).clamp(320.0, 440.0),
              child: SafeArea(
                child: TlatoaniNotesPanel(
                  slide: _slide,
                  onClose: () => Navigator.of(context).pop(),
                ),
              ),
            ),
      body: SafeArea(
        child: Column(
          children: [
            _buildTopBar(
              pal: pal,
              isWide: isWide,
              reducedMotion: reducedMotion,
            ),
            Expanded(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Expanded(
                    child: Stack(
                      children: [
                        // Zero-scroll full-viewport presentation slide!
                        Padding(
                          padding: EdgeInsets.fromLTRB(
                            screenW < 700 ? 12 : 24,
                            10,
                            screenW < 700 ? 12 : 24,
                            8,
                          ),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.stretch,
                            children: [
                              // Prominent, large, child-friendly story beat driving the slide
                              _buildLargeStoryHeader(pal, isSolved, screenW),
                              const SizedBox(height: 10),
                              // Full-screen Expanded Flame stage!
                              Expanded(
                                child: PlayableStageHost(
                                  slide: _slide,
                                  reducedMotion: reducedMotion,
                                  hasNextSlide: _currentIndex <
                                      kExplainCurriculum.length - 1,
                                  onSolvedChanged: (solved) {
                                    if (solved) {
                                      setState(() => _solvedIds.add(_slide.id));
                                    }
                                  },
                                  onAdvanceViaPortal: () =>
                                      _jumpToSlide(_currentIndex + 1),
                                  onRestartStory: () => _jumpToSlide(0),
                                  onOpenNotes: () => _openNotes(isWide),
                                ),
                              ),
                              const SizedBox(height: 6),
                              // Compact bottom dock: Animated clickable companions + Permanent watermark
                              _buildBottomBar(
                                pal: pal,
                                reducedMotion: reducedMotion,
                                isSolved: isSolved,
                              ),
                            ],
                          ),
                        ),
                        // Floating hint popover right above Mācron & Tlatoāni (zero scroll!)
                        if (_activeHint != null)
                          Positioned(
                            left: screenW < 700 ? 12 : 24,
                            bottom: 62,
                            child: ConstrainedBox(
                              constraints: BoxConstraints(
                                maxWidth: math.min(screenW - 36, 480),
                              ),
                              child: _buildFloatingHintBubble(pal),
                            ),
                          ),
                      ],
                    ),
                  ),
                  if (isWide && _notesOpen)
                    Container(
                      width: 390,
                      decoration: BoxDecoration(
                        border: Border(left: BorderSide(color: pal.border)),
                      ),
                      child: TlatoaniNotesPanel(
                        slide: _slide,
                        onClose: () => setState(() => _notesOpen = false),
                      ),
                    ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Large, prominent, simple Mācron & Tlatoāni dialogue driving the entire slide.
  Widget _buildLargeStoryHeader(
    ExplainPalette pal,
    bool isSolved,
    double screenW,
  ) {
    final compact = screenW < 760;

    if (isSolved && _slide.solvedLine.isNotEmpty) {
      return Container(
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        decoration: BoxDecoration(
          color: ExplainColors.stageGold.withValues(alpha: 0.12),
          borderRadius: BorderRadius.circular(12),
          border: Border.all(
            color: ExplainColors.stageGold.withValues(alpha: 0.55),
          ),
        ),
        child: Row(
          children: [
            const TlatoaniAvatar(size: 40, mood: TlatoaniMood.smiling),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                _slide.solvedLine,
                style: ExplainTypography.displaySerif(
                  size: compact ? 17 : 21,
                  color: pal.ink,
                  letterSpacing: -0.3,
                ),
              ),
            ),
          ],
        ),
      );
    }

    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
      decoration: BoxDecoration(
        color: pal.card,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: pal.border),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        mainAxisSize: MainAxisSize.min,
        children: [
          Row(
            children: [
              Text(
                'MĀCRON: ',
                style: ExplainTypography.eyebrow(color: pal.accentTeal),
              ),
              Expanded(
                child: Text(
                  _slide.macronAsk,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: ExplainTypography.displaySerif(
                    size: compact ? 17 : 22,
                    color: pal.ink,
                    letterSpacing: -0.4,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 4),
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: const EdgeInsets.only(top: 3),
                child: Text(
                  'TLATOĀNI: ',
                  style: ExplainTypography.eyebrow(color: pal.accentCoral),
                ),
              ),
              Expanded(
                child: Text(
                  _slide.tlatoaniAnswer,
                  maxLines: 2,
                  overflow: TextOverflow.ellipsis,
                  style: ExplainTypography.body(
                    size: compact ? 14 : 16,
                    color: pal.muted,
                    height: 1.35,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildBottomBar({
    required ExplainPalette pal,
    required bool reducedMotion,
    required bool isSolved,
  }) {
    return AnimatedBuilder(
      animation: _idleCtrl,
      builder: (context, _) {
        final phase = reducedMotion ? 0.0 : _idleCtrl.value;
        final floatM = math.cos(phase * math.pi) * 2.2;
        final floatT = math.sin(phase * math.pi) * 2.2;
        final gillSway = reducedMotion ? 0.0 : (phase - 0.5) * 5.0;

        return Row(
          children: [
            Tooltip(
              message: 'Tap Mācron for a friendly nudge!',
              child: InkWell(
                key: const Key('hint-macron-button'),
                onTap: _pokeMacron,
                borderRadius: BorderRadius.circular(999),
                child: Transform.translate(
                  offset: Offset(0, -floatM),
                  child: MacronAvatar(
                    size: 40,
                    mood: isSolved ? MacronMood.happy : MacronMood.curious,
                    orbPulse: phase,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 6),
            Tooltip(
              message: 'Tap Tlatoāni for a calm hint!',
              child: InkWell(
                key: const Key('hint-tlatoani-button'),
                onTap: _pokeTlatoani,
                borderRadius: BorderRadius.circular(999),
                child: Transform.translate(
                  offset: Offset(0, -floatT),
                  child: TlatoaniAvatar(
                    size: 42,
                    mood: isSolved ? TlatoaniMood.smiling : TlatoaniMood.calm,
                    gillSway: gillSway,
                  ),
                ),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Text(
                'Tap Mācron or Tlatoāni anytime for a friendly hint!  ·  Slide ${_currentIndex + 1} of ${kExplainCurriculum.length}',
                overflow: TextOverflow.ellipsis,
                style: ExplainTypography.body(
                  size: 12,
                  color: pal.muted,
                  height: 1.2,
                ),
              ),
            ),
            const SizedBox(width: 8),
            _buildPermanentWatermark(pal),
          ],
        );
      },
    );
  }

  Widget _buildFloatingHintBubble(ExplainPalette pal) {
    final isTlatoani = _hintFromTlatoani == true;
    return Material(
      elevation: 10,
      borderRadius: BorderRadius.circular(14),
      color: pal.cardElevated,
      child: Container(
        padding: const EdgeInsets.fromLTRB(14, 10, 8, 12),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isTlatoani ? pal.accentCoral : pal.accentTeal,
            width: 1.5,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                mainAxisSize: MainAxisSize.min,
                children: [
                  Text(
                    isTlatoani
                        ? 'TLATOĀNI’S FRIENDLY HINT (TAP AGAIN FOR MORE)'
                        : 'MĀCRON SPEAKS UP (TAP AGAIN FOR MORE)',
                    style: ExplainTypography.eyebrow(
                      color: isTlatoani ? pal.accentCoral : pal.accentTeal,
                    ),
                  ),
                  const SizedBox(height: 4),
                  Text(
                    _activeHint!,
                    style: ExplainTypography.body(
                      size: 14,
                      color: pal.ink,
                      height: 1.45,
                    ),
                  ),
                ],
              ),
            ),
            IconButton(
              icon: Icon(Icons.close, size: 17, color: pal.muted),
              tooltip: 'Close hint',
              onPressed: () => setState(() => _activeHint = null),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPermanentWatermark(ExplainPalette pal) {
    final watermarkGray =
        pal.isDark ? const Color(0xFF8A9692) : const Color(0xFF6E7774);

    return Semantics(
      link: true,
      label: 'EXPLāiN by Tlatoāni — LinkedIn profile',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: pal.card.withValues(alpha: 0.90),
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: pal.border.withValues(alpha: 0.65)),
        ),
        child: RichText(
          text: TextSpan(
            style: ExplainTypography.body(
              size: 11.5,
              color: watermarkGray,
              height: 1.2,
            ),
            children: <InlineSpan>[
              const TextSpan(text: 'EXPLāiN by '),
              TextSpan(
                text: 'Tlatoāni',
                style: ExplainTypography.body(
                  size: 11.5,
                  weight: FontWeight.w600,
                  color: watermarkGray,
                  height: 1.2,
                ).copyWith(
                  decoration: TextDecoration.underline,
                  decorationColor: watermarkGray,
                ),
                recognizer: TapGestureRecognizer()
                  ..onTap = () => openExternalUrl(kTlatoaniLinkedInUrl),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildTopBar({
    required ExplainPalette pal,
    required bool isWide,
    required bool reducedMotion,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: pal.card,
        border: Border(bottom: BorderSide(color: pal.border)),
      ),
      child: Row(
        children: [
          IconButton(
            tooltip: 'Open full navigation menu',
            onPressed: () => _scaffoldKey.currentState?.openDrawer(),
            icon: Icon(Icons.menu, color: pal.ink),
          ),
          const SizedBox(width: 4),
          ExplainLogo(
            capHeight: 17,
            darkSurface: pal.isDark,
            onTap: () => _jumpToSlide(0),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: SingleChildScrollView(
              scrollDirection: Axis.horizontal,
              child: Row(
                children: [
                  _crumbChip(
                    pal: pal,
                    label: _slide.topic,
                    onTap: () => _scaffoldKey.currentState?.openDrawer(),
                  ),
                  _CrumbChevron(color: pal.muted),
                  _crumbChip(
                    pal: pal,
                    label: _slide.subtopic,
                    onTap: () => _scaffoldKey.currentState?.openDrawer(),
                  ),
                  _CrumbChevron(color: pal.muted),
                  _crumbChip(
                    pal: pal,
                    label: _slide.subsubtopic,
                    isActive: true,
                    onTap: () => _scaffoldKey.currentState?.openDrawer(),
                  ),
                ],
              ),
            ),
          ),
          const SizedBox(width: 6),
          Tooltip(
            message: widget.isDarkMode
                ? 'Switch to Warm Paper Light Theme'
                : 'Switch to Dark Workshop Theme',
            child: IconButton(
              key: const Key('theme-toggle-button'),
              onPressed: widget.onToggleTheme,
              icon: Icon(
                widget.isDarkMode
                    ? Icons.light_mode_outlined
                    : Icons.dark_mode_outlined,
                size: 20,
                color: widget.isDarkMode
                    ? ExplainColors.stageGold
                    : ExplainColors.ink,
              ),
            ),
          ),
          Tooltip(
            message: reducedMotion
                ? 'Reduced motion is ON (tap to allow subtle animations)'
                : 'Enable Reduced Motion (WCAG 2.3.3)',
            child: IconButton(
              onPressed: () => setState(
                () => _manualReducedMotion = !_manualReducedMotion,
              ),
              icon: Icon(
                reducedMotion
                    ? Icons.motion_photos_off_outlined
                    : Icons.animation_outlined,
                size: 20,
                color: reducedMotion ? pal.accentCoral : pal.muted,
              ),
            ),
          ),
          const SizedBox(width: 4),
          FilledButton.tonalIcon(
            onPressed: () => _openNotes(isWide),
            style: FilledButton.styleFrom(
              backgroundColor:
                  _notesOpen && isWide ? pal.portalBg : pal.noteTray,
              foregroundColor: _notesOpen && isWide ? pal.portalFg : pal.ink,
              minimumSize: const Size(44, 38),
              padding: const EdgeInsets.symmetric(horizontal: 12),
            ),
            icon: const Icon(Icons.menu_book_outlined, size: 16),
            label: Text(
              isWide ? 'Tlatoāni’s Notes' : 'Notes',
              style: const TextStyle(fontSize: 12.5, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }

  Widget _crumbChip({
    required ExplainPalette pal,
    required String label,
    required VoidCallback onTap,
    bool isActive = false,
  }) {
    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(6),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
        decoration: BoxDecoration(
          color: isActive ? pal.pill : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
          border: isActive ? Border.all(color: pal.border) : null,
        ),
        child: Text(
          label,
          style: ExplainTypography.mono(
            size: 11,
            color: isActive ? pal.ink : pal.muted,
            weight: isActive ? FontWeight.w700 : FontWeight.w500,
            tabular: false,
          ),
        ),
      ),
    );
  }

  Widget _buildCurriculumDrawer(ExplainPalette pal) {
    final topicOrder = <String>[];
    final byTopic = <String, List<int>>{};
    for (var i = 0; i < kExplainCurriculum.length; i++) {
      final topic = kExplainCurriculum[i].topic;
      if (!byTopic.containsKey(topic)) {
        topicOrder.add(topic);
        byTopic[topic] = <int>[];
      }
      byTopic[topic]!.add(i);
    }

    final totalPlayable = kExplainCurriculum.where((s) => s.isPlayable).length;

    return Drawer(
      width: 350,
      child: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(18, 14, 12, 14),
              decoration: BoxDecoration(
                color: pal.bg,
                border: Border(bottom: BorderSide(color: pal.border)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      alignment: Alignment.centerLeft,
                      child: ExplainLogo(
                        capHeight: 17,
                        darkSurface: pal.isDark,
                        showDomainTag: true,
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  IconButton(
                    tooltip: 'Close menu',
                    onPressed: () => Navigator.of(context).pop(),
                    icon: Icon(Icons.close, color: pal.ink),
                  ),
                ],
              ),
            ),
            Expanded(
              child: ListView(
                padding: const EdgeInsets.symmetric(vertical: 10),
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 4,
                    ),
                    child: Text(
                      '16-SLIDE STORY · ${_solvedIds.length}/$totalPlayable PLAYABLE SOLVED',
                      style: ExplainTypography.eyebrow(color: pal.muted),
                    ),
                  ),
                  for (final topic in topicOrder) ...[
                    Padding(
                      padding: const EdgeInsets.fromLTRB(18, 12, 18, 4),
                      child: Text(
                        topic,
                        style: ExplainTypography.eyebrow(color: pal.accentTeal),
                      ),
                    ),
                    for (final idx in byTopic[topic]!)
                      _buildDrawerSlideTile(pal, idx),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDrawerSlideTile(ExplainPalette pal, int idx) {
    final slide = kExplainCurriculum[idx];
    final isCurrent = idx == _currentIndex;
    final isSolved = _solvedIds.contains(slide.id);
    final isVisited = _visitedIds.contains(slide.id);

    return ListTile(
      dense: true,
      selected: isCurrent,
      selectedTileColor: pal.pill,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 1),
      leading: Icon(
        !slide.isPlayable
            ? Icons.menu_book_outlined
            : isSolved
                ? Icons.check_circle
                : isVisited
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
        size: 18,
        color: isSolved
            ? pal.accentTeal
            : isCurrent
                ? pal.accentCoral
                : pal.muted,
      ),
      title: Text(
        '${idx + 1}. ${slide.subsubtopic}',
        style: ExplainTypography.body(
          size: 13,
          weight: isCurrent ? FontWeight.w700 : FontWeight.w500,
          color: pal.ink,
          height: 1.25,
        ),
      ),
      subtitle: Text(
        '${slide.subtopic}${slide.isPlayable ? '' : ' · Next Sprint + Notes'}',
        style: ExplainTypography.body(
          size: 11,
          color: pal.muted,
          height: 1.2,
        ),
      ),
      onTap: () {
        Navigator.of(context).pop();
        _jumpToSlide(idx);
      },
    );
  }
}

class _CrumbChevron extends StatelessWidget {
  const _CrumbChevron({required this.color});

  final Color color;

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 2),
      child: Icon(Icons.chevron_right, size: 15, color: color),
    );
  }
}
