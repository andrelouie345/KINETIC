import 'package:flutter/foundation.dart';

import 'fuel_train_bridge.dart';

/// Biological sex selector used in the Mifflin-St Jeor BMR constant (`s`).
enum BiologicalSex {
  male('male', 'Male', 5),
  female('female', 'Female', -161);

  const BiologicalSex(this.dbValue, this.label, this.mifflinOffset);

  final String dbValue;
  final String label;
  final int mifflinOffset;

  static BiologicalSex fromDb(String? raw) {
    return raw?.toLowerCase() == 'female'
        ? BiologicalSex.female
        : BiologicalSex.male;
  }
}

/// Daily physical activity multipliers ranging from 1.2 (sedentary) to 1.9 (athlete).
enum ActivityLevel {
  sedentary('sedentary', 'Sedentary', 'Desk job, light walking', 1.2),
  light('light', 'Light', '1–3 workouts / wk', 1.375),
  moderate('moderate', 'Moderate', '3–5 workouts / wk', 1.55),
  active('active', 'Active', '6–7 workouts / wk', 1.725),
  veryActive('very_active', '2x / Pro', 'Two-a-day or physical labor', 1.9);

  const ActivityLevel(this.dbValue, this.label, this.subtitle, this.multiplier);

  final String dbValue;
  final String label;
  final String subtitle;
  final double multiplier;

  static ActivityLevel fromDb(String? raw) {
    switch (raw?.toLowerCase()) {
      case 'sedentary':
        return ActivityLevel.sedentary;
      case 'light':
        return ActivityLevel.light;
      case 'active':
        return ActivityLevel.active;
      case 'very_active':
        return ActivityLevel.veryActive;
      default:
        return ActivityLevel.moderate;
    }
  }
}

/// Calorie adjustment preset applied on top of calculated maintenance TDEE.
enum NutritionGoalMode {
  cut('cut', 'Cut', -400),
  maintain('maintain', 'Maintain', 0),
  bulk('bulk', 'Bulk', 300);

  const NutritionGoalMode(this.dbValue, this.label, this.calorieDelta);

  final String dbValue;
  final String label;
  final int calorieDelta;

  static NutritionGoalMode fromDb(String? raw) {
    switch (raw?.toLowerCase()) {
      case 'cut':
        return NutritionGoalMode.cut;
      case 'bulk':
        return NutritionGoalMode.bulk;
      default:
        return NutritionGoalMode.maintain;
    }
  }
}

/// Output of the Mifflin-St Jeor BMR & TDEE calculation plus auto-synced macros.
@immutable
class TdeeResult {
  const TdeeResult({
    required this.bmrCalories,
    required this.maintenanceCalories,
    required this.targetCalories,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
    required this.goalMode,
    required this.activityLevel,
  });

  final int bmrCalories;
  final int maintenanceCalories;
  final int targetCalories;
  final int proteinG;
  final int carbsG;
  final int fatG;
  final NutritionGoalMode goalMode;
  final ActivityLevel activityLevel;

  BaseFuelTargets toBaseFuelTargets() => BaseFuelTargets(
    calories: targetCalories,
    proteinG: proteinG,
    carbsG: carbsG,
    fatG: fatG,
  );
}

/// Calculates BMR using Mifflin-St Jeor and derives daily maintenance & macro
/// targets across Cut (-400 kcal), Maintain (0), and Bulk (+300 kcal) presets.
abstract final class TdeeCalculator {
  static TdeeResult calculate({
    required double weightKg,
    required double heightCm,
    required int age,
    required BiologicalSex sex,
    required ActivityLevel activityLevel,
    required NutritionGoalMode goalMode,
  }) {
    final safeWeight = weightKg.clamp(35.0, 260.0);
    final safeHeight = heightCm.clamp(120.0, 240.0);
    final safeAge = age.clamp(13, 100);

    // Mifflin-St Jeor: 10*kg + 6.25*cm - 5*age + s (male: +5, female: -161)
    final bmrRaw =
        (10.0 * safeWeight) +
        (6.25 * safeHeight) -
        (5.0 * safeAge) +
        sex.mifflinOffset;
    final bmr = bmrRaw.round().clamp(900, 4500);
    final maintenance = (bmrRaw * activityLevel.multiplier).round().clamp(
      1200,
      6000,
    );
    final targetCalories = (maintenance + goalMode.calorieDelta).clamp(
      1200,
      6500,
    );

    // Athletic macro allocation:
    // - Protein: ~2.1 g/kg on Cut (preserve lean tissue), 2.0 g/kg Maintain/Bulk
    // - Fat: ~25% of target calories (min 40g for hormonal health)
    // - Carbs: remainder of target calories at 4 kcal/g
    final proteinPerKg = goalMode == NutritionGoalMode.cut ? 2.1 : 2.0;
    final proteinG = (safeWeight * proteinPerKg).round().clamp(80, 320);
    final fatG = ((targetCalories * 0.25) / 9.0).round().clamp(40, 160);
    final remainingKcal = targetCalories - (proteinG * 4) - (fatG * 9);
    final carbsG = (remainingKcal / 4.0).round().clamp(60, 800);

    return TdeeResult(
      bmrCalories: bmr,
      maintenanceCalories: maintenance,
      targetCalories: targetCalories,
      proteinG: proteinG,
      carbsG: carbsG,
      fatG: fatG,
      goalMode: goalMode,
      activityLevel: activityLevel,
    );
  }
}
