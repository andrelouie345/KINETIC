import 'package:drift/drift.dart' as drift;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../../../core/utils/id_generator.dart';
import '../../../core/utils/unit_converter.dart';
import '../../auth/auth_repository.dart';
import '../../nutrition/application/nutrition_providers.dart';
import '../../profile/application/user_profile_provider.dart';
import '../../retention/application/forgiving_streak_provider.dart';
import '../../sharing/domain/muscle_load_calculator.dart';
import '../../skills/application/skill_tree_providers.dart';
import '../../skills/domain/skill_progression_engine.dart';
import '../../skills/domain/skill_tree_models.dart';
import '../domain/workout_generator.dart';
import '../domain/workout_models.dart';
import 'workout_providers.dart';
import 'workout_timers_controller.dart';

@immutable
class WorkoutCompletionSummary {
  const WorkoutCompletionSummary({
    required this.workoutId,
    required this.title,
    required this.discipline,
    required this.durationSeconds,
    required this.completedSets,
    required this.totalVolumeKg,
    required this.prCount,
    required this.prHighlights,
    required this.heatmap,
    this.unlockedSkills = const [],
  });

  final String workoutId;
  final String title;
  final String discipline;
  final int durationSeconds;
  final int completedSets;
  final double totalVolumeKg;
  final int prCount;
  final List<String> prHighlights;
  final MuscleHeatmapResult heatmap;
  final List<SkillUnlockEvent> unlockedSkills;
}

@immutable
class ActiveWorkoutState {
  const ActiveWorkoutState({
    required this.workoutId,
    required this.userId,
    required this.title,
    required this.discipline,
    required this.startedAt,
    required this.recoveryMode,
    required this.readiness,
    required this.selectedEquipment,
    required this.activeInjuries,
    required this.blocks,
    required this.showRoundTimer,
    this.programId,
    this.difficultyTier,
    this.swapCursorBySlot = const {},
    this.unlockedSkills = const [],
  });

  final String workoutId;
  final String userId;
  final String title;
  final TrainingDiscipline discipline;
  final DateTime startedAt;
  final bool recoveryMode;
  final ReadinessCheck readiness;
  final Set<String> selectedEquipment;
  final Set<InjuryFlag> activeInjuries;
  final List<ActiveExerciseBlock> blocks;
  final bool showRoundTimer;
  final String? programId;
  final String? difficultyTier;
  final Map<int, int> swapCursorBySlot;
  final List<SkillUnlockEvent> unlockedSkills;

  int get completedSetsCount => blocks.fold<int>(
    0,
    (sum, b) => sum + b.sets.where((s) => s.isCompleted).length,
  );

  int get totalSetsCount =>
      blocks.fold<int>(0, (sum, b) => sum + b.sets.length);

  int get prCount => blocks.fold<int>(
    0,
    (sum, b) => sum + b.sets.where((s) => s.isCompleted && s.isPr).length,
  );

  double get totalVolumeKg => blocks.fold<double>(
    0,
    (sum, b) =>
        sum +
        b.sets
            .where((s) => s.isCompleted)
            .fold<double>(0, (sSum, s) => sSum + (s.weightKg * s.reps)),
  );

  ActiveWorkoutState copyWith({
    List<ActiveExerciseBlock>? blocks,
    bool? showRoundTimer,
    Map<int, int>? swapCursorBySlot,
    List<SkillUnlockEvent>? unlockedSkills,
  }) {
    return ActiveWorkoutState(
      workoutId: workoutId,
      userId: userId,
      title: title,
      discipline: discipline,
      startedAt: startedAt,
      recoveryMode: recoveryMode,
      readiness: readiness,
      selectedEquipment: selectedEquipment,
      activeInjuries: activeInjuries,
      blocks: blocks ?? this.blocks,
      showRoundTimer: showRoundTimer ?? this.showRoundTimer,
      programId: programId,
      difficultyTier: difficultyTier,
      swapCursorBySlot: swapCursorBySlot ?? this.swapCursorBySlot,
      unlockedSkills: unlockedSkills ?? this.unlockedSkills,
    );
  }
}

