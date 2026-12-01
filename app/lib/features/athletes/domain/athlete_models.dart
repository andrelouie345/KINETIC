import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';

import '../../../core/database/app_database.dart';
import '../../workouts/domain/workout_models.dart';

/// Reality Scaler tier scaling famous athlete workloads to real-world athletes.
enum RealityTier {
  rookie(
    keyName: 'rookie',
    label: 'Rookie',
    defaultVolumeMultiplier: 0.65,
    defaultRestMultiplier: 1.25,
    description: '65% volume · +25% recovery rest',
  ),
  amateur(
    keyName: 'amateur',
    label: 'Amateur',
    defaultVolumeMultiplier: 0.85,
    defaultRestMultiplier: 1.10,
    description: '85% volume · +10% recovery rest',
  ),
  pro(
    keyName: 'pro',
    label: 'Pro',
    defaultVolumeMultiplier: 1.00,
    defaultRestMultiplier: 1.00,
    description: '100% authentic pro workload',
  );

  const RealityTier({
    required this.keyName,
    required this.label,
    required this.defaultVolumeMultiplier,
    required this.defaultRestMultiplier,
    required this.description,
  });

  final String keyName;
  final String label;
  final double defaultVolumeMultiplier;
  final double defaultRestMultiplier;
  final String description;
}

@immutable
class AthleteFuelingSplit {
  const AthleteFuelingSplit({
    required this.dailyCalories,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
    required this.hydrationLiters,
    required this.preWorkout,
    required this.postWorkout,
    required this.notes,
  });

  factory AthleteFuelingSplit.fromMap(Map<String, dynamic> map) {
    return AthleteFuelingSplit(
      dailyCalories: (map['dailyCalories'] as num?)?.round() ?? 0,
      proteinG: (map['proteinG'] as num?)?.round() ?? 0,
      carbsG: (map['carbsG'] as num?)?.round() ?? 0,
      fatG: (map['fatG'] as num?)?.round() ?? 0,
      hydrationLiters: (map['hydrationLiters'] as num?)?.toDouble() ?? 3.5,
      preWorkout: (map['preWorkout'] as String?) ?? '',
      postWorkout: (map['postWorkout'] as String?) ?? '',
      notes: (map['notes'] as String?) ?? '',
    );
  }

  final int dailyCalories;
  final int proteinG;
  final int carbsG;
  final int fatG;
  final double hydrationLiters;
  final String preWorkout;
  final String postWorkout;
  final String notes;

  bool get isAvailable => dailyCalories > 0;

  /// Scales calories & macros cleanly when the athlete views Rookie/Amateur/Pro.
  AthleteFuelingSplit scaledForTier(RealityTier tier) {
    final kcalFactor = switch (tier) {
      RealityTier.rookie => 0.82,
      RealityTier.amateur => 0.92,
      RealityTier.pro => 1.00,
    };
    return AthleteFuelingSplit(
      dailyCalories: ((dailyCalories * kcalFactor) / 50).round() * 50,
      proteinG: (proteinG * kcalFactor).round(),
      carbsG: (carbsG * kcalFactor).round(),
      fatG: (fatG * kcalFactor).round(),
      hydrationLiters: double.parse(
        (hydrationLiters * math.max(0.85, kcalFactor)).toStringAsFixed(1),
      ),
      preWorkout: preWorkout,
      postWorkout: postWorkout,
      notes: notes,
    );
  }
}

@immutable
class AthleteDayExercise {
  const AthleteDayExercise({
    required this.exerciseId,
    required this.name,
    required this.baseSets,
    required this.baseReps,
    required this.baseRestSeconds,
  });

  factory AthleteDayExercise.fromMap(Map<String, dynamic> map) {
    return AthleteDayExercise(
      exerciseId: (map['exerciseId'] as String?) ?? '',
      name: (map['name'] as String?) ?? 'Exercise',
      baseSets: (map['sets'] as num?)?.round() ?? 4,
      baseReps: (map['reps'] as num?)?.round() ?? 8,
      baseRestSeconds: (map['restSeconds'] as num?)?.round() ?? 90,
    );
  }

