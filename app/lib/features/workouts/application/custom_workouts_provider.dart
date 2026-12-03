import 'package:drift/drift.dart' as drift;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../../../core/utils/id_generator.dart';
import '../../auth/auth_repository.dart';
import '../domain/workout_models.dart';
import 'workout_providers.dart';

@immutable
class CustomWorkoutSlot {
  const CustomWorkoutSlot({
    required this.id,
    required this.exercise,
    required this.targetSets,
    required this.targetReps,
    required this.roundSeconds,
    required this.restSeconds,
  });

  final String id;
  final ExerciseItem exercise;
  final int targetSets;
  final int targetReps;
  final int roundSeconds;
  final int restSeconds;

  CustomWorkoutSlot copyWith({
    String? id,
    ExerciseItem? exercise,
    int? targetSets,
    int? targetReps,
    int? roundSeconds,
    int? restSeconds,
  }) {
    return CustomWorkoutSlot(
      id: id ?? this.id,
      exercise: exercise ?? this.exercise,
      targetSets: targetSets ?? this.targetSets,
      targetReps: targetReps ?? this.targetReps,
      roundSeconds: roundSeconds ?? this.roundSeconds,
      restSeconds: restSeconds ?? this.restSeconds,
    );
  }
}

@immutable
class CustomWorkoutRoutine {
  const CustomWorkoutRoutine({
    required this.id,
    required this.title,
    required this.discipline,
    required this.updatedAt,
    required this.slots,
    this.notes,
  });

  final String id;
  final String title;
  final TrainingDiscipline discipline;
  final String? notes;
  final DateTime updatedAt;
  final List<CustomWorkoutSlot> slots;

  int get totalSets => slots.fold<int>(0, (sum, s) => sum + s.targetSets);

  int get estimatedMinutes {
    var totalSeconds = 0;
    for (final slot in slots) {
      final workPerSet =
          slot.exercise.trackingType == ExerciseTrackingType.timedRounds
          ? slot.roundSeconds
          : 45;
      totalSeconds += slot.targetSets * (workPerSet + slot.restSeconds);
    }
    return (totalSeconds / 60).ceil().clamp(5, 180);
  }

  /// Converts a user-authored routine into a [GeneratedWorkoutPlan] ready for
  /// immediate launch inside the Active Workout Player.
  GeneratedWorkoutPlan toWorkoutPlan({
    required ReadinessCheck readiness,
    required Set<String> availableEquipment,
    required Set<InjuryFlag> activeInjuries,
  }) {
    final hasTimed = slots.any(
      (s) => s.exercise.trackingType == ExerciseTrackingType.timedRounds,
    );
    return GeneratedWorkoutPlan(
      title: title,
      discipline: discipline,
      estimatedMinutes: estimatedMinutes,
      recoveryMode: false,
      readiness: readiness,
      selectedEquipment: availableEquipment,
      activeInjuries: activeInjuries,
      enableRoundTimerByDefault:
          discipline == TrainingDiscipline.mma || hasTimed,
      exercises: [
        for (final slot in slots)
          PlannedExercise(
            exercise: slot.exercise,
            targetSets: slot.targetSets,
            targetReps: slot.targetReps,
            restSeconds: slot.restSeconds,
            roundSeconds: slot.roundSeconds,
            loadGuidance: 'Custom · ${slot.exercise.trackingType.label}',
          ),
      ],
    );
  }
}

/// Offline-first list of saved custom workouts hydrated with their ordered exercises.
final customWorkoutsProvider = FutureProvider<List<CustomWorkoutRoutine>>((
  ref,
) async {
  final db = ref.watch(appDatabaseProvider);
  final routines = await db.getAllCustomWorkouts();
  final slotRows = await db.getAllCustomWorkoutExercises();
  final catalog = await ref.watch(exerciseCatalogProvider.future);
  final byId = {for (final ex in catalog) ex.id: ex};

  final slotsByWorkout = <String, List<CustomWorkoutSlot>>{};
  for (final row in slotRows) {
    final ex = byId[row.exerciseId];
    if (ex == null) continue;
    slotsByWorkout
        .putIfAbsent(row.customWorkoutId, () => <CustomWorkoutSlot>[])
        .add(
          CustomWorkoutSlot(
            id: row.id,
            exercise: ex,
            targetSets: row.targetSets,
            targetReps: row.targetReps,
            roundSeconds: row.roundSeconds,
            restSeconds: row.restSeconds,
          ),
        );
  }

  return [
    for (final r in routines)
      CustomWorkoutRoutine(
        id: r.id,
        title: r.title,
        discipline: TrainingDiscipline.fromLabel(r.discipline),
        notes: r.notes,
        updatedAt: r.updatedAt,
        slots: slotsByWorkout[r.id] ?? const <CustomWorkoutSlot>[],
      ),
  ];
});

/// Controller handling offline-first Drift CRUD for user-built routines.
class CustomWorkoutController {
  const CustomWorkoutController(this.ref);

  final Ref ref;

  Future<String> saveRoutine({
    String? existingId,
    required String title,
    required TrainingDiscipline discipline,
    required List<CustomWorkoutSlot> slots,
    String? notes,
  }) async {
    final db = ref.read(appDatabaseProvider);
    final auth = ref.read(authRepositoryProvider).currentSnapshot;
    final userId = auth.user?.id ?? 'local-athlete';
    final routineId = existingId ?? IdGenerator.uuidV4();
    final now = DateTime.now().toUtc();

    final itemCompanions = <LocalCustomWorkoutExercisesCompanion>[
      for (var i = 0; i < slots.length; i++)
        LocalCustomWorkoutExercisesCompanion.insert(
          id: IdGenerator.uuidV4(),
          customWorkoutId: routineId,
          userId: userId,
          exerciseId: slots[i].exercise.id,
          sortOrder: drift.Value(i),
          targetSets: drift.Value(slots[i].targetSets.clamp(1, 20)),
          targetReps: drift.Value(slots[i].targetReps.clamp(1, 999)),
          roundSeconds: drift.Value(slots[i].roundSeconds.clamp(30, 600)),
          restSeconds: drift.Value(slots[i].restSeconds.clamp(15, 600)),
          updatedAt: drift.Value(now),
          syncStatus: const drift.Value('pending'),
        ),
    ];

    final trimmedNotes = notes?.trim();
    await db.saveCustomWorkoutRoutine(
      routine: LocalCustomWorkoutsCompanion.insert(
        id: routineId,
        userId: userId,
        title: title.trim(),
        discipline: drift.Value(discipline.label),
        notes: drift.Value(
          (trimmedNotes == null || trimmedNotes.isEmpty) ? null : trimmedNotes,
        ),
        updatedAt: drift.Value(now),
        syncStatus: const drift.Value('pending'),
      ),
      items: itemCompanions,
    );
    ref.invalidate(customWorkoutsProvider);
    ref.invalidate(localCacheSummaryProvider);
    return routineId;
  }

  Future<void> deleteRoutine(String routineId) async {
    await ref.read(appDatabaseProvider).deleteCustomWorkoutRoutine(routineId);
    ref.invalidate(customWorkoutsProvider);
    ref.invalidate(localCacheSummaryProvider);
  }
}

final customWorkoutControllerProvider = Provider<CustomWorkoutController>((
  ref,
) {
  return CustomWorkoutController(ref);
});
