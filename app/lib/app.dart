import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/theme/app_theme.dart';
import 'core/theme/theme_controller.dart';
import 'features/onboarding/presentation/landing_screen.dart';
import 'features/profile/application/user_profile_provider.dart';
import 'features/shell/home_shell.dart';

class AthleticPerformanceApp extends ConsumerWidget {
  const AthleticPerformanceApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final themeMode = ref.watch(themeModeProvider);
    final accentPreset = ref.watch(accentPresetProvider);
    final accentOverride = ref.watch(accentColorProvider);
    final profile = ref.watch(userProfileProvider);

    final Widget homeScreen;
    if (profile.onboardingCompleted) {
      homeScreen = const HomeShell();
    } else if (!profile.isHydrated) {
      homeScreen = const Scaffold(
        backgroundColor: Color(0xFF0A0A0A),
        body: Center(child: CircularProgressIndicator()),
      );
    } else {
      homeScreen = const LandingScreen();
    }

    return MaterialApp(
      title: 'Athletic Performance',
      debugShowCheckedModeBanner: false,
      themeMode: themeMode,
      theme: AppTheme.light(
        accentPreset: accentPreset,
        accentOverride: accentOverride,
      ),
      darkTheme: AppTheme.dark(
        accentPreset: accentPreset,
        accentOverride: accentOverride,
      ),
      builder: (context, child) {
        if (!kIsWeb || child == null) {
          return child ?? const SizedBox.shrink();
        }
        final colors = context.appColors;
        return ColoredBox(
          color: colors.canvas,
          child: Center(
            child: ConstrainedBox(
              constraints: const BoxConstraints(maxWidth: 460),
              child: DecoratedBox(
                decoration: BoxDecoration(
                  border: Border.symmetric(
                    vertical: BorderSide(color: colors.hairline),
                  ),
                ),
                child: child,
              ),
            ),
          ),
        );
      },
      home: homeScreen,
    );
  }
}
