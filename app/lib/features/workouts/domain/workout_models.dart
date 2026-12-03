import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../../core/database/app_database.dart';
import '../../../core/utils/unit_converter.dart';

/// Adaptive tracking mode controlling how each exercise renders and logs inside
/// the Active Workout Player.
enum ExerciseTrackingType {
  weightedReps('weighted_reps', 'Weighted'),
  bodyweightReps('bodyweight_reps', 'Bodyweight'),
  timedRounds('timed_rounds', 'Timed Rounds');

  const ExerciseTrackingType(this.dbValue, this.label);

  final String dbValue;
  final String label;

  static ExerciseTrackingType fromDb(String? raw) {
    switch (raw?.toLowerCase()) {
      case 'bodyweight_reps':
        return ExerciseTrackingType.bodyweightReps;
      case 'timed_rounds':
        return ExerciseTrackingType.timedRounds;
      default:
        return ExerciseTrackingType.weightedReps;
    }
  }
}

/// Converts Latin wger anatomical names into clean, scannable plain-English
/// labels for Kinetic Editorial UI cards (never exposing raw Latin strings).
abstract final class MuscleLabelFormatter {
  static String toPlainEnglish(String raw, {String? fallbackCategory}) {
    final lower = raw.trim().toLowerCase();
    if (lower.isEmpty) {
      return _categoryFallback(fallbackCategory);
    }
    if (lower.contains('full body') || lower == 'cardio') {
      return 'Full Body';
    }
    if (lower.contains('pectoral') || lower.contains('chest')) {
      return 'Chest';
    }
    if (lower.contains('latissimus') ||
        lower.contains('rhomboid') ||
        lower == 'lat' ||
        lower == 'lats' ||
        lower == 'back' ||
        lower == 'upper back') {
      return 'Back';
    }
    if (lower.contains('erector spinae') || lower.contains('lower back')) {
      return 'Lower Back';
    }
    if (lower.contains('trapezius') || lower.contains('trap')) {
      return 'Traps';
    }
    if (lower.contains('quadriceps') || lower.contains('quad')) {
      return 'Quads';
    }
    if (lower.contains('biceps femoris') || lower.contains('hamstring')) {
      return 'Hamstrings';
    }
    if (lower.contains('gluteus') || lower.contains('glute')) {
      return 'Glutes';
    }
    if (lower.contains('gastrocnemius') ||
        lower.contains('soleus') ||
        lower.contains('calf') ||
        lower.contains('calves')) {
      return 'Calves';
    }
    if (lower.contains('posterior deltoid') || lower.contains('rear delt')) {
      return 'Rear Delts';
    }
    if (lower.contains('deltoid') || lower.contains('shoulder')) {
      return 'Shoulders';
    }
    if (lower.contains('biceps') || lower.contains('brachialis')) {
      return 'Biceps';
    }
    if (lower.contains('triceps')) {
      return 'Triceps';
    }
    if (lower.contains('forearm')) {
      return 'Forearms';
    }
    if (lower.contains('obliqu')) {
      return 'Obliques';
    }
    if (lower.contains('rectus abdominis') ||
        lower.contains('abdom') ||
        lower.contains('iliopsoas') ||
        lower.contains('core') ||
        lower == 'abs') {
      return 'Abs';
    }
    return raw.trim();
  }

  static String _categoryFallback(String? category) {
    final c = (category ?? '').trim().toLowerCase();
    return switch (c) {
      'legs' => 'Legs',
      'chest' => 'Chest',
      'back' => 'Back',
      'shoulders' => 'Shoulders',
      'arms' => 'Arms',
      'abs' => 'Core',
      'cardio' => 'Full Body',
      _ => 'Full Body',
    };
  }
}

enum TrainingDiscipline {
  athletic(
    label: 'Athletic',
    tagline: 'Explosive power, compound strength & vertical output',
    defaultRestSeconds: 90,
    defaultReps: 6,
    defaultSets: 4,
  ),
  lean(
    label: 'Lean',
    tagline: 'Commercial gym hypertrophy & balanced physique',
    defaultRestSeconds: 75,
    defaultReps: 10,
    defaultSets: 4,
  ),
  calisthenics(
    label: 'Calisthenics',
    tagline: 'Bodyweight relative strength & bar/floor mastery',
    defaultRestSeconds: 75,
    defaultReps: 10,
    defaultSets: 4,
  ),
  mma(
    label: 'MMA',
    tagline: 'Striking rounds, grappling drills & fight conditioning',
    defaultRestSeconds: 60,
    defaultReps: 10,
    defaultSets: 3,
  );