/// Offline-first Active Workout Player controller backed directly by Drift.
class ActiveWorkoutNotifier extends Notifier<ActiveWorkoutState?> {
  @override
  ActiveWorkoutState? build() => null;

  Future<void> startSession(GeneratedWorkoutPlan plan) async {
    final db = ref.read(appDatabaseProvider);
    final catalog = await ref.read(exerciseCatalogProvider.future);
    final auth = ref.read(authRepositoryProvider).currentSnapshot;
    final userId = auth.user?.id ?? 'local-athlete';
    final workoutId = IdGenerator.uuidV4();
    final now = DateTime.now().toUtc();

    // Persist workout shell offline immediately in Drift.
    await db.upsertWorkout(
      LocalWorkoutsCompanion.insert(
        id: workoutId,
        userId: userId,
        programId: drift.Value(plan.programId),
        title: plan.title,
        discipline: drift.Value(plan.discipline.label),
        difficultyTier: drift.Value(plan.difficultyTier),
        readinessSleep: drift.Value(plan.readiness.sleepQuality),
        readinessSoreness: drift.Value(plan.readiness.muscleSoreness),
        recoveryMode: drift.Value(plan.recoveryMode),
        startedAt: drift.Value(now),
        updatedAt: drift.Value(now),
      ),
    );

    final activeIds = plan.exercises.map((e) => e.exercise.id).toSet();
    final blocks = <ActiveExerciseBlock>[];

    for (final planned in plan.exercises) {
      final historical = await db.getHistoricalSetsForExercise(
        planned.exercise.id,
        excludeWorkoutId: workoutId,
      );
      final previousBest = WorkoutEngine.summarizePreviousBest(historical);
      final suggestedWeight = _defaultSuggestedWeight(
        planned.exercise,
        previousBest,
        recoveryMode: plan.recoveryMode,
      );

      final isTimed =
          planned.exercise.trackingType == ExerciseTrackingType.timedRounds;
      final defaultDuration =
          planned.roundSeconds ?? planned.exercise.defaultRoundSeconds;
      final sets = List<ActiveSetLog>.generate(planned.targetSets, (index) {
        return ActiveSetLog(
          id: IdGenerator.uuidV4(),
          setNumber: index + 1,
          targetReps: isTimed ? defaultDuration : planned.targetReps,
          weightKg: suggestedWeight,
          reps: isTimed ? defaultDuration : planned.targetReps,
          durationSeconds: defaultDuration,
          isCompleted: false,
        );
      });

      final swaps = WorkoutEngine.findSameMuscleSwaps(
        current: planned.exercise,
        catalog: catalog,
        excludeExerciseIds: activeIds,
        availableEquipment: plan.selectedEquipment,
        activeInjuries: plan.activeInjuries,
      );

      blocks.add(
        ActiveExerciseBlock(
          exercise: planned.exercise,
          restSeconds: planned.restSeconds,
          previousBest: previousBest,
          sets: sets,
          swapAlternativesCount: swaps.length,
          loadGuidance: planned.loadGuidance,
          showWeightColumn:
              planned.exercise.trackingType ==
              ExerciseTrackingType.weightedReps,
        ),
      );
    }

    final timers = ref.read(workoutTimersProvider.notifier);
    timers.stopAll();
    if (plan.discipline == TrainingDiscipline.mma) {
      timers.configureRoundMinutes(5);
      timers.configureTotalRounds(3);
    } else {
      timers.configureRoundMinutes(3);
      timers.configureTotalRounds(3);
    }

    state = ActiveWorkoutState(
      workoutId: workoutId,
      userId: userId,
      title: plan.title,
      discipline: plan.discipline,
      startedAt: now,
      recoveryMode: plan.recoveryMode,
      readiness: plan.readiness,
      selectedEquipment: plan.selectedEquipment,
      activeInjuries: plan.activeInjuries,
      blocks: blocks,
      showRoundTimer: plan.enableRoundTimerByDefault,
      programId: plan.programId,
      difficultyTier: plan.difficultyTier,
    );

    ref.invalidate(localCacheSummaryProvider);
    ref.invalidate(todayWorkoutsProvider);
  }

