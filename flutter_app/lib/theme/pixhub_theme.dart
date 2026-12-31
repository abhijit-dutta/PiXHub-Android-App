import 'package:material_ui/material_ui.dart';
import 'package:google_fonts/google_fonts.dart';

/// PiXHub Editorial Studio — Stitch v3 Monochrome Design System
/// Source: DESIGN.md & tailwind.config.js (synced 2027-01-01)
class PiXColors {
  // Primary monochrome accent (light: obsidian #18181B, dark: studio white #FFFFFF)
  static const Color accentMono = Color(0xFF18181B);
  static const Color onAccentMono = Color(0xFFFFFFFF);
  static const Color accentMonoDark = Color(0xFFFFFFFF);
  static const Color onAccentMonoDark = Color(0xFF18181B);

  // Kept as semantic aliases mapped to monochrome so every legacy callsite matches Stitch v3
  static const Color accentLime = accentMono;
  static const Color onAccentLime = onAccentMono;

  static const Color heroBlush = Color(0xFFF5B8C8);
  static const Color heroScrim = Color(0xFF2A1F24);
  static const Color success = Color(0xFF15803D);
  static const Color warning = Color(0xFFB45309);

  // Light M3 tokens
  static const Color lightPrimary = Color(0xFF18181B);
  static const Color lightOnPrimary = Color(0xFFFFFFFF);
  static const Color lightPrimaryContainer = Color(0xFF303033);
  static const Color lightSurface = Color(0xFFFDF8F8);
  static const Color lightSurfaceLowest = Color(0xFFFFFFFF);
  static const Color lightSurfaceLow = Color(0xFFF7F3F2);
  static const Color lightSurfaceContainer = Color(0xFFF1EDED);
  static const Color lightSurfaceHigh = Color(0xFFEBE7E7);
  static const Color lightSurfaceHighest = Color(0xFFE5E2E1);
  static const Color lightOnSurface = Color(0xFF1C1B1C);
  static const Color lightOnSurfaceVariant = Color(0xFF47464B);
  static const Color lightOutline = Color(0xFF77767B);
  static const Color lightOutlineVariant = Color(0xFFC8C5CB);
  static const Color lightError = Color(0xFFBA1A1A);
  static const Color lightErrorContainer = Color(0xFFFFDAD6);
  static const Color lightOnErrorContainer = Color(0xFF93000A);

  // Dark M3 tokens (dark-primary: #FFFFFF in Stitch v3!)
  static const Color darkPrimary = Color(0xFFFFFFFF);
  static const Color darkOnPrimary = Color(0xFF18181B);
  static const Color darkPrimaryContainer = Color(0xFF303033);
  static const Color darkSurface = Color(0xFF141313);
  static const Color darkSurfaceLowest = Color(0xFF0E0E0E);
  static const Color darkSurfaceLow = Color(0xFF1C1B1C);
  static const Color darkSurfaceContainer = Color(0xFF201F20);
  static const Color darkSurfaceHigh = Color(0xFF2B2A2A);
  static const Color darkSurfaceHighest = Color(0xFF353435);
  static const Color darkOnSurface = Color(0xFFE5E2E1);
  static const Color darkOnSurfaceVariant = Color(0xFFC8C5CB);
  static const Color darkOutline = Color(0xFF919095);
  static const Color darkOutlineVariant = Color(0xFF47464B);
  static const Color darkError = Color(0xFFFFB4AB);
  static const Color darkErrorContainer = Color(0xFF93000A);
  static const Color darkOnErrorContainer = Color(0xFFFFDAD6);

  /// Polarity-aware monochrome accent (obsidian in light, studio white in dark).
  static Color accentOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? accentMonoDark : accentMono;

  static Color onAccentOf(BuildContext context) =>
      Theme.of(context).brightness == Brightness.dark ? onAccentMonoDark : onAccentMono;
}

class PiXSpacing {
  static const double xs = 4;
  static const double sm = 8;
  static const double md = 12;
  static const double lg = 16;
  static const double xl = 24;
  static const double section = 28;
  static const double pageMargin = 20;
  static const double bottomNavClearance = 112;
}

/// Typography — Stitch v3: Plus Jakarta Sans (700) + Inter + JetBrains Mono
class PiXType {
  static TextStyle displayLgMobile(Color color) => GoogleFonts.plusJakartaSans(
        fontSize: 32,
        height: 36 / 32,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.6,
        color: color,
      );

  static TextStyle headlineLgMobile(Color color) => GoogleFonts.plusJakartaSans(
        fontSize: 26,
        height: 32 / 26,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.5,
        color: color,
      );

  static TextStyle headlineMd(Color color) => GoogleFonts.plusJakartaSans(
        fontSize: 22,
        height: 28 / 22,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.3,
        color: color,
      );

  static TextStyle titleLg(Color color) => GoogleFonts.inter(
        fontSize: 18,
        height: 24 / 18,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.2,
        color: color,
      );

  static TextStyle titleMd(Color color) => GoogleFonts.inter(
        fontSize: 16,
        height: 22 / 16,
        fontWeight: FontWeight.w600,
        letterSpacing: -0.1,
        color: color,
      );

