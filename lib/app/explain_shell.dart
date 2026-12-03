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

/// Main EXPLāiN application shell featuring:
/// - Dark Workshop Theme enabled by default + crisp Light/Dark Theme toggle
/// - Top-left Hamburger menu (`[≡]`) opening the full hierarchical curriculum tree
/// - Punchy `EXPL[āi]N` logo
/// - Top `TOPIC > SUBTOPIC > SUBSUBTOPIC` interactive breadcrumb trail
/// - Always-handy "Tlatoāni's Notes" toggle + Reduced Motion accessibility control
/// - Gently animated, clickable Tlatoāni & Mācron hint companions on every page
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

class _ExplainShellState extends State<ExplainShell> {
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  int _currentIndex = 0;
  final Set<String> _solvedIds = <String>{};
  final Set<String> _visitedIds = <String>{kExplainCurriculum.first.id};
  bool _notesOpen = false;
  bool _manualReducedMotion = false;

  ExplainSlide get _slide => kExplainCurriculum[_currentIndex];

  void _jumpToSlide(int index) {
    if (index < 0 || index >= kExplainCurriculum.length) return;
    setState(() {
      _currentIndex = index;
      _visitedIds.add(kExplainCurriculum[index].id);
    });
  }

  void _openNotes(bool isWide) {
    if (isWide) {
      setState(() => _notesOpen = !_notesOpen);
    } else {
      _scaffoldKey.currentState?.openEndDrawer();
    }
  }

