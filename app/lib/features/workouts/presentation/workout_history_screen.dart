import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/utils/unit_converter.dart';
import '../../../core/widgets/editorial_empty_state.dart';
import '../../../core/widgets/editorial_primitives.dart';
import '../../profile/application/user_profile_provider.dart';
import '../../sharing/domain/muscle_load_calculator.dart';
import '../../sharing/presentation/muscle_heatmap_share_sheet.dart';
import '../../shell/home_shell.dart';
import '../application/workout_providers.dart';
import '../domain/workout_models.dart';

/// Workout History & Interactive Monthly Calendar View:
/// - Highlights every date with logged Drift sessions in the active accent color
/// - Tap any past date to inspect logged sets (converted cleanly to kg/lb)
/// - 1-tap re-open & re-share of that session's Muscle Heatmap Card
class WorkoutHistoryScreen extends ConsumerStatefulWidget {
  const WorkoutHistoryScreen({super.key});

  @override
  ConsumerState<WorkoutHistoryScreen> createState() =>
      _WorkoutHistoryScreenState();
}

class _WorkoutHistoryScreenState extends ConsumerState<WorkoutHistoryScreen> {
  static const List<String> _monthNames = [
    'JANUARY',
    'FEBRUARY',
    'MARCH',
    'APRIL',
    'MAY',
    'JUNE',
    'JULY',
    'AUGUST',
    'SEPTEMBER',
    'OCTOBER',
    'NOVEMBER',
    'DECEMBER',
  ];
  static const List<String> _weekdayLabels = [
    'M',
    'T',
    'W',
    'T',
    'F',
    'S',
    'S',
  ];

  late DateTime _visibleMonth;
  late DateTime _selectedDate;

  @override
  void initState() {
    super.initState();
    final now = DateTime.now();
    _visibleMonth = DateTime(now.year, now.month);
    _selectedDate = DateTime(now.year, now.month, now.day);
  }

  static String _dateKey(DateTime dt) {
    final local = dt.toLocal();
    return '${local.year}-${local.month.toString().padLeft(2, '0')}-${local.day.toString().padLeft(2, '0')}';
  }

