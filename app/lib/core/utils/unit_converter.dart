import 'package:flutter/foundation.dart';

/// User's preferred weight display/input unit.
///
/// All weights in Drift SQLite and Supabase PostgreSQL are stored canonically
/// in kilograms (`kg`) and converted at display/input boundaries.
enum WeightUnit {
  kg('metric', 'kg', 'KG'),
  lb('imperial', 'lb', 'LB');

  const WeightUnit(this.dbValue, this.shortLabel, this.upperLabel);

  final String dbValue;
  final String shortLabel;
  final String upperLabel;

  static WeightUnit fromDb(String? raw) {
    if (raw == 'imperial' || raw == 'lb') return WeightUnit.lb;
    return WeightUnit.kg;
  }
}

/// Pure conversion & formatting utilities for canonical-kg storage.
@immutable
abstract final class UnitConverter {
  static const double lbPerKg = 2.20462262;

  static double kgToDisplay(double kg, WeightUnit unit) {
    if (unit == WeightUnit.kg) return kg;
    return double.parse((kg * lbPerKg).toStringAsFixed(1));
  }

  static double displayToKg(double value, WeightUnit unit) {
    if (value <= 0) return 0;
    if (unit == WeightUnit.kg) return double.parse(value.toStringAsFixed(2));
    return double.parse((value / lbPerKg).toStringAsFixed(2));
  }

  static String formatWeight(
    double kg,
    WeightUnit unit, {
    bool includeUnit = true,
  }) {
    final val = kgToDisplay(kg, unit);
    final numStr = val == val.roundToDouble()
        ? val.toStringAsFixed(0)
        : val.toStringAsFixed(1);
    return includeUnit ? '$numStr ${unit.shortLabel}' : numStr;
  }

  static String formatVolume(
    double volumeKg,
    WeightUnit unit, {
    bool upperUnit = false,
  }) {
    final val = kgToDisplay(volumeKg, unit).round();
    final label = upperUnit ? unit.upperLabel : unit.shortLabel;
    return '$val $label';
  }

  static String formatE1rm(double e1rmKg, WeightUnit unit) {
    final val = kgToDisplay(e1rmKg, unit);
    return '${val.toStringAsFixed(1)} ${unit.shortLabel}';
  }

  static String formatInputValue(double kg, WeightUnit unit) {
    if (kg <= 0) return '0';
    final val = kgToDisplay(kg, unit);
    return val == val.roundToDouble()
        ? val.toStringAsFixed(0)
        : val.toStringAsFixed(1);
  }
}