  void toggleRoundTimerVisibility() {
    final current = state;
    if (current == null) return;
    state = current.copyWith(showRoundTimer: !current.showRoundTimer);
  }

  /// Updates weight, reps, or round duration for a set.
  ///
  /// **Auto-Cascade Sets:** When editing Set 1 (`setIndex == 0`), all unlogged
  /// sets below it in the same exercise block automatically inherit the new
  /// value so the athlete only has to tap the checkmark (✓) to log.
  void updateSetInput({
    required int exerciseIndex,
    required int setIndex,
    double? weightKg,
    int? reps,
    int? durationSeconds,
  }) {
    final current = state;
    if (current == null) return;
    if (exerciseIndex < 0 || exerciseIndex >= current.blocks.length) return;

    final block = current.blocks[exerciseIndex];
    if (setIndex < 0 || setIndex >= block.sets.length) return;

    final clampedWeight = weightKg != null
        ? (weightKg < 0 ? 0.0 : (weightKg * 100).round() / 100)
        : null;
    final clampedDuration = durationSeconds?.clamp(30, 600);
    final isTimed =
        block.exercise.trackingType == ExerciseTrackingType.timedRounds;
    final clampedReps = clampedDuration != null && isTimed
        ? clampedDuration
        : reps?.clamp(0, 999);

    final updatedSets = List<ActiveSetLog>.from(block.sets);
    updatedSets[setIndex] = updatedSets[setIndex].copyWith(
      weightKg: clampedWeight,
      reps: clampedReps,
      durationSeconds: clampedDuration,
    );

    // Auto-cascade Set 1 changes to all unlogged sets below it.
    if (setIndex == 0) {
      for (var i = 1; i < updatedSets.length; i++) {
        if (!updatedSets[i].isCompleted) {
          updatedSets[i] = updatedSets[i].copyWith(
            weightKg: clampedWeight,
            reps: clampedReps,
            durationSeconds: clampedDuration,
          );
        }
      }
    }

    final updatedBlocks = List<ActiveExerciseBlock>.from(current.blocks);
    updatedBlocks[exerciseIndex] = block.copyWith(sets: updatedSets);
    state = current.copyWith(blocks: updatedBlocks);
  }

  /// Quick-tap weight stepper (±2.5 kg or ±5 lb in canonical kg) with Set 1 auto-cascade.
  void adjustSetWeight({
    required int exerciseIndex,
    required int setIndex,
    required double deltaKg,
  }) {
    final current = state;
    if (current == null) return;
    if (exerciseIndex < 0 || exerciseIndex >= current.blocks.length) return;
    final block = current.blocks[exerciseIndex];
    if (setIndex < 0 || setIndex >= block.sets.length) return;
    final target = block.sets[setIndex];
    if (target.isCompleted) return;

    updateSetInput(
      exerciseIndex: exerciseIndex,
      setIndex: setIndex,
      weightKg: target.weightKg + deltaKg,
    );
  }

  /// Quick-tap rep stepper (±1 rep) with Set 1 auto-cascade.
  void adjustSetReps({
    required int exerciseIndex,
    required int setIndex,
    required int deltaReps,
  }) {
    final current = state;
    if (current == null) return;
    if (exerciseIndex < 0 || exerciseIndex >= current.blocks.length) return;
    final block = current.blocks[exerciseIndex];
    if (setIndex < 0 || setIndex >= block.sets.length) return;
    final target = block.sets[setIndex];
    if (target.isCompleted) return;

    updateSetInput(
      exerciseIndex: exerciseIndex,
      setIndex: setIndex,
      reps: (target.reps + deltaReps).clamp(1, 200),
    );
  }

  /// Quick-tap round duration stepper (±30s) for `timed_rounds` with Round 1 auto-cascade.
  void adjustRoundDuration({
    required int exerciseIndex,
    required int setIndex,
    required int deltaSeconds,
  }) {
    final current = state;
    if (current == null) return;
    if (exerciseIndex < 0 || exerciseIndex >= current.blocks.length) return;
    final block = current.blocks[exerciseIndex];
    if (setIndex < 0 || setIndex >= block.sets.length) return;
    final target = block.sets[setIndex];
    if (target.isCompleted) return;

    updateSetInput(
      exerciseIndex: exerciseIndex,
      setIndex: setIndex,
      durationSeconds: (target.durationSeconds + deltaSeconds).clamp(30, 600),
    );
  }

