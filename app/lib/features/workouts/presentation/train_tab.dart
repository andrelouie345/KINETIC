import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/utils/unit_converter.dart';
import '../../../core/widgets/editorial_primitives.dart';
import '../../../core/widgets/kinetic_gradient_hero.dart';
import '../../profile/application/user_profile_provider.dart';
import '../../skills/presentation/skill_tree_screen.dart';
import '../application/active_workout_controller.dart';
import '../application/custom_workouts_provider.dart';
import '../application/workout_providers.dart';
import '../application/workout_timers_controller.dart';
import '../domain/workout_models.dart';
import 'active_workout_screen.dart';
import 'custom_workout_builder_screen.dart';
import 'widgets/mma_motion_player.dart';
import 'widgets/mma_tutorial_sheet.dart';
import 'widgets/readiness_check_card.dart';
import 'workout_history_screen.dart';
import 'workout_session_summary_screen.dart';

/// Phase 2 Train Tab: Goal-Based Workout Generator + 5-Second Readiness Check
/// + launch into the Offline-First Active Workout Player.
class TrainTab extends ConsumerWidget {
  const TrainTab({super.key});

  static const List<int> _timeOptions = [20, 30, 45, 60];

  Future<void> _launchPlan(
    BuildContext context,
    WidgetRef ref,
    GeneratedWorkoutPlan plan,
  ) async {
    await ref.read(activeWorkoutProvider.notifier).startSession(plan);
    if (!context.mounted) return;
    await Navigator.of(context).push(
      MaterialPageRoute<void>(builder: (_) => const ActiveWorkoutScreen()),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final config = ref.watch(workoutGeneratorProvider);
    final generator = ref.read(workoutGeneratorProvider.notifier);
    final planAsync = ref.watch(generatedWorkoutPlanProvider);
    final activeSession = ref.watch(activeWorkoutProvider);
    final recentWorkouts = ref.watch(recentWorkoutsProvider);
    final unit = ref.watch(weightUnitProvider);

    return ListView(
      key: const Key('train_scroll_view'),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 36),
      children: [
        if (activeSession != null) ...[
          EditorialCard(
            padding: const EdgeInsets.all(16),
            child: Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const SignalTag(label: 'Session Live'),
                      const SizedBox(height: 8),
                      Text(activeSession.title, style: textTheme.titleMedium),
                      Text(
                        '${activeSession.completedSetsCount}/${activeSession.totalSetsCount} sets completed',
                        style: textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                FilledButton(
                  onPressed: () => Navigator.of(context).push(
                    MaterialPageRoute<void>(
                      builder: (_) => const ActiveWorkoutScreen(),
                    ),
                  ),
                  child: const Text('Resume'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
        ],
        const Align(
          alignment: Alignment.centerLeft,
          child: SignalTag(label: 'Workout Generator'),
        ),
        const SizedBox(height: 14),
        Text('BUILD YOUR\nSESSION', style: textTheme.displaySmall),
        const SizedBox(height: 8),
        Text(
          'Select your discipline, equipment, time budget, and joint profile '
          'to build your session in seconds.',
          style: textTheme.bodyMedium?.copyWith(color: colors.textSecondary),
        ),
        const SizedBox(height: 16),
        EditorialCard(
          padding: const EdgeInsets.all(14),
          child: Row(
            children: [
              Icon(Icons.account_tree_rounded, size: 20, color: colors.accent),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text('Discipline Skill Trees', style: textTheme.titleSmall),
                    Text(
                      'Calisthenics & MMA node progressions auto-unlock on target reps.',
                      style: textTheme.bodySmall,
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              OutlinedButton(
                key: const Key('open_skill_trees_button'),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const SkillTreeScreen(),
                  ),
                ),
                style: OutlinedButton.styleFrom(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                ),
                child: const Text('Trees'),
              ),
            ],
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: OutlinedButton.icon(
                key: const Key('train_open_history_button'),
                onPressed: () => Navigator.of(context).push(
                  MaterialPageRoute<void>(
                    builder: (_) => const WorkoutHistoryScreen(),
                  ),
                ),
                icon: Icon(
                  Icons.calendar_month_rounded,
                  size: 16,
                  color: colors.accent,
                ),
                label: const Text('Workout History'),
              ),
            ),
            const SizedBox(width: 8),
            Expanded(
              child: Row(
                children: [
                  Expanded(
                    child: InkWell(
                      key: const Key('tier_foundation_button'),
                      borderRadius: BorderRadius.circular(999),
                      onTap: () => generator.setIncludeAdvanced(false),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 11),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: !config.includeAdvanced
                              ? colors.accent
                              : colors.surface,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: !config.includeAdvanced
                                ? colors.accent
                                : colors.hairline,
                          ),
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'FOUNDATION',
                            style: textTheme.labelSmall?.copyWith(
                              color: !config.includeAdvanced
                                  ? colors.onAccent
                                  : colors.textPrimary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 6),
                  Expanded(
                    child: InkWell(
                      key: const Key('tier_pro_button'),
                      borderRadius: BorderRadius.circular(999),
                      onTap: () => generator.setIncludeAdvanced(true),
                      child: Container(
                        padding: const EdgeInsets.symmetric(vertical: 11),
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: config.includeAdvanced
                              ? colors.accent
                              : colors.surface,
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: config.includeAdvanced
                                ? colors.accent
                                : colors.hairline,
                          ),
                        ),
                        child: FittedBox(
                          fit: BoxFit.scaleDown,
                          child: Text(
                            'PRO TIER',
                            style: textTheme.labelSmall?.copyWith(
                              color: config.includeAdvanced
                                  ? colors.onAccent
                                  : colors.textPrimary,
                            ),
                          ),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
        const SizedBox(height: 20),

        // 01 // DISCIPLINE
        const TechnicalCalloutLine(
          index: '01',
          label: 'Discipline',
          trailing: '4 Modes',
        ),
        const SizedBox(height: 12),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          mainAxisSpacing: 10,
          crossAxisSpacing: 10,
          childAspectRatio: 1.95,
          children: [
            for (final discipline in TrainingDiscipline.values)
              _DisciplineCard(
                discipline: discipline,
                selected: config.discipline == discipline,
                onTap: () => generator.selectDiscipline(discipline),
              ),
          ],
        ),
        const SizedBox(height: 24),

        // 02 // BODYWEIGHT & MUSCLE GROUPS
        TechnicalCalloutLine(
          index: '02',
          label: 'Bodyweight & Muscle Groups',
          trailing: config.bodyweightOnly
              ? 'Bodyweight Only'
              : config.selectedMuscleGroups.isEmpty
              ? 'Full Body'
              : '${config.selectedMuscleGroups.length} Selected',
        ),
        const SizedBox(height: 12),
        InkWell(
          key: const Key('bodyweight_only_toggle'),
          borderRadius: BorderRadius.circular(14),
          onTap: generator.toggleBodyweightOnly,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 140),
            padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 12),
            decoration: BoxDecoration(
              color: config.bodyweightOnly
                  ? colors.accent.withValues(alpha: 0.14)
                  : colors.surface,
              borderRadius: BorderRadius.circular(14),
              border: Border.all(
                color: config.bodyweightOnly ? colors.accent : colors.hairline,
              ),
            ),
            child: Row(
              children: [
                Icon(
                  config.bodyweightOnly
                      ? Icons.check_circle_rounded
                      : Icons.accessibility_new_rounded,
                  size: 18,
                  color: config.bodyweightOnly
                      ? colors.accent
                      : colors.textSecondary,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('Bodyweight Only', style: textTheme.titleSmall),
                      Text(
                        'No equipment required — strictly bodyweight movements',
                        style: textTheme.bodySmall?.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ],
                  ),
                ),
                Switch(
                  value: config.bodyweightOnly,
                  onChanged: (_) => generator.toggleBodyweightOnly(),
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            for (final group in MuscleGroupFilter.values)
              FilterChip(
                key: Key('muscle_group_${group.label}'),
                selected: group == MuscleGroupFilter.fullBody
                    ? config.selectedMuscleGroups.isEmpty
                    : config.selectedMuscleGroups.contains(group),
                showCheckmark: false,
                label: Text(group.label),
                onSelected: (_) => generator.toggleMuscleGroup(group),
              ),
          ],
        ),
        const SizedBox(height: 24),

        // 03 // TIME LIMIT
        TechnicalCalloutLine(
          index: '03',
          label: 'Time Limit',
          trailing: '${config.timeLimitMinutes} Min',
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            for (var i = 0; i < _timeOptions.length; i++) ...[
              if (i > 0) const SizedBox(width: 8),
              Expanded(
                child: InkWell(
                  key: Key('time_limit_${_timeOptions[i]}'),
                  borderRadius: BorderRadius.circular(999),
                  onTap: () => generator.selectTimeLimit(_timeOptions[i]),
                  child: Container(
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: config.timeLimitMinutes == _timeOptions[i]
                          ? colors.accent
                          : colors.surface,
                      borderRadius: BorderRadius.circular(999),
                      border: Border.all(
                        color: config.timeLimitMinutes == _timeOptions[i]
                            ? colors.accent
                            : colors.hairline,
                      ),
                    ),
                    child: Text(
                      '${_timeOptions[i]}m',
                      style: textTheme.labelLarge?.copyWith(
                        color: config.timeLimitMinutes == _timeOptions[i]
                            ? colors.onAccent
                            : colors.textPrimary,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
        const SizedBox(height: 24),

        // 04 // INJURY FLAGS
        TechnicalCalloutLine(
          index: '04',
          label: 'Injury Flags',
          trailing: config.injuryFlags.isEmpty
              ? 'All Clear'
              : '${config.injuryFlags.length} Active',
        ),
        const SizedBox(height: 12),
        Wrap(
          spacing: 8,
          runSpacing: 8,
          children: [
            FilterChip(
              key: const Key('injury_none'),
              selected: config.injuryFlags.isEmpty,
              showCheckmark: false,
              label: const Text('None'),
              onSelected: (_) => generator.clearInjuries(),
            ),
            for (final injury in InjuryFlag.values)
              FilterChip(
                key: Key('injury_${injury.label}'),
                selected: config.injuryFlags.contains(injury),
                showCheckmark: false,
                label: Text(injury.label),
                onSelected: (_) => generator.toggleInjury(injury),
              ),
          ],
        ),
        const SizedBox(height: 24),

        // 05 // 5-SECOND READINESS CHECK
        const TechnicalCalloutLine(
          index: '05',
          label: 'Pre-Workout Readiness',
          trailing: '5 Sec',
        ),
        const SizedBox(height: 12),
        ReadinessCheckCard(
          readiness: config.readiness,
          onSleepChanged: generator.setSleepQuality,
          onSorenessChanged: generator.setMuscleSoreness,
          onRecoveryModeChanged: generator.setRecoveryMode,
        ),
        const SizedBox(height: 24),

        // 06 // GENERATED BLUEPRINT
        const TechnicalCalloutLine(
          index: '06',
          label: 'Generated Blueprint',
          trailing: 'Progressive Split',
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: [
              for (var d = 0; d < 4; d++) ...[
                if (d > 0) const SizedBox(width: 8),
                ChoiceChip(
                  key: Key('train_day_chip_$d'),
                  label: Text(switch (d) {
                    0 => 'Day 1 · Primary',
                    1 => 'Day 2 · Variation',
                    2 => 'Day 3 · Density',
                    _ => 'Day 4 · Overload',
                  }),
                  showCheckmark: false,
                  selected: config.dayIndex == d,
                  onSelected: (_) => generator.selectDayIndex(d),
                ),
              ],
            ],
          ),
        ),
        const SizedBox(height: 12),
        planAsync.when(
          loading: () => const EditorialCard(
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (err, _) =>
              EditorialCard(child: Text('Could not generate workout: $err')),
          data: (plan) => EditorialCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    SignalTag(label: plan.discipline.label),
                    const SizedBox(width: 8),
                    if (plan.recoveryMode)
                      const SignalTag(label: 'Recovery Mode', muted: true)
                    else
                      SignalTag(
                        label:
                            '${plan.totalSets} Sets · ${plan.estimatedMinutes}m',
                        muted: true,
                      ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  plan.title,
                  key: const Key('generated_plan_title'),
                  style: textTheme.headlineSmall,
                ),
                const SizedBox(height: 12),
                for (var i = 0; i < plan.exercises.length; i++) ...[
                  if (i > 0)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 10),
                      child: Divider(),
                    ),
                  Row(
                    children: [
                      Text(
                        '0${i + 1}',
                        style: textTheme.labelSmall?.copyWith(
                          color: colors.accent,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              plan.exercises[i].exercise.name,
                              style: textTheme.titleSmall,
                            ),
                            Text(
                              plan.exercises[i].exercise.primaryMuscleLabel,
                              style: textTheme.bodySmall,
                            ),
                            if (plan.exercises[i].loadGuidance case final g?
                                when g.contains('->') || g.contains('+'))
                              Padding(
                                padding: const EdgeInsets.only(top: 2),
                                child: Text(
                                  g,
                                  style: textTheme.labelSmall?.copyWith(
                                    color: colors.accent,
                                    fontWeight: FontWeight.w700,
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                      Text(
                        plan.exercises[i].exercise.trackingType ==
                                ExerciseTrackingType.timedRounds
                            ? '${plan.exercises[i].targetSets} × '
                                  '${WorkoutTimersNotifier.formatShortClock(plan.exercises[i].exercise.defaultRoundSeconds)} · '
                                  '${plan.exercises[i].restSeconds}s'
                            : '${plan.exercises[i].targetSets}×${plan.exercises[i].targetReps} · '
                                  '${plan.exercises[i].restSeconds}s',
                        style: textTheme.labelMedium?.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ],
                const SizedBox(height: 18),
                SizedBox(
                  width: double.infinity,
                  child: FilledButton.icon(
                    key: const Key('start_generated_workout_button'),
                    onPressed: () => _launchPlan(context, ref, plan),
                    icon: const Icon(Icons.play_arrow_rounded, size: 20),
                    label: Text(
                      plan.recoveryMode
                          ? 'Start Recovery Session'
                          : 'Start Workout',
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),

        if (config.discipline == TrainingDiscipline.mma) ...[
          const SizedBox(height: 24),
          const _MmaTutorialsSection(),
        ],

        const SizedBox(height: 24),
        _CustomWorkoutsSection(
          onLaunchPlan: (plan) => _launchPlan(context, ref, plan),
        ),

        // 07 // RECENT OFFLINE SESSIONS
        recentWorkouts.when(
          data: (workouts) {
            if (workouts.isEmpty) return const SizedBox.shrink();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 28),
                TechnicalCalloutLine(
                  index: '07',
                  label: 'Recent Sessions',
                  trailing: '${workouts.length} Saved',
                ),
                const SizedBox(height: 12),
                EditorialCard(
                  child: Column(
                    children: [
                      for (var i = 0; i < workouts.length; i++) ...[
                        if (i > 0)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 10),
                            child: Divider(),
                          ),
                        InkWell(
                          borderRadius: BorderRadius.circular(10),
                          onTap: () => Navigator.of(context).push(
                            MaterialPageRoute<void>(
                              builder: (_) => WorkoutSessionSummaryScreen(
                                workout: workouts[i],
                              ),
                            ),
                          ),
                          child: Padding(
                            padding: const EdgeInsets.symmetric(vertical: 4),
                            child: Row(
                              children: [
                                Expanded(
                                  child: Column(
                                    crossAxisAlignment:
                                        CrossAxisAlignment.start,
                                    children: [
                                      Text(
                                        workouts[i].title,
                                        style: textTheme.titleSmall,
                                      ),
                                      Text(
                                        '${workouts[i].discipline.toUpperCase()}'
                                        '${workouts[i].recoveryMode ? ' · RECOVERY' : ''}',
                                        style: textTheme.labelSmall,
                                      ),
                                    ],
                                  ),
                                ),
                                Text(
                                  UnitConverter.formatVolume(
                                    workouts[i].totalVolumeKg,
                                    unit,
                                  ),
                                  style: textTheme.labelLarge?.copyWith(
                                    color: colors.accent,
                                  ),
                                ),
                                const SizedBox(width: 4),
                                Icon(
                                  Icons.chevron_right_rounded,
                                  size: 18,
                                  color: colors.textSecondary,
                                ),
                              ],
                            ),
                          ),
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            );
          },
          loading: () => const SizedBox.shrink(),
          error: (_, _) => const SizedBox.shrink(),
        ),
      ],
    );
  }
}

class _DisciplineCard extends StatelessWidget {
  const _DisciplineCard({
    required this.discipline,
    required this.selected,
    required this.onTap,
  });

  final TrainingDiscipline discipline;
  final bool selected;
  final VoidCallback onTap;

  static String _photoUrlFor(TrainingDiscipline discipline) {
    return switch (discipline) {
      TrainingDiscipline.athletic => 'https://thumb.wikimedia.org/wikipedia/commons/thumb/1/15/Usain_BoltLondon2012.jpg/960px-Usain_BoltLondon2012.jpg',
      TrainingDiscipline.lean => 'https://thumb.wikimedia.org/wikipedia/commons/thumb/2/2d/Arnold_Schwarzenegger_being_filmed_for_Pumping_Iron.jpg/960px-Arnold_Schwarzenegger_being_filmed_for_Pumping_Iron.jpg',
      TrainingDiscipline.calisthenics => 'https://thumb.wikimedia.org/wikipedia/commons/thumb/a/a9/02025_0832_Street_workout_in_Bielsko-Bia%C5%82a.jpg/960px-02025_0832_Street_workout_in_Bielsko-Bia%C5%82a.jpg',
      TrainingDiscipline.mma => 'https://upload.wikimedia.org/wikipedia/commons/8/80/Khabib_Nurmagomedov_2.png',
    };
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return InkWell(
      key: Key('discipline_${discipline.label}'),
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: KineticGradientHero(
        imageUrl: _photoUrlFor(discipline),
        selectedHighlight: selected,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: selected ? colors.accent : colors.hairline,
          width: selected ? 1.8 : 1,
        ),
        padding: const EdgeInsets.all(14),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    discipline.label.toUpperCase(),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleSmall?.copyWith(
                      color: selected ? colors.accent : colors.textPrimary,
                      letterSpacing: 0.4,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  padding: const EdgeInsets.all(4),
                  decoration: BoxDecoration(
                    color: selected
                        ? colors.accent
                        : colors.surface.withValues(alpha: 0.85),
                    borderRadius: BorderRadius.circular(8),
                  ),
                  child: Icon(
                    switch (discipline) {
                      TrainingDiscipline.athletic => Icons.flash_on_rounded,
                      TrainingDiscipline.lean =>
                        Icons.local_fire_department_rounded,
                      TrainingDiscipline.calisthenics =>
                        Icons.accessibility_new_rounded,
                      TrainingDiscipline.mma => Icons.sports_mma_rounded,
                    },
                    size: 14,
                    color: selected ? colors.onAccent : colors.accent,
                  ),
                ),
              ],
            ),
            Text(
              discipline.tagline,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: textTheme.bodySmall?.copyWith(
                fontSize: 11,
                color: colors.textSecondary,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _MmaTutorialsSection extends ConsumerStatefulWidget {
  const _MmaTutorialsSection();

  @override
  ConsumerState<_MmaTutorialsSection> createState() =>
      _MmaTutorialsSectionState();
}

class _MmaTutorialsSectionState extends ConsumerState<_MmaTutorialsSection> {
  static const List<String> _categories = [
    'All',
    'Punches',
    'Kicks',
    'Elbows & Knees',
    'Footwork & Defense',
    'Grappling',
  ];

  String _selectedCategory = 'All';

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final tutorialsAsync = ref.watch(mmaTutorialsProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const TechnicalCalloutLine(
          index: '06B',
          label: 'MMA Techniques & Tutorials',
          trailing: 'Tap to Learn',
        ),
        const SizedBox(height: 10),
        SingleChildScrollView(
          scrollDirection: Axis.horizontal,
          child: Row(
            children: _categories
                .map((cat) {
                  final selected = _selectedCategory == cat;
                  final label = cat == 'Footwork & Defense' ? 'Defense' : cat;
                  return Padding(
                    padding: const EdgeInsets.only(right: 8),
                    child: ChoiceChip(
                      label: Text(label),
                      selected: selected,
                      onSelected: (_) =>
                          setState(() => _selectedCategory = cat),
                    ),
                  );
                })
                .toList(growable: false),
          ),
        ),
        const SizedBox(height: 12),
        tutorialsAsync.when(
          loading: () => const Center(child: CircularProgressIndicator()),
          error: (e, _) => Text('Unable to load tutorials: $e'),
          data: (tutorials) {
            final filtered = _selectedCategory == 'All'
                ? tutorials
                : tutorials
                      .where((t) => t.category == _selectedCategory)
                      .toList(growable: false);
            if (filtered.isEmpty) {
              return EditorialCard(
                child: Text(
                  'No tutorials in $_selectedCategory yet.',
                  style: textTheme.bodySmall?.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              );
            }
            return Column(
              children: filtered
                  .map((tut) {
                    return Padding(
                      padding: const EdgeInsets.only(bottom: 10),
                      child: EditorialCard(
                        padding: EdgeInsets.zero,
                        child: Material(
                          type: MaterialType.transparency,
                          child: ListTile(
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(18),
                            ),
                            contentPadding: const EdgeInsets.symmetric(
                              horizontal: 16,
                              vertical: 6,
                            ),
                            leading: Container(
                              width: 64,
                              height: 46,
                              clipBehavior: Clip.antiAlias,
                              decoration: BoxDecoration(
                                borderRadius: BorderRadius.circular(10),
                                border: Border.all(
                                  color: colors.accent.withValues(alpha: 0.35),
                                ),
                              ),
                              child: MmaMotionCanvas(
                                tutorialId: tut.id,
                                progress: 0.50,
                                compact: true,
                              ),
                            ),
                            title: Text(
                              tut.title,
                              style: textTheme.titleSmall?.copyWith(
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            subtitle: Text(
                              '${tut.category} · ${tut.difficulty} · ${tut.recommendedDrill}',
                              style: textTheme.bodySmall?.copyWith(
                                color: colors.textSecondary,
                              ),
                            ),
                            trailing: Column(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.play_circle_filled_rounded,
                                  color: colors.accent,
                                ),
                                Text(
                                  'MOTION',
                                  style: textTheme.labelSmall?.copyWith(
                                    fontSize: 9,
                                    fontWeight: FontWeight.w800,
                                    color: colors.accent,
                                  ),
                                ),
                              ],
                            ),
                            onTap: () => showMmaTutorialSheet(context, tut),
                          ),
                        ),
                      ),
                    );
                  })
                  .toList(growable: false),
            );
          },
        ),
      ],
    );
  }
}

class _CustomWorkoutsSection extends ConsumerWidget {
  const _CustomWorkoutsSection({required this.onLaunchPlan});

  final Future<void> Function(GeneratedWorkoutPlan plan) onLaunchPlan;

  Future<void> _openBuilder(
    BuildContext context, {
    CustomWorkoutRoutine? existing,
  }) async {
    await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => CustomWorkoutBuilderScreen(existingRoutine: existing),
      ),
    );
  }

  Future<void> _confirmDelete(
    BuildContext context,
    WidgetRef ref,
    CustomWorkoutRoutine routine,
  ) async {
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        final colors = dialogContext.appColors;
        return AlertDialog(
          title: const Text('Delete Custom Routine?'),
          content: Text(
            'Remove "${routine.title}" from your saved routines? This will not delete past logged workouts.',
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(false),
              child: const Text('Cancel'),
            ),
            FilledButton(
              style: FilledButton.styleFrom(
                backgroundColor: colors.danger,
                foregroundColor: const Color(0xFFFFFFFF),
              ),
              onPressed: () => Navigator.of(dialogContext).pop(true),
              child: const Text('Delete'),
            ),
          ],
        );
      },
    );
    if (confirmed == true) {
      await ref.read(customWorkoutControllerProvider).deleteRoutine(routine.id);
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final routinesAsync = ref.watch(customWorkoutsProvider);
    final config = ref.watch(workoutGeneratorProvider);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('MY CUSTOM ROUTINES', style: textTheme.labelSmall),
                  const SizedBox(height: 2),
                  Text(
                    'Build, edit & launch your own split',
                    style: textTheme.bodySmall?.copyWith(
                      color: colors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            FilledButton.icon(
              key: const Key('create_custom_workout_button'),
              onPressed: () => _openBuilder(context),
              icon: const Icon(Icons.add_rounded, size: 18),
              label: const Text('New Routine'),
            ),
          ],
        ),
        const SizedBox(height: 12),
        routinesAsync.when(
          loading: () => const EditorialCard(
            padding: EdgeInsets.all(14),
            child: LinearProgressIndicator(),
          ),
          error: (e, _) =>
              EditorialCard(child: Text('Unable to load custom routines: $e')),
          data: (routines) {
            if (routines.isEmpty) {
              return EditorialCard(
                key: const Key('custom_workouts_empty_card'),
                padding: const EdgeInsets.all(14),
                child: Row(
                  children: [
                    Icon(Icons.tune_rounded, size: 18, color: colors.accent),
                    const SizedBox(width: 10),
                    Expanded(
                      child: Text(
                        'No saved custom routines yet. Tap "New Routine" to pick exercises, sets, reps, or round timers.',
                        style: textTheme.bodySmall?.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ),
                  ],
                ),
              );
            }

            return Column(
              children: [
                for (var i = 0; i < routines.length; i++) ...[
                  if (i > 0) const SizedBox(height: 10),
                  EditorialCard(
                    key: Key('custom_routine_card_${routines[i].id}'),
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Expanded(
                              child: Wrap(
                                spacing: 6,
                                runSpacing: 6,
                                children: [
                                  SignalTag(
                                    label: routines[i].discipline.label,
                                  ),
                                  SignalTag(
                                    label:
                                        '${routines[i].slots.length} ${routines[i].slots.length == 1 ? 'Exercise' : 'Exercises'} · ${routines[i].totalSets} Sets',
                                    muted: true,
                                  ),
                                ],
                              ),
                            ),
                            IconButton(
                              key: Key('edit_custom_routine_${routines[i].id}'),
                              tooltip: 'Edit Routine',
                              visualDensity: VisualDensity.compact,
                              onPressed: () =>
                                  _openBuilder(context, existing: routines[i]),
                              icon: Icon(
                                Icons.edit_outlined,
                                size: 18,
                                color: colors.textSecondary,
                              ),
                            ),
                            IconButton(
                              key: Key(
                                'delete_custom_routine_${routines[i].id}',
                              ),
                              tooltip: 'Delete Routine',
                              visualDensity: VisualDensity.compact,
                              onPressed: () =>
                                  _confirmDelete(context, ref, routines[i]),
                              icon: Icon(
                                Icons.delete_outline_rounded,
                                size: 18,
                                color: colors.danger,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Text(routines[i].title, style: textTheme.titleMedium),
                        if (routines[i].slots.isNotEmpty) ...[
                          const SizedBox(height: 4),
                          Text(
                            routines[i].slots
                                .map((s) => s.exercise.name)
                                .join(' · '),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodySmall?.copyWith(
                              color: colors.textSecondary,
                            ),
                          ),
                        ],
                        const SizedBox(height: 12),
                        SizedBox(
                          width: double.infinity,
                          child: OutlinedButton.icon(
                            key: Key('launch_custom_routine_${routines[i].id}'),
                            onPressed: routines[i].slots.isEmpty
                                ? null
                                : () {
                                    final plan = routines[i].toWorkoutPlan(
                                      readiness: config.readiness,
                                      availableEquipment:
                                          config.selectedEquipment,
                                      activeInjuries: config.injuryFlags,
                                    );
                                    onLaunchPlan(plan);
                                  },
                            icon: Icon(
                              Icons.play_arrow_rounded,
                              size: 18,
                              color: colors.accent,
                            ),
                            label: Text(
                              'Launch Routine (~${routines[i].estimatedMinutes}m)',
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ],
            );
          },
        ),
      ],
    );
  }
}
