import 'package:flutter/material.dart';
import 'package:google_fonts/google_fonts.dart';

import 'accent_presets.dart';

/// Semantic color tokens for the Kinetic Editorial design system.
///
/// Follows the 85% Monochrome / 15% Accent principle and enables runtime
/// customization of the accent color without rebuilding the entire palette.
@immutable
class AppColorsExtension extends ThemeExtension<AppColorsExtension> {
  const AppColorsExtension({
    required this.canvas,
    required this.surface,
    required this.muted,
    required this.textPrimary,
    required this.textSecondary,
    required this.accent,
    required this.onAccent,
    required this.hairline,
    required this.danger,
    required this.warning,
  });

  /// Obsidian Dark Mode palette (default).
  static const AppColorsExtension dark = AppColorsExtension(
    canvas: Color(0xFF0A0A0A),
    surface: Color(0xFF161716),
    muted: Color(0xFF2A2C2A),
    textPrimary: Color(0xFFFFFFFF),
    textSecondary: Color(0xFF8E928E),
    accent: Color(0xFF00E676),
    onAccent: Color(0xFF0A0A0A),
    hairline: Color(0xFF2A2C2A),
    danger: Color(0xFFFF4D4F),
    warning: Color(0xFFFFB020),
  );

  /// Concrete Light Mode palette.
  static const AppColorsExtension light = AppColorsExtension(
    canvas: Color(0xFFF4F5F4),
    surface: Color(0xFFFFFFFF),
    muted: Color(0xFFE2E5E2),
    textPrimary: Color(0xFF0A0A0A),
    textSecondary: Color(0xFF5E635E),
    accent: Color(0xFF00A854),
    onAccent: Color(0xFFFFFFFF),
    hairline: Color(0xFFD6DBD6),
    danger: Color(0xFFD92D20),
    warning: Color(0xFFB54708),
  );

  final Color canvas;
  final Color surface;
  final Color muted;
  final Color textPrimary;
  final Color textSecondary;
  final Color accent;
  final Color onAccent;
  final Color hairline;
  final Color danger;
  final Color warning;

  /// Returns a copy with [accent] overridden and an accessible [onAccent] ink.
  AppColorsExtension withAccent(Color customAccent) {
    final luminance = customAccent.computeLuminance();
    final ink = luminance > 0.42
        ? const Color(0xFF0A0A0A)
        : const Color(0xFFFFFFFF);
    return copyWith(accent: customAccent, onAccent: ink);
  }

  @override
  AppColorsExtension copyWith({
    Color? canvas,
    Color? surface,
    Color? muted,
    Color? textPrimary,
    Color? textSecondary,
    Color? accent,
    Color? onAccent,
    Color? hairline,
    Color? danger,
    Color? warning,
  }) {
    return AppColorsExtension(
      canvas: canvas ?? this.canvas,
      surface: surface ?? this.surface,
      muted: muted ?? this.muted,
      textPrimary: textPrimary ?? this.textPrimary,
      textSecondary: textSecondary ?? this.textSecondary,
      accent: accent ?? this.accent,
      onAccent: onAccent ?? this.onAccent,
      hairline: hairline ?? this.hairline,
      danger: danger ?? this.danger,
      warning: warning ?? this.warning,
    );
  }

  @override
  AppColorsExtension lerp(ThemeExtension<AppColorsExtension>? other, double t) {
    if (other is! AppColorsExtension) {
      return this;
    }
    return AppColorsExtension(
      canvas: Color.lerp(canvas, other.canvas, t) ?? canvas,
      surface: Color.lerp(surface, other.surface, t) ?? surface,
      muted: Color.lerp(muted, other.muted, t) ?? muted,
      textPrimary: Color.lerp(textPrimary, other.textPrimary, t) ?? textPrimary,
      textSecondary:
          Color.lerp(textSecondary, other.textSecondary, t) ?? textSecondary,
      accent: Color.lerp(accent, other.accent, t) ?? accent,
      onAccent: Color.lerp(onAccent, other.onAccent, t) ?? onAccent,
      hairline: Color.lerp(hairline, other.hairline, t) ?? hairline,
      danger: Color.lerp(danger, other.danger, t) ?? danger,
      warning: Color.lerp(warning, other.warning, t) ?? warning,
    );
  }
}

extension AppThemeContext on BuildContext {
  AppColorsExtension get appColors =>
      Theme.of(this).extension<AppColorsExtension>() ?? AppColorsExtension.dark;
}