  Future<void> _reopenHeatmap(
    LocalWorkout workout,
    List<LocalWorkoutSet> sets,
    Map<String, ExerciseItem> catalogById,
  ) async {
    final countsByExercise = <String, int>{};
    for (final s in sets) {
      countsByExercise[s.exerciseId] =
          (countsByExercise[s.exerciseId] ?? 0) + 1;
    }

    final inputs = <MuscleLoadInput>[];
    for (final entry in countsByExercise.entries) {
      final ex = catalogById[entry.key];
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

    final heatmap = MuscleLoadCalculator.calculate(inputs);
    if (!mounted) return;
    await showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      builder: (_) => MuscleHeatmapShareSheet(
        workoutTitle: workout.title,
        discipline: workout.discipline,
        completedSets: sets.length,
        totalVolumeKg: workout.totalVolumeKg,
        prCount: sets.where((s) => s.isPr).length,
        heatmap: heatmap,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final historyAsync = ref.watch(completedWorkoutHistoryProvider);
    final catalogAsync = ref.watch(exerciseCatalogProvider);
    final unit = ref.watch(weightUnitProvider);

    return Scaffold(
      key: const Key('workout_history_screen'),
      appBar: AppBar(
        title: const Text('Workout History'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: colors.hairline),
        ),
      ),
      body: historyAsync.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (err, _) => Center(child: Text('Could not load history: $err')),
        data: (workouts) {
          final catalogById = {
            for (final ex
                in (catalogAsync.asData?.value ?? const <ExerciseItem>[]))
              ex.id: ex,
          };

          final workoutsByDay = <String, List<LocalWorkout>>{};
          for (final w in workouts) {
            final key = _dateKey(w.completedAt ?? w.startedAt);
            workoutsByDay.putIfAbsent(key, () => <LocalWorkout>[]).add(w);
          }

          final selectedKey = _dateKey(_selectedDate);
          final selectedWorkouts = workoutsByDay[selectedKey] ?? const [];

          return ListView(
            key: const Key('history_scroll_view'),
            padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
            children: [
              // Interactive Month Calendar Card
              EditorialCard(
                padding: const EdgeInsets.all(16),
                child: Column(
                  children: [
                    Row(
                      children: [
                        IconButton(
                          key: const Key('history_prev_month'),
                          visualDensity: VisualDensity.compact,
                          onPressed: () => setState(() {
                            _visibleMonth = DateTime(
                              _visibleMonth.year,
                              _visibleMonth.month - 1,
                            );
                          }),
                          icon: const Icon(Icons.chevron_left_rounded),
                        ),
                        Expanded(
                          child: Text(
                            '${_monthNames[_visibleMonth.month - 1]} ${_visibleMonth.year}',
                            textAlign: TextAlign.center,
                            style: textTheme.titleSmall?.copyWith(
                              letterSpacing: 1.0,
                            ),
                          ),
                        ),
                        IconButton(
                          key: const Key('history_next_month'),
                          visualDensity: VisualDensity.compact,
                          onPressed: () => setState(() {
                            _visibleMonth = DateTime(
                              _visibleMonth.year,
                              _visibleMonth.month + 1,
                            );
                          }),
                          icon: const Icon(Icons.chevron_right_rounded),
                        ),
                      ],
                    ),
                    const SizedBox(height: 10),
                    Row(
                      children: [
                        for (final day in _weekdayLabels)
                          Expanded(
                            child: Text(
                              day,
                              textAlign: TextAlign.center,
                              style: textTheme.labelSmall,
                            ),
                          ),
                      ],
                    ),
                    const SizedBox(height: 8),
                    _buildMonthGrid(context, workoutsByDay),
                  ],
                ),
              ),
              const SizedBox(height: 22),

              TechnicalCalloutLine(
                index: '01',
                label: 'Logged on $selectedKey',
                trailing:
                    '${selectedWorkouts.length} Session${selectedWorkouts.length == 1 ? '' : 's'}',
              ),
              const SizedBox(height: 12),

              if (workouts.isEmpty)
                EditorialEmptyState(
                  key: const Key('history_empty_state'),
                  icon: Icons.calendar_today_rounded,
                  tag: 'No Sessions Yet',
                  title: 'YOUR TRAINING LOG IS OPEN',
                  subtitle:
                      'Complete your first training session to light up the '
                      'calendar, track PRs, and share Muscle Heatmap cards.',
                  ctaLabel: 'Build First Workout',
                  ctaKey: const Key('history_empty_cta'),
                  onCtaPressed: () {
                    ref.read(shellTabProvider.notifier).select(1);
                    Navigator.of(context).pop();
                  },
                )
              else if (selectedWorkouts.isEmpty)
                EditorialEmptyState(
                  key: const Key('history_day_empty_state'),
                  icon: Icons.event_available_rounded,
                  tag: 'Rest Day',
                  title: 'NO WORKOUTS ON THIS DATE',
                  subtitle:
                      'Tap any accent-highlighted date on the calendar to '
                      'inspect logged sets or re-share its Muscle Heatmap.',
                  ctaLabel: 'Start Session Now',
                  onCtaPressed: () {
                    ref.read(shellTabProvider.notifier).select(1);
                    Navigator.of(context).pop();
                  },
                )
              else
                for (var i = 0; i < selectedWorkouts.length; i++) ...[
                  _HistorySessionCard(
                    index: i,
                    workout: selectedWorkouts[i],
                    catalogById: catalogById,
                    unit: unit,
                    onReopenHeatmap: (sets) =>
                        _reopenHeatmap(selectedWorkouts[i], sets, catalogById),
                  ),
                  const SizedBox(height: 14),
                ],
            ],
          );
        },
      ),
    );
  }

  Widget _buildMonthGrid(
    BuildContext context,
    Map<String, List<LocalWorkout>> workoutsByDay,
  ) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    final firstOfMonth = DateTime(_visibleMonth.year, _visibleMonth.month);
    final leadingBlanks = firstOfMonth.weekday - 1; // Mon = 0 .. Sun = 6
    final daysInMonth = DateTime(
      _visibleMonth.year,
      _visibleMonth.month + 1,
      0,
    ).day;
    final totalCells = ((leadingBlanks + daysInMonth + 6) ~/ 7) * 7;