  final String exerciseId;
  final String name;
  final int baseSets;
  final int baseReps;
  final int baseRestSeconds;

  int scaledSets(double volumeMultiplier) =>
      math.max(2, (baseSets * volumeMultiplier).round());

  int scaledReps(double volumeMultiplier) =>
      math.max(4, (baseReps * math.min(1.0, volumeMultiplier + 0.1)).round());

  int scaledRestSeconds(double restMultiplier) =>
      (((baseRestSeconds * restMultiplier) / 5).round() * 5).clamp(30, 240);
}

@immutable
class AthleteProgramDay {
  const AthleteProgramDay({
    required this.dayNumber,
    required this.label,
    required this.exercises,
  });

  factory AthleteProgramDay.fromMap(Map<String, dynamic> map) {
    final rawExercises = (map['exercises'] as List?) ?? const [];
    return AthleteProgramDay(
      dayNumber: (map['day'] as num?)?.round() ?? 1,
      label: (map['label'] as String?) ?? 'Training Day',
      exercises: rawExercises
          .whereType<Map<String, dynamic>>()
          .map(AthleteDayExercise.fromMap)
          .toList(),
    );
  }

  final int dayNumber;
  final String label;
  final List<AthleteDayExercise> exercises;

  int totalScaledSets(double volumeMultiplier) => exercises.fold<int>(
    0,
    (sum, ex) => sum + ex.scaledSets(volumeMultiplier),
  );
}

@immutable
class AthleteProfile {
  const AthleteProfile({
    required this.id,
    required this.slug,
    required this.athleteName,
    required this.title,
    required this.sport,
    required this.discipline,
    required this.summary,
    required this.durationWeeks,
    required this.daysPerWeek,
    required this.tierMultipliers,
    required this.restMultipliers,
    required this.focusTags,
    required this.requiredEquipment,
    required this.days,
    required this.fuelingSplit,
    this.imageUrl,
    this.heroImageUrl,
  });

  factory AthleteProfile.fromRow(CachedAthleteProgram row) {
    final tierMap = _decodeDoubleMap(row.tierMultipliersJson, const {
      'rookie': 0.65,
      'amateur': 0.85,
      'pro': 1.00,
    });
    final restMap = _decodeDoubleMap(row.restMultipliersJson, const {
      'rookie': 1.25,
      'amateur': 1.10,
      'pro': 1.00,
    });
    final rawDays = _decodeList(row.scheduleTemplateJson);
    final fuelingMap = _decodeMap(row.fuelingSplitJson);
    final resolvedPhoto = (row.imageUrl != null && row.imageUrl!.isNotEmpty)
        ? row.imageUrl
        : row.heroImageUrl;

    return AthleteProfile(
      id: row.id,
      slug: row.slug,
      athleteName: row.athleteName,
      title: row.title,
      sport: row.sport,
      discipline: TrainingDiscipline.fromLabel(row.discipline),
      summary: row.summary,
      imageUrl: resolvedPhoto,
      heroImageUrl: resolvedPhoto,
      durationWeeks: row.durationWeeks,
      daysPerWeek: row.daysPerWeek,
      tierMultipliers: tierMap,
      restMultipliers: restMap,
      focusTags: _decodeStrings(row.focusTagsJson),
      requiredEquipment: _decodeStrings(row.requiredEquipmentJson),
      days: rawDays
          .whereType<Map<String, dynamic>>()
          .map(AthleteProgramDay.fromMap)
          .toList(),
      fuelingSplit: AthleteFuelingSplit.fromMap(fuelingMap),
    );
  }

  final String id;
  final String slug;
  final String athleteName;
  final String title;
  final String sport;
  final TrainingDiscipline discipline;
  final String summary;
  final String? imageUrl;
  final String? heroImageUrl;
  final int durationWeeks;
  final int daysPerWeek;
  final Map<String, double> tierMultipliers;
  final Map<String, double> restMultipliers;
  final List<String> focusTags;
  final List<String> requiredEquipment;
  final List<AthleteProgramDay> days;
  final AthleteFuelingSplit fuelingSplit;

