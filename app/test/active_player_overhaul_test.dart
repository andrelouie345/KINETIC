import 'package:athletic_performance/core/database/app_database.dart';
import 'package:athletic_performance/core/database/database_provider.dart';
import 'package:athletic_performance/core/services/audio_cue_service.dart';
import 'package:athletic_performance/core/theme/app_theme.dart';
import 'package:athletic_performance/features/profile/application/user_profile_provider.dart';
import 'package:athletic_performance/features/workouts/application/active_workout_controller.dart';
import 'package:athletic_performance/features/workouts/application/workout_timers_controller.dart';
import 'package:athletic_performance/features/workouts/domain/workout_models.dart';
import 'package:athletic_performance/features/workouts/presentation/active_workout_screen.dart';
import 'package:drift/drift.dart' as drift;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

class _SilentCuePlayer implements AudioCuePlayer {
  @override
  Future<void> play(TimerCue cue) async {}
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('Authentic Discipline Pools & Plain-English Muscle Labels', () {
    test(
      'catalog exposes zero Latin muscle labels and authentic discipline pools',
      () async {
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);

        final rows = await db.getAllExercises();
        final catalog = rows.map(ExerciseItem.fromRow).toList();

        const forbiddenLatin = [
          'pectoralis',
          'latissimus',
          'quadriceps',
          'biceps femoris',
          'gluteus',
          'deltoid',
          'obliquus',
          'rectus abdominis',
          'erector spinae',
          'gastrocnemius',
          'trapezius',
        ];

        for (final ex in catalog) {
          final label = ex.primaryMuscleLabel.toLowerCase();
          for (final latin in forbiddenLatin) {
            expect(
              label.contains(latin),
              isFalse,
              reason: '${ex.name} exposed Latin muscle label "$label"',
            );
          }
        }

        // Lean / Bodybuilding commercial gym pool
        final leanFoundation = catalog
            .where((e) => e.isFoundation && e.disciplines.contains('Lean'))
            .toList();
        expect(leanFoundation.length, greaterThanOrEqualTo(8));
        expect(
          leanFoundation.any((e) => e.name == 'Barbell Bench Press'),
          isTrue,
        );
        expect(leanFoundation.any((e) => e.name == 'Lat Pulldown'), isTrue);
        expect(
          leanFoundation.any(
            (e) => e.trackingType == ExerciseTrackingType.weightedReps,
          ),
          isTrue,
        );

        // Calisthenics bodyweight pool
        final calFoundation = catalog
            .where(
              (e) => e.isFoundation && e.disciplines.contains('Calisthenics'),
            )
            .toList();
        expect(calFoundation.length, greaterThanOrEqualTo(8));
        expect(
          calFoundation.every(
            (e) => e.trackingType == ExerciseTrackingType.bodyweightReps,
          ),
          isTrue,
        );

        // MMA pool includes authentic timed_rounds striking/grappling drills
        final mmaFoundation = catalog
            .where((e) => e.isFoundation && e.disciplines.contains('MMA'))
            .toList();
        expect(mmaFoundation.length, greaterThanOrEqualTo(8));
        expect(
          mmaFoundation
              .where((e) => e.trackingType == ExerciseTrackingType.timedRounds)
              .length,
          greaterThanOrEqualTo(4),
        );
        expect(
          mmaFoundation.any((e) => e.name.contains('Shadowboxing')),
          isTrue,
        );
        expect(
          mmaFoundation.any((e) => e.name.contains('Sprawl-to-Shot')),
          isTrue,
        );
      },
    );
  });

  group('Active Workout Player Overhaul — Dark & Light Theme Verification', () {
    for (final mode in [ThemeMode.dark, ThemeMode.light]) {
      testWidgets(
        'renders all 3 adaptive logging modes, auto-cascade, Complete All, and compact Prev tag in ${mode.name} mode',
        (WidgetTester tester) async {
          tester.view.physicalSize = const Size(430, 932);
          tester.view.devicePixelRatio = 1.0;
          addTearDown(() {
            tester.view.resetPhysicalSize();
            tester.view.resetDevicePixelRatio();
          });

          final db = AppDatabase(NativeDatabase.memory());
          addTearDown(db.close);

          final catalog = (await db.getAllExercises())
              .map(ExerciseItem.fromRow)
              .toList();

          final bench = catalog.firstWhere(
            (e) => e.name == 'Barbell Bench Press',
          );
          final pushUps = catalog.firstWhere(
            (e) => e.name == 'Standard Push-Ups',
          );
          final shadowboxing = catalog.firstWhere(
            (e) => e.name.contains('Shadowboxing'),
          );

          // Seed a prior workout set ONLY for Barbell Bench Press (60 kg × 10)
          // so Push-Ups and Shadowboxing have zero history (no baseline banner).
          const priorWorkoutId = 'prior-workout-bench';
          await db.upsertWorkout(
            LocalWorkoutsCompanion.insert(
              id: priorWorkoutId,
              userId: 'local-athlete',
              title: 'Prior Push Session',
              discipline: const drift.Value('Lean'),
            ),
          );
          await db.upsertWorkoutSet(
            LocalWorkoutSetsCompanion.insert(
              id: 'prior-set-bench-1',
              workoutId: priorWorkoutId,
              userId: 'local-athlete',
              exerciseId: bench.id,
              setNumber: 1,
              reps: 10,
              weightKg: const drift.Value(60),
              e1rmKg: const drift.Value(80),
            ),
          );

          final mixedPlan = GeneratedWorkoutPlan(
            title: 'Adaptive 3-Mode Verification',
            discipline: TrainingDiscipline.mma,
            estimatedMinutes: 30,
            recoveryMode: false,
            readiness: const ReadinessCheck(sleepQuality: 4, muscleSoreness: 2),
            selectedEquipment: const {
              'Bodyweight',
              'Barbell',
              'Bench',
              'Pull-Up Bar',
            },
            activeInjuries: const {},
            exercises: [
              PlannedExercise(
                exercise: bench,
                targetSets: 3,
                targetReps: 10,
                restSeconds: 75,
              ),
              PlannedExercise(
                exercise: pushUps,
                targetSets: 3,
                targetReps: 12,
                restSeconds: 60,
              ),
              PlannedExercise(
                exercise: shadowboxing,
                targetSets: 3,
                targetReps: 180,
                restSeconds: 60,
              ),
            ],
          );

          final container = ProviderContainer(
            overrides: [
              appDatabaseProvider.overrideWithValue(db),
              audioCuePlayerProvider.overrideWithValue(_SilentCuePlayer()),
              skipOnboardingGateProvider.overrideWithValue(true),
            ],
          );
          addTearDown(container.dispose);

          await container
              .read(activeWorkoutProvider.notifier)
              .startSession(mixedPlan);

          await tester.pumpWidget(
            UncontrolledProviderScope(
              container: container,
              child: MaterialApp(
                theme: AppTheme.light(),
                darkTheme: AppTheme.dark(),
                themeMode: mode,
                home: const ActiveWorkoutScreen(),
              ),
            ),
          );
          await tester.pumpAndSettle();

          // 1. Compact single-line PREV tag shown ONLY for Bench Press; hidden for Push-Ups & Shadowboxing
          expect(find.byKey(const Key('prev_best_0')), findsOneWidget);
          expect(
            tester.widget<Text>(find.byKey(const Key('prev_best_0'))).data,
            equals('PREV: 60 KG × 10'),
          );
          expect(find.byKey(const Key('prev_best_1')), findsNothing);
          expect(find.byKey(const Key('prev_best_2')), findsNothing);
          expect(find.textContaining('FIRST SESSION'), findsNothing);

          // 2. Mode A (`weighted_reps`) Auto-Cascade: tap Set 1 +2.5 kg -> Sets 1, 2, 3 all become 62.5
          expect(find.byKey(const Key('weight_header_0')), findsOneWidget);
          await tester.tap(find.byKey(const Key('weight_inc_0_0')));
          await tester.pumpAndSettle();

          final benchSetsAfterInc = container
              .read(activeWorkoutProvider)!
              .blocks[0]
              .sets;
          expect(benchSetsAfterInc[0].weightKg, 62.5);
          expect(benchSetsAfterInc[1].weightKg, 62.5);
          expect(benchSetsAfterInc[2].weightKg, 62.5);

          // 3. 1-tap Complete All logs all 3 Bench sets & triggers auto-rest
          final playerScroll = find
              .descendant(
                of: find.byKey(const Key('active_workout_scroll_view')),
                matching: find.byType(Scrollable),
              )
              .first;
          final completeAll0 = find.byKey(const Key('complete_all_sets_0'));
          await tester.scrollUntilVisible(
            completeAll0,
            150,
            scrollable: playerScroll,
          );
          await tester.ensureVisible(completeAll0);
          await tester.pumpAndSettle();
          await tester.tap(completeAll0);
          await tester.pump(const Duration(milliseconds: 250));

          expect(
            container.read(activeWorkoutProvider)!.blocks[0].allSetsCompleted,
            isTrue,
          );
          expect(find.byKey(const Key('auto_rest_dock')), findsOneWidget);

          // 4. Mode B (`bodyweight_reps`): Weight column hidden by default, revealed via `+ WEIGHT` chip
          final bwToggle = find.byKey(const Key('toggle_bw_weight_1'));
          await tester.scrollUntilVisible(
            bwToggle,
            200,
            scrollable: playerScroll,
          );
          await tester.ensureVisible(bwToggle);
          await tester.pumpAndSettle();
          expect(find.byKey(const Key('weight_header_1')), findsNothing);

          await tester.tap(bwToggle);
          await tester.pumpAndSettle();
          expect(find.byKey(const Key('weight_header_1')), findsOneWidget);

          // 5. Mode C (`timed_rounds`): Shows 3 × 3:00 and 1-tap `Start Round` launches MMA Round Timer
          final startRoundBtn = find.byKey(const Key('start_round_2_0'));
          await tester.scrollUntilVisible(
            startRoundBtn,
            220,
            scrollable: playerScroll,
          );
          await tester.ensureVisible(startRoundBtn);
          await tester.pumpAndSettle();
          expect(find.byKey(const Key('round_dur_value_2_0')), findsOneWidget);

          await tester.tap(startRoundBtn);
          await tester.pump(const Duration(milliseconds: 200));

          final timerState = container.read(workoutTimersProvider);
          expect(timerState.isRoundRunning, isTrue);
          expect(timerState.roundPhase, RoundTimerPhase.fight);
          expect(timerState.roundDurationSeconds, 180);
          expect(container.read(activeWorkoutProvider)!.showRoundTimer, isTrue);

          // Cleanly stop timers before test teardown
          container.read(workoutTimersProvider.notifier).stopAll();
        },
      );
    }
  });
}