  const TrainingDiscipline({
    required this.label,
    required this.tagline,
    required this.defaultRestSeconds,
    required this.defaultReps,
    required this.defaultSets,
  });

  final String label;
  final String tagline;
  final int defaultRestSeconds;
  final int defaultReps;
  final int defaultSets;

  static TrainingDiscipline fromLabel(String value) {
    return TrainingDiscipline.values.firstWhere(
      (d) => d.label.toLowerCase() == value.toLowerCase(),
      orElse: () => TrainingDiscipline.athletic,
    );
  }
}

enum EquipmentOption {
  bodyweight('Bodyweight'),
  barbell('Barbell'),
  dumbbells('Dumbbells'),
  kettlebell('Kettlebell'),
  pullUpBar('Pull-Up Bar'),
  bench('Bench'),
  cableBand('Cable / Band'),
  squatRack('Squat Rack'),
  plyoBox('Plyo Box'),
  medicineBall('Medicine Ball'),
  heavyBag('Heavy Bag');

  const EquipmentOption(this.label);

  final String label;
}

enum MuscleGroupFilter {
  fullBody('Full Body'),
  chest('Chest'),
  back('Back'),
  shoulders('Shoulders'),
  arms('Arms'),
  triceps('Triceps'),
  legs('Legs'),
  core('Core');

  const MuscleGroupFilter(this.label);

  final String label;
}

enum InjuryFlag {
  lowerBack('Lower Back'),
  knees('Knees'),
  shoulders('Shoulders'),
  wrists('Wrists'),
  ankles('Ankles');

  const InjuryFlag(this.label);

  final String label;
}

enum ExerciseComplexityTier {
  foundation('foundation', 'Foundation'),
  advanced('advanced', 'Pro / Advanced');

  const ExerciseComplexityTier(this.dbValue, this.label);

  final String dbValue;
  final String label;

  static ExerciseComplexityTier fromDb(String raw) {
    return raw.toLowerCase() == 'advanced'
        ? ExerciseComplexityTier.advanced
        : ExerciseComplexityTier.foundation;
  }
}

@immutable
class ExerciseFormCues {
  const ExerciseFormCues({
    required this.setup,
    required this.execution,
    required this.breathing,
  });

  factory ExerciseFormCues.fromJsonString(String raw, String fallbackDesc) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, dynamic>) {
        final setup = (decoded['setup'] as String?)?.trim() ?? '';
        final execution = (decoded['execution'] as String?)?.trim() ?? '';
        final breathing = (decoded['breathing'] as String?)?.trim() ?? '';
        if (setup.isNotEmpty || execution.isNotEmpty || breathing.isNotEmpty) {
          return ExerciseFormCues(
            setup: setup.isNotEmpty
                ? setup
                : 'Establish a braced neutral spine and athletic stance.',
            execution: execution.isNotEmpty ? execution : fallbackDesc,
            breathing: breathing.isNotEmpty ? breathing : 'Inhale under control on the eccentric; exhale on peak drive.',
          );
        }
      }
    } catch (_) {}
    return ExerciseFormCues(
      setup: 'Establish a braced neutral spine and stable joint alignment.',
      execution: fallbackDesc.isNotEmpty
          ? fallbackDesc
          : 'Move smoothly through full range of motion with controlled tempo.',
      breathing:
          'Inhale on the lowering phase; exhale powerfully through drive.',
    );
  }

  final String setup;
  final String execution;
  final String breathing;
}

@immutable
class ExerciseDemoFrame {
  const ExerciseDemoFrame({
    required this.pose,
    required this.phase,
    required this.label,
    this.imageUrl,
  });

  final String pose;
  final String phase;
  final String label;
  final String? imageUrl;