  @override
  Widget build(BuildContext context) {
    final pal = ExplainPalette.of(context);
    final screenW = MediaQuery.sizeOf(context).width;
    final isWide = screenW >= 1080;
    final systemReduce = MediaQuery.disableAnimationsOf(context);
    final reducedMotion = systemReduce || _manualReducedMotion;
    final isSolved = _solvedIds.contains(_slide.id);

    final activeDialogue = (isSolved && _slide.solvedDialogue.isNotEmpty)
        ? _slide.solvedDialogue
        : _slide.openingDialogue;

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
        child: Stack(
          children: [
            Column(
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
                        child: SingleChildScrollView(
                          padding: EdgeInsets.fromLTRB(
                            screenW < 640 ? 16 : 32,
                            20,
                            screenW < 640 ? 16 : 32,
                            56,
                          ),
                          child: Center(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxWidth: 960),
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  // Editorial heading
                                  Text(
                                    '${_slide.topic}  ›  ${_slide.subtopic}',
                                    style: ExplainTypography.eyebrow(
                                      color: pal.accentTeal,
                                    ),
                                  ),
                                  const SizedBox(height: 6),
                                  Text(
                                    _slide.title,
                                    style: ExplainTypography.displaySerif(
                                      size: screenW < 640 ? 27 : 35,
                                      color: pal.ink,
                                      letterSpacing: -1.1,
                                    ),
                                  ),
                                  const SizedBox(height: 8),
                                  Text(
                                    _slide.subtitle,
                                    style: ExplainTypography.body(
                                      size: 15.5,
                                      color: pal.muted,
                                    ),
                                  ),
                                  const SizedBox(height: 16),
                                  // Playable Flame stage (no generic Next button!)
                                  PlayableStageHost(
                                    slide: _slide,
                                    reducedMotion: reducedMotion,
                                    hasNextSlide: _currentIndex <
                                        kExplainCurriculum.length - 1,
                                    onSolvedChanged: (solved) {
                                      if (solved) {
                                        setState(
                                          () => _solvedIds.add(_slide.id),
                                        );
                                      }
                                    },
                                    onAdvanceViaPortal: () =>
                                        _jumpToSlide(_currentIndex + 1),
                                    onOpenNotes: () => _openNotes(isWide),
                                  ),
                                  const SizedBox(height: 14),
                                  // Always-present gently animated clickable hint companions
                                  InteractiveHintGuides(
                                    slideId: _slide.id,
                                    tlatoaniHints: _slide.tlatoaniHints,
                                    macronHints: _slide.macronHints,
                                    reducedMotion: reducedMotion,
                                    macronMood: isSolved
                                        ? MacronMood.happy
                                        : MacronMood.curious,
                                    tlatoaniMood: isSolved
                                        ? TlatoaniMood.smiling
                                        : TlatoaniMood.calm,
                                  ),
                                  const SizedBox(height: 14),
                                  // Lively Tlatoāni & Mācron first-person dialogue
                                  CompanionDialogueStrip(
                                    turns: activeDialogue,
                                    macronMood: isSolved
                                        ? MacronMood.happy
                                        : MacronMood.curious,
                                    tlatoaniMood: isSolved
                                        ? TlatoaniMood.smiling
                                        : TlatoaniMood.calm,
                                  ),
                                  const SizedBox(height: 14),
                                  _buildInlineNotesStrip(pal, isWide),
                                ],
                              ),
                            ),
                          ),
                        ),
                      ),
                      if (isWide && _notesOpen)
                        Container(
                          width: 390,
                          decoration: BoxDecoration(
                            border: Border(
                              left: BorderSide(color: pal.border),
                            ),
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
            // Permanent lil' gray bottom-right watermark visible on ALL pages
            Positioned(
              right: 14,
              bottom: 10,
              child: _buildPermanentWatermark(pal),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildPermanentWatermark(ExplainPalette pal) {
    final watermarkGray = pal.isDark
        ? const Color(0xFF8A9692)
        : const Color(0xFF6E7774);

    return Semantics(
      link: true,
      label: 'EXPLāiN by Tlatoāni — LinkedIn profile',
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 5),
        decoration: BoxDecoration(
          color: pal.bg.withValues(alpha: 0.86),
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
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 8),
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
            capHeight: 18,
            darkSurface: pal.isDark,
            onTap: () => _jumpToSlide(0),
          ),
          const SizedBox(width: 14),
          // Quick Breadcrumb Index: TOPIC > SUBTOPIC > SUBSUBTOPIC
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
          // Dark / Light Theme toggle (Dark enabled by default!)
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
              minimumSize: const Size(44, 40),
              padding: const EdgeInsets.symmetric(horizontal: 12),
            ),
            icon: const Icon(Icons.menu_book_outlined, size: 17),
            label: Text(
              isWide ? 'Tlatoāni’s Notes' : 'Notes',
              style: const TextStyle(fontSize: 13, fontWeight: FontWeight.w600),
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
        padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 5),
        decoration: BoxDecoration(
          color: isActive ? pal.pill : Colors.transparent,
          borderRadius: BorderRadius.circular(6),
          border: isActive ? Border.all(color: pal.border) : null,
        ),
        child: Text(
          label,
          style: ExplainTypography.mono(
            size: 11.5,
            color: isActive ? pal.ink : pal.muted,
            weight: isActive ? FontWeight.w700 : FontWeight.w500,
            tabular: false,
          ),
        ),
      ),
    );
  }

  Widget _buildInlineNotesStrip(ExplainPalette pal, bool isWide) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
      decoration: BoxDecoration(
        color: pal.noteTray,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: pal.border),
      ),
      child: Row(
        children: [
          Icon(
            Icons.auto_stories_outlined,
            color: pal.accentTeal,
            size: 20,
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              'Want the deep math, misconception boundaries, and ${_slide.notes.references.length} primary papers behind this slide?',
              style: ExplainTypography.body(size: 13.5, color: pal.ink),
            ),
          ),
          const SizedBox(width: 10),
          TextButton(
            onPressed: () => _openNotes(isWide),
            child: Text(
              'Open Tlatoāni’s Notes →',
              style: TextStyle(
                fontWeight: FontWeight.w700,
                color: pal.accentTeal,
              ),
            ),
          ),
        ],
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

    return Drawer(
      width: 340,
      child: SafeArea(
        child: Column(
          children: [
            Container(
              padding: const EdgeInsets.fromLTRB(18, 16, 12, 16),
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
                padding: const EdgeInsets.symmetric(vertical: 12),
                children: [
                  Padding(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 18,
                      vertical: 4,
                    ),
                    child: Text(
                      'JUMP TO ANY SECTION · ${_solvedIds.length}/5 PLAYABLE SOLVED',
                      style: ExplainTypography.eyebrow(color: pal.muted),
                    ),
                  ),
                  const SizedBox(height: 6),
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
      selected: isCurrent,
      selectedTileColor: pal.pill,
      contentPadding: const EdgeInsets.symmetric(horizontal: 18, vertical: 2),
      leading: Icon(
        !slide.isPlayable
            ? Icons.menu_book_outlined
            : isSolved
                ? Icons.check_circle
                : isVisited
                    ? Icons.radio_button_checked
                    : Icons.radio_button_unchecked,
        size: 19,
        color: isSolved
            ? pal.accentTeal
            : isCurrent
                ? pal.accentCoral
                : pal.muted,
      ),
      title: Text(
        slide.subsubtopic,
        style: ExplainTypography.body(
          size: 13.5,
          weight: isCurrent ? FontWeight.w700 : FontWeight.w500,
          color: pal.ink,
          height: 1.3,
        ),
      ),
      subtitle: Text(
        '${slide.subtopic}${slide.isPlayable ? '' : ' · Roadmap + Notes'}',
        style: ExplainTypography.body(
          size: 11.5,
          color: pal.muted,
          height: 1.25,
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
      child: Icon(Icons.chevron_right, size: 16, color: color),
    );
  }
}
