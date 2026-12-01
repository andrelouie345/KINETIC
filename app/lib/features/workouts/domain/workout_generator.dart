import 'dart:math' as math;

import '../../../core/database/app_database.dart';
import 'workout_models.dart';

/// Pure, deterministic workout generation, 1-tap muscle-group swapping, and
/// progressive overload / PR calculation engine.
abstract final class WorkoutEngine {
  /// Generates a goal-based workout tailored to discipline, equipment, time
  /// limit, injury flags, and the 5-second Pre-Workout Readiness Check.
  ///
  /// Defaults strictly to `foundation` staple exercises unless
  /// [includeAdvanced] is `true` (Pro tier).
  static GeneratedWorkoutPlan generate({
    required List<ExerciseItem> catalog,
    required TrainingDiscipline discipline,
    required Set<String> availableEquipment,
    required int timeLimitMinutes,
    required Set<InjuryFlag> injuryFlags,
    required ReadinessCheck readiness,
    bool includeAdvanced = false,
    bool bodyweightOnly = false,
    Set<MuscleGroupFilter> selectedMuscleGroups = const {},
    int? defaultRestSecondsOverride,
  }) {
    final normalizedEquip = {
      'bodyweight',
      ...availableEquipment.map((e) => e.toLowerCase()),
    };
    final injuryLabels = injuryFlags.map((i) => i.label.toLowerCase()).toSet();

    // 0. Default to proven `foundation` staples unless Pro tier is toggled.
    final tierPool = includeAdvanced
        ? catalog
        : catalog.where((ex) => ex.isFoundation).toList();
    final activeCatalog = tierPool.isNotEmpty ? tierPool : catalog;

    bool matchesMuscleGroups(ExerciseItem ex) {
      if (selectedMuscleGroups.isEmpty ||
          selectedMuscleGroups.contains(MuscleGroupFilter.fullBody)) {
        return true;
      }
      final cat = ex.category.toLowerCase();
      final primary = ex.primaryMuscleLabel.toLowerCase();
      for (final group in selectedMuscleGroups) {
        switch (group) {
          case MuscleGroupFilter.fullBody:
            return true;
          case MuscleGroupFilter.chest:
            if (cat == 'chest' || primary == 'chest') return true;
          case MuscleGroupFilter.back:
            if (cat == 'back' ||
                primary == 'back' ||
                primary == 'lower back' ||
                primary == 'traps') {
              return true;
            }
          case MuscleGroupFilter.shoulders:
            if (cat == 'shoulders' ||
                primary == 'shoulders' ||
                primary == 'rear delts') {
              return true;
            }
          case MuscleGroupFilter.arms:
            if (cat == 'arms' ||
                primary == 'biceps' ||
                primary == 'triceps' ||
                primary == 'forearms') {
              return true;
            }
          case MuscleGroupFilter.triceps:
            if (primary == 'triceps') {
              return true;
            }
          case MuscleGroupFilter.legs:
            if (cat == 'legs' ||
                primary == 'quads' ||
                primary == 'hamstrings' ||
                primary == 'glutes' ||
                primary == 'calves' ||
                primary == 'legs') {
              return true;
            }
          case MuscleGroupFilter.core:
            if (cat == 'abs' ||
                primary == 'abs' ||
                primary == 'obliques' ||
                primary == 'core') {
              return true;
            }
        }
      }
      return false;
    }

    // 1. Filter strictly by injury safety, bodyweight-only mode, muscle groups,
    //    and equipment availability.
    final safeAndEquipped = activeCatalog.where((exercise) {
      final hasInjuryConflict = exercise.contraindicatedInjuries.any(
        (flag) => injuryLabels.contains(flag.toLowerCase()),
      );
      if (hasInjuryConflict) return false;
      if (!matchesMuscleGroups(exercise)) return false;

      if (bodyweightOnly) {
        return exercise.isBodyweightOnly;
      }
      if (exercise.isBodyweightOnly) return true;
      return exercise.equipment.every(
        (req) => normalizedEquip.contains(req.toLowerCase()),
      );
    }).toList();

    // Fallback: if strict equipment/muscle intersection is empty, relax
    // equipment ONLY when bodyweightOnly is false, while still strictly
    // enforcing bodyweightOnly and injury safety.
    final pool = safeAndEquipped.isNotEmpty
        ? safeAndEquipped
        : activeCatalog
              .where(
                (ex) =>
                    !ex.contraindicatedInjuries.any(
                      (flag) => injuryLabels.contains(flag.toLowerCase()),
                    ) &&
                    (!bodyweightOnly || ex.isBodyweightOnly) &&
                    matchesMuscleGroups(ex),
              )
              .toList();

    // 2. Score exercises by discipline alignment + category balance.
    final disciplineMatches = pool
        .where(
          (ex) => ex.disciplines.any(
            (d) => d.toLowerCase() == discipline.label.toLowerCase(),
          ),
        )
        .toList();
    final secondaryPool = pool
        .where((ex) => !disciplineMatches.contains(ex))
        .toList();

    // When Pro tier is enabled, prioritize advanced lifts first inside matches.
    if (includeAdvanced) {
      disciplineMatches.sort((a, b) {
        final aAdv = a.isFoundation ? 1 : 0;
        final bAdv = b.isFoundation ? 1 : 0;
        if (aAdv != bAdv) return aAdv.compareTo(bAdv);
        return a.name.compareTo(b.name);
      });
    }

    final orderedCandidates = [...disciplineMatches, ...secondaryPool];

    // 3. Determine target exercise count based on time limit & Recovery Mode.
    final recoveryActive = readiness.recoveryModeAccepted;
    final baseCount = switch (timeLimitMinutes) {
      <= 20 => 3,
      <= 30 => 4,
      <= 45 => 5,
      _ => 6,
    };
    final targetExerciseCount = recoveryActive
        ? math.max(3, baseCount - 1)
        : baseCount;

    // Pick balanced movement categories first (or round-robin across selected
    // muscle groups when combining multiple targets like Arms + Back).
    final selected = <ExerciseItem>[];
    final activeGroups = selectedMuscleGroups
        .where((g) => g != MuscleGroupFilter.fullBody)
        .toList();

    if (activeGroups.length > 1) {
      // Round-robin across each selected muscle group for balanced combination.
      var madeProgress = true;
      while (selected.length < targetExerciseCount && madeProgress) {
        madeProgress = false;
        for (final group in activeGroups) {
          if (selected.length >= targetExerciseCount) break;
          final match = orderedCandidates.cast<ExerciseItem?>().firstWhere(
                (ex) =>
                    ex != null &&
                    !selected.any((s) => s.id == ex.id) &&
                    (ex.category.toLowerCase() == group.label.toLowerCase() ||
                        ex.primaryMuscles.any(
                          (m) => m.toLowerCase() == group.label.toLowerCase(),
                        ) ||
                        (group == MuscleGroupFilter.arms &&
                            ex.category.toLowerCase() == 'arms') ||
                        (group == MuscleGroupFilter.core &&
                            ex.category.toLowerCase() == 'abs')),
                orElse: () => null,
              );
          if (match != null) {
            selected.add(match);
            madeProgress = true;
          }
        }
      }
    }

    final usedCategories = selected.map((e) => e.category).toSet();
    for (final candidate in orderedCandidates) {
      if (selected.length >= targetExerciseCount) break;
      if (!usedCategories.contains(candidate.category) &&
          !selected.any((e) => e.id == candidate.id)) {
        selected.add(candidate);
        usedCategories.add(candidate.category);
      }
    }
    for (final candidate in orderedCandidates) {
      if (selected.length >= targetExerciseCount) break;
      if (!selected.any((e) => e.id == candidate.id)) {
        selected.add(candidate);
      }
    }

    // 4. Scale sets, reps, and rest for discipline + Recovery Mode.
    final baseSets = timeLimitMinutes <= 20
        ? math.max(2, discipline.defaultSets - 1)
        : discipline.defaultSets;
    final setsPerExercise = recoveryActive
        ? math.max(2, (baseSets * 0.65).round())
        : baseSets;
    final baseRest =
        defaultRestSecondsOverride ?? discipline.defaultRestSeconds;
    final restSeconds = recoveryActive ? baseRest + 25 : baseRest;
    final loadGuidance = recoveryActive
        ? 'Recovery Mode · 70–75% load · RPE 6.5'
        : switch (discipline) {
            TrainingDiscipline.athletic => 'Explosive intent · RPE 8',
            TrainingDiscipline.lean => 'Controlled tempo · RPE 8.5',
            TrainingDiscipline.calisthenics => 'Strict lockout · RPE 8',
            TrainingDiscipline.mma => 'Fight-pace output · RPE 8.5',
          };

    final planned = selected.map((exercise) {
      final isTimed = exercise.trackingType == ExerciseTrackingType.timedRounds;
      final reps = isTimed
          ? exercise.defaultRoundSeconds
          : exercise.category == 'Abs'
          ? math.max(10, discipline.defaultReps)
          : discipline.defaultReps;
      return PlannedExercise(
        exercise: exercise,
        targetSets: setsPerExercise,
        targetReps: reps,
        restSeconds: restSeconds,
        loadGuidance: loadGuidance,
      );
    }).toList();

    final title = recoveryActive
        ? '${discipline.label} Recovery Protocol'
        : includeAdvanced
        ? '${discipline.label} Pro Session'
        : '${discipline.label} Foundation Session';

    return GeneratedWorkoutPlan(
      title: title,
      discipline: discipline,
      estimatedMinutes: timeLimitMinutes,
      recoveryMode: recoveryActive,
      readiness: readiness,
      selectedEquipment: availableEquipment,
      activeInjuries: injuryFlags,
      exercises: planned,
      enableRoundTimerByDefault: discipline == TrainingDiscipline.mma,
      includeAdvanced: includeAdvanced,
    );
  }

