import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/unit_converter.dart';
import '../../../core/widgets/editorial_primitives.dart';
import '../../profile/application/user_profile_provider.dart';
import '../application/workout_providers.dart';

/// Strava-inspired Session Summary & Athlete Intelligence screen for any
/// completed workout in Kinetic Editorial style (Dark & Light theme).
class WorkoutSessionSummaryScreen extends ConsumerWidget {
  const WorkoutSessionSummaryScreen({
    super.key,
    required this.workout,
  });

  final LocalWorkout workout;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final profile = ref.watch(userProfileProvider);
    final unit = profile.weightUnit;
    final athleteName = profile.displayName.trim().isNotEmpty
        ? profile.displayName.trim()
        : 'Kinetic Athlete';
    final db = ref.watch(appDatabaseProvider);
    final recentWorkouts =
        ref.watch(recentWorkoutsProvider).asData?.value ?? const [];

    return Scaffold(
      appBar: AppBar(
        title: Text(workout.discipline),
      ),
      body: FutureBuilder<List<LocalWorkoutSet>>(
        future: db.getSetsForWorkout(workout.id),
        builder: (context, snapshot) {
          final sets = snapshot.data ?? const <LocalWorkoutSet>[];
          final totalSets = sets.length;
          final prSets = sets.where((s) => s.isPr).toList();
          final durationSec = (workout.durationSeconds ?? 0) > 0
              ? workout.durationSeconds!
              : (workout.completedAt != null
                    ? workout.completedAt!
                        .difference(workout.startedAt)
                        .inSeconds
                    : 0);
          final estCalories = _estimateCalories(
            durationSec: durationSec,
            volumeKg: workout.totalVolumeKg,
            setsCount: totalSets,
          );

          // Group sets by exercise
          final byExercise = <String, List<LocalWorkoutSet>>{};
          for (final s in sets) {
            final label = s.exerciseId.replaceFirst('ex-', '').replaceAll('-', ' ');
            byExercise.putIfAbsent(label, () => []).add(s);
          }

          // Top e1RM / Best Effort
          LocalWorkoutSet? bestSet;
          for (final s in sets) {
            if (bestSet == null || s.e1rmKg > bestSet.e1rmKg) {
              bestSet = s;
            }
          }

          // Average volume comparison across recent workouts
          final otherWorkouts = recentWorkouts
              .where((w) => w.id != workout.id && w.totalVolumeKg > 0)
              .toList();
          final avgVol = otherWorkouts.isEmpty
              ? workout.totalVolumeKg
              : otherWorkouts
                        .map((w) => w.totalVolumeKg)
                        .reduce((a, b) => a + b) /
                    otherWorkouts.length;
          final volDeltaPct = avgVol > 0
              ? (((workout.totalVolumeKg - avgVol) / avgVol) * 100).round()
              : 0;

          return ListView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            children: [
              // Athlete Header
              Row(
                children: [
                  CircleAvatar(
                    radius: 20,
                    backgroundColor: colors.accent.withValues(alpha: 0.16),
                    child: Text(
                      athleteName.characters.first.toUpperCase(),
                      style: textTheme.titleMedium?.copyWith(
                        color: colors.accent,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          athleteName,
                          style: textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          _formatDate(workout.startedAt),
                          style: textTheme.bodySmall?.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 5,
                    ),
                    decoration: BoxDecoration(
                      color: colors.accent.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(999),
                    ),
                    child: Text(
                      workout.discipline.toUpperCase(),
                      style: textTheme.labelSmall?.copyWith(
                        color: colors.accent,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),

              // Session Title
              Text(
                workout.title,
                style: textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 14),

              // Streak / Milestone Banner
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 14,
                  vertical: 12,
                ),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(14),
                  border: Border.all(
                    color: colors.accent.withValues(alpha: 0.4),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(
                      Icons.local_fire_department_rounded,
                      color: colors.accent,
                      size: 22,
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        prSets.isNotEmpty
                            ? 'You hit ${prSets.length} new PR${prSets.length == 1 ? '' : 's'} this session!'
                            : 'Session complete — $totalSets sets logged!',
                        style: textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // 2x2 + 1 Hero Stats Grid
              EditorialCard(
                child: Column(
                  children: [
                    Row(
                      children: [
                        Expanded(
                          child: _HeroStat(
                            label: 'Total Volume',
                            value: UnitConverter.formatVolume(
                              workout.totalVolumeKg,
                              unit,
                            ),
                          ),
                        ),
                        Expanded(
                          child: _HeroStat(
                            label: 'Duration',
                            value: _formatDuration(durationSec),
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    Row(
                      children: [
                        Expanded(
                          child: _HeroStat(
                            label: 'Sets Logged',
                            value: '$totalSets',
                          ),
                        ),
                        Expanded(
                          child: _HeroStat(
                            label: 'Est. Calories',
                            value: '$estCalories kcal',
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 14),
                    _HeroStat(
                      label: 'PRs Hit',
                      value: '${prSets.length}',
                      highlight: prSets.isNotEmpty,
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              // Athlete Intelligence Card
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: colors.surface,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: colors.hairline),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(
                          Icons.auto_awesome_rounded,
                          color: colors.accent,
                          size: 18,
                        ),
                        const SizedBox(width: 8),
                        Text(
                          'Athlete Intelligence',
                          style: textTheme.titleSmall?.copyWith(
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    Text(
                      _buildIntelligenceSummary(
                        workout: workout,
                        totalSets: totalSets,
                        exerciseCount: byExercise.length,
                        prCount: prSets.length,
                        volDeltaPct: volDeltaPct,
                      ),
                      style: textTheme.bodyMedium?.copyWith(
                        color: colors.textSecondary,
                        height: 1.4,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 16),

              // 2x2 Analysis & Trends Grid
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _AnalysisTile(
                      title: 'Workout Analysis',
                      subtitle: '${byExercise.length} Exercises',
                      body: byExercise.isEmpty
                          ? 'No sets recorded'
                          : byExercise.entries
                              .take(3)
                              .map(
                                (e) => '${e.key} (${e.value.length}×)',
                              )
                              .join('\n'),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _AnalysisTile(
                      title: 'Volume Trend',
                      subtitle: volDeltaPct >= 0
                          ? '+$volDeltaPct% vs avg'
                          : '$volDeltaPct% vs avg',
                      subtitleColor: volDeltaPct >= 0
                          ? colors.accent
                          : colors.warning,
                      body:
                          'Current: ${UnitConverter.formatVolume(workout.totalVolumeKg, unit)}\n'
                          'Avg: ${UnitConverter.formatVolume(avgVol, unit)}',
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 12),
              Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Expanded(
                    child: _AnalysisTile(
                      title: 'Best Effort',
                      subtitle: bestSet != null && bestSet.isPr
                          ? 'NEW PR'
                          : 'TOP SET',
                      subtitleColor: bestSet != null && bestSet.isPr
                          ? colors.accent
                          : colors.textSecondary,
                      body: bestSet == null
                          ? 'No weighted sets'
                          : '${bestSet.exerciseId.replaceFirst('ex-', '').replaceAll('-', ' ')}\n'
                              '${UnitConverter.formatWeight(bestSet.weightKg, unit)} × ${bestSet.reps}',
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: _AnalysisTile(
                      title: 'Recovery Status',
                      subtitle: workout.recoveryMode
                          ? 'RECOVERY'
                          : 'STANDARD',
                      body:
                          'Sleep: ${workout.readinessSleep}/5\n'
                          'Soreness: ${workout.readinessSoreness}/5',
                    ),
                  ),
                ],
              ),
            ],
          );
        },
      ),
    );
  }

  static int _estimateCalories({
    required int durationSec,
    required double volumeKg,
    required int setsCount,
  }) {
    final mins = (durationSec / 60).clamp(5, 180);
    final base = (mins * 6.5).round();
    final workBonus = (setsCount * 4) + (volumeKg * 0.015).round();
    return base + workBonus;
  }

  static String _formatDuration(int totalSeconds) {
    if (totalSeconds <= 0) return '—';
    final mins = totalSeconds ~/ 60;
    final secs = totalSeconds % 60;
    return '${mins}m ${secs.toString().padLeft(2, '0')}s';
  }

  static String _formatDate(DateTime dt) {
    final local = dt.toLocal();
    final hour = local.hour % 12 == 0 ? 12 : local.hour % 12;
    final amPm = local.hour >= 12 ? 'PM' : 'AM';
    final min = local.minute.toString().padLeft(2, '0');
    return '${local.month}/${local.day}/${local.year} at $hour:$min $amPm';
  }

  static String _buildIntelligenceSummary({
    required LocalWorkout workout,
    required int totalSets,
    required int exerciseCount,
    required int prCount,
    required int volDeltaPct,
  }) {
    final buffer = StringBuffer();
    buffer.write(
      'Solid ${workout.discipline} session across $exerciseCount exercises ($totalSets sets). ',
    );
    if (prCount > 0) {
      buffer.write(
        'You set $prCount new personal record${prCount == 1 ? '' : 's'} — progressive overload is working. ',
      );
    }
    if (volDeltaPct > 5) {
      buffer.write(
        'Total volume was $volDeltaPct% above your recent average. Prioritize protein and sleep tonight for recovery.',
      );
    } else if (volDeltaPct < -10) {
      buffer.write(
        'Volume was lighter than your recent average — great for managing fatigue.',
      );
    } else {
      buffer.write(
        'Consistent output right in line with your recent training baseline.',
      );
    }
    return buffer.toString();
  }
}

class _HeroStat extends StatelessWidget {
  const _HeroStat({
    required this.label,
    required this.value,
    this.highlight = false,
  });

  final String label;
  final String value;
  final bool highlight;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    return Column(
      children: [
        Text(
          label,
          style: textTheme.labelSmall?.copyWith(
            color: colors.textSecondary,
          ),
        ),
        const SizedBox(height: 4),
        Text(
          value,
          style: textTheme.titleLarge?.copyWith(
            fontWeight: FontWeight.w800,
            color: highlight ? colors.accent : colors.textPrimary,
          ),
        ),
      ],
    );
  }
}

class _AnalysisTile extends StatelessWidget {
  const _AnalysisTile({
    required this.title,
    required this.subtitle,
    required this.body,
    this.subtitleColor,
  });

  final String title;
  final String subtitle;
  final String body;
  final Color? subtitleColor;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    return EditorialCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: textTheme.labelLarge?.copyWith(
              fontWeight: FontWeight.w800,
            ),
          ),
          const SizedBox(height: 2),
          Text(
            subtitle,
            style: textTheme.labelSmall?.copyWith(
              color: subtitleColor ?? colors.textSecondary,
              fontWeight: FontWeight.w700,
            ),
          ),
          const SizedBox(height: 8),
          Text(
            body,
            style: textTheme.bodySmall?.copyWith(
              color: colors.textSecondary,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }
}