  /// Reveals or hides the optional added-weight column on `bodyweight_reps` exercises.
  void toggleWeightColumn(int exerciseIndex) {
    final current = state;
    if (current == null) return;
    if (exerciseIndex < 0 || exerciseIndex >= current.blocks.length) return;

    final block = current.blocks[exerciseIndex];
    final updatedBlocks = List<ActiveExerciseBlock>.from(current.blocks);
    updatedBlocks[exerciseIndex] = block.copyWith(
      showWeightColumn: !block.showWeightColumn,
    );
    state = current.copyWith(blocks: updatedBlocks);
  }

  /// Wires a `timed_rounds` row's 1-tap "Start Round" button directly into the
  /// MMA Round Timer panel and starts the fight clock immediately.
  void launchTimedRound({required int exerciseIndex, required int setIndex}) {
    final current = state;
    if (current == null) return;
    if (exerciseIndex < 0 || exerciseIndex >= current.blocks.length) return;

    final block = current.blocks[exerciseIndex];
    if (setIndex < 0 || setIndex >= block.sets.length) return;
    final roundLog = block.sets[setIndex];

    if (!current.showRoundTimer) {
      state = current.copyWith(showRoundTimer: true);
    }

    ref
        .read(workoutTimersProvider.notifier)
        .startCustomRound(
          durationSeconds: roundLog.durationSeconds,
          totalRounds: block.sets.length,
          roundNumber: roundLog.setNumber,
          restSeconds: block.restSeconds,
          drillName: block.exercise.name,
        );
  }

  /// 1-tap "Complete All Sets" to log every remaining unlogged set in a block
  /// during high-pace sessions without repetitive tapping.
  Future<void> completeAllSets(int exerciseIndex) async {
    final current = state;
    if (current == null) return;
    if (exerciseIndex < 0 || exerciseIndex >= current.blocks.length) return;

    final db = ref.read(appDatabaseProvider);
    final block = current.blocks[exerciseIndex];
    final isTimed =
        block.exercise.trackingType == ExerciseTrackingType.timedRounds;
    final updatedSets = List<ActiveSetLog>.from(block.sets);
    final unlocked = <SkillUnlockEvent>[];
    var loggedAny = false;

    for (var s = 0; s < updatedSets.length; s++) {
      final targetSet = updatedSets[s];
      if (targetSet.isCompleted) continue;

      final effectiveReps = isTimed
          ? targetSet.durationSeconds
          : targetSet.reps;
      final effectiveWeight = isTimed ? 0.0 : targetSet.weightKg;
      final benchmark = _sessionBenchmark(
        historical: block.previousBest,
        sets: updatedSets,
        excludeIndex: s,
      );
      final evaluation = WorkoutEngine.evaluateSetPr(
        weightKg: effectiveWeight,
        reps: effectiveReps,
        benchmark: benchmark,
      );

      final completedSet = targetSet.copyWith(
        weightKg: effectiveWeight,
        reps: effectiveReps,
        isCompleted: true,
        e1rmKg: evaluation.e1rmKg,
        isPr: evaluation.isPr,
        prType: evaluation.prType,
        clearPrType: !evaluation.isPr,
      );
      updatedSets[s] = completedSet;
      loggedAny = true;

      final now = DateTime.now().toUtc();
      await db.upsertWorkoutSet(
        LocalWorkoutSetsCompanion.insert(
          id: completedSet.id,
          workoutId: current.workoutId,
          userId: current.userId,
          exerciseId: block.exercise.id,
          setNumber: completedSet.setNumber,
          reps: completedSet.reps,
          weightKg: drift.Value(completedSet.weightKg),
          restSeconds: drift.Value(block.restSeconds),
          e1rmKg: drift.Value(completedSet.e1rmKg),
          isPr: drift.Value(completedSet.isPr),
          prType: drift.Value(completedSet.prType),
          completedAt: drift.Value(now),
          updatedAt: drift.Value(now),
        ),
      );

      final skillEvents = await SkillProgressionEngine.evaluateCompletedSet(
        db: db,
        userId: current.userId,
        exerciseId: block.exercise.id,
        exerciseName: block.exercise.name,
        achievedValue: completedSet.reps,
        workoutId: current.workoutId,
      );
      unlocked.addAll(skillEvents);
    }

    if (!loggedAny) return;

    ref.read(workoutTimersProvider.notifier).startRest(block.restSeconds);

    final updatedBlocks = List<ActiveExerciseBlock>.from(current.blocks);
    updatedBlocks[exerciseIndex] = block.copyWith(sets: updatedSets);
    final nextState = current.copyWith(
      blocks: updatedBlocks,
      unlockedSkills: [...current.unlockedSkills, ...unlocked],
    );
    state = nextState;

    await db.upsertWorkout(
      LocalWorkoutsCompanion(
        id: drift.Value(nextState.workoutId),
        userId: drift.Value(nextState.userId),
        title: drift.Value(nextState.title),
        discipline: drift.Value(nextState.discipline.label),
        totalVolumeKg: drift.Value(nextState.totalVolumeKg),
        updatedAt: drift.Value(DateTime.now().toUtc()),
      ),
    );
    ref.invalidate(localCacheSummaryProvider);
    ref.invalidate(todayWorkoutsProvider);
    if (unlocked.isNotEmpty) {
      ref.invalidate(allSkillBranchesProvider);
    }
  }

