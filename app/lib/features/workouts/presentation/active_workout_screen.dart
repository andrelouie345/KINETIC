import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/unit_converter.dart';
import '../../../core/widgets/editorial_primitives.dart';
import '../../profile/application/user_profile_provider.dart';
import '../../sharing/presentation/muscle_heatmap_share_sheet.dart';
import '../application/active_workout_controller.dart';
import '../application/workout_timers_controller.dart';
import '../domain/workout_models.dart';
import 'widgets/dynamic_warmup_card.dart';
import 'widgets/exercise_demo_sheet.dart';
import 'widgets/round_timer_panel.dart';

/// Offline-first Active Workout Player backed directly by Drift.
///
/// Includes:
/// - Optional collapsible 3-Minute Dynamic Warm-Up matched to today's muscles
/// - Lightweight 2-frame AnimatedSwitcher exercise demo + 3-line Form Cues
/// - 1-tap "Swap Exercise" targeting the same primary muscle group
/// - Auto-rest countdown triggered on every set check-off
/// - Optional / MMA 3- or 5-minute Round Timer with audio cues
/// - Inline Previous Best readouts, automatic PR flagging & global kg/lb conversion
class ActiveWorkoutScreen extends ConsumerWidget {
  const ActiveWorkoutScreen({super.key});

