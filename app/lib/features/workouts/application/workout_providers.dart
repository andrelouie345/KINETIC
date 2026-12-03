import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../../profile/application/user_profile_provider.dart';
import '../domain/workout_generator.dart';
import '../domain/workout_models.dart';

/// Offline-first wger-aligned exercise catalog loaded from Drift.
final exerciseCatalogProvider = FutureProvider<List<ExerciseItem>>((ref) async {
  final db = ref.watch(appDatabaseProvider);
  final rows = await db.getAllExercises();
  return rows.map(ExerciseItem.fromRow).toList();
});

/// Recent completed workouts persisted offline in Drift.
final recentWorkoutsProvider = FutureProvider<List<LocalWorkout>>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return db.getRecentCompletedWorkouts(limit: 8);
});

/// Full completed workout history powering the History & Calendar View.
final completedWorkoutHistoryProvider = FutureProvider<List<LocalWorkout>>((
  ref,
) {
  final db = ref.watch(appDatabaseProvider);
  return db.getAllCompletedWorkouts();
});

/// Historical previous best benchmarks keyed by exerciseId for progressive overload.
final exercisePreviousBestsProvider =
    FutureProvider<Map<String, ExercisePreviousBest>>((ref) async {
      final db = ref.watch(appDatabaseProvider);
      final allSets = await db.getAllWorkoutSets();
      final byExercise = <String, List<LocalWorkoutSet>>{};
      for (final s in allSets) {
        byExercise.putIfAbsent(s.exerciseId, () => []).add(s);
      }
      return {
        for (final entry in byExercise.entries)
          entry.key: WorkoutEngine.summarizePreviousBest(entry.value),
      };
    });

@immutable
class WorkoutGeneratorState {
  const WorkoutGeneratorState({
    required this.discipline,
    required this.selectedEquipment,
    required this.timeLimitMinutes,
    required this.injuryFlags,
    required this.readiness,
    this.includeAdvanced = false,
    this.bodyweightOnly = false,
    this.selectedMuscleGroups = const {},
    this.dayIndex = 0,
  });

  final TrainingDiscipline discipline;
  final Set<String> selectedEquipment;
  final int timeLimitMinutes;
  final Set<InjuryFlag> injuryFlags;
  final ReadinessCheck readiness;
  final bool includeAdvanced;
  final bool bodyweightOnly;
  final Set<MuscleGroupFilter> selectedMuscleGroups;
  final int dayIndex;

  WorkoutGeneratorState copyWith({
    TrainingDiscipline? discipline,
    Set<String>? selectedEquipment,
    int? timeLimitMinutes,
    Set<InjuryFlag>? injuryFlags,
    ReadinessCheck? readiness,
    bool? includeAdvanced,
    bool? bodyweightOnly,
    Set<MuscleGroupFilter>? selectedMuscleGroups,
    int? dayIndex,
  }) {
    return WorkoutGeneratorState(
      discipline: discipline ?? this.discipline,
      selectedEquipment: selectedEquipment ?? this.selectedEquipment,
      timeLimitMinutes: timeLimitMinutes ?? this.timeLimitMinutes,
      injuryFlags: injuryFlags ?? this.injuryFlags,
      readiness: readiness ?? this.readiness,
      includeAdvanced: includeAdvanced ?? this.includeAdvanced,
      bodyweightOnly: bodyweightOnly ?? this.bodyweightOnly,
      selectedMuscleGroups: selectedMuscleGroups ?? this.selectedMuscleGroups,
      dayIndex: dayIndex ?? this.dayIndex,
    );
  }
}

class WorkoutGeneratorNotifier extends Notifier<WorkoutGeneratorState> {
  @override
  WorkoutGeneratorState build() {
    // Seed defaults directly from the athlete's saved onboarding & settings profile
    // so the very first generated workout is tailored immediately.
    final profile = ref.watch(userProfileProvider);
    return WorkoutGeneratorState(
      discipline: profile.primaryDiscipline,
      selectedEquipment: Set<String>.from(profile.defaultEquipment),
      timeLimitMinutes: 45,
      injuryFlags: Set<InjuryFlag>.from(profile.defaultInjuryFlags),
      readiness: const ReadinessCheck(sleepQuality: 4, muscleSoreness: 2),
    );
  }

