import 'dart:math' as math;

import 'package:flutter/material.dart';

import '../../../core/theme/accent_presets.dart';

enum BodySide { front, back }

/// Canonical anatomical regions mapped onto our minimalist front/back SVG
/// silhouettes (viewBox 340 × 270: front centered at x=88, back at x=252).
enum MuscleRegion {
  chest('Chest', BodySide.front, Offset(88, 76)),
  frontShoulders('Shoulders', BodySide.front, Offset(62, 65)),
  biceps('Biceps', BodySide.front, Offset(54, 96)),
  forearms('Forearms', BodySide.front, Offset(46, 128)),
  abs('Abs', BodySide.front, Offset(88, 112)),
  obliques('Obliques', BodySide.front, Offset(70, 112)),
  quads('Quads', BodySide.front, Offset(76, 178)),
  traps('Traps', BodySide.back, Offset(252, 60)),
  rearShoulders('Rear Delts', BodySide.back, Offset(278, 68)),
  lats('Lats', BodySide.back, Offset(234, 94)),
  triceps('Triceps', BodySide.back, Offset(286, 98)),
  lowerBack('Lower Back', BodySide.back, Offset(252, 118)),
  glutes('Glutes', BodySide.back, Offset(252, 144)),
  hamstrings('Hamstrings', BodySide.back, Offset(240, 182)),
  calves('Calves', BodySide.back, Offset(240, 228));

  const MuscleRegion(this.label, this.side, this.svgAnchor);

  final String label;
  final BodySide side;
  final Offset svgAnchor;
}

@immutable
class MuscleLoadInput {
  const MuscleLoadInput({
    required this.primaryMuscles,
    required this.secondaryMuscles,
    required this.completedSets,
  });

  final List<String> primaryMuscles;
  final List<String> secondaryMuscles;
  final int completedSets;
}

@immutable
class MuscleCallout {
  const MuscleCallout({
    required this.region,
    required this.intensity,
    required this.rawLoad,
  });

  final MuscleRegion region;
  final double intensity;
  final double rawLoad;

  int get percent => (intensity * 100).round();
}

@immutable
class MuscleHeatmapResult {
  const MuscleHeatmapResult({
    required this.intensities,
    required this.rawLoads,
    required this.topMuscles,
  });

  final Map<MuscleRegion, double> intensities;
  final Map<MuscleRegion, double> rawLoads;
  final List<MuscleCallout> topMuscles;

  double intensityFor(MuscleRegion region) => intensities[region] ?? 0.0;
}

/// Calculates normalized 0.0–1.0 muscle load scores from completed sets where
/// `primary_muscles = 1.0` and `secondary_muscles = 0.5`.
abstract final class MuscleLoadCalculator {
  static const double primaryWeight = 1.0;
  static const double secondaryWeight = 0.5;

  static MuscleHeatmapResult calculate(List<MuscleLoadInput> inputs) {
    final loads = <MuscleRegion, double>{
      for (final region in MuscleRegion.values) region: 0.0,
    };

    for (final input in inputs) {
      if (input.completedSets <= 0) continue;

      final primaryRegions = input.primaryMuscles
          .map(mapMuscleName)
          .whereType<MuscleRegion>()
          .toSet();
      for (final region in primaryRegions) {
        loads[region] =
            (loads[region] ?? 0.0) + (input.completedSets * primaryWeight);
      }

      final secondaryRegions = input.secondaryMuscles
          .map(mapMuscleName)
          .whereType<MuscleRegion>()
          .toSet();
      for (final region in secondaryRegions) {
        loads[region] =
            (loads[region] ?? 0.0) + (input.completedSets * secondaryWeight);
      }
    }

    final maxLoad = loads.values.fold<double>(0.0, math.max);
    final normalized = <MuscleRegion, double>{};
    for (final entry in loads.entries) {
      normalized[entry.key] = maxLoad <= 0
          ? 0.0
          : double.parse(
              (entry.value / maxLoad).clamp(0.0, 1.0).toStringAsFixed(3),
            );
    }

    final worked =
        loads.entries
            .where((e) => e.value > 0)
            .map(
              (e) => MuscleCallout(
                region: e.key,
                intensity: normalized[e.key] ?? 0.0,
                rawLoad: e.value,
              ),
            )
            .toList()
          ..sort((a, b) {
            final byScore = b.intensity.compareTo(a.intensity);
            if (byScore != 0) return byScore;
            return a.region.label.compareTo(b.region.label);
          });

    return MuscleHeatmapResult(
      intensities: normalized,
      rawLoads: loads,
      topMuscles: worked.take(4).toList(),
    );
  }