  Future<void> toggleSetComplete({
    required int exerciseIndex,
    required int setIndex,
  }) async {
    final current = state;
    if (current == null) return;
    if (exerciseIndex < 0 || exerciseIndex >= current.blocks.length) return;

    final db = ref.read(appDatabaseProvider);
    final block = current.blocks[exerciseIndex];
    if (setIndex < 0 || setIndex >= block.sets.length) return;

    final targetSet = block.sets[setIndex];
    final nextCompleted = !targetSet.isCompleted;
    final updatedSets = List<ActiveSetLog>.from(block.sets);

    if (nextCompleted) {
      final isTimed =
          block.exercise.trackingType == ExerciseTrackingType.timedRounds;
      final effectiveReps = isTimed
          ? targetSet.durationSeconds
          : targetSet.reps;
      final effectiveWeight = isTimed ? 0.0 : targetSet.weightKg;

      // Compute progressive overload benchmark combining historical PRs and
      // any earlier completed sets of this exercise in the current session.
      final benchmark = _sessionBenchmark(
        historical: block.previousBest,
        sets: updatedSets,
        excludeIndex: setIndex,
      );
      final evaluation = WorkoutEngine.evaluateSetPr(
        weightKg: effectiveWeight,
        reps: effectiveReps,
        benchmark: benchmark,
      );

      final completedSet = targetSet.copyWith(
        weightKg: effectiveWeight,
        reps: effectiveReps,
        isCompleted: true,
        e1rmKg: evaluation.e1rmKg,
        isPr: evaluation.isPr,
        prType: evaluation.prType,
        clearPrType: !evaluation.isPr,
      );
      updatedSets[setIndex] = completedSet;

      final now = DateTime.now().toUtc();
      await db.upsertWorkoutSet(
        LocalWorkoutSetsCompanion.insert(
          id: completedSet.id,
          workoutId: current.workoutId,
          userId: current.userId,
          exerciseId: block.exercise.id,
          setNumber: completedSet.setNumber,
          reps: completedSet.reps,
          weightKg: drift.Value(completedSet.weightKg),
          restSeconds: drift.Value(block.restSeconds),
          e1rmKg: drift.Value(completedSet.e1rmKg),
          isPr: drift.Value(completedSet.isPr),
          prType: drift.Value(completedSet.prType),
          completedAt: drift.Value(now),
          updatedAt: drift.Value(now),
        ),
      );

      // Auto-start discipline/exercise rest countdown immediately on check-off.
      ref.read(workoutTimersProvider.notifier).startRest(block.restSeconds);

      // Phase 5: Auto-evaluate Calisthenics & MMA skill tree progression nodes.
      final newSkillEvents = await SkillProgressionEngine.evaluateCompletedSet(
        db: db,
        userId: current.userId,
        exerciseId: block.exercise.id,
        exerciseName: block.exercise.name,
        achievedValue: completedSet.reps,
        workoutId: current.workoutId,
      );

      final updatedBlocks = List<ActiveExerciseBlock>.from(current.blocks);
      updatedBlocks[exerciseIndex] = block.copyWith(sets: updatedSets);
      final nextState = current.copyWith(
        blocks: updatedBlocks,
        unlockedSkills: [...current.unlockedSkills, ...newSkillEvents],
      );
      state = nextState;

      await db.upsertWorkout(
        LocalWorkoutsCompanion(
          id: drift.Value(nextState.workoutId),
          userId: drift.Value(nextState.userId),
          title: drift.Value(nextState.title),
          discipline: drift.Value(nextState.discipline.label),
          totalVolumeKg: drift.Value(nextState.totalVolumeKg),
          updatedAt: drift.Value(DateTime.now().toUtc()),
        ),
      );
      ref.invalidate(localCacheSummaryProvider);
      ref.invalidate(todayWorkoutsProvider);
      if (newSkillEvents.isNotEmpty) {
        ref.invalidate(allSkillBranchesProvider);
      }
      return;
    } else {
      updatedSets[setIndex] = targetSet.copyWith(
        isCompleted: false,
        e1rmKg: 0,
        isPr: false,
        clearPrType: true,
      );
      await db.deleteWorkoutSet(targetSet.id);
    }

    final updatedBlocks = List<ActiveExerciseBlock>.from(current.blocks);
    updatedBlocks[exerciseIndex] = block.copyWith(sets: updatedSets);
    final nextState = current.copyWith(blocks: updatedBlocks);
    state = nextState;

    await db.upsertWorkout(
      LocalWorkoutsCompanion(
        id: drift.Value(nextState.workoutId),
        userId: drift.Value(nextState.userId),
        title: drift.Value(nextState.title),
        discipline: drift.Value(nextState.discipline.label),
        totalVolumeKg: drift.Value(nextState.totalVolumeKg),
        updatedAt: drift.Value(DateTime.now().toUtc()),
      ),
    );
    ref.invalidate(localCacheSummaryProvider);
    ref.invalidate(todayWorkoutsProvider);
  }