  String get initials {
    final parts = athleteName.trim().split(RegExp(r'\s+'));
    if (parts.length == 1) return parts.first.substring(0, 1).toUpperCase();
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  double volumeMultiplierFor(RealityTier tier) =>
      tierMultipliers[tier.keyName] ?? tier.defaultVolumeMultiplier;

  double restMultiplierFor(RealityTier tier) =>
      restMultipliers[tier.keyName] ?? tier.defaultRestMultiplier;

  int averageScaledRestSeconds(RealityTier tier) {
    final allExercises = days.expand((d) => d.exercises).toList();
    if (allExercises.isEmpty) return discipline.defaultRestSeconds;
    final restMult = restMultiplierFor(tier);
    final total = allExercises.fold<int>(
      0,
      (sum, ex) => sum + ex.scaledRestSeconds(restMult),
    );
    return (total / allExercises.length).round();
  }

  int totalWeeklyScaledSets(RealityTier tier) {
    if (days.isEmpty) return 0;
    final volMult = volumeMultiplierFor(tier);
    final perDayAvg =
        days.fold<int>(0, (sum, d) => sum + d.totalScaledSets(volMult)) /
        days.length;
    return (perDayAvg * daysPerWeek).round();
  }

  /// Converts a specific scaled program day into an executable workout plan.
  GeneratedWorkoutPlan buildWorkoutPlanForDay({
    required AthleteProgramDay day,
    required RealityTier tier,
    required List<ExerciseItem> catalog,
  }) {
    final volMult = volumeMultiplierFor(tier);
    final restMult = restMultiplierFor(tier);

    final byId = {for (final ex in catalog) ex.id: ex};
    final planned = <PlannedExercise>[];

    for (final slot in day.exercises) {
      final matched =
          byId[slot.exerciseId] ??
          catalog.firstWhere(
            (ex) => ex.name.toLowerCase() == slot.name.toLowerCase(),
            orElse: () => ExerciseItem(
              id: slot.exerciseId.isNotEmpty
                  ? slot.exerciseId
                  : 'custom-${slot.name.toLowerCase().replaceAll(' ', '-')}',
              name: slot.name,
              description: '$athleteName · ${day.label}',
              category: discipline.label,
              primaryMuscles: const ['Full Body'],
              secondaryMuscles: const [],
              equipment: requiredEquipment,
              disciplines: [discipline.label],
              contraindicatedInjuries: const [],
            ),
          );

      planned.add(
        PlannedExercise(
          exercise: matched,
          targetSets: slot.scaledSets(volMult),
          targetReps: slot.scaledReps(volMult),
          restSeconds: slot.scaledRestSeconds(restMult),
          loadGuidance:
              '${tier.label} Scale (${(volMult * 100).round()}% volume)',
        ),
      );
    }

    return GeneratedWorkoutPlan(
      title: '$athleteName · ${day.label}',
      discipline: discipline,
      estimatedMinutes: math.max(25, (planned.length * 10 * volMult).round()),
      recoveryMode: false,
      readiness: const ReadinessCheck(sleepQuality: 4, muscleSoreness: 2),
      selectedEquipment: requiredEquipment.toSet(),
      activeInjuries: const {},
      exercises: planned,
      programId: id,
      difficultyTier: tier.keyName,
      enableRoundTimerByDefault: discipline == TrainingDiscipline.mma,
    );
  }

  static List<String> _decodeStrings(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) return decoded.map((e) => e.toString()).toList();
    } catch (_) {}
    return const [];
  }

  static List<dynamic> _decodeList(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) return decoded;
    } catch (_) {}
    return const [];
  }

  static Map<String, dynamic> _decodeMap(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) return decoded;
    } catch (_) {}
    return const {};
  }

  static Map<String, double> _decodeDoubleMap(
    String raw,
    Map<String, double> fallback,
  ) {
    final map = _decodeMap(raw);
    if (map.isEmpty) return fallback;
    return map.map(
      (k, v) => MapEntry(k, (v is num) ? v.toDouble() : (fallback[k] ?? 1.0)),
    );
  }
}