    return GridView.builder(
      shrinkWrap: true,
      physics: const NeverScrollableScrollPhysics(),
      itemCount: totalCells,
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 7,
        mainAxisSpacing: 6,
        crossAxisSpacing: 6,
      ),
      itemBuilder: (_, cellIndex) {
        final dayNum = cellIndex - leadingBlanks + 1;
        if (dayNum < 1 || dayNum > daysInMonth) {
          return const SizedBox.shrink();
        }
        final date = DateTime(_visibleMonth.year, _visibleMonth.month, dayNum);
        final key = _dateKey(date);
        final hasWorkout = workoutsByDay.containsKey(key);
        final isSelected = _dateKey(_selectedDate) == key;

        return InkWell(
          key: Key('history_day_$key'),
          borderRadius: BorderRadius.circular(10),
          onTap: () => setState(() => _selectedDate = date),
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 120),
            decoration: BoxDecoration(
              color: isSelected
                  ? colors.accent
                  : (hasWorkout ? colors.muted : Colors.transparent),
              borderRadius: BorderRadius.circular(10),
              border: Border.all(
                color: isSelected
                    ? colors.accent
                    : (hasWorkout ? colors.accent : colors.hairline),
              ),
            ),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Text(
                  '$dayNum',
                  style: textTheme.labelMedium?.copyWith(
                    color: isSelected ? colors.onAccent : colors.textPrimary,
                    fontWeight: hasWorkout || isSelected
                        ? FontWeight.w800
                        : FontWeight.w500,
                  ),
                ),
                if (hasWorkout)
                  Container(
                    margin: const EdgeInsets.only(top: 2),
                    width: 4,
                    height: 4,
                    decoration: BoxDecoration(
                      color: isSelected ? colors.onAccent : colors.accent,
                      shape: BoxShape.circle,
                    ),
                  ),
              ],
            ),
          ),
        );
      },
    );
  }
}

class _HistorySessionCard extends ConsumerWidget {
  const _HistorySessionCard({
    required this.index,
    required this.workout,
    required this.catalogById,
    required this.unit,
    required this.onReopenHeatmap,
  });

  final int index;
  final LocalWorkout workout;
  final Map<String, ExerciseItem> catalogById;
  final WeightUnit unit;
  final ValueChanged<List<LocalWorkoutSet>> onReopenHeatmap;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final db = ref.watch(appDatabaseProvider);

    return FutureBuilder<List<LocalWorkoutSet>>(
      future: db.getSetsForWorkout(workout.id),
      builder: (context, snapshot) {
        final sets = snapshot.data ?? const <LocalWorkoutSet>[];
        return EditorialCard(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  SignalTag(label: workout.discipline),
                  const SizedBox(width: 8),
                  if (workout.recoveryMode)
                    const SignalTag(label: 'Recovery', muted: true),
                  const Spacer(),
                  Text(
                    UnitConverter.formatVolume(workout.totalVolumeKg, unit),
                    key: Key('history_session_volume_$index'),
                    style: textTheme.labelLarge?.copyWith(color: colors.accent),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(workout.title, style: textTheme.titleMedium),
              const SizedBox(height: 10),
              if (sets.isEmpty)
                Text('No individual sets logged.', style: textTheme.bodySmall)
              else
                for (var s = 0; s < sets.length; s++) ...[
                  if (s > 0)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 6),
                      child: Divider(),
                    ),
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          catalogById[sets[s].exerciseId]?.name ??
                              sets[s].exerciseId,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.bodyMedium,
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        sets[s].weightKg > 0
                            ? '${UnitConverter.formatWeight(sets[s].weightKg, unit)} × ${sets[s].reps}'
                            : '${sets[s].reps} reps (BW)',
                        style: textTheme.labelMedium?.copyWith(
                          color: sets[s].isPr
                              ? colors.accent
                              : colors.textPrimary,
                        ),
                      ),
                      if (sets[s].isPr) ...[
                        const SizedBox(width: 6),
                        const SignalTag(label: 'PR'),
                      ],
                    ],
                  ),
                ],
              const SizedBox(height: 14),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton.icon(
                  key: Key('history_reopen_heatmap_$index'),
                  onPressed: () => onReopenHeatmap(sets),
                  icon: Icon(
                    Icons.ios_share_rounded,
                    size: 16,
                    color: colors.accent,
                  ),
                  label: const Text('Re-Open Muscle Heatmap Card'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }
}