  static List<ExerciseDemoFrame> listFromJsonString(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List && decoded.isNotEmpty) {
        final frames = <ExerciseDemoFrame>[];
        for (final item in decoded) {
          if (item is Map<String, dynamic>) {
            frames.add(
              ExerciseDemoFrame(
                pose: (item['pose'] as String?) ?? 'squat',
                phase: (item['phase'] as String?) ?? 'start',
                label: (item['label'] as String?) ?? 'POSITION',
                imageUrl: item['imageUrl'] as String?,
              ),
            );
          }
        }
        if (frames.length >= 2) return frames;
      }
    } catch (_) {}
    return const [
      ExerciseDemoFrame(
        pose: 'squat',
        phase: 'start',
        label: '01 // START POSITION',
      ),
      ExerciseDemoFrame(
        pose: 'squat',
        phase: 'end',
        label: '02 // PEAK EXTENSION',
      ),
    ];
  }
}

/// 5-second Pre-Workout Readiness Check input & fatigue classification.
@immutable
class ReadinessCheck {
  const ReadinessCheck({
    required this.sleepQuality,
    required this.muscleSoreness,
    this.recoveryModeAccepted = false,
  });

  /// 1 = Poor (<5h), 5 = Peak (8h+)
  final int sleepQuality;

  /// 1 = Fresh, 5 = Wrecked / heavily sore
  final int muscleSoreness;

  /// Whether the user enabled lower-volume Recovery Mode.
  final bool recoveryModeAccepted;

  /// Composite readiness score from 0 to 100.
  int get readinessScore {
    final sleepScore = (sleepQuality.clamp(1, 5) - 1) * 12.5; // 0..50
    final freshnessScore = (5 - muscleSoreness.clamp(1, 5)) * 12.5; // 0..50
    return (sleepScore + freshnessScore).round().clamp(0, 100);
  }

  /// True when fatigue signals warrant recommending Recovery Mode.
  bool get isFatigued =>
      sleepQuality <= 2 || muscleSoreness >= 4 || readinessScore < 55;

  String get statusLabel {
    if (readinessScore >= 75) return 'PEAK READINESS';
    if (!isFatigued) return 'MODERATE LOAD';
    return 'FATIGUE DETECTED';
  }

  ReadinessCheck copyWith({
    int? sleepQuality,
    int? muscleSoreness,
    bool? recoveryModeAccepted,
  }) {
    return ReadinessCheck(
      sleepQuality: sleepQuality ?? this.sleepQuality,
      muscleSoreness: muscleSoreness ?? this.muscleSoreness,
      recoveryModeAccepted: recoveryModeAccepted ?? this.recoveryModeAccepted,
    );
  }
}

@immutable
class ExerciseItem {
  const ExerciseItem({
    required this.id,
    required this.name,
    required this.description,
    required this.category,
    required this.primaryMuscles,
    required this.secondaryMuscles,
    required this.equipment,
    required this.disciplines,
    required this.contraindicatedInjuries,
    this.wgerId,
    this.complexityTier = ExerciseComplexityTier.foundation,
    this.trackingType = ExerciseTrackingType.weightedReps,
    this.defaultRoundSeconds = 180,
    this.demoFrames = const [
      ExerciseDemoFrame(
        pose: 'squat',
        phase: 'start',
        label: '01 // START POSITION',
      ),
      ExerciseDemoFrame(
        pose: 'squat',
        phase: 'end',
        label: '02 // PEAK EXTENSION',
      ),
    ],
    this.formCues = const ExerciseFormCues(
      setup: 'Establish a braced neutral spine and athletic stance.',
      execution: 'Move smoothly through full range of motion with control.',
      breathing: 'Inhale on eccentric; exhale powerfully through peak drive.',
    ),
  });

  factory ExerciseItem.fromRow(CachedExercise row) {
    return ExerciseItem(
      id: row.id,
      wgerId: row.wgerId,
      name: row.name,
      description: row.description,
      category: row.category,
      primaryMuscles: _decodeStringList(row.primaryMusclesJson),
      secondaryMuscles: _decodeStringList(row.secondaryMusclesJson),
      equipment: _decodeStringList(row.equipmentJson),
      disciplines: _decodeStringList(row.disciplinesJson),
      contraindicatedInjuries: _decodeStringList(
        row.contraindicatedInjuriesJson,
      ),
      complexityTier: ExerciseComplexityTier.fromDb(row.complexityTier),
      trackingType: ExerciseTrackingType.fromDb(row.trackingType),
      defaultRoundSeconds: row.defaultRoundSeconds,
      demoFrames: ExerciseDemoFrame.listFromJsonString(row.demoFramesJson),
      formCues: ExerciseFormCues.fromJsonString(
        row.formCuesJson,
        row.description,
      ),
    );
  }

