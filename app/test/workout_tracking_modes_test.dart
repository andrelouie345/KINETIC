import 'package:athletic_performance/core/database/app_database.dart';
import 'package:athletic_performance/core/database/database_provider.dart';
import 'package:athletic_performance/core/services/audio_cue_service.dart';
import 'package:athletic_performance/core/theme/app_theme.dart';
import 'package:athletic_performance/features/workouts/application/active_workout_controller.dart';
import 'package:athletic_performance/features/workouts/domain/workout_models.dart';
import 'package:athletic_performance/features/workouts/presentation/active_workout_screen.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';

class _SilentCuePlayer implements AudioCuePlayer {
  @override
  Future<void> play(TimerCue cue) async {}
}

void main() {
  setUpAll(() {
    TestWidgetsFlutterBinding.ensureInitialized();
  });

  test('formats anatomical muscle names into plain-English labels', () {
    expect(
      MuscleLabelFormatter.toPlainEnglish('OBLIQUUS EXTERNUS ABDOMINIS'),
      'Obliques',
    );
    expect(MuscleLabelFormatter.toPlainEnglish('QUADRICEPS FEMORIS'), 'Quads');
    expect(MuscleLabelFormatter.toPlainEnglish('lateral deltoid'), 'Shoulders');
  });

  testWidgets('renders each tracking mode in dark and light themes', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(430, 932);
    tester.view.devicePixelRatio = 1;
    addTearDown(() {
      tester.view.resetPhysicalSize();
      tester.view.resetDevicePixelRatio();
    });

    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        audioCuePlayerProvider.overrideWithValue(_SilentCuePlayer()),
      ],
    );
    addTearDown(container.dispose);

    final exercises = (await db.getAllExercises())
        .map(ExerciseItem.fromRow)
        .toList();
    final modeCases =
        <
          ({
            String exerciseName,
            TrainingDiscipline discipline,
            ExerciseTrackingType trackingType,
          })
        >[
          (
            exerciseName: 'Barbell Bench Press',
            discipline: TrainingDiscipline.lean,
            trackingType: ExerciseTrackingType.weightedReps,
          ),
          (
            exerciseName: 'Standard Push-Ups',
            discipline: TrainingDiscipline.calisthenics,
            trackingType: ExerciseTrackingType.bodyweightReps,
          ),
          (
            exerciseName: 'Shadowboxing (Combos + Head Movement)',
            discipline: TrainingDiscipline.mma,
            trackingType: ExerciseTrackingType.timedRounds,
          ),
        ];

    for (final theme in [AppTheme.dark(), AppTheme.light()]) {
      for (final modeCase in modeCases) {
        final exercise = exercises.firstWhere(
          (item) => item.name == modeCase.exerciseName,
        );
        expect(exercise.trackingType, modeCase.trackingType);

        final plan = GeneratedWorkoutPlan(
          title: '${modeCase.discipline.label} Test',
          discipline: modeCase.discipline,
          estimatedMinutes: 20,
          recoveryMode: false,
          readiness: const ReadinessCheck(sleepQuality: 4, muscleSoreness: 2),
          selectedEquipment: const {'Bodyweight', 'Barbell', 'Bench'},
          activeInjuries: const {},
          exercises: [
            PlannedExercise(
              exercise: exercise,
              targetSets: 3,
              targetReps: 8,
              restSeconds: 60,
            ),
          ],
          enableRoundTimerByDefault:
              modeCase.trackingType == ExerciseTrackingType.timedRounds,
        );
        await container.read(activeWorkoutProvider.notifier).startSession(plan);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(theme: theme, home: const ActiveWorkoutScreen()),
          ),
        );
        await tester.pumpAndSettle();
        await tester.ensureVisible(
          find.byKey(const Key('active_exercise_name_0')),
        );

        expect(
          find.text('PREV BEST: FIRST SESSION · SET YOUR BASELINE'),
          findsNothing,
        );
        expect(find.byKey(const Key('complete_all_sets_0')), findsOneWidget);

        switch (modeCase.trackingType) {
          case ExerciseTrackingType.weightedReps:
            expect(find.byKey(const Key('weight_header_0')), findsOneWidget);
            expect(find.text('REPS'), findsOneWidget);
          case ExerciseTrackingType.bodyweightReps:
            expect(find.byKey(const Key('weight_header_0')), findsNothing);
            expect(find.byKey(const Key('toggle_bw_weight_0')), findsOneWidget);
            expect(find.text('REPS'), findsOneWidget);
          case ExerciseTrackingType.timedRounds:
            expect(find.byKey(const Key('start_round_0_0')), findsOneWidget);
            expect(find.text('DURATION'), findsOneWidget);
            expect(find.text('Start Round'), findsNWidgets(3));
        }
        expect(tester.takeException(), isNull);
      }
    }
  });

  test('editing Set 1 cascades only into unlogged sets', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);
    final container = ProviderContainer(
      overrides: [
        appDatabaseProvider.overrideWithValue(db),
        audioCuePlayerProvider.overrideWithValue(_SilentCuePlayer()),
      ],
    );
    addTearDown(container.dispose);

    final exercise = (await db.getAllExercises())
        .map(ExerciseItem.fromRow)
        .firstWhere((item) => item.name == 'Barbell Bench Press');
    final plan = GeneratedWorkoutPlan(
      title: 'Cascade Test',
      discipline: TrainingDiscipline.lean,
      estimatedMinutes: 20,
      recoveryMode: false,
      readiness: const ReadinessCheck(sleepQuality: 4, muscleSoreness: 2),
      selectedEquipment: const {'Barbell', 'Bench'},
      activeInjuries: const {},
      exercises: [
        PlannedExercise(
          exercise: exercise,
          targetSets: 3,
          targetReps: 8,
          restSeconds: 60,
        ),
      ],
    );
    final notifier = container.read(activeWorkoutProvider.notifier);
    await notifier.startSession(plan);
    await notifier.toggleSetComplete(exerciseIndex: 0, setIndex: 1);

    notifier.updateSetInput(
      exerciseIndex: 0,
      setIndex: 0,
      weightKg: 42.5,
      reps: 10,
    );

    final sets = container.read(activeWorkoutProvider)!.blocks.first.sets;
    expect(sets[0].weightKg, 42.5);
    expect(sets[0].reps, 10);
    expect(sets[1].isCompleted, isTrue);
    expect(sets[1].weightKg, isNot(42.5));
    expect(sets[2].weightKg, 42.5);
    expect(sets[2].reps, 10);
  });
}
