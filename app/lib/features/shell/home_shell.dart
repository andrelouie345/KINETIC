import 'dart:async';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../core/services/media_precache_service.dart';
import '../../core/sync/sync_status_indicator.dart';
import '../../core/theme/app_theme.dart';
import '../../core/theme/theme_controller.dart';
import '../athletes/application/athlete_providers.dart';
import '../athletes/presentation/athletes_tab.dart';
import '../auth/auth_repository.dart';
import '../nutrition/presentation/fuel_tab.dart';
import '../profile/application/user_profile_provider.dart';
import '../settings/presentation/settings_screen.dart';
import '../workouts/application/workout_providers.dart';
import '../workouts/presentation/train_tab.dart';
import 'tabs/dashboard_tab.dart';

enum HomeDestination {
  dashboard('Dashboard', Icons.grid_view_rounded),
  train('Train', Icons.fitness_center_rounded),
  fuel('Fuel', Icons.bolt_rounded),
  athletes('Athletes', Icons.military_tech_rounded);

  const HomeDestination(this.label, this.icon);

  final String label;
  final IconData icon;
}

class ShellTabNotifier extends Notifier<int> {
  @override
  int build() => 0;

  void select(int index) {
    if (index >= 0 && index < HomeDestination.values.length) {
      state = index;
    }
  }
}

final shellTabProvider = NotifierProvider<ShellTabNotifier, int>(
  ShellTabNotifier.new,
);

/// Home Shell with clean 4-tab Bottom Navigation (Dashboard, Train, Fuel,
/// Athletes), subtle AppBar sync status indicator, Dark/Light toggle,
/// background media pre-caching, and top-right Profile Avatar button opening
/// the unified 5-section Settings & Profile Hub.
class HomeShell extends ConsumerStatefulWidget {
  const HomeShell({super.key});

  @override
  ConsumerState<HomeShell> createState() => _HomeShellState();
}

class _HomeShellState extends ConsumerState<HomeShell> {
  bool _precacheScheduled = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (!_precacheScheduled) {
      _precacheScheduled = true;
      WidgetsBinding.instance.addPostFrameCallback((_) {
        unawaited(_warmMediaCaches());
      });
    }
  }

  Future<void> _warmMediaCaches() async {
    if (!mounted) return;
    try {
      final athletes = await ref.read(athleteCatalogProvider.future);
      final exercises = await ref.read(exerciseCatalogProvider.future);
      if (!mounted) return;
      final accent = ref.read(accentPresetProvider);
      await ref
          .read(mediaPrecacheServiceProvider)
          .warmLocalMedia(
            context: context,
            athletes: athletes,
            exercises: exercises,
            accentPreset: accent,
          );
    } catch (_) {
      // Offline/test environments ignore pre-cache errors silently.
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final currentIndex = ref.watch(shellTabProvider);
    final themeMode = ref.watch(themeModeProvider);
    final profile = ref.watch(userProfileProvider);
    final authSnapshot =
        ref.watch(authSnapshotProvider).asData?.value ??
        ref.read(authRepositoryProvider).currentSnapshot;

    final isDark = themeMode == ThemeMode.dark;

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 16,
        title: Row(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              width: 8,
              height: 8,
              decoration: BoxDecoration(
                color: colors.accent,
                shape: BoxShape.circle,
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                'KINETIC',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.titleMedium?.copyWith(
                  fontWeight: FontWeight.w800,
                  letterSpacing: 1.2,
                ),
              ),
            ),
          ],
        ),
        actions: [
          // Subtle non-intrusive sync status indicator
          const Padding(
            padding: EdgeInsets.only(right: 6),
            child: SyncStatusIndicator(),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 8),
            child: Tooltip(
              message: isDark ? 'Switch to Light Mode' : 'Switch to Dark Mode',
              child: InkWell(
                key: const Key('theme_toggle_button'),
                onTap: () => ref.read(themeModeProvider.notifier).toggle(),
                borderRadius: BorderRadius.circular(999),
                child: Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: colors.muted,
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(color: colors.hairline),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        isDark
                            ? Icons.light_mode_rounded
                            : Icons.dark_mode_rounded,
                        size: 15,
                        color: colors.accent,
                      ),
                      const SizedBox(width: 4),
                      Text(
                        isDark ? 'DARK' : 'LIGHT',
                        style: textTheme.labelSmall?.copyWith(
                          fontSize: 10,
                          color: colors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ),
          // Top-right Profile Avatar button opening the Unified Settings & Profile Hub
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: Tooltip(
              message: 'Athlete Profile & Settings',
              child: InkWell(
                key: const Key('settings_button'),
                onTap: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const SettingsScreen(),
                  ),
                ),
                borderRadius: BorderRadius.circular(999),
                child: Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Container(
                      key: const Key('profile_avatar_button'),
                      width: 34,
                      height: 34,
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: colors.surface,
                        shape: BoxShape.circle,
                        border: Border.all(color: colors.accent, width: 1.5),
                      ),
                      child: Text(
                        profile.initials,
                        style: textTheme.labelSmall?.copyWith(
                          color: colors.textPrimary,
                          fontWeight: FontWeight.w800,
                          letterSpacing: 0.2,
                        ),
                      ),
                    ),
                    if (authSnapshot.status == AuthStatus.authenticated)
                      Positioned(
                        right: -1,
                        bottom: -1,
                        child: Container(
                          width: 10,
                          height: 10,
                          decoration: BoxDecoration(
                            color: colors.accent,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: colors.canvas,
                              width: 1.5,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: colors.hairline),
        ),
      ),
      body: IndexedStack(
        index: currentIndex,
        children: const [DashboardTab(), TrainTab(), FuelTab(), AthletesTab()],
      ),
      bottomNavigationBar: DecoratedBox(
        decoration: BoxDecoration(
          border: Border(top: BorderSide(color: colors.hairline)),
        ),
        child: NavigationBar(
          selectedIndex: currentIndex,
          onDestinationSelected: (index) =>
              ref.read(shellTabProvider.notifier).select(index),
          destinations: [
            for (final dest in HomeDestination.values)
              NavigationDestination(icon: Icon(dest.icon), label: dest.label),
          ],
        ),
      ),
    );
  }
}
