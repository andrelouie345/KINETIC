import 'package:athletic_performance/core/theme/app_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('AppTheme & AppColorsExtension', () {
    test('dark theme matches Obsidian & Signal Green tokens', () {
      final theme = AppTheme.dark();
      final colors = theme.extension<AppColorsExtension>();

      expect(colors, isNotNull);
      expect(theme.brightness, Brightness.dark);
      expect(theme.scaffoldBackgroundColor, const Color(0xFF0A0A0A));
      expect(colors!.canvas, const Color(0xFF0A0A0A));
      expect(colors.surface, const Color(0xFF161716));
      expect(colors.muted, const Color(0xFF2A2C2A));
      expect(colors.textPrimary, const Color(0xFFFFFFFF));
      expect(colors.textSecondary, const Color(0xFF8E928E));
      expect(colors.accent, const Color(0xFF00E676));
      expect(theme.colorScheme.primary, const Color(0xFF00E676));
    });

    test('light theme matches Concrete & Deep Kinetic Green tokens', () {
      final theme = AppTheme.light();
      final colors = theme.extension<AppColorsExtension>();

      expect(colors, isNotNull);
      expect(theme.brightness, Brightness.light);
      expect(theme.scaffoldBackgroundColor, const Color(0xFFF4F5F4));
      expect(colors!.canvas, const Color(0xFFF4F5F4));
      expect(colors.surface, const Color(0xFFFFFFFF));
      expect(colors.muted, const Color(0xFFE2E5E2));
      expect(colors.textPrimary, const Color(0xFF0A0A0A));
      expect(colors.textSecondary, const Color(0xFF5E635E));
      expect(colors.accent, const Color(0xFF00A854));
      expect(theme.colorScheme.primary, const Color(0xFF00A854));
    });

    test('supports runtime accent override and lerp transitions', () {
      const customAccent = Color(0xFFFF5500);
      final customTheme = AppTheme.dark(accentOverride: customAccent);
      final customColors = customTheme.extension<AppColorsExtension>()!;

      expect(customColors.accent, customAccent);
      expect(customTheme.colorScheme.primary, customAccent);

      final midpoint = AppColorsExtension.dark.lerp(
        AppColorsExtension.light,
        0.5,
      );
      expect(
        midpoint.canvas,
        Color.lerp(const Color(0xFF0A0A0A), const Color(0xFFF4F5F4), 0.5),
      );
    });
  });
}
