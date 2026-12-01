import 'package:flutter/foundation.dart';

import '../../../core/database/app_database.dart';
import '../../workouts/domain/workout_models.dart';

enum FuelDayMode {
  auto('Auto'),
  highIntensity('High Day'),
  moderate('Moderate'),
  rest('Rest Day');

  const FuelDayMode(this.label);

  final String label;
}

enum TrainingDayClassification {
  highIntensity('HIGH-INTENSITY DAY'),
  moderate('MODERATE TRAINING DAY'),
  rest('REST DAY');

  const TrainingDayClassification(this.badgeLabel);

  final String badgeLabel;
}

@immutable
class BaseFuelTargets {
  const BaseFuelTargets({
    this.calories = 2400,
    this.proteinG = 175,
    this.carbsG = 250,
    this.fatG = 75,
  });

  final int calories;
  final int proteinG;
  final int carbsG;
  final int fatG;
}

@immutable
class DynamicFuelTargets {
  const DynamicFuelTargets({
    required this.classification,
    required this.mode,
    required this.baseCalories,
    required this.adjustedCalories,
    required this.baseCarbsG,
    required this.adjustedCarbsG,
    required this.proteinG,
    required this.fatG,
    required this.rationale,
  });

  final TrainingDayClassification classification;
  final FuelDayMode mode;
  final int baseCalories;
  final int adjustedCalories;
  final int baseCarbsG;
  final int adjustedCarbsG;
  final int proteinG;
  final int fatG;
  final String rationale;

  int get calorieDelta => adjustedCalories - baseCalories;
  int get carbDeltaG => adjustedCarbsG - baseCarbsG;
}

/// Fuel-to-Train Bridge:
/// Automatically shifts daily carbohydrate & calorie targets upward on
/// high-intensity training days (e.g., Athletic / MMA / non-recovery sessions)
/// and downward on rest days while keeping daily protein anchored.
abstract final class FuelTrainBridge {
  static DynamicFuelTargets evaluate({
    BaseFuelTargets base = const BaseFuelTargets(),
    required FuelDayMode mode,
    required List<LocalWorkout> todaysWorkouts,
    TrainingDiscipline? activeWorkoutDiscipline,
    bool activeWorkoutRecoveryMode = false,
  }) {
    final resolved = _resolveClassification(
      mode: mode,
      todaysWorkouts: todaysWorkouts,
      activeWorkoutDiscipline: activeWorkoutDiscipline,
      activeWorkoutRecoveryMode: activeWorkoutRecoveryMode,
    );

    final (carbShiftRatio, rationale) = switch (resolved) {
      TrainingDayClassification.highIntensity => (
        0.18,
        _highIntensityRationale(
          mode: mode,
          todaysWorkouts: todaysWorkouts,
          activeDiscipline: activeWorkoutDiscipline,
        ),
      ),
      TrainingDayClassification.moderate => (
        0.0,
        mode == FuelDayMode.auto
            ? 'Moderate or recovery training load detected — holding baseline targets.'
            : 'Moderate training schedule selected — holding baseline targets.',
      ),
      TrainingDayClassification.rest => (
        -0.18,
        mode == FuelDayMode.auto
            ? 'No high-intensity training logged today — dialing carbs & kcal down while keeping protein steady.'
            : 'Rest day selected — dialing carbs & kcal down while anchoring protein.',
      ),
    };

    final rawCarbDelta = (base.carbsG * carbShiftRatio).round();
    final carbDelta = (rawCarbDelta / 5).round() * 5;
    final adjustedCarbs = (base.carbsG + carbDelta).clamp(80, 700);
    // 4 kcal per gram of carbohydrate keeps macro math exact.
    final calorieDelta = carbDelta * 4;
    final adjustedCalories = (base.calories + calorieDelta).clamp(1200, 6000);

    return DynamicFuelTargets(
      classification: resolved,
      mode: mode,
      baseCalories: base.calories,
      adjustedCalories: adjustedCalories,
      baseCarbsG: base.carbsG,
      adjustedCarbsG: adjustedCarbs,
      proteinG: base.proteinG,
      fatG: base.fatG,
      rationale: rationale,
    );
  }

  static TrainingDayClassification _resolveClassification({
    required FuelDayMode mode,
    required List<LocalWorkout> todaysWorkouts,
    required TrainingDiscipline? activeWorkoutDiscipline,
    required bool activeWorkoutRecoveryMode,
  }) {
    if (mode != FuelDayMode.auto) {
      return switch (mode) {
        FuelDayMode.highIntensity => TrainingDayClassification.highIntensity,
        FuelDayMode.moderate => TrainingDayClassification.moderate,
        FuelDayMode.rest => TrainingDayClassification.rest,
        FuelDayMode.auto => TrainingDayClassification.rest,
      };
    }

    // Check active workout in progress first
    if (activeWorkoutDiscipline != null) {
      if (activeWorkoutRecoveryMode) {
        return TrainingDayClassification.moderate;
      }
      if (activeWorkoutDiscipline == TrainingDiscipline.athletic ||
          activeWorkoutDiscipline == TrainingDiscipline.mma) {
        return TrainingDayClassification.highIntensity;
      }
      return TrainingDayClassification.moderate;
    }

    // Inspect today's persisted Drift workouts
    if (todaysWorkouts.isEmpty) {
      return TrainingDayClassification.rest;
    }

    final hasHighIntensity = todaysWorkouts.any((w) {
      if (w.recoveryMode) return false;
      final disc = w.discipline.toLowerCase();
      return disc == 'athletic' || disc == 'mma' || w.totalVolumeKg >= 2500;
    });

    if (hasHighIntensity) {
      return TrainingDayClassification.highIntensity;
    }
    return TrainingDayClassification.moderate;
  }

  static String _highIntensityRationale({
    required FuelDayMode mode,
    required List<LocalWorkout> todaysWorkouts,
    required TrainingDiscipline? activeDiscipline,
  }) {
    if (mode == FuelDayMode.highIntensity) {
      return 'Scheduled high-intensity day — boosting carbs & calories for peak glycogen output.';
    }
    if (activeDiscipline != null) {
      return 'Live ${activeDiscipline.label} session active — boosting carbs & calories for glycogen reload.';
    }
    final primary = todaysWorkouts.first;
    return '${primary.discipline} session logged today — boosting carbs & calories for glycogen recovery.';
  }
}
