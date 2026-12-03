import 'package:flutter/material.dart';

import '../data/curriculum.dart';
import '../theme/explain_theme.dart';
import 'companions.dart';

/// Scholarly "Tlatoāni's Notes" drawer/panel accessible from every page.
/// Carries the exact formal equations, misconception clarifications, and
/// tracked primary academic references without cluttering the main canvas.
class TlatoaniNotesPanel extends StatelessWidget {
  const TlatoaniNotesPanel({
    super.key,
    required this.slide,
    required this.onClose,
  });

  final ExplainSlide slide;
  final VoidCallback onClose;

  @override
  Widget build(BuildContext context) {
    final pal = ExplainPalette.of(context);
    final notes = slide.notes;

    return Material(
      color: pal.card,
      child: Column(
        children: [
          Container(
            padding: const EdgeInsets.fromLTRB(18, 14, 10, 14),
            decoration: BoxDecoration(
              color: pal.noteTray,
              border: Border(bottom: BorderSide(color: pal.border)),
            ),
            child: Row(
              children: [
                const TlatoaniAvatar(size: 38, mood: TlatoaniMood.intrigued),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        'TLATOĀNI’S NOTES',
                        style: ExplainTypography.eyebrow(color: pal.accentTeal),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        slide.subsubtopic,
                        style: ExplainTypography.body(
                          size: 13.5,
                          weight: FontWeight.w600,
                          color: pal.ink,
                          height: 1.25,
                        ),
                      ),
                    ],
                  ),
                ),
                IconButton(
                  tooltip: 'Close Tlatoāni’s Notes',
                  onPressed: onClose,
                  icon: Icon(Icons.close, color: pal.ink),
                ),
              ],
            ),
          ),
          Expanded(
            child: ListView(
              padding: const EdgeInsets.all(18),
              children: [
                // Italic editorial slogan with coral left stripe (`macron.dev` style)
                Container(
                  padding: const EdgeInsets.fromLTRB(14, 8, 8, 8),
                  decoration: BoxDecoration(
                    border: Border(
                      left: BorderSide(color: pal.accentCoral, width: 3),
                    ),
                  ),
                  child: Text(
                    notes.slogan,
                    style: ExplainTypography.slogan(
                      size: 17.5,
                      color: pal.accentTeal,
                    ),
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  'UNDER THE HOOD (FORMAL INTUITION)',
                  style: ExplainTypography.eyebrow(color: pal.muted),
                ),
                const SizedBox(height: 8),
                Text(
                  notes.formalSummary,
                  style: ExplainTypography.body(
                    size: 14.5,
                    color: pal.ink,
                    height: 1.6,
                  ),
                ),
                const SizedBox(height: 16),
                // Formal equations tray
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: pal.codeSurface,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: pal.border),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      for (var i = 0; i < notes.equations.length; i++) ...[
                        if (i > 0) const SizedBox(height: 8),
                        SelectableText(
                          notes.equations[i],
                          style: ExplainTypography.mono(
                            size: 13,
                            color: pal.isDark
                                ? ExplainColors.cyanGlow
                                : ExplainColors.ink,
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
                const SizedBox(height: 18),
                // Misconception boundary callout
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: pal.accentCoral.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(
                      color: pal.accentCoral.withValues(alpha: 0.42),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.verified_outlined,
                            size: 16,
                            color: pal.accentCoral,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              'PRECISION & MISCONCEPTION CHECK',
                              style: ExplainTypography.eyebrow(
                                color: pal.accentCoral,
                              ),
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      Text(
                        notes.misconceptionCheck,
                        style: ExplainTypography.body(
                          size: 14,
                          color: pal.ink,
                          height: 1.55,
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(height: 20),
                Text(
                  'PRIMARY REFERENCES (${notes.references.length})',
                  style: ExplainTypography.eyebrow(color: pal.muted),
                ),
                const SizedBox(height: 10),
                for (final ref in notes.references)
                  Container(
                    margin: const EdgeInsets.only(bottom: 10),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: pal.cardElevated,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: pal.border),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          '${ref.authors} (${ref.year})',
                          style: ExplainTypography.body(
                            size: 12.5,
                            weight: FontWeight.w700,
                            color: pal.accentTeal,
                            height: 1.3,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          ref.title,
                          style: ExplainTypography.body(
                            size: 13.5,
                            weight: FontWeight.w500,
                            color: pal.ink,
                            height: 1.35,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          ref.identifier != null
                              ? '${ref.venue} · ${ref.identifier}'
                              : ref.venue,
                          style: ExplainTypography.mono(
                            size: 11.5,
                            color: pal.muted,
                            tabular: false,
                          ),
                        ),
                      ],
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}
