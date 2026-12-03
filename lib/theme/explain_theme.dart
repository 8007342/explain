import 'package:flutter/material.dart';

/// Core color constants aligned with `macron.dev` and the Tlatoāni + Mācron Canon.
abstract final class ExplainColors {
  // Light warm-paper shell
  static const Color paper = Color(0xFFF7F3E9);
  static const Color cardPaper = Color(0xFFFFFCF3);
  static const Color cardBright = Color(0xFFFFFDF7);
  static const Color cardBorderWarm = Color(0xFFDAD8C8);
  static const Color ink = Color(0xFF173F3D);
  static const Color mutedSage = Color(0xFF566761);
  static const Color hairline = Color(0xFFD6DBCF);
  static const Color pillSurface = Color(0xFFEDF0E5);
  static const Color noteTray = Color(0xFFE8EDDF);
  static const Color codeSurface = Color(0xFFEDE8DA);
  static const Color teal = Color(0xFF276D69);
  static const Color coral = Color(0xFFAE4B40);

  // Dark workshop shell (default theme — derived from `macron.dev` dark mode)
  static const Color darkBg = Color(0xFF0F1D1C);
  static const Color darkCard = Color(0xFF152927);
  static const Color darkCardElevated = Color(0xFF1A3330);
  static const Color darkBorder = Color(0xFF2A4542);
  static const Color darkPill = Color(0xFF1C3634);
  static const Color darkNoteTray = Color(0xFF132826);
  static const Color darkCode = Color(0xFF0A1716);
  static const Color darkInk = Color(0xFFECE6D6);
  static const Color darkMuted = Color(0xFFA3B2AC);
  static const Color darkTeal = Color(0xFF7CC4BD);
  static const Color darkCoral = Color(0xFFE8907F);

  // Character canon coordinates
  static const Color axolotlPink = Color(0xFFF39A9A);
  static const Color gillCoral = Color(0xFFEC6F7B);
  static const Color tunicCream = Color(0xFFEFE0C4);
  static const Color deepTeal = Color(0xFF123E42);
  static const Color macronShell = Color(0xFFE4D4B5);
  static const Color macronScreen = Color(0xFF102B2E);
  static const Color cyanGlow = Color(0xFF62D6D1);

  // Interactive Flame stage ("Inside Mācron's Screen")
  static const Color stageCanvas = Color(0xFF102B2E);
  static const Color stageRecess = Color(0xFF0A1716);
  static const Color stageCard = Color(0xFF152927);
  static const Color stageGrid = Color(0xFF2B4240);
  static const Color stageInk = Color(0xFFECE6D6);
  static const Color stageMuted = Color(0xFFA3B2AC);
  static const Color stageTeal = Color(0xFF7CC4BD);
  static const Color stageCoral = Color(0xFFE8907F);
  static const Color stageGold = Color(0xFFF4C97A);
}

/// Adaptive palette exposed through `Theme.of(context).extension<ExplainPalette>()`.
class ExplainPalette extends ThemeExtension<ExplainPalette> {
  const ExplainPalette({
    required this.isDark,
    required this.bg,
    required this.card,
    required this.cardElevated,
    required this.border,
    required this.pill,
    required this.noteTray,
    required this.codeSurface,
    required this.ink,
    required this.muted,
    required this.accentTeal,
    required this.accentCoral,
    required this.portalBg,
    required this.portalFg,
  });

  final bool isDark;
  final Color bg;
  final Color card;
  final Color cardElevated;
  final Color border;
  final Color pill;
  final Color noteTray;
  final Color codeSurface;
  final Color ink;
  final Color muted;
  final Color accentTeal;
  final Color accentCoral;
  final Color portalBg;
  final Color portalFg;

  static const ExplainPalette dark = ExplainPalette(
    isDark: true,
    bg: ExplainColors.darkBg,
    card: ExplainColors.darkCard,
    cardElevated: ExplainColors.darkCardElevated,
    border: ExplainColors.darkBorder,
    pill: ExplainColors.darkPill,
    noteTray: ExplainColors.darkNoteTray,
    codeSurface: ExplainColors.darkCode,
    ink: ExplainColors.darkInk,
    muted: ExplainColors.darkMuted,
    accentTeal: ExplainColors.darkTeal,
    accentCoral: ExplainColors.darkCoral,
    portalBg: ExplainColors.teal,
    portalFg: ExplainColors.paper,
  );