  Future<void> _handleSwap(
    BuildContext context,
    WidgetRef ref,
    int exerciseIndex,
  ) async {
    final swapped = await ref
        .read(activeWorkoutProvider.notifier)
        .swapExercise(exerciseIndex);
    if (!context.mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    if (swapped == null) {
      messenger.showSnackBar(
        const SnackBar(
          content: Text('No other injury-safe exercises in this muscle group.'),
        ),
      );
      return;
    }

    messenger.showSnackBar(
      SnackBar(
        content: Text(
          'Swapped → ${swapped.name} (${swapped.primaryMuscleLabel})',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _handleFinish(BuildContext context, WidgetRef ref) async {
    final unit = ref.read(weightUnitProvider);
    final summary = await ref
        .read(activeWorkoutProvider.notifier)
        .finishSession();
    if (!context.mounted || summary == null) return;

    await showDialog<void>(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        final colors = dialogContext.appColors;
        final textTheme = Theme.of(dialogContext).textTheme;

        return AlertDialog(
          title: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SignalTag(label: 'Session Logged Offline'),
              const SizedBox(height: 12),
              Text(summary.title, style: textTheme.headlineSmall),
            ],
          ),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              _SummaryRow(
                label: 'COMPLETED SETS',
                value: '${summary.completedSets}',
              ),
              const SizedBox(height: 8),
              _SummaryRow(
                label: 'TOTAL VOLUME',
                value: UnitConverter.formatVolume(summary.totalVolumeKg, unit),
              ),
              const SizedBox(height: 8),
              _SummaryRow(
                label: 'NEW PRS',
                value: '${summary.prCount}',
                accent: summary.prCount > 0,
              ),
              if (summary.prHighlights.isNotEmpty) ...[
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Divider(),
                ),
                Text(
                  'PR HIGHLIGHTS',
                  style: textTheme.labelSmall?.copyWith(color: colors.accent),
                ),
                const SizedBox(height: 8),
                for (final item in summary.prHighlights.take(4))
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text('• $item', style: textTheme.bodySmall),
                  ),
              ],
              if (summary.unlockedSkills.isNotEmpty) ...[
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 12),
                  child: Divider(),
                ),
                Text(
                  'SKILL MILESTONES UNLOCKED',
                  style: textTheme.labelSmall?.copyWith(color: colors.accent),
                ),
                const SizedBox(height: 8),
                for (final event in summary.unlockedSkills)
                  Padding(
                    padding: const EdgeInsets.only(bottom: 4),
                    child: Text(
                      '★ ${event.headline}',
                      style: textTheme.bodySmall?.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
              ],
            ],
          ),
          actions: [
            OutlinedButton.icon(
              key: const Key('open_heatmap_share_button'),
              onPressed: () {
                showModalBottomSheet<void>(
                  context: dialogContext,
                  isScrollControlled: true,
                  builder: (_) => MuscleHeatmapShareSheet(
                    workoutTitle: summary.title,
                    discipline: summary.discipline,
                    completedSets: summary.completedSets,
                    totalVolumeKg: summary.totalVolumeKg,
                    prCount: summary.prCount,
                    heatmap: summary.heatmap,
                  ),
                );
              },
              icon: const Icon(Icons.ios_share_rounded, size: 16),
              label: const Text('Share Heatmap'),
            ),
            FilledButton(
              key: const Key('close_summary_button'),
              onPressed: () {
                Navigator.of(dialogContext).pop();
                Navigator.of(context).pop();
              },
              child: const Text('Done'),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final session = ref.watch(activeWorkoutProvider);
    final timers = ref.watch(workoutTimersProvider);
    final unit = ref.watch(weightUnitProvider);

    if (session == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Workout Player')),
        body: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Text('No active session', style: textTheme.headlineSmall),
              const SizedBox(height: 12),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                child: const Text('Back to Train'),
              ),
            ],
          ),
        ),
      );
    }

    return Scaffold(
      appBar: AppBar(
        titleSpacing: 8,
        title: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              session.title,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: textTheme.titleMedium,
            ),
            Text(
              '${session.completedSetsCount}/${session.totalSetsCount} SETS · '
              '${UnitConverter.formatVolume(session.totalVolumeKg, unit).toUpperCase()} · '
              '${session.prCount} PR',
              style: textTheme.labelSmall?.copyWith(color: colors.accent),
            ),
          ],
        ),
        actions: [
          IconButton(
            key: const Key('toggle_round_timer_button'),
            tooltip: 'Toggle MMA / HIIT Round Timer',
            onPressed: ref
                .read(activeWorkoutProvider.notifier)
                .toggleRoundTimerVisibility,
            icon: Icon(
              Icons.timer_outlined,
              color: session.showRoundTimer
                  ? colors.accent
                  : colors.textSecondary,
            ),
          ),
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton(
              key: const Key('finish_workout_button'),
              onPressed: () => _handleFinish(context, ref),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 8,
                ),
              ),
              child: const Text('Finish'),
            ),
          ),
        ],
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: colors.hairline),
        ),
      ),
      body: Column(
        children: [
          if (timers.hasActiveRest) const _AutoRestBanner(),
          Expanded(
            child: ListView(
              key: const Key('active_workout_scroll_view'),
              padding: const EdgeInsets.fromLTRB(16, 16, 16, 40),
              children: [
                Wrap(
                  spacing: 8,
                  runSpacing: 8,
                  children: [
                    SignalTag(label: session.discipline.label),
                    if (session.recoveryMode)
                      const SignalTag(label: 'Recovery Mode', muted: true),
                    if (session.difficultyTier != null)
                      SignalTag(
                        label: '${session.difficultyTier!} scale',
                        muted: true,
                      ),
                    SignalTag(label: 'Units: ${unit.upperLabel}', muted: true),
                    const SignalTag(label: 'Offline Drift Sync', muted: true),
                  ],
                ),
                if (session.unlockedSkills.isNotEmpty) ...[
                  const SizedBox(height: 12),
                  Container(
                    key: const Key('active_skill_unlock_banner'),
                    padding: const EdgeInsets.all(12),
                    decoration: BoxDecoration(
                      color: colors.surface,
                      borderRadius: BorderRadius.circular(14),
                      border: Border.all(color: colors.accent),
                    ),
                    child: Row(
                      children: [
                        Icon(
                          Icons.verified_rounded,
                          size: 18,
                          color: colors.accent,
                        ),
                        const SizedBox(width: 10),
                        Expanded(
                          child: Text(
                            session.unlockedSkills.last.headline,
                            style: textTheme.labelLarge?.copyWith(
                              color: colors.accent,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                DynamicWarmupCard(blocks: session.blocks),
                if (session.showRoundTimer) ...[
                  const SizedBox(height: 14),
                  const RoundTimerPanel(),
                ],
                const SizedBox(height: 16),
                for (var i = 0; i < session.blocks.length; i++) ...[
                  _ExercisePlayerCard(
                    exerciseIndex: i,
                    block: session.blocks[i],
                    unit: unit,
                    onSwap: () => _handleSwap(context, ref, i),
                    onShowDemo: () => showModalBottomSheet<void>(
                      context: context,
                      isScrollControlled: true,
                      builder: (_) => ExerciseDemoSheet(
                        exercise: session.blocks[i].exercise,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _AutoRestBanner extends ConsumerWidget {
  const _AutoRestBanner();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final timers = ref.watch(workoutTimersProvider);
    final controller = ref.read(workoutTimersProvider.notifier);

    return Container(
      key: const Key('auto_rest_dock'),
      width: double.infinity,
      padding: const EdgeInsets.fromLTRB(16, 10, 16, 12),
      decoration: BoxDecoration(
        color: colors.surface,
        border: Border(bottom: BorderSide(color: colors.hairline)),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(
                Icons.hourglass_bottom_rounded,
                size: 16,
                color: colors.accent,
              ),
              const SizedBox(width: 6),
              Text('REST', style: textTheme.labelSmall),
              const SizedBox(width: 8),
              Text(
                WorkoutTimersNotifier.formatClock(timers.restRemainingSeconds),
                key: const Key('auto_rest_clock'),
                style: textTheme.titleMedium?.copyWith(color: colors.accent),
              ),
              const Spacer(),
              TextButton(
                onPressed: () => controller.adjustRest(-15),
                style: TextButton.styleFrom(
                  minimumSize: Size.zero,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 6,
                  ),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text('-15s'),
              ),
              TextButton(
                onPressed: () => controller.adjustRest(15),
                style: TextButton.styleFrom(
                  minimumSize: Size.zero,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 6,
                  ),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text('+15s'),
              ),
              IconButton(
                visualDensity: VisualDensity.compact,
                constraints: const BoxConstraints(),
                padding: const EdgeInsets.all(6),
                onPressed: controller.togglePauseRest,
                icon: Icon(
                  timers.isRestRunning
                      ? Icons.pause_rounded
                      : Icons.play_arrow_rounded,
                  size: 18,
                  color: colors.textPrimary,
                ),
              ),
              TextButton(
                key: const Key('skip_rest_button'),
                onPressed: controller.skipRest,
                style: TextButton.styleFrom(
                  minimumSize: Size.zero,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 6,
                  ),
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                ),
                child: const Text('Skip'),
              ),
            ],
          ),
          const SizedBox(height: 6),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: timers.restProgress,
              minHeight: 3,
              backgroundColor: colors.muted,
              valueColor: AlwaysStoppedAnimation<Color>(colors.accent),
            ),
          ),
        ],
      ),
    );
  }
}

class _ExercisePlayerCard extends ConsumerWidget {
  const _ExercisePlayerCard({
    required this.exerciseIndex,
    required this.block,
    required this.unit,
    required this.onSwap,
    required this.onShowDemo,
  });

  final int exerciseIndex;
  final ActiveExerciseBlock block;
  final WeightUnit unit;
  final VoidCallback onSwap;
  final VoidCallback onShowDemo;

  Future<void> _openWeightSheet(
    BuildContext context,
    ActiveWorkoutNotifier notifier,
    int setIndex,
    ActiveSetLog setLog,
  ) async {
    final currentDisplay = UnitConverter.kgToDisplay(setLog.weightKg, unit);
    final presets = unit == WeightUnit.kg
        ? const <double>[0, 20, 40, 60, 80, 100]
        : const <double>[0, 45, 95, 135, 185, 225];
    final result = await showModalBottomSheet<double>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _QuickNumericSheet(
        title: 'WEIGHT (${unit.upperLabel})',
        subtitle: setIndex == 0
            ? 'Editing Set 1 auto-fills unlogged sets below.'
            : 'Set ${setLog.setNumber} target weight.',
        initialValue: currentDisplay,
        allowDecimal: true,
        presets: [
          for (final p in presets)
            _NumericPreset(
              label: '${p.toStringAsFixed(0)} ${unit.shortLabel}',
              value: p,
            ),
        ],
      ),
    );
    if (result == null) return;
    notifier.updateSetInput(
      exerciseIndex: exerciseIndex,
      setIndex: setIndex,
      weightKg: UnitConverter.displayToKg(result, unit),
    );
  }

  Future<void> _openRepsSheet(
    BuildContext context,
    ActiveWorkoutNotifier notifier,
    int setIndex,
    ActiveSetLog setLog,
  ) async {
    final result = await showModalBottomSheet<double>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _QuickNumericSheet(
        title: 'REPS',
        subtitle: setIndex == 0
            ? 'Editing Set 1 auto-fills unlogged sets below.'
            : 'Set ${setLog.setNumber} target reps.',
        initialValue: setLog.reps.toDouble(),
        allowDecimal: false,
        presets: const [
          _NumericPreset(label: '5', value: 5),
          _NumericPreset(label: '8', value: 8),
          _NumericPreset(label: '10', value: 10),
          _NumericPreset(label: '12', value: 12),
          _NumericPreset(label: '15', value: 15),
          _NumericPreset(label: '20', value: 20),
        ],
      ),
    );
    if (result == null) return;
    notifier.updateSetInput(
      exerciseIndex: exerciseIndex,
      setIndex: setIndex,
      reps: result.round().clamp(1, 200),
    );
  }

  Future<void> _openDurationSheet(
    BuildContext context,
    ActiveWorkoutNotifier notifier,
    int setIndex,
    ActiveSetLog setLog,
  ) async {
    final result = await showModalBottomSheet<double>(
      context: context,
      isScrollControlled: true,
      builder: (_) => _QuickNumericSheet(
        title: 'ROUND DURATION (SEC)',
        subtitle: setIndex == 0
            ? 'Editing Round 1 auto-fills unlogged rounds below.'
            : 'Round ${setLog.setNumber} clock target.',
        initialValue: setLog.durationSeconds.toDouble(),
        allowDecimal: false,
        presets: const [
          _NumericPreset(label: '1:00', value: 60),
          _NumericPreset(label: '2:00', value: 120),
          _NumericPreset(label: '3:00', value: 180),
          _NumericPreset(label: '4:00', value: 240),
          _NumericPreset(label: '5:00', value: 300),
        ],
      ),
    );
    if (result == null) return;
    notifier.updateSetInput(
      exerciseIndex: exerciseIndex,
      setIndex: setIndex,
      durationSeconds: result.round().clamp(30, 600),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final notifier = ref.read(activeWorkoutProvider.notifier);
    final timers = ref.watch(workoutTimersProvider);

    final trackingType = block.exercise.trackingType;
    final isTimed = trackingType == ExerciseTrackingType.timedRounds;
    final isBodyweightMode =
        trackingType == ExerciseTrackingType.bodyweightReps;
    final showWeight = !isTimed && block.showWeightColumn;
    final stepWeightKg = unit == WeightUnit.kg
        ? 2.5
        : UnitConverter.displayToKg(5, WeightUnit.lb);

    final primaryDuration = block.sets.isNotEmpty
        ? block.sets.first.durationSeconds
        : block.exercise.defaultRoundSeconds;
    final subtitleText = isTimed
        ? '${block.exercise.primaryMuscleLabel.toUpperCase()} · '
              '${block.sets.length} × ${WorkoutTimersNotifier.formatShortClock(primaryDuration)}'
        : '${block.exercise.primaryMuscleLabel.toUpperCase()} · '
              'REST ${block.restSeconds}S';

    final showMetaStrip = block.previousBest.hasHistory || isBodyweightMode;

    return EditorialCard(
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      block.exercise.name,
                      key: Key('active_exercise_name_$exerciseIndex'),
                      style: textTheme.titleLarge,
                    ),
                    const SizedBox(height: 3),
                    Text(
                      subtitleText,
                      key: Key('active_exercise_muscle_$exerciseIndex'),
                      style: textTheme.labelSmall?.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 4),
              IconButton(
                key: Key('demo_exercise_$exerciseIndex'),
                tooltip: '2-Frame Demo & Form Cues',
                visualDensity: VisualDensity.compact,
                constraints: const BoxConstraints(minWidth: 34, minHeight: 34),
                padding: const EdgeInsets.all(4),
                onPressed: onShowDemo,
                icon: Icon(
                  Icons.play_circle_outline_rounded,
                  size: 21,
                  color: colors.accent,
                ),
              ),
              const SizedBox(width: 2),
              OutlinedButton.icon(
                key: Key('swap_exercise_$exerciseIndex'),
                onPressed: block.swapAlternativesCount > 0 ? onSwap : null,
                style: OutlinedButton.styleFrom(
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 9,
                    vertical: 7,
                  ),
                ),
                icon: Icon(
                  Icons.swap_horiz_rounded,
                  size: 15,
                  color: block.swapAlternativesCount > 0
                      ? colors.accent
                      : colors.textSecondary,
                ),
                label: Text(
                  block.swapAlternativesCount > 0 ? 'Swap' : 'No Swap',
                  style: textTheme.labelSmall?.copyWith(
                    color: block.swapAlternativesCount > 0
                        ? colors.textPrimary
                        : colors.textSecondary,
                  ),
                ),
              ),
            ],
          ),
          if (showMetaStrip) ...[
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 6,
              crossAxisAlignment: WrapCrossAlignment.center,
              children: [
                if (block.previousBest.hasHistory)
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 9,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: colors.canvas,
                      borderRadius: BorderRadius.circular(8),
                      border: Border.all(color: colors.hairline),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(
                          Icons.history_rounded,
                          size: 12,
                          color: colors.accent,
                        ),
                        const SizedBox(width: 5),
                        Text(
                          block.previousBest.formatCompactForUnit(
                            unit,
                            trackingType: trackingType,
                          ),
                          key: Key('prev_best_$exerciseIndex'),
                          style: textTheme.labelSmall?.copyWith(
                            color: colors.textPrimary,
                          ),
                        ),
                      ],
                    ),
                  ),
                if (isBodyweightMode)
                  InkWell(
                    key: Key('toggle_bw_weight_$exerciseIndex'),
                    borderRadius: BorderRadius.circular(999),
                    onTap: () => notifier.toggleWeightColumn(exerciseIndex),
                    child: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: block.showWeightColumn
                            ? colors.accent.withValues(alpha: 0.14)
                            : colors.canvas,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: block.showWeightColumn
                              ? colors.accent
                              : colors.hairline,
                        ),
                      ),
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            block.showWeightColumn
                                ? Icons.check_rounded
                                : Icons.add_rounded,
                            size: 13,
                            color: colors.accent,
                          ),
                          const SizedBox(width: 4),
                          Text(
                            block.showWeightColumn ? 'WEIGHTED' : '+ WEIGHT',
                            style: textTheme.labelSmall?.copyWith(
                              color: block.showWeightColumn
                                  ? colors.accent
                                  : colors.textPrimary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
              ],
            ),
          ],
          const SizedBox(height: 12),
          // Adaptive Column Headers
          if (isTimed)
            Row(
              children: [
                SizedBox(
                  width: 30,
                  child: Text('RND', style: textTheme.labelSmall),
                ),
                const SizedBox(width: 6),
                Expanded(
                  flex: 11,
                  child: Text('DURATION', style: textTheme.labelSmall),
                ),
                const SizedBox(width: 6),
                Expanded(
                  flex: 9,
                  child: Text(
                    'TIMER',
                    textAlign: TextAlign.center,
                    style: textTheme.labelSmall,
                  ),
                ),
                const SizedBox(width: 6),
                SizedBox(
                  width: 42,
                  child: Text(
                    'LOG',
                    textAlign: TextAlign.center,
                    style: textTheme.labelSmall,
                  ),
                ),
              ],
            )
          else if (showWeight)
            Row(
              children: [
                SizedBox(
                  width: 30,
                  child: Text('SET', style: textTheme.labelSmall),
                ),
                const SizedBox(width: 6),
                Expanded(
                  flex: 12,
                  child: FittedBox(
                    alignment: Alignment.centerLeft,
                    fit: BoxFit.scaleDown,
                    child: Text(
                      'WEIGHT (${unit.upperLabel})',
                      key: Key('weight_header_$exerciseIndex'),
                      style: textTheme.labelSmall,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Expanded(
                  flex: 10,
                  child: Text('REPS', style: textTheme.labelSmall),
                ),
                const SizedBox(width: 6),
                SizedBox(
                  width: 42,
                  child: Text(
                    'LOG',
                    textAlign: TextAlign.center,
                    style: textTheme.labelSmall,
                  ),
                ),
              ],
            )
          else
            Row(
              children: [
                SizedBox(
                  width: 30,
                  child: Text('SET', style: textTheme.labelSmall),
                ),
                const SizedBox(width: 8),
                Expanded(child: Text('REPS', style: textTheme.labelSmall)),
                const SizedBox(width: 8),
                SizedBox(
                  width: 46,
                  child: Text(
                    'LOG',
                    textAlign: TextAlign.center,
                    style: textTheme.labelSmall,
                  ),
                ),
              ],
            ),
          const SizedBox(height: 8),
          for (var s = 0; s < block.sets.length; s++) ...[
            _AdaptiveSetRow(
              key: ValueKey('${block.sets[s].id}_${unit.dbValue}'),
              exerciseIndex: exerciseIndex,
              setIndex: s,
              setLog: block.sets[s],
              trackingType: trackingType,
              showWeightColumn: showWeight,
              unit: unit,
              isRoundLive:
                  isTimed &&
                  timers.isRoundRunning &&
                  timers.activeDrillName == block.exercise.name &&
                  timers.currentRound == block.sets[s].setNumber,
              onDecrementWeight: () => notifier.adjustSetWeight(
                exerciseIndex: exerciseIndex,
                setIndex: s,
                deltaKg: -stepWeightKg,
              ),
              onIncrementWeight: () => notifier.adjustSetWeight(
                exerciseIndex: exerciseIndex,
                setIndex: s,
                deltaKg: stepWeightKg,
              ),
              onTapWeightValue: () =>
                  _openWeightSheet(context, notifier, s, block.sets[s]),
              onDecrementReps: () => notifier.adjustSetReps(
                exerciseIndex: exerciseIndex,
                setIndex: s,
                deltaReps: -1,
              ),
              onIncrementReps: () => notifier.adjustSetReps(
                exerciseIndex: exerciseIndex,
                setIndex: s,
                deltaReps: 1,
              ),
              onTapRepsValue: () =>
                  _openRepsSheet(context, notifier, s, block.sets[s]),
              onDecrementDuration: () => notifier.adjustRoundDuration(
                exerciseIndex: exerciseIndex,
                setIndex: s,
                deltaSeconds: -30,
              ),
              onIncrementDuration: () => notifier.adjustRoundDuration(
                exerciseIndex: exerciseIndex,
                setIndex: s,
                deltaSeconds: 30,
              ),
              onTapDurationValue: () =>
                  _openDurationSheet(context, notifier, s, block.sets[s]),
              onStartRound: () => notifier.launchTimedRound(
                exerciseIndex: exerciseIndex,
                setIndex: s,
              ),
              onToggleComplete: () => notifier.toggleSetComplete(
                exerciseIndex: exerciseIndex,
                setIndex: s,
              ),
            ),
            const SizedBox(height: 8),
          ],
          const SizedBox(height: 2),
          Row(
            children: [
              TextButton.icon(
                key: Key('add_set_$exerciseIndex'),
                onPressed: () => notifier.addSet(exerciseIndex),
                style: TextButton.styleFrom(
                  minimumSize: Size.zero,
                  tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 8,
                    vertical: 7,
                  ),
                ),
                icon: Icon(Icons.add_rounded, size: 16, color: colors.accent),
                label: Text(
                  isTimed ? 'Add Round' : 'Add Set',
                  style: textTheme.labelMedium?.copyWith(
                    color: colors.textPrimary,
                  ),
                ),
              ),
              const Spacer(),
              InkWell(
                key: Key('complete_all_sets_$exerciseIndex'),
                borderRadius: BorderRadius.circular(999),
                onTap: block.allSetsCompleted
                    ? null
                    : () => notifier.completeAllSets(exerciseIndex),
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 140),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 7,
                  ),
                  decoration: BoxDecoration(
                    color: block.allSetsCompleted
                        ? colors.muted
                        : colors.accent.withValues(alpha: 0.14),
                    borderRadius: BorderRadius.circular(999),
                    border: Border.all(
                      color: block.allSetsCompleted
                          ? colors.hairline
                          : colors.accent,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        block.allSetsCompleted
                            ? Icons.verified_rounded
                            : Icons.done_all_rounded,
                        size: 15,
                        color: block.allSetsCompleted
                            ? colors.textSecondary
                            : colors.accent,
                      ),
                      const SizedBox(width: 5),
                      Text(
                        block.allSetsCompleted ? 'All Done' : 'Complete All',
                        style: textTheme.labelSmall?.copyWith(
                          color: block.allSetsCompleted
                              ? colors.textSecondary
                              : colors.accent,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _AdaptiveSetRow extends StatelessWidget {
  const _AdaptiveSetRow({
    required this.exerciseIndex,
    required this.setIndex,
    required this.setLog,
    required this.trackingType,
    required this.showWeightColumn,
    required this.unit,
    required this.isRoundLive,
    required this.onDecrementWeight,
    required this.onIncrementWeight,
    required this.onTapWeightValue,
    required this.onDecrementReps,
    required this.onIncrementReps,
    required this.onTapRepsValue,
    required this.onDecrementDuration,
    required this.onIncrementDuration,
    required this.onTapDurationValue,
    required this.onStartRound,
    required this.onToggleComplete,
    super.key,
  });

  final int exerciseIndex;
  final int setIndex;
  final ActiveSetLog setLog;
  final ExerciseTrackingType trackingType;
  final bool showWeightColumn;
  final WeightUnit unit;
  final bool isRoundLive;
  final VoidCallback onDecrementWeight;
  final VoidCallback onIncrementWeight;
  final VoidCallback onTapWeightValue;
  final VoidCallback onDecrementReps;
  final VoidCallback onIncrementReps;
  final VoidCallback onTapRepsValue;
  final VoidCallback onDecrementDuration;
  final VoidCallback onIncrementDuration;
  final VoidCallback onTapDurationValue;
  final VoidCallback onStartRound;
  final VoidCallback onToggleComplete;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final completed = setLog.isCompleted;
    final isTimed = trackingType == ExerciseTrackingType.timedRounds;

    final setBadge = Container(
      width: 30,
      height: 38,
      alignment: Alignment.center,
      decoration: BoxDecoration(
        color: completed ? colors.accent : colors.muted,
        borderRadius: BorderRadius.circular(10),
      ),
      child: Text(
        '${setLog.setNumber}',
        style: textTheme.labelLarge?.copyWith(
          color: completed ? colors.onAccent : colors.textPrimary,
        ),
      ),
    );

    final checkButton = SizedBox(
      width: isTimed || showWeightColumn ? 42 : 46,
      child: InkWell(
        key: Key('complete_set_${exerciseIndex}_$setIndex'),
        borderRadius: BorderRadius.circular(10),
        onTap: onToggleComplete,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 140),
          height: 38,
          alignment: Alignment.center,
          decoration: BoxDecoration(
            color: completed ? colors.accent : colors.canvas,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(
              color: completed ? colors.accent : colors.hairline,
            ),
          ),
          child: Icon(
            Icons.check_rounded,
            size: 18,
            color: completed ? colors.onAccent : colors.textSecondary,
          ),
        ),
      ),
    );

    final prLabel = isTimed
        ? 'NEW PR · ${WorkoutTimersNotifier.formatShortClock(setLog.durationSeconds)}'
        : 'NEW PR · ${(setLog.prType ?? 'e1rm').toUpperCase()}'
              '${setLog.e1rmKg > 0 ? ' (${UnitConverter.formatE1rm(setLog.e1rmKg, unit).toUpperCase()})' : ''}';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (isTimed)
          Row(
            children: [
              setBadge,
              const SizedBox(width: 6),
              Expanded(
                flex: 11,
                child: _CompactStepper(
                  valueText: WorkoutTimersNotifier.formatShortClock(
                    setLog.durationSeconds,
                  ),
                  disabled: completed,
                  decKey: Key('round_dur_dec_${exerciseIndex}_$setIndex'),
                  valueKey: Key('round_dur_value_${exerciseIndex}_$setIndex'),
                  incKey: Key('round_dur_inc_${exerciseIndex}_$setIndex'),
                  onDecrement: onDecrementDuration,
                  onTapValue: onTapDurationValue,
                  onIncrement: onIncrementDuration,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                flex: 9,
                child: InkWell(
                  key: Key('start_round_${exerciseIndex}_$setIndex'),
                  borderRadius: BorderRadius.circular(10),
                  onTap: onStartRound,
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 140),
                    height: 38,
                    padding: const EdgeInsets.symmetric(horizontal: 6),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: isRoundLive
                          ? colors.accent
                          : colors.accent.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: colors.accent),
                    ),
                    child: FittedBox(
                      fit: BoxFit.scaleDown,
                      child: Row(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          Icon(
                            isRoundLive
                                ? Icons.graphic_eq_rounded
                                : Icons.play_arrow_rounded,
                            size: 15,
                            color: isRoundLive
                                ? colors.onAccent
                                : colors.accent,
                          ),
                          const SizedBox(width: 3),
                          Text(
                            isRoundLive ? 'LIVE' : 'Start Round',
                            style: textTheme.labelSmall?.copyWith(
                              color: isRoundLive
                                  ? colors.onAccent
                                  : colors.accent,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 6),
              checkButton,
            ],
          )
        else if (showWeightColumn)
          Row(
            children: [
              setBadge,
              const SizedBox(width: 6),
              Expanded(
                flex: 12,
                child: _CompactStepper(
                  valueText: UnitConverter.formatInputValue(
                    setLog.weightKg,
                    unit,
                  ),
                  disabled: completed,
                  decKey: Key('weight_dec_${exerciseIndex}_$setIndex'),
                  valueKey: Key('weight_value_${exerciseIndex}_$setIndex'),
                  incKey: Key('weight_inc_${exerciseIndex}_$setIndex'),
                  onDecrement: onDecrementWeight,
                  onTapValue: onTapWeightValue,
                  onIncrement: onIncrementWeight,
                ),
              ),
              const SizedBox(width: 6),
              Expanded(
                flex: 10,
                child: _CompactStepper(
                  valueText: '${setLog.reps}',
                  disabled: completed,
                  decKey: Key('reps_dec_${exerciseIndex}_$setIndex'),
                  valueKey: Key('reps_value_${exerciseIndex}_$setIndex'),
                  incKey: Key('reps_inc_${exerciseIndex}_$setIndex'),
                  onDecrement: onDecrementReps,
                  onTapValue: onTapRepsValue,
                  onIncrement: onIncrementReps,
                ),
              ),
              const SizedBox(width: 6),
              checkButton,
            ],
          )
        else
          Row(
            children: [
              setBadge,
              const SizedBox(width: 8),
              Expanded(
                child: _CompactStepper(
                  valueText: '${setLog.reps}',
                  disabled: completed,
                  decKey: Key('reps_dec_${exerciseIndex}_$setIndex'),
                  valueKey: Key('reps_value_${exerciseIndex}_$setIndex'),
                  incKey: Key('reps_inc_${exerciseIndex}_$setIndex'),
                  onDecrement: onDecrementReps,
                  onTapValue: onTapRepsValue,
                  onIncrement: onIncrementReps,
                ),
              ),
              const SizedBox(width: 8),
              checkButton,
            ],
          ),
        if (completed && setLog.isPr) ...[
          const SizedBox(height: 6),
          Padding(
            padding: const EdgeInsets.only(left: 36),
            child: SignalTag(
              key: Key('pr_badge_${exerciseIndex}_$setIndex'),
              label: prLabel,
            ),
          ),
        ],
      ],
    );
  }
}

/// Zero-typing compact `-` / `value` / `+` stepper pill.
/// Tapping the center value opens [_QuickNumericSheet] for fast manual entry.
class _CompactStepper extends StatelessWidget {
  const _CompactStepper({
    required this.valueText,
    required this.disabled,
    required this.decKey,
    required this.valueKey,
    required this.incKey,
    required this.onDecrement,
    required this.onTapValue,
    required this.onIncrement,
  });

  final String valueText;
  final bool disabled;
  final Key decKey;
  final Key valueKey;
  final Key incKey;
  final VoidCallback onDecrement;
  final VoidCallback onTapValue;
  final VoidCallback onIncrement;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      height: 38,
      decoration: BoxDecoration(
        color: disabled ? colors.muted.withValues(alpha: 0.65) : colors.canvas,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: colors.hairline),
      ),
      child: Row(
        children: [
          InkWell(
            key: decKey,
            borderRadius: const BorderRadius.horizontal(
              left: Radius.circular(9),
            ),
            onTap: disabled ? null : onDecrement,
            child: SizedBox(
              width: 28,
              height: 38,
              child: Icon(
                Icons.remove_rounded,
                size: 15,
                color: disabled
                    ? colors.textSecondary.withValues(alpha: 0.4)
                    : colors.textSecondary,
              ),
            ),
          ),
          Expanded(
            child: InkWell(
              key: valueKey,
              onTap: disabled ? null : onTapValue,
              child: Container(
                height: 38,
                alignment: Alignment.center,
                padding: const EdgeInsets.symmetric(horizontal: 2),
                decoration: BoxDecoration(
                  border: Border.symmetric(
                    vertical: BorderSide(
                      color: colors.hairline.withValues(alpha: 0.7),
                    ),
                  ),
                ),
                child: FittedBox(
                  fit: BoxFit.scaleDown,
                  child: Text(
                    valueText,
                    style: textTheme.labelLarge?.copyWith(
                      color: disabled
                          ? colors.textSecondary
                          : colors.textPrimary,
                    ),
                  ),
                ),
              ),
            ),
          ),
          InkWell(
            key: incKey,
            borderRadius: const BorderRadius.horizontal(
              right: Radius.circular(9),
            ),
            onTap: disabled ? null : onIncrement,
            child: SizedBox(
              width: 28,
              height: 38,
              child: Icon(
                Icons.add_rounded,
                size: 15,
                color: disabled
                    ? colors.textSecondary.withValues(alpha: 0.4)
                    : colors.accent,
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class _NumericPreset {
  const _NumericPreset({required this.label, required this.value});

  final String label;
  final double value;
}

class _QuickNumericSheet extends StatefulWidget {
  const _QuickNumericSheet({
    required this.title,
    required this.subtitle,
    required this.initialValue,
    required this.allowDecimal,
    required this.presets,
  });

  final String title;
  final String subtitle;
  final double initialValue;
  final bool allowDecimal;
  final List<_NumericPreset> presets;

  @override
  State<_QuickNumericSheet> createState() => _QuickNumericSheetState();
}

class _QuickNumericSheetState extends State<_QuickNumericSheet> {
  late final TextEditingController _controller;

  @override
  void initState() {
    super.initState();
    final initial = widget.initialValue == widget.initialValue.roundToDouble()
        ? widget.initialValue.toStringAsFixed(0)
        : widget.initialValue.toStringAsFixed(1);
    _controller = TextEditingController(text: initial);
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  void _apply() {
    final parsed = double.tryParse(_controller.text.trim());
    Navigator.of(context).pop(parsed ?? widget.initialValue);
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final bottomInset = MediaQuery.viewInsetsOf(context).bottom;

    return Padding(
      padding: EdgeInsets.fromLTRB(20, 16, 20, 20 + bottomInset),
      child: Column(
        key: const Key('quick_numeric_sheet'),
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              SignalTag(label: widget.title),
              const Spacer(),
              IconButton(
                visualDensity: VisualDensity.compact,
                onPressed: () => Navigator.of(context).pop(),
                icon: const Icon(Icons.close_rounded, size: 20),
              ),
            ],
          ),
          const SizedBox(height: 6),
          Text(
            widget.subtitle,
            style: textTheme.bodySmall?.copyWith(color: colors.textSecondary),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              for (final preset in widget.presets)
                ActionChip(
                  label: Text(preset.label),
                  onPressed: () => Navigator.of(context).pop(preset.value),
                ),
            ],
          ),
          const SizedBox(height: 14),
          TextField(
            key: const Key('numeric_sheet_input'),
            controller: _controller,
            keyboardType: TextInputType.numberWithOptions(
              decimal: widget.allowDecimal,
            ),
            textInputAction: TextInputAction.done,
            onSubmitted: (_) => _apply(),
            style: textTheme.titleLarge,
            decoration: const InputDecoration(
              labelText: 'Custom value',
              isDense: true,
            ),
          ),
          const SizedBox(height: 14),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              key: const Key('numeric_sheet_apply'),
              onPressed: _apply,
              child: const Text('Apply'),
            ),
          ),
        ],
      ),
    );
  }
}

class _SummaryRow extends StatelessWidget {
  const _SummaryRow({
    required this.label,
    required this.value,
    this.accent = false,
  });

  final String label;
  final String value;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    return Row(
      children: [
        Text(label, style: textTheme.labelSmall),
        const Spacer(),
        Text(
          value,
          style: textTheme.titleMedium?.copyWith(
            color: accent ? colors.accent : colors.textPrimary,
          ),
        ),
      ],
    );
  }
}