  /// Maps wger anatomical names (or common labels) to a [MuscleRegion].
  static MuscleRegion? mapMuscleName(String rawName) {
    final name = rawName.trim().toLowerCase();
    if (name.isEmpty) return null;

    if (name.contains('pectoral') || name.contains('chest')) {
      return MuscleRegion.chest;
    }
    if (name.contains('posterior deltoid') || name.contains('rear delt')) {
      return MuscleRegion.rearShoulders;
    }
    if (name.contains('deltoid') || name.contains('shoulder')) {
      return MuscleRegion.frontShoulders;
    }
    if (name.contains('biceps femoris') || name.contains('hamstring')) {
      return MuscleRegion.hamstrings;
    }
    if (name.contains('biceps') || name.contains('brachialis')) {
      return MuscleRegion.biceps;
    }
    if (name.contains('triceps')) {
      return MuscleRegion.triceps;
    }
    if (name.contains('forearm') || name.contains('wrist')) {
      return MuscleRegion.forearms;
    }
    if (name.contains('quadriceps') || name.contains('quad')) {
      return MuscleRegion.quads;
    }
    if (name.contains('gluteus') || name.contains('glute')) {
      return MuscleRegion.glutes;
    }
    if (name.contains('gastrocnemius') ||
        name.contains('soleus') ||
        name.contains('calf') ||
        name.contains('calves')) {
      return MuscleRegion.calves;
    }
    if (name.contains('latissimus') ||
        name.contains('rhomboid') ||
        name.contains('lat') ||
        name == 'back' ||
        name == 'upper back') {
      return MuscleRegion.lats;
    }
    if (name.contains('trapezius') || name.contains('trap')) {
      return MuscleRegion.traps;
    }
    if (name.contains('erector spinae') || name.contains('lower back')) {
      return MuscleRegion.lowerBack;
    }
    if (name.contains('obliqu')) {
      return MuscleRegion.obliques;
    }
    if (name.contains('rectus abdominis') ||
        name.contains('abdom') ||
        name.contains('iliopsoas') ||
        name.contains('core') ||
        name.contains('abs') ||
        name.contains('full body')) {
      return MuscleRegion.abs;
    }
    return null;
  }

  /// Interpolates an intensity value (`0.0–1.0`) along the selected dynamic
  /// [AccentPreset] ramp (defaulting to Signal Green `#00E676`).
  static Color colorForIntensity(
    double intensity, {
    required bool transparentMode,
    AccentPreset accentPreset = AccentPreset.signalGreen,
  }) {
    final clamped = intensity.clamp(0.0, 1.0);
    if (clamped <= 0.01) {
      return transparentMode
          ? const Color(0x38FFFFFF)
          : const Color(0xFF232623);
    }
    if (clamped < 0.5) {
      return Color.lerp(
        accentPreset.rampLow,
        accentPreset.rampMid,
        clamped / 0.5,
      )!;
    }
    return Color.lerp(
      accentPreset.rampMid,
      accentPreset.darkColor,
      (clamped - 0.5) / 0.5,
    )!;
  }

  static String toSvgHex(Color color) {
    final argb = color.toARGB32();
    return '#${argb.toRadixString(16).padLeft(8, '0').substring(2).toUpperCase()}';
  }

  static double toSvgOpacity(Color color) => color.a;
}