  void addSet(int exerciseIndex) {
    final current = state;
    if (current == null) return;
    if (exerciseIndex < 0 || exerciseIndex >= current.blocks.length) return;

    final block = current.blocks[exerciseIndex];
    final lastSet = block.sets.isNotEmpty ? block.sets.last : null;
    final defaultDuration =
        lastSet?.durationSeconds ?? block.exercise.defaultRoundSeconds;
    final isTimed =
        block.exercise.trackingType == ExerciseTrackingType.timedRounds;
    final nextSet = ActiveSetLog(
      id: IdGenerator.uuidV4(),
      setNumber: block.sets.length + 1,
      targetReps: isTimed ? defaultDuration : (lastSet?.targetReps ?? 8),
      weightKg: lastSet?.weightKg ?? 0,
      reps: isTimed ? defaultDuration : (lastSet?.reps ?? 8),
      durationSeconds: defaultDuration,
      isCompleted: false,
    );

    final updatedBlocks = List<ActiveExerciseBlock>.from(current.blocks);
    updatedBlocks[exerciseIndex] = block.copyWith(
      sets: [...block.sets, nextSet],
    );
    state = current.copyWith(blocks: updatedBlocks);
  }

  /// 1-tap Swap Exercise targeting the same primary muscle group.
  Future<ExerciseItem?> swapExercise(int exerciseIndex) async {
    final current = state;
    if (current == null) return null;
    if (exerciseIndex < 0 || exerciseIndex >= current.blocks.length) {
      return null;
    }

    final db = ref.read(appDatabaseProvider);
    final catalog = await ref.read(exerciseCatalogProvider.future);
    final currentBlock = current.blocks[exerciseIndex];

    final otherActiveIds = <String>{
      for (var i = 0; i < current.blocks.length; i++)
        if (i != exerciseIndex) current.blocks[i].exercise.id,
    };

    final alternatives = WorkoutEngine.findSameMuscleSwaps(
      current: currentBlock.exercise,
      catalog: catalog,
      excludeExerciseIds: otherActiveIds,
      availableEquipment: current.selectedEquipment,
      activeInjuries: current.activeInjuries,
    );

    if (alternatives.isEmpty) return null;

    final cursor = current.swapCursorBySlot[exerciseIndex] ?? 0;
    final replacement = alternatives[cursor % alternatives.length];

    // Remove any completed sets from the old exercise in this slot.
    for (final set in currentBlock.sets.where((s) => s.isCompleted)) {
      await db.deleteWorkoutSet(set.id);
    }

    final historical = await db.getHistoricalSetsForExercise(
      replacement.id,
      excludeWorkoutId: current.workoutId,
    );
    final previousBest = WorkoutEngine.summarizePreviousBest(historical);
    final suggestedWeight = _defaultSuggestedWeight(
      replacement,
      previousBest,
      recoveryMode: current.recoveryMode,
    );

    final replacementIsTimed =
        replacement.trackingType == ExerciseTrackingType.timedRounds;
    final wasTimed =
        currentBlock.exercise.trackingType == ExerciseTrackingType.timedRounds;
    final freshSets = List<ActiveSetLog>.generate(currentBlock.sets.length, (
      idx,
    ) {
      final template = currentBlock.sets[idx];
      final targetReps = replacementIsTimed
          ? replacement.defaultRoundSeconds
          : (wasTimed ? current.discipline.defaultReps : template.targetReps);
      return ActiveSetLog(
        id: IdGenerator.uuidV4(),
        setNumber: idx + 1,
        targetReps: targetReps,
        weightKg: suggestedWeight,
        reps: targetReps,
        durationSeconds: replacement.defaultRoundSeconds,
        isCompleted: false,
      );
    });

    final updatedBlocks = List<ActiveExerciseBlock>.from(current.blocks);
    updatedBlocks[exerciseIndex] = currentBlock.copyWith(
      exercise: replacement,
      previousBest: previousBest,
      sets: freshSets,
      swapAlternativesCount: alternatives.length,
      showWeightColumn:
          replacement.trackingType == ExerciseTrackingType.weightedReps,
    );

    final nextCursors = Map<int, int>.from(current.swapCursorBySlot);
    nextCursors[exerciseIndex] = cursor + 1;

    state = current.copyWith(
      blocks: updatedBlocks,
      swapCursorBySlot: nextCursors,
    );
    return replacement;
  }