  final String id;
  final int? wgerId;
  final String name;
  final String description;
  final String category;
  final List<String> primaryMuscles;
  final List<String> secondaryMuscles;
  final List<String> equipment;
  final List<String> disciplines;
  final List<String> contraindicatedInjuries;
  final ExerciseComplexityTier complexityTier;
  final ExerciseTrackingType trackingType;
  final int defaultRoundSeconds;
  final List<ExerciseDemoFrame> demoFrames;
  final ExerciseFormCues formCues;

  bool get isFoundation => complexityTier == ExerciseComplexityTier.foundation;

  /// Clean, scannable plain-English primary muscle label (never raw Latin).
  String get primaryMuscleLabel => MuscleLabelFormatter.toPlainEnglish(
    primaryMuscles.isEmpty ? category : primaryMuscles.first,
    fallbackCategory: category,
  );

  bool get isBodyweightOnly =>
      equipment.isEmpty ||
      (equipment.length == 1 && equipment.first.toLowerCase() == 'bodyweight');

  static List<String> _decodeStringList(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded.map((e) => e.toString()).toList();
      }
    } catch (_) {}
    return const [];
  }
}

@immutable
class PlannedExercise {
  const PlannedExercise({
    required this.exercise,
    required this.targetSets,
    required this.targetReps,
    required this.restSeconds,
    this.roundSeconds,
    this.loadGuidance,
  });

  final ExerciseItem exercise;
  final int targetSets;
  final int targetReps;
  final int restSeconds;
  final int? roundSeconds;
  final String? loadGuidance;
}

@immutable
class GeneratedWorkoutPlan {
  const GeneratedWorkoutPlan({
    required this.title,
    required this.discipline,
    required this.estimatedMinutes,
    required this.recoveryMode,
    required this.readiness,
    required this.selectedEquipment,
    required this.activeInjuries,
    required this.exercises,
    this.programId,
    this.difficultyTier,
    this.enableRoundTimerByDefault = false,
    this.includeAdvanced = false,
  });

  final String title;
  final TrainingDiscipline discipline;
  final int estimatedMinutes;
  final bool recoveryMode;
  final ReadinessCheck readiness;
  final Set<String> selectedEquipment;
  final Set<InjuryFlag> activeInjuries;
  final List<PlannedExercise> exercises;
  final String? programId;
  final String? difficultyTier;
  final bool enableRoundTimerByDefault;
  final bool includeAdvanced;

  int get totalSets => exercises.fold<int>(0, (sum, e) => sum + e.targetSets);
}

@immutable
class ExercisePreviousBest {
  const ExercisePreviousBest({
    required this.bestWeightKg,
    required this.bestReps,
    required this.bestE1rmKg,
    required this.bestVolumeKg,
    required this.bestSetLabel,
    this.headlineWeightKg = 0,
    this.headlineReps = 0,
  });

  const ExercisePreviousBest.none()
    : bestWeightKg = 0,
      bestReps = 0,
      bestE1rmKg = 0,
      bestVolumeKg = 0,
      bestSetLabel = '',
      headlineWeightKg = 0,
      headlineReps = 0;

  final double bestWeightKg;
  final int bestReps;
  final double bestE1rmKg;
  final double bestVolumeKg;
  final String bestSetLabel;
  final double headlineWeightKg;
  final int headlineReps;

  bool get hasHistory => bestReps > 0 || bestWeightKg > 0 || bestE1rmKg > 0;

  String formatForUnit(WeightUnit unit) {
    if (!hasHistory) return '';
    final weight = headlineWeightKg > 0 ? headlineWeightKg : bestWeightKg;
    final reps = headlineReps > 0 ? headlineReps : bestReps;
    if (weight <= 0) {
      return '$reps reps (BW)';
    }
    final setStr = '${UnitConverter.formatWeight(weight, unit)} × $reps';
    if (bestE1rmKg > 0) {
      return '$setStr · e1RM ${UnitConverter.formatE1rm(bestE1rmKg, unit)}';
    }
    return setStr;
  }