  /// Finds valid 1-tap swap alternatives sharing the same primary muscle group
  /// (falling back to same category if needed), respecting active injuries and
  /// excluding exercises already active in the workout. Manual swaps allow
  /// both `foundation` and `advanced` movements.
  static List<ExerciseItem> findSameMuscleSwaps({
    required ExerciseItem current,
    required List<ExerciseItem> catalog,
    required Set<String> excludeExerciseIds,
    Set<String>? availableEquipment,
    Set<InjuryFlag> activeInjuries = const {},
  }) {
    final targetMuscles = current.primaryMuscles
        .map((m) => m.toLowerCase())
        .toSet();
    final injuryLabels = activeInjuries
        .map((i) => i.label.toLowerCase())
        .toSet();
    final normalizedEquip = availableEquipment == null
        ? null
        : {'bodyweight', ...availableEquipment.map((e) => e.toLowerCase())};

    bool isInjurySafe(ExerciseItem ex) => !ex.contraindicatedInjuries.any(
      (flag) => injuryLabels.contains(flag.toLowerCase()),
    );

    bool matchesEquipment(ExerciseItem ex) {
      if (normalizedEquip == null || ex.isBodyweightOnly) return true;
      return ex.equipment.every(
        (req) => normalizedEquip.contains(req.toLowerCase()),
      );
    }

    final currentDisciplines = current.disciplines
        .map((d) => d.toLowerCase())
        .toSet();

    bool sharesDiscipline(ExerciseItem ex) =>
        ex.disciplines.any((d) => currentDisciplines.contains(d.toLowerCase()));

    int compareCandidates(ExerciseItem a, ExerciseItem b) {
      final aFit = matchesEquipment(a) ? 0 : 1;
      final bFit = matchesEquipment(b) ? 0 : 1;
      if (aFit != bFit) return aFit.compareTo(bFit);
      final aDisc = sharesDiscipline(a) ? 0 : 1;
      final bDisc = sharesDiscipline(b) ? 0 : 1;
      if (aDisc != bDisc) return aDisc.compareTo(bDisc);
      final aTier = a.isFoundation ? 0 : 1;
      final bTier = b.isFoundation ? 0 : 1;
      if (aTier != bTier) return aTier.compareTo(bTier);
      return a.name.compareTo(b.name);
    }

    final exactMuscleMatches = catalog.where((candidate) {
      if (candidate.id == current.id) return false;
      if (excludeExerciseIds.contains(candidate.id)) return false;
      if (!isInjurySafe(candidate)) return false;
      final sharesPrimary = candidate.primaryMuscles.any(
        (m) => targetMuscles.contains(m.toLowerCase()),
      );
      return sharesPrimary;
    }).toList();

    // Sort equipment-compatible, same-discipline, and foundation alternatives first.
    exactMuscleMatches.sort(compareCandidates);

    if (exactMuscleMatches.isNotEmpty) {
      return exactMuscleMatches;
    }

    // Fallback: same category, injury-safe.
    final categoryFallback = catalog.where((candidate) {
      if (candidate.id == current.id) return false;
      if (excludeExerciseIds.contains(candidate.id)) return false;
      if (!isInjurySafe(candidate)) return false;
      return candidate.category.toLowerCase() == current.category.toLowerCase();
    }).toList();
    categoryFallback.sort(compareCandidates);
    return categoryFallback;
  }