  void selectDiscipline(TrainingDiscipline discipline) {
    state = state.copyWith(discipline: discipline);
  }

  void setIncludeAdvanced(bool enabled) {
    state = state.copyWith(includeAdvanced: enabled);
  }

  void toggleBodyweightOnly() {
    state = state.copyWith(bodyweightOnly: !state.bodyweightOnly);
  }

  void toggleMuscleGroup(MuscleGroupFilter group) {
    final next = Set<MuscleGroupFilter>.from(state.selectedMuscleGroups);
    if (group == MuscleGroupFilter.fullBody) {
      next.clear();
    } else {
      next.remove(MuscleGroupFilter.fullBody);
      if (next.contains(group)) {
        next.remove(group);
      } else {
        next.add(group);
      }
    }
    state = state.copyWith(selectedMuscleGroups: next);
  }

  void toggleEquipment(String label) {
    final next = Set<String>.from(state.selectedEquipment);
    if (next.contains(label)) {
      if (label == 'Bodyweight' && next.length == 1) return;
      next.remove(label);
    } else {
      next.add(label);
    }
    if (next.isEmpty) {
      next.add('Bodyweight');
    }
    state = state.copyWith(selectedEquipment: next);
  }

  void selectTimeLimit(int minutes) {
    state = state.copyWith(timeLimitMinutes: minutes);
  }

  void toggleInjury(InjuryFlag flag) {
    final next = Set<InjuryFlag>.from(state.injuryFlags);
    if (next.contains(flag)) {
      next.remove(flag);
    } else {
      next.add(flag);
    }
    state = state.copyWith(injuryFlags: next);
  }

  void clearInjuries() {
    state = state.copyWith(injuryFlags: const {});
  }

  void setSleepQuality(int value) {
    final updated = state.readiness.copyWith(sleepQuality: value.clamp(1, 5));
    state = state.copyWith(
      readiness: updated.isFatigued
          ? updated
          : updated.copyWith(recoveryModeAccepted: false),
    );
  }

  void setMuscleSoreness(int value) {
    final updated = state.readiness.copyWith(muscleSoreness: value.clamp(1, 5));
    state = state.copyWith(
      readiness: updated.isFatigued
          ? updated
          : updated.copyWith(recoveryModeAccepted: false),
    );
  }

  void setRecoveryMode(bool enabled) {
    state = state.copyWith(
      readiness: state.readiness.copyWith(recoveryModeAccepted: enabled),
    );
  }

  void selectDayIndex(int index) {
    state = state.copyWith(dayIndex: index.clamp(0, 3));
  }

  void advanceDay() {
    state = state.copyWith(dayIndex: (state.dayIndex + 1) % 4);
  }
}

final workoutGeneratorProvider =
    NotifierProvider<WorkoutGeneratorNotifier, WorkoutGeneratorState>(
      WorkoutGeneratorNotifier.new,
    );

/// Live generated workout plan recomputed whenever generator inputs, user
/// training preferences, previous performance benchmarks, or the exercise catalog change.
final generatedWorkoutPlanProvider = Provider<AsyncValue<GeneratedWorkoutPlan>>(
  (ref) {
    final config = ref.watch(workoutGeneratorProvider);
    final defaultRest = ref.watch(
      userProfileProvider.select((p) => p.defaultRestSeconds),
    );
    final catalogAsync = ref.watch(exerciseCatalogProvider);
    final prevBests =
        ref.watch(exercisePreviousBestsProvider).asData?.value ?? const {};

    return catalogAsync.whenData(
      (catalog) => WorkoutEngine.generate(
        catalog: catalog,
        discipline: config.discipline,
        availableEquipment: config.selectedEquipment,
        timeLimitMinutes: config.timeLimitMinutes,
        injuryFlags: config.injuryFlags,
        readiness: config.readiness,
        includeAdvanced: config.includeAdvanced,
        bodyweightOnly: config.bodyweightOnly,
        selectedMuscleGroups: config.selectedMuscleGroups,
        defaultRestSecondsOverride: defaultRest != 90 ? defaultRest : null,
        dayIndex: config.dayIndex,
        previousBests: prevBests,
      ),
    );
  },
);

final mmaTutorialsProvider = FutureProvider<List<CachedMmaTutorial>>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return db.getAllMmaTutorials();
});