  /// Compact single-line tag (e.g. `PREV: 60 KG × 10` or `PREV: 12 REPS`).
  String formatCompactForUnit(
    WeightUnit unit, {
    ExerciseTrackingType trackingType = ExerciseTrackingType.weightedReps,
  }) {
    if (!hasHistory) return '';
    final weight = headlineWeightKg > 0 ? headlineWeightKg : bestWeightKg;
    final reps = headlineReps > 0 ? headlineReps : bestReps;
    if (trackingType == ExerciseTrackingType.timedRounds) {
      final mins = reps ~/ 60;
      final secs = reps % 60;
      return 'PREV: ${mins > 0 ? '$mins:${secs.toString().padLeft(2, '0')}' : '${reps}S'}';
    }
    if (weight <= 0) {
      return 'PREV: $reps REPS';
    }
    return 'PREV: ${UnitConverter.formatWeight(weight, unit).toUpperCase()} × $reps';
  }
}

@immutable
class PrEvaluation {
  const PrEvaluation({required this.isPr, required this.e1rmKg, this.prType});

  final bool isPr;
  final double e1rmKg;
  final String? prType;
}

@immutable
class ActiveSetLog {
  const ActiveSetLog({
    required this.id,
    required this.setNumber,
    required this.targetReps,
    required this.weightKg,
    required this.reps,
    required this.isCompleted,
    this.durationSeconds = 180,
    this.e1rmKg = 0,
    this.isPr = false,
    this.prType,
  });

  final String id;
  final int setNumber;
  final int targetReps;
  final double weightKg;
  final int reps;
  final int durationSeconds;
  final bool isCompleted;
  final double e1rmKg;
  final bool isPr;
  final String? prType;

  ActiveSetLog copyWith({
    double? weightKg,
    int? reps,
    int? durationSeconds,
    bool? isCompleted,
    double? e1rmKg,
    bool? isPr,
    String? prType,
    bool clearPrType = false,
  }) {
    return ActiveSetLog(
      id: id,
      setNumber: setNumber,
      targetReps: targetReps,
      weightKg: weightKg ?? this.weightKg,
      reps: reps ?? this.reps,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      isCompleted: isCompleted ?? this.isCompleted,
      e1rmKg: e1rmKg ?? this.e1rmKg,
      isPr: isPr ?? this.isPr,
      prType: clearPrType ? null : (prType ?? this.prType),
    );
  }
}

@immutable
class ActiveExerciseBlock {
  ActiveExerciseBlock({
    required this.exercise,
    required this.restSeconds,
    required this.previousBest,
    required this.sets,
    required this.swapAlternativesCount,
    this.loadGuidance,
    bool? showWeightColumn,
  }) : showWeightColumn =
           showWeightColumn ??
           (exercise.trackingType == ExerciseTrackingType.weightedReps);

  final ExerciseItem exercise;
  final int restSeconds;
  final ExercisePreviousBest previousBest;
  final List<ActiveSetLog> sets;
  final int swapAlternativesCount;
  final String? loadGuidance;
  final bool showWeightColumn;

  bool get allSetsCompleted =>
      sets.isNotEmpty && sets.every((s) => s.isCompleted);

  ActiveExerciseBlock copyWith({
    ExerciseItem? exercise,
    int? restSeconds,
    ExercisePreviousBest? previousBest,
    List<ActiveSetLog>? sets,
    int? swapAlternativesCount,
    String? loadGuidance,
    bool? showWeightColumn,
  }) {
    return ActiveExerciseBlock(
      exercise: exercise ?? this.exercise,
      restSeconds: restSeconds ?? this.restSeconds,
      previousBest: previousBest ?? this.previousBest,
      sets: sets ?? this.sets,
      swapAlternativesCount:
          swapAlternativesCount ?? this.swapAlternativesCount,
      loadGuidance: loadGuidance ?? this.loadGuidance,
      showWeightColumn: showWeightColumn ?? this.showWeightColumn,
    );
  }
}