  static const ExplainPalette light = ExplainPalette(
    isDark: false,
    bg: ExplainColors.paper,
    card: ExplainColors.cardPaper,
    cardElevated: ExplainColors.cardBright,
    border: ExplainColors.hairline,
    pill: ExplainColors.pillSurface,
    noteTray: ExplainColors.noteTray,
    codeSurface: ExplainColors.codeSurface,
    ink: ExplainColors.ink,
    muted: ExplainColors.mutedSage,
    accentTeal: ExplainColors.teal,
    accentCoral: ExplainColors.coral,
    portalBg: ExplainColors.ink,
    portalFg: ExplainColors.paper,
  );

  static ExplainPalette of(BuildContext context) {
    return Theme.of(context).extension<ExplainPalette>() ?? ExplainPalette.dark;
  }

  @override
  ExplainPalette copyWith({
    bool? isDark,
    Color? bg,
    Color? card,
    Color? cardElevated,
    Color? border,
    Color? pill,
    Color? noteTray,
    Color? codeSurface,
    Color? ink,
    Color? muted,
    Color? accentTeal,
    Color? accentCoral,
    Color? portalBg,
    Color? portalFg,
  }) {
    return ExplainPalette(
      isDark: isDark ?? this.isDark,
      bg: bg ?? this.bg,
      card: card ?? this.card,
      cardElevated: cardElevated ?? this.cardElevated,
      border: border ?? this.border,
      pill: pill ?? this.pill,
      noteTray: noteTray ?? this.noteTray,
      codeSurface: codeSurface ?? this.codeSurface,
      ink: ink ?? this.ink,
      muted: muted ?? this.muted,
      accentTeal: accentTeal ?? this.accentTeal,
      accentCoral: accentCoral ?? this.accentCoral,
      portalBg: portalBg ?? this.portalBg,
      portalFg: portalFg ?? this.portalFg,
    );
  }

  @override
  ExplainPalette lerp(ThemeExtension<ExplainPalette>? other, double t) {
    if (other is! ExplainPalette) return this;
    return ExplainPalette(
      isDark: t < 0.5 ? isDark : other.isDark,
      bg: Color.lerp(bg, other.bg, t)!,
      card: Color.lerp(card, other.card, t)!,
      cardElevated: Color.lerp(cardElevated, other.cardElevated, t)!,
      border: Color.lerp(border, other.border, t)!,
      pill: Color.lerp(pill, other.pill, t)!,
      noteTray: Color.lerp(noteTray, other.noteTray, t)!,
      codeSurface: Color.lerp(codeSurface, other.codeSurface, t)!,
      ink: Color.lerp(ink, other.ink, t)!,
      muted: Color.lerp(muted, other.muted, t)!,
      accentTeal: Color.lerp(accentTeal, other.accentTeal, t)!,
      accentCoral: Color.lerp(accentCoral, other.accentCoral, t)!,
      portalBg: Color.lerp(portalBg, other.portalBg, t)!,
      portalFg: Color.lerp(portalFg, other.portalFg, t)!,
    );
  }
}

abstract final class ExplainTypography {
  static const List<String> serifFallback = <String>[
    'Georgia',
    'Times New Roman',
    'serif',
  ];

  static const List<String> sansFallback = <String>[
    'system-ui',
    '-apple-system',
    'Segoe UI',
    'sans-serif',
  ];

  static const List<String> monoFallback = <String>[
    'ui-monospace',
    'SFMono-Regular',
    'Menlo',
    'Consolas',
    'monospace',
  ];

  static TextStyle displaySerif({
    double size = 32,
    Color color = ExplainColors.darkInk,
    FontStyle fontStyle = FontStyle.normal,
    double letterSpacing = -0.9,
  }) {
    return TextStyle(
      fontFamily: 'Georgia',
      fontFamilyFallback: serifFallback,
      fontSize: size,
      fontWeight: FontWeight.w400,
      fontStyle: fontStyle,
      height: 1.15,
      letterSpacing: letterSpacing,
      color: color,
    );
  }

  static TextStyle slogan({
    double size = 18,
    Color color = ExplainColors.darkTeal,
  }) {
    return displaySerif(
      size: size,
      color: color,
      fontStyle: FontStyle.italic,
      letterSpacing: -0.2,
    );
  }