  /// Summarizes prior best performance for an exercise from Drift history.
  static ExercisePreviousBest summarizePreviousBest(
    List<LocalWorkoutSet> historicalSets,
  ) {
    if (historicalSets.isEmpty) {
      return const ExercisePreviousBest.none();
    }

    var bestWeight = 0.0;
    var bestReps = 0;
    var bestE1rm = 0.0;
    var bestVolume = 0.0;
    LocalWorkoutSet? headlineSet;

    for (final set in historicalSets) {
      final volume = set.weightKg * set.reps;
      if (set.weightKg > bestWeight) bestWeight = set.weightKg;
      if (set.reps > bestReps) bestReps = set.reps;
      if (volume > bestVolume) bestVolume = volume;
      if (set.e1rmKg > bestE1rm ||
          (set.e1rmKg == bestE1rm &&
              (headlineSet == null || set.reps > headlineSet.reps))) {
        bestE1rm = set.e1rmKg;
        headlineSet = set;
      }
    }

    final label = headlineSet == null
        ? ''
        : headlineSet.weightKg > 0
        ? '${_fmtNum(headlineSet.weightKg)} kg × ${headlineSet.reps}'
        : '${headlineSet.reps} reps (BW)';

    return ExercisePreviousBest(
      bestWeightKg: bestWeight,
      bestReps: bestReps,
      bestE1rmKg: bestE1rm,
      bestVolumeKg: bestVolume,
      bestSetLabel: label,
      headlineWeightKg: headlineSet?.weightKg ?? bestWeight,
      headlineReps: headlineSet?.reps ?? bestReps,
    );
  }