  static TextStyle bodyLg(Color color) => GoogleFonts.inter(
        fontSize: 16,
        height: 24 / 16,
        fontWeight: FontWeight.w400,
        color: color,
      );

  static TextStyle bodyMd(Color color) => GoogleFonts.inter(
        fontSize: 14,
        height: 20 / 14,
        fontWeight: FontWeight.w400,
        color: color,
      );

  static TextStyle bodySm(Color color) => GoogleFonts.inter(
        fontSize: 12,
        height: 16 / 12,
        fontWeight: FontWeight.w400,
        letterSpacing: 0.1,
        color: color,
      );

  static TextStyle labelLg(Color color) => GoogleFonts.inter(
        fontSize: 14,
        height: 20 / 14,
        fontWeight: FontWeight.w600,
        color: color,
      );

  static TextStyle labelMd(Color color) => GoogleFonts.inter(
        fontSize: 12,
        height: 16 / 12,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.1,
        color: color,
      );

  static TextStyle labelSm(Color color) => GoogleFonts.inter(
        fontSize: 12,
        height: 14 / 12,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.1,
        color: color,
      );

  static TextStyle monoSm(Color color) => GoogleFonts.jetBrainsMono(
        fontSize: 12,
        height: 16 / 12,
        fontWeight: FontWeight.w500,
        letterSpacing: 0.2,
        color: color,
      );
}

ThemeData buildPiXTheme(Brightness brightness) {
  final isDark = brightness == Brightness.dark;
  final scheme = isDark
      ? const ColorScheme(
          brightness: Brightness.dark,
          primary: PiXColors.darkPrimary,
          onPrimary: PiXColors.darkOnPrimary,
          primaryContainer: PiXColors.darkPrimaryContainer,
          onPrimaryContainer: Color(0xFFF4F0EF),
          secondary: Color(0xFFC9C6C7),
          onSecondary: Color(0xFF1C1B1D),
          secondaryContainer: Color(0xFF474648),
          onSecondaryContainer: Color(0xFFE5E1E3),
          tertiary: Color(0xFFCBC6BD),
          onTertiary: Color(0xFF1D1B16),
          error: PiXColors.darkError,
          onError: Color(0xFF690005),
          errorContainer: PiXColors.darkErrorContainer,
          onErrorContainer: PiXColors.darkOnErrorContainer,
          surface: PiXColors.darkSurface,
          onSurface: PiXColors.darkOnSurface,
          onSurfaceVariant: PiXColors.darkOnSurfaceVariant,
          outline: PiXColors.darkOutline,
          outlineVariant: PiXColors.darkOutlineVariant,
          surfaceContainerLowest: PiXColors.darkSurfaceLowest,
          surfaceContainerLow: PiXColors.darkSurfaceLow,
          surfaceContainer: PiXColors.darkSurfaceContainer,
          surfaceContainerHigh: PiXColors.darkSurfaceHigh,
          surfaceContainerHighest: PiXColors.darkSurfaceHighest,
        )
      : const ColorScheme(
          brightness: Brightness.light,
          primary: PiXColors.lightPrimary,
          onPrimary: PiXColors.lightOnPrimary,
          primaryContainer: PiXColors.lightPrimaryContainer,
          onPrimaryContainer: Color(0xFFF4F0EF),
          secondary: Color(0xFF5F5E5F),
          onSecondary: Color(0xFFFFFFFF),
          secondaryContainer: Color(0xFFE5E1E3),
          onSecondaryContainer: Color(0xFF1C1B1C),
          tertiary: Color(0xFF47464B),
          onTertiary: Color(0xFFFFFFFF),
          error: PiXColors.lightError,
          onError: Color(0xFFFFFFFF),
          errorContainer: PiXColors.lightErrorContainer,
          onErrorContainer: PiXColors.lightOnErrorContainer,
          surface: PiXColors.lightSurface,
          onSurface: PiXColors.lightOnSurface,
          onSurfaceVariant: PiXColors.lightOnSurfaceVariant,
          outline: PiXColors.lightOutline,
          outlineVariant: PiXColors.lightOutlineVariant,
          surfaceContainerLowest: PiXColors.lightSurfaceLowest,
          surfaceContainerLow: PiXColors.lightSurfaceLow,
          surfaceContainer: PiXColors.lightSurfaceContainer,
          surfaceContainerHigh: PiXColors.lightSurfaceHigh,
          surfaceContainerHighest: PiXColors.lightSurfaceHighest,
        );

  return ThemeData(
    useMaterial3: true,
    brightness: brightness,
    colorScheme: scheme,
    scaffoldBackgroundColor: scheme.surface,
    textTheme: GoogleFonts.interTextTheme(
      isDark ? ThemeData.dark().textTheme : ThemeData.light().textTheme,
    ),
    chipTheme: ChipThemeData(
      shape: const StadiumBorder(),
      side: BorderSide(color: scheme.outlineVariant.withValues(alpha: 0.45)),
      selectedColor: scheme.primary,
      backgroundColor: scheme.surfaceContainerLowest,
      labelStyle: PiXType.labelMd(scheme.onSurface),
    ),
  );
}