  static TextStyle body({
    double size = 15,
    FontWeight weight = FontWeight.w400,
    Color color = ExplainColors.darkInk,
    double height = 1.6,
  }) {
    return TextStyle(
      fontFamilyFallback: sansFallback,
      fontSize: size,
      fontWeight: weight,
      height: height,
      color: color,
    );
  }

  static TextStyle eyebrow({Color color = ExplainColors.darkMuted}) {
    return TextStyle(
      fontFamilyFallback: sansFallback,
      fontSize: 11,
      fontWeight: FontWeight.w700,
      letterSpacing: 1.6,
      color: color,
    );
  }

  static TextStyle mono({
    double size = 13,
    Color color = ExplainColors.darkInk,
    FontWeight weight = FontWeight.w500,
    bool tabular = true,
  }) {
    return TextStyle(
      fontFamily: 'monospace',
      fontFamilyFallback: monoFallback,
      fontSize: size,
      fontWeight: weight,
      height: 1.5,
      color: color,
      fontFeatures:
          tabular ? const <FontFeature>[FontFeature.tabularFigures()] : null,
    );
  }
}

ThemeData buildExplainTheme({required bool isDark}) {
  final pal = isDark ? ExplainPalette.dark : ExplainPalette.light;
  final colorScheme = ColorScheme.fromSeed(
    seedColor: ExplainColors.teal,
    brightness: isDark ? Brightness.dark : Brightness.light,
    surface: pal.bg,
  ).copyWith(
    primary: isDark ? ExplainColors.cyanGlow : ExplainColors.ink,
    onPrimary: isDark ? ExplainColors.stageRecess : ExplainColors.paper,
    secondary: pal.accentTeal,
    onSecondary: pal.bg,
    tertiary: pal.accentCoral,
    surface: pal.bg,
    onSurface: pal.ink,
    outline: pal.border,
  );

  return ThemeData(
    useMaterial3: true,
    brightness: isDark ? Brightness.dark : Brightness.light,
    colorScheme: colorScheme,
    scaffoldBackgroundColor: pal.bg,
    dividerColor: pal.border,
    extensions: <ThemeExtension<dynamic>>[pal],
    appBarTheme: AppBarTheme(
      backgroundColor: pal.card,
      foregroundColor: pal.ink,
      elevation: 0,
      scrolledUnderElevation: 0,
      surfaceTintColor: Colors.transparent,
    ),
    drawerTheme: DrawerThemeData(
      backgroundColor: pal.card,
      surfaceTintColor: Colors.transparent,
    ),
    sliderTheme: SliderThemeData(
      activeTrackColor: isDark ? ExplainColors.cyanGlow : ExplainColors.teal,
      thumbColor: isDark ? ExplainColors.cyanGlow : ExplainColors.ink,
      inactiveTrackColor: pal.border,
    ),
    chipTheme: ChipThemeData(
      backgroundColor: pal.cardElevated,
      selectedColor: isDark ? ExplainColors.teal : ExplainColors.ink,
      side: BorderSide(color: pal.border),
      labelStyle: ExplainTypography.body(size: 12.5, color: pal.ink),
    ),
    textTheme: TextTheme(
      headlineLarge: ExplainTypography.displaySerif(
        size: 36,
        color: pal.ink,
        letterSpacing: -1.4,
      ),
      headlineMedium: ExplainTypography.displaySerif(
        size: 28,
        color: pal.ink,
        letterSpacing: -0.8,
      ),
      titleMedium: ExplainTypography.body(
        size: 16,
        weight: FontWeight.w600,
        color: pal.ink,
      ),
      bodyLarge: ExplainTypography.body(size: 16, color: pal.ink),
      bodyMedium: ExplainTypography.body(size: 14.5, color: pal.ink),
      labelLarge: ExplainTypography.body(
        size: 13,
        weight: FontWeight.w600,
        color: pal.ink,
      ),
    ),
    filledButtonTheme: FilledButtonThemeData(
      style: FilledButton.styleFrom(
        backgroundColor: isDark ? ExplainColors.teal : ExplainColors.ink,
        foregroundColor: ExplainColors.paper,
        minimumSize: const Size(44, 44),
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    ),
    outlinedButtonTheme: OutlinedButtonThemeData(
      style: OutlinedButton.styleFrom(
        foregroundColor: pal.ink,
        minimumSize: const Size(44, 44),
        side: BorderSide(color: pal.border),
        padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 10),
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
      ),
    ),
  );
}
