import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/theme_controller.dart';
import '../../../core/utils/unit_converter.dart';
import '../../../core/widgets/editorial_empty_state.dart';
import '../../../core/widgets/editorial_primitives.dart';
import '../../auth/auth_repository.dart';
import '../../nutrition/application/nutrition_providers.dart';
import '../../profile/application/user_profile_provider.dart';
import '../../retention/presentation/forgiving_streak_card.dart';
import '../../sharing/domain/muscle_load_calculator.dart';
import '../../sharing/presentation/muscle_heatmap_share_sheet.dart';
import '../../workouts/application/workout_providers.dart';
import '../../workouts/presentation/workout_history_screen.dart';
import '../home_shell.dart';

/// Dashboard tab surfacing Kinetic Editorial telemetry, Forgiving Streaks,
/// Muscle Heatmap share card launcher, Fuel-to-Train status, and Drift metrics.
class DashboardTab extends ConsumerWidget {
  const DashboardTab({super.key});

  Future<void> _openLatestHeatmapShare(
    BuildContext context,
    WidgetRef ref,
  ) async {
    final db = ref.read(appDatabaseProvider);
    final recent = await db.getRecentCompletedWorkouts(limit: 1);
    final catalog = await ref.read(exerciseCatalogProvider.future);
    final byId = {for (final ex in catalog) ex.id: ex};

    String title = 'Athletic Lower & Posterior';
    String discipline = 'Athletic';
    var completedSets = 12;
    var totalVolumeKg = 6480.0;
    var prCount = 1;
    final inputs = <MuscleLoadInput>[];

    if (recent.isNotEmpty) {
      final latest = recent.first;
      title = latest.title;
      discipline = latest.discipline;
      totalVolumeKg = latest.totalVolumeKg;
      final sets = await db.getSetsForWorkout(latest.id);
      completedSets = sets.length;
      prCount = sets.where((s) => s.isPr).length;

      final countsByExercise = <String, int>{};
      for (final s in sets) {
        countsByExercise[s.exerciseId] =
            (countsByExercise[s.exerciseId] ?? 0) + 1;
      }
      for (final entry in countsByExercise.entries) {
        final ex = byId[entry.key];
        if (ex != null) {
          inputs.add(
            MuscleLoadInput(
              primaryMuscles: ex.primaryMuscles,
              secondaryMuscles: ex.secondaryMuscles,
              completedSets: entry.value,
            ),
          );
        }
      }
    }

    // Provide a realistic preview distribution if user hasn't completed a set yet
    final heatmap = MuscleLoadCalculator.calculate(
      inputs.isNotEmpty
          ? inputs
          : const [
              MuscleLoadInput(
                primaryMuscles: ['Quadriceps femoris', 'Gluteus maximus'],
                secondaryMuscles: ['Biceps femoris', 'Erector spinae'],
                completedSets: 4,
              ),
              MuscleLoadInput(
                primaryMuscles: ['Latissimus dorsi'],
                secondaryMuscles: ['Biceps brachii', 'Rectus abdominis'],
                completedSets: 4,
              ),
            ],
    );

    if (!context.mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => MuscleHeatmapShareSheet(
        workoutTitle: title,
        discipline: discipline,
        completedSets: completedSets,
        totalVolumeKg: totalVolumeKg,
        prCount: prCount,
        heatmap: heatmap,
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final themeMode = ref.watch(themeModeProvider);
    final accentPreset = ref.watch(accentPresetProvider);
    final unit = ref.watch(weightUnitProvider);
    final cacheSummary = ref.watch(localCacheSummaryProvider);
    final fuelTargets = ref.watch(dynamicFuelTargetsProvider);
    final authSnapshot =
        ref.watch(authSnapshotProvider).asData?.value ??
        ref.read(authRepositoryProvider).currentSnapshot;

    final isDark = themeMode == ThemeMode.dark;

    return ListView(
      key: const Key('dashboard_scroll_view'),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 32),
      children: [
        const Row(
          children: [
            SignalTag(label: 'Kinetic Ready'),
            SizedBox(width: 8),
            SignalTag(label: 'Offline-First', muted: true),
          ],
        ),
        const SizedBox(height: 16),
        Text('ATHLETIC\nPERFORMANCE', style: textTheme.displayLarge),
        const SizedBox(height: 10),
        Text(
          'Goal-based training, offline Drift player, smart macro tracking, '
          'forgiving streaks, and high-res muscle heatmap share cards.',
          style: textTheme.bodyMedium?.copyWith(color: colors.textSecondary),
        ),
        const SizedBox(height: 18),
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                onPressed: () => ref.read(shellTabProvider.notifier).select(1),
                icon: const Icon(Icons.fitness_center_rounded, size: 18),
                label: const Text('Build Workout'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                key: const Key('dashboard_share_heatmap_button'),
                onPressed: () => _openLatestHeatmapShare(context, ref),
                icon: Icon(
                  Icons.ios_share_rounded,
                  size: 18,
                  color: colors.accent,
                ),
                label: const Text('Heatmap Card'),
              ),
            ),
          ],
        ),
        const SizedBox(height: 10),
        SizedBox(
          width: double.infinity,
          child: OutlinedButton.icon(
            key: const Key('dashboard_history_button'),
            onPressed: () => Navigator.of(context).push(
              MaterialPageRoute<void>(
                builder: (_) => const WorkoutHistoryScreen(),
              ),
            ),
            icon: Icon(
              Icons.calendar_month_rounded,
              size: 18,
              color: colors.accent,
            ),
            label: const Text('Workout History & Calendar'),
          ),
        ),
        const SizedBox(height: 22),

        // 01 // FORGIVING STREAKS
        const TechnicalCalloutLine(
          index: '01',
          label: 'Weekly Consistency',
          trailing: 'Forgiving',
        ),
        const SizedBox(height: 12),
        const ForgivingStreakCard(),
        const SizedBox(height: 22),

        // 02 // PERFORMANCE & FUEL TELEMETRY
        const TechnicalCalloutLine(
          index: '02',
          label: 'Performance Readout',
          trailing: 'Drift SQLite',
        ),
        const SizedBox(height: 12),
        cacheSummary.when(
          loading: () => const EditorialCard(
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (_, _) =>
              const EditorialCard(child: Text('Local telemetry unavailable')),
          data: (summary) => Column(
            children: [
              Row(
                children: [
                  Expanded(
                    child: EditorialCard(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('WORKOUTS', style: textTheme.labelSmall),
                          const SizedBox(height: 4),
                          Text(
                            '${summary.completedWorkouts}',
                            style: textTheme.headlineLarge,
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: EditorialCard(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text('PRS LOGGED', style: textTheme.labelSmall),
                          const SizedBox(height: 4),
                          Text(
                            '${summary.prCount}',
                            style: textTheme.headlineLarge?.copyWith(
                              color: colors.accent,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: EditorialCard(
                      padding: const EdgeInsets.all(14),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'VOLUME (${unit.upperLabel})',
                            key: const Key('dashboard_volume_unit_label'),
                            style: textTheme.labelSmall,
                          ),
                          const SizedBox(height: 4),
                          Text(
                            UnitConverter.kgToDisplay(
                              summary.totalVolumeKg,
                              unit,
                            ).toStringAsFixed(0),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.headlineLarge,
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
              if (summary.completedWorkouts == 0) ...[
                const SizedBox(height: 12),
                EditorialEmptyState(
                  key: const Key('dashboard_empty_state'),
                  icon: Icons.bolt_rounded,
                  tag: 'First Session Ready',
                  title: 'SET YOUR BASELINE TODAY',
                  subtitle:
                      'Your Foundation session is ready offline. Log Set 1 to '
                      'start tracking e1RM PRs and Muscle Heatmaps.',
                  ctaLabel: 'Start First Workout',
                  ctaKey: const Key('dashboard_empty_cta'),
                  onCtaPressed: () =>
                      ref.read(shellTabProvider.notifier).select(1),
                ),
              ] else if (summary.prCount == 0) ...[
                const SizedBox(height: 12),
                EditorialEmptyState(
                  key: const Key('pr_empty_state'),
                  icon: Icons.emoji_events_outlined,
                  tag: 'PR Tracker',
                  title: 'NO PERSONAL RECORDS YET',
                  subtitle:
                      'Check off any weighted or bodyweight set in the Active '
                      'Player to auto-flag your first e1RM or rep PR.',
                  ctaLabel: 'Chase Your First PR',
                  onCtaPressed: () =>
                      ref.read(shellTabProvider.notifier).select(1),
                ),
              ],
              const SizedBox(height: 12),
              EditorialCard(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'FUEL TODAY · ${fuelTargets.classification.badgeLabel}',
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.labelSmall?.copyWith(
                              color: colors.accent,
                            ),
                          ),
                          const SizedBox(height: 4),
                          Text(
                            '${summary.todayCalories.round()} / ${fuelTargets.adjustedCalories} kcal · '
                            '${fuelTargets.adjustedCarbsG}g C',
                            style: textTheme.titleMedium,
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 8),
                    OutlinedButton(
                      onPressed: () =>
                          ref.read(shellTabProvider.notifier).select(2),
                      style: OutlinedButton.styleFrom(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 12,
                          vertical: 8,
                        ),
                      ),
                      child: const Text('Fuel'),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              const TechnicalCalloutLine(
                index: '03',
                label: 'System Telemetry',
                trailing: 'Live',
              ),
              const SizedBox(height: 12),
              EditorialCard(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    _TelemetryRow(
                      label: 'ACTIVE PALETTE',
                      value: isDark
                          ? 'OBSIDIAN / ${accentPreset.label.toUpperCase()}'
                          : 'CONCRETE / ${accentPreset.keyName == 'signal_green' ? 'DEEP KINETIC' : accentPreset.label.toUpperCase()}',
                      accentValue: true,
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 14),
                      child: Divider(),
                    ),
                    _TelemetryRow(
                      label: 'AUTH STATUS',
                      value: authSnapshot.displayLabel.toUpperCase(),
                    ),
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 14),
                      child: Divider(),
                    ),
                    _TelemetryRow(
                      label: 'DRIFT LOCAL CACHE',
                      value:
                          '${summary.cachedExercises} EXERCISES · '
                          '${summary.cachedPrograms} ATHLETES · '
                          '${summary.pendingSyncCount} PENDING',
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _TelemetryRow extends StatelessWidget {
  const _TelemetryRow({
    required this.label,
    required this.value,
    this.accentValue = false,
  });

  final String label;
  final String value;
  final bool accentValue;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      children: [
        Expanded(
          child: Text(
            label,
            style: textTheme.labelMedium?.copyWith(color: colors.textSecondary),
          ),
        ),
        const SizedBox(width: 12),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.right,
            style: textTheme.labelLarge?.copyWith(
              color: accentValue ? colors.accent : colors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
