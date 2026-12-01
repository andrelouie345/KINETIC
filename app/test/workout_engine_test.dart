import 'package:athletic_performance/core/database/app_database.dart';
import 'package:athletic_performance/core/services/audio_cue_service.dart';
import 'package:athletic_performance/features/workouts/application/workout_timers_controller.dart';
import 'package:athletic_performance/features/workouts/domain/workout_generator.dart';
import 'package:athletic_performance/features/workouts/domain/workout_models.dart';
import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _RecordingAudioCuePlayer implements AudioCuePlayer {
  final List<TimerCue> played = <TimerCue>[];

  @override
  Future<void> play(TimerCue cue) async {
    played.add(cue);
  }
}

void main() {
  late AppDatabase db;
  late List<ExerciseItem> catalog;

  setUp(() async {
    db = AppDatabase(NativeDatabase.memory());
    final rows = await db.getAllExercises();
    catalog = rows.map(ExerciseItem.fromRow).toList();
  });

  tearDown(() async {
    await db.close();
  });

  group('Goal-Based Workout Generator & Readiness Check', () {
    test('respects discipline, equipment, time limit, and injury flags', () {
      final plan = WorkoutEngine.generate(
        catalog: catalog,
        discipline: TrainingDiscipline.calisthenics,
        availableEquipment: const {'Bodyweight', 'Pull-Up Bar'},
        timeLimitMinutes: 30,
        injuryFlags: const {InjuryFlag.shoulders, InjuryFlag.wrists},
        readiness: const ReadinessCheck(sleepQuality: 4, muscleSoreness: 2),
      );

      expect(plan.exercises, isNotEmpty);
      expect(plan.recoveryMode, isFalse);
      for (final slot in plan.exercises) {
        final ex = slot.exercise;
        expect(
          ex.contraindicatedInjuries.contains('Shoulders'),
          isFalse,
          reason: '${ex.name} should be excluded for shoulder injury',
        );
        expect(
          ex.contraindicatedInjuries.contains('Wrists'),
          isFalse,
          reason: '${ex.name} should be excluded for wrist injury',
        );
        expect(
          ex.isBodyweightOnly ||
              ex.equipment.every(
                (req) => req == 'Bodyweight' || req == 'Pull-Up Bar',
              ),
          isTrue,
          reason: '${ex.name} requires unavailable equipment ${ex.equipment}',
        );
      }
    });

    test('readiness fatigue flags Recovery Mode and cuts set volume', () {
      const fresh = ReadinessCheck(sleepQuality: 5, muscleSoreness: 1);
      const fatigued = ReadinessCheck(
        sleepQuality: 2,
        muscleSoreness: 5,
        recoveryModeAccepted: true,
      );

      expect(fresh.isFatigued, isFalse);
      expect(fatigued.isFatigued, isTrue);

      final normalPlan = WorkoutEngine.generate(
        catalog: catalog,
        discipline: TrainingDiscipline.athletic,
        availableEquipment: const {
          'Bodyweight',
          'Barbell',
          'Dumbbells',
          'Bench',
          'Squat Rack',
        },
        timeLimitMinutes: 45,
        injuryFlags: const {},
        readiness: fresh,
      );

      final recoveryPlan = WorkoutEngine.generate(
        catalog: catalog,
        discipline: TrainingDiscipline.athletic,
        availableEquipment: const {
          'Bodyweight',
          'Barbell',
          'Dumbbells',
          'Bench',
          'Squat Rack',
        },
        timeLimitMinutes: 45,
        injuryFlags: const {},
        readiness: fatigued,
      );

      expect(recoveryPlan.recoveryMode, isTrue);
      expect(recoveryPlan.totalSets, lessThan(normalPlan.totalSets));
      expect(
        recoveryPlan.exercises.first.restSeconds,
        greaterThan(normalPlan.exercises.first.restSeconds),
      );
    });
  });

  group('1-Tap Same-Muscle Swap & PR Engine', () {
    test(
      'swap finds alternative exercises sharing the same primary muscle',
      () {
        final squat = catalog.firstWhere(
          (e) => e.id == 'ex-barbell-back-squat',
        );
        final swaps = WorkoutEngine.findSameMuscleSwaps(
          current: squat,
          catalog: catalog,
          excludeExerciseIds: {squat.id},
          availableEquipment: const {
            'Bodyweight',
            'Dumbbells',
            'Bench',
            'Kettlebell',
          },
          activeInjuries: const {InjuryFlag.lowerBack},
        );

        expect(swaps, isNotEmpty);
        for (final alt in swaps) {
          final sharesPrimary = alt.primaryMuscles.any(
            (m) => squat.primaryMuscles.contains(m),
          );
          expect(sharesPrimary, isTrue);
          expect(alt.contraindicatedInjuries.contains('Lower Back'), isFalse);
        }
      },
    );

    test('PR engine detects new e1RM, weight, and bodyweight rep PRs', () {
      const priorBest = ExercisePreviousBest(
        bestWeightKg: 100,
        bestReps: 5,
        bestE1rmKg: 116.67,
        bestVolumeKg: 500,
        bestSetLabel: '100 kg × 5',
      );

      final notPr = WorkoutEngine.evaluateSetPr(
        weightKg: 95,
        reps: 5,
        benchmark: priorBest,
      );
      expect(notPr.isPr, isFalse);

      final newE1rmPr = WorkoutEngine.evaluateSetPr(
        weightKg: 105,
        reps: 5,
        benchmark: priorBest,
      );
      expect(newE1rmPr.isPr, isTrue);
      expect(newE1rmPr.prType, 'e1rm');
      expect(newE1rmPr.e1rmKg, 122.5);

      const bwPrior = ExercisePreviousBest(
        bestWeightKg: 0,
        bestReps: 10,
        bestE1rmKg: 0,
        bestVolumeKg: 0,
        bestSetLabel: '10 reps (BW)',
      );
      final bwPr = WorkoutEngine.evaluateSetPr(
        weightKg: 0,
        reps: 12,
        benchmark: bwPrior,
      );
      expect(bwPr.isPr, isTrue);
      expect(bwPr.prType, 'reps');
    });
  });

  group('Discipline-Specific Timers & Audio Cues', () {
    test('auto-rest countdown plays 3-2-1 ticks and completion cue', () {
      final cueRecorder = _RecordingAudioCuePlayer();
      final container = ProviderContainer(
        overrides: [audioCuePlayerProvider.overrideWithValue(cueRecorder)],
      );
      addTearDown(container.dispose);

      final notifier = container.read(workoutTimersProvider.notifier);
      notifier.startRest(4);

      expect(container.read(workoutTimersProvider).restRemainingSeconds, 4);
      notifier.tickOneSecond(); // 3 -> tick
      notifier.tickOneSecond(); // 2 -> tick
      notifier.tickOneSecond(); // 1 -> tick
      notifier.tickOneSecond(); // 0 -> complete

      expect(container.read(workoutTimersProvider).hasActiveRest, isFalse);
      expect(cueRecorder.played, [
        TimerCue.restCountdownTick,
        TimerCue.restCountdownTick,
        TimerCue.restCountdownTick,
        TimerCue.restComplete,
      ]);
    });

    test('MMA round timer supports 3/5 min rounds, 10s clapper, and bells', () {
      final cueRecorder = _RecordingAudioCuePlayer();
      final container = ProviderContainer(
        overrides: [audioCuePlayerProvider.overrideWithValue(cueRecorder)],
      );
      addTearDown(container.dispose);

      final notifier = container.read(workoutTimersProvider.notifier);
      notifier.configureRoundMinutes(5);
      notifier.configureTotalRounds(2);
      expect(container.read(workoutTimersProvider).roundRemainingSeconds, 300);

      notifier.configureRoundMinutes(3);
      expect(container.read(workoutTimersProvider).roundRemainingSeconds, 180);

      notifier.startOrResumeRoundTimer();
      expect(cueRecorder.played.last, TimerCue.roundStartBell);

      // Advance 170 seconds -> 10 seconds remaining triggers 10s clapper
      for (var i = 0; i < 170; i++) {
        notifier.tickOneSecond();
      }
      expect(container.read(workoutTimersProvider).roundRemainingSeconds, 10);
      expect(cueRecorder.played.last, TimerCue.tenSecondClapper);

      // Advance final 10 seconds -> round end bell + corner rest
      for (var i = 0; i < 10; i++) {
        notifier.tickOneSecond();
      }
      expect(
        container.read(workoutTimersProvider).roundPhase,
        RoundTimerPhase.cornerRest,
      );
      expect(cueRecorder.played.last, TimerCue.roundEndBell);

      // Complete 60s corner rest -> Round 2 start bell
      for (var i = 0; i < 60; i++) {
        notifier.tickOneSecond();
      }
      final state = container.read(workoutTimersProvider);
      expect(state.roundPhase, RoundTimerPhase.fight);
      expect(state.currentRound, 2);
      expect(cueRecorder.played.last, TimerCue.roundStartBell);
    });
  });
}