  Future<WorkoutCompletionSummary?> finishSession() async {
    final current = state;
    if (current == null) return null;

    final db = ref.read(appDatabaseProvider);
    final completedAt = DateTime.now().toUtc();
    final durationSeconds = completedAt
        .difference(current.startedAt)
        .inSeconds
        .clamp(1, 86400);

    await db.upsertWorkout(
      LocalWorkoutsCompanion(
        id: drift.Value(current.workoutId),
        userId: drift.Value(current.userId),
        programId: drift.Value(current.programId),
        title: drift.Value(current.title),
        discipline: drift.Value(current.discipline.label),
        difficultyTier: drift.Value(current.difficultyTier),
        readinessSleep: drift.Value(current.readiness.sleepQuality),
        readinessSoreness: drift.Value(current.readiness.muscleSoreness),
        recoveryMode: drift.Value(current.recoveryMode),
        startedAt: drift.Value(current.startedAt),
        completedAt: drift.Value(completedAt),
        durationSeconds: drift.Value(durationSeconds),
        totalVolumeKg: drift.Value(current.totalVolumeKg),
        updatedAt: drift.Value(completedAt),
        syncStatus: const drift.Value('pending'),
      ),
    );

    final unit = ref.read(weightUnitProvider);
    final prHighlights = <String>[];
    final muscleInputs = <MuscleLoadInput>[];
    for (final block in current.blocks) {
      final doneSets = block.sets.where((s) => s.isCompleted).toList();
      if (doneSets.isNotEmpty) {
        muscleInputs.add(
          MuscleLoadInput(
            primaryMuscles: block.exercise.primaryMuscles,
            secondaryMuscles: block.exercise.secondaryMuscles,
            completedSets: doneSets.length,
          ),
        );
      }
      for (final set in doneSets) {
        if (set.isPr) {
          final isTimed =
              block.exercise.trackingType == ExerciseTrackingType.timedRounds;
          final metric = isTimed
              ? '${WorkoutTimersNotifier.formatShortClock(set.durationSeconds)} round'
              : set.weightKg > 0
              ? '${UnitConverter.formatWeight(set.weightKg, unit)} × ${set.reps} '
                    '(e1RM ${UnitConverter.formatE1rm(set.e1rmKg, unit)})'
              : '${set.reps} reps';
          prHighlights.add('${block.exercise.name} · $metric');
        }
      }
    }

    final heatmap = MuscleLoadCalculator.calculate(muscleInputs);

    final summary = WorkoutCompletionSummary(
      workoutId: current.workoutId,
      title: current.title,
      discipline: current.discipline.label,
      durationSeconds: durationSeconds,
      completedSets: current.completedSetsCount,
      totalVolumeKg: current.totalVolumeKg,
      prCount: current.prCount,
      prHighlights: prHighlights,
      heatmap: heatmap,
      unlockedSkills: current.unlockedSkills,
    );

    ref.read(workoutTimersProvider.notifier).stopAll();
    state = null;
    ref.invalidate(localCacheSummaryProvider);
    ref.invalidate(recentWorkoutsProvider);
    ref.invalidate(completedWorkoutHistoryProvider);
    ref.invalidate(todayWorkoutsProvider);
    ref.invalidate(forgivingStreakProvider);
    ref.invalidate(exercisePreviousBestsProvider);
    ref.read(workoutGeneratorProvider.notifier).advanceDay();
    return summary;
  }