  /// Evaluates whether a completed set breaks the athlete's previous best.
  static PrEvaluation evaluateSetPr({
    required double weightKg,
    required int reps,
    required ExercisePreviousBest benchmark,
  }) {
    final e1rm = AppDatabase.calculateE1rm(weightKg: weightKg, reps: reps);
    if (reps <= 0) {
      return PrEvaluation(isPr: false, e1rmKg: e1rm);
    }

    // Weighted exercise PR evaluation
    if (weightKg > 0) {
      if (e1rm > benchmark.bestE1rmKg) {
        return PrEvaluation(isPr: true, e1rmKg: e1rm, prType: 'e1rm');
      }
      if (weightKg > benchmark.bestWeightKg) {
        return PrEvaluation(isPr: true, e1rmKg: e1rm, prType: 'weight');
      }
      final volume = weightKg * reps;
      if (volume > benchmark.bestVolumeKg) {
        return PrEvaluation(isPr: true, e1rmKg: e1rm, prType: 'volume');
      }
      return PrEvaluation(isPr: false, e1rmKg: e1rm);
    }

    // Bodyweight exercise PR evaluation (max reps)
    if (reps > benchmark.bestReps) {
      return const PrEvaluation(isPr: true, e1rmKg: 0, prType: 'reps');
    }
    return const PrEvaluation(isPr: false, e1rmKg: 0);
  }

  static String _fmtNum(double value) {
    return value == value.roundToDouble()
        ? value.toStringAsFixed(0)
        : value.toStringAsFixed(1);
  }
}