/// Material 3 Kinetic Editorial themes for Dark (Obsidian) and Light (Concrete).
abstract final class AppTheme {
  static ThemeData dark({
    AccentPreset accentPreset = AccentPreset.signalGreen,
    Color? accentOverride,
  }) {
    final resolvedAccent = accentOverride ?? accentPreset.darkColor;
    final palette = resolvedAccent == AppColorsExtension.dark.accent
        ? AppColorsExtension.dark
        : AppColorsExtension.dark.withAccent(resolvedAccent);
    return _buildTheme(brightness: Brightness.dark, colors: palette);
  }

  static ThemeData light({
    AccentPreset accentPreset = AccentPreset.signalGreen,
    Color? accentOverride,
  }) {
    final resolvedAccent = accentOverride ?? accentPreset.lightColor;
    final palette = resolvedAccent == AppColorsExtension.light.accent
        ? AppColorsExtension.light
        : AppColorsExtension.light.withAccent(resolvedAccent);
    return _buildTheme(brightness: Brightness.light, colors: palette);
  }

  static ThemeData _buildTheme({
    required Brightness brightness,
    required AppColorsExtension colors,
  }) {
    final isDark = brightness == Brightness.dark;

    final colorScheme = ColorScheme(
      brightness: brightness,
      primary: colors.accent,
      onPrimary: colors.onAccent,
      secondary: colors.textPrimary,
      onSecondary: colors.canvas,
      error: colors.danger,
      onError: const Color(0xFFFFFFFF),
      surface: colors.surface,
      onSurface: colors.textPrimary,
      surfaceContainerLowest: colors.canvas,
      surfaceContainerLow: colors.surface,
      surfaceContainer: colors.surface,
      surfaceContainerHigh: colors.muted,
      surfaceContainerHighest: colors.muted,
      onSurfaceVariant: colors.textSecondary,
      outline: colors.hairline,
      outlineVariant: colors.hairline,
    );

    final textTheme = _buildTextTheme(colors);

    return ThemeData(
      useMaterial3: true,
      brightness: brightness,
      colorScheme: colorScheme,
      scaffoldBackgroundColor: colors.canvas,
      canvasColor: colors.canvas,
      textTheme: textTheme,
      extensions: <ThemeExtension<dynamic>>[colors],
      appBarTheme: AppBarTheme(
        backgroundColor: colors.canvas,
        foregroundColor: colors.textPrimary,
        elevation: 0,
        scrolledUnderElevation: 0,
        centerTitle: false,
        titleTextStyle: textTheme.titleLarge,
        surfaceTintColor: Colors.transparent,
      ),
      dividerTheme: DividerThemeData(
        color: colors.hairline,
        thickness: 1,
        space: 1,
      ),
      cardTheme: CardThemeData(
        color: colors.surface,
        elevation: 0,
        margin: EdgeInsets.zero,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(16),
          side: BorderSide(color: colors.hairline),
        ),
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: colors.accent,
          foregroundColor: colors.onAccent,
          shape: const StadiumBorder(),
          padding: const EdgeInsets.symmetric(horizontal: 24, vertical: 14),
          textStyle: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.2,
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: colors.textPrimary,
          side: BorderSide(color: colors.hairline),
          shape: const StadiumBorder(),
          padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 14),
          textStyle: GoogleFonts.plusJakartaSans(
            fontSize: 14,
            fontWeight: FontWeight.w600,
            letterSpacing: -0.2,
          ),
        ),
      ),
      inputDecorationTheme: InputDecorationTheme(
        filled: true,
        fillColor: colors.surface,
        hintStyle: textTheme.bodyMedium?.copyWith(color: colors.textSecondary),
        labelStyle: textTheme.labelMedium?.copyWith(
          color: colors.textSecondary,
        ),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 14,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colors.hairline),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colors.hairline),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide(color: colors.accent, width: 1.5),
        ),
      ),
      chipTheme: ChipThemeData(
        backgroundColor: colors.muted,
        selectedColor: colors.accent,
        labelStyle: GoogleFonts.inter(
          fontSize: 12,
          fontWeight: FontWeight.w600,
          color: colors.textPrimary,
        ),
        secondaryLabelStyle: GoogleFonts.inter(
          fontSize: 12,
          fontWeight: FontWeight.w700,
          color: colors.onAccent,
        ),
        side: BorderSide(color: colors.hairline),
        shape: const StadiumBorder(),
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      ),
      navigationBarTheme: NavigationBarThemeData(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        elevation: 0,
        height: 70,
        indicatorColor: colors.accent.withValues(alpha: isDark ? 0.16 : 0.14),
        labelBehavior: NavigationDestinationLabelBehavior.alwaysShow,
        iconTheme: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return IconThemeData(
            size: 22,
            color: isSelected ? colors.accent : colors.textSecondary,
          );
        }),
        labelTextStyle: WidgetStateProperty.resolveWith((states) {
          final isSelected = states.contains(WidgetState.selected);
          return GoogleFonts.inter(
            fontSize: 11,
            fontWeight: isSelected ? FontWeight.w700 : FontWeight.w500,
            letterSpacing: 0.4,
            color: isSelected ? colors.textPrimary : colors.textSecondary,
          );
        }),
      ),
      dialogTheme: DialogThemeData(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(20),
          side: BorderSide(color: colors.hairline),
        ),
      ),
      bottomSheetTheme: BottomSheetThemeData(
        backgroundColor: colors.surface,
        surfaceTintColor: Colors.transparent,
        shape: RoundedRectangleBorder(
          borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
          side: BorderSide(color: colors.hairline),
        ),
      ),
    );
  }

  static TextTheme _buildTextTheme(AppColorsExtension colors) {
    final display = GoogleFonts.plusJakartaSansTextTheme();
    final body = GoogleFonts.interTextTheme();
    const tabular = <FontFeature>[FontFeature.tabularFigures()];

    return TextTheme(
      displayLarge: display.displayLarge?.copyWith(
        fontSize: 44,
        fontWeight: FontWeight.w800,
        height: 1.02,
        letterSpacing: -1.6,
        color: colors.textPrimary,
      ),
      displayMedium: display.displayMedium?.copyWith(
        fontSize: 34,
        fontWeight: FontWeight.w800,
        height: 1.06,
        letterSpacing: -1.2,
        color: colors.textPrimary,
      ),
      displaySmall: display.displaySmall?.copyWith(
        fontSize: 28,
        fontWeight: FontWeight.w800,
        height: 1.1,
        letterSpacing: -0.9,
        color: colors.textPrimary,
      ),
      headlineLarge: display.headlineLarge?.copyWith(
        fontSize: 24,
        fontWeight: FontWeight.w800,
        height: 1.14,
        letterSpacing: -0.7,
        color: colors.textPrimary,
      ),
      headlineMedium: display.headlineMedium?.copyWith(
        fontSize: 20,
        fontWeight: FontWeight.w700,
        height: 1.2,
        letterSpacing: -0.5,
        color: colors.textPrimary,
      ),
      headlineSmall: display.headlineSmall?.copyWith(
        fontSize: 18,
        fontWeight: FontWeight.w700,
        height: 1.24,
        letterSpacing: -0.4,
        color: colors.textPrimary,
      ),
      titleLarge: display.titleLarge?.copyWith(
        fontSize: 17,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.35,
        color: colors.textPrimary,
      ),
      titleMedium: display.titleMedium?.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.25,
        color: colors.textPrimary,
      ),
      titleSmall: display.titleSmall?.copyWith(
        fontSize: 13,
        fontWeight: FontWeight.w700,
        letterSpacing: -0.15,
        color: colors.textPrimary,
      ),
      bodyLarge: body.bodyLarge?.copyWith(
        fontSize: 15,
        fontWeight: FontWeight.w400,
        height: 1.45,
        color: colors.textPrimary,
        fontFeatures: tabular,
      ),
      bodyMedium: body.bodyMedium?.copyWith(
        fontSize: 14,
        fontWeight: FontWeight.w400,
        height: 1.45,
        color: colors.textPrimary,
        fontFeatures: tabular,
      ),
      bodySmall: body.bodySmall?.copyWith(
        fontSize: 12,
        fontWeight: FontWeight.w400,
        height: 1.4,
        color: colors.textSecondary,
        fontFeatures: tabular,
      ),
      labelLarge: body.labelLarge?.copyWith(
        fontSize: 13,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.2,
        color: colors.textPrimary,
        fontFeatures: tabular,
      ),
      labelMedium: body.labelMedium?.copyWith(
        fontSize: 11,
        fontWeight: FontWeight.w600,
        letterSpacing: 0.7,
        color: colors.textSecondary,
        fontFeatures: tabular,
      ),
      labelSmall: body.labelSmall?.copyWith(
        fontSize: 10,
        fontWeight: FontWeight.w700,
        letterSpacing: 1.0,
        color: colors.textSecondary,
        fontFeatures: tabular,
      ),
    );
  }
}