  void discardSession() {
    ref.read(workoutTimersProvider.notifier).stopAll();
    state = null;
  }

  static ExercisePreviousBest _sessionBenchmark({
    required ExercisePreviousBest historical,
    required List<ActiveSetLog> sets,
    required int excludeIndex,
  }) {
    var bestWeight = historical.bestWeightKg;
    var bestReps = historical.bestReps;
    var bestE1rm = historical.bestE1rmKg;
    var bestVolume = historical.bestVolumeKg;

    for (var i = 0; i < sets.length; i++) {
      if (i == excludeIndex) continue;
      final s = sets[i];
      if (!s.isCompleted) continue;
      if (s.weightKg > bestWeight) bestWeight = s.weightKg;
      if (s.reps > bestReps) bestReps = s.reps;
      if (s.e1rmKg > bestE1rm) bestE1rm = s.e1rmKg;
      final vol = s.weightKg * s.reps;
      if (vol > bestVolume) bestVolume = vol;
    }

    return ExercisePreviousBest(
      bestWeightKg: bestWeight,
      bestReps: bestReps,
      bestE1rmKg: bestE1rm,
      bestVolumeKg: bestVolume,
      bestSetLabel: historical.bestSetLabel,
    );
  }

  static double _defaultSuggestedWeight(
    ExerciseItem exercise,
    ExercisePreviousBest previousBest, {
    required bool recoveryMode,
  }) {
    if (exercise.trackingType != ExerciseTrackingType.weightedReps ||
        exercise.isBodyweightOnly) {
      return 0;
    }
    if (previousBest.bestWeightKg > 0) {
      if (recoveryMode) {
        return ((previousBest.bestWeightKg * 0.75) / 2.5).round() * 2.5;
      }
      return previousBest.bestWeightKg;
    }
    if (exercise.equipment.contains('Barbell')) return 60;
    if (exercise.equipment.contains('Cable / Band')) return 30;
    if (exercise.equipment.contains('Kettlebell')) return 20;
    if (exercise.equipment.contains('Dumbbells')) return 16;
    if (exercise.equipment.contains('Medicine Ball')) return 8;
    return 0;
  }
}

final activeWorkoutProvider =
    NotifierProvider<ActiveWorkoutNotifier, ActiveWorkoutState?>(
      ActiveWorkoutNotifier.new,
    );
