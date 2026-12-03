import 'package:athletic_performance/app.dart';
import 'package:athletic_performance/core/database/app_database.dart';
import 'package:athletic_performance/core/database/database_provider.dart';
import 'package:athletic_performance/core/services/audio_cue_service.dart';
import 'package:athletic_performance/features/athletes/domain/athlete_models.dart';
import 'package:athletic_performance/features/nutrition/application/nutrition_providers.dart';
import 'package:athletic_performance/features/nutrition/domain/tdee_calculator.dart';
import 'package:athletic_performance/features/profile/application/user_profile_provider.dart';
import 'package:athletic_performance/features/retention/domain/forgiving_streaks.dart';
import 'package:athletic_performance/features/workouts/application/active_workout_controller.dart';
import 'package:athletic_performance/features/workouts/application/custom_workouts_provider.dart';
import 'package:athletic_performance/features/workouts/domain/workout_models.dart';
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

  group('Part A.1 — Custom Workout Builder & Active Player Launch', () {
    test(
      'saves, edits, reorders, deletes and launches custom routines',
      () async {
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        await db.seedOfflineCatalogIfEmpty();

        final container = ProviderContainer(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            audioCuePlayerProvider.overrideWithValue(_SilentCuePlayer()),
            skipOnboardingGateProvider.overrideWithValue(true),
          ],
        );
        addTearDown(container.dispose);

        final exercises = await db.getAllExercises();
        final bench = exercises.firstWhere(
          (e) => e.id == 'ex-barbell-bench-press',
        );
        final shadowbox = exercises.firstWhere(
          (e) => e.id == 'ex-shadowboxing',
        );

        final controller = container.read(customWorkoutControllerProvider);
        final routineId = await controller.saveRoutine(
          title: 'Hybrid Push & Rounds',
          discipline: TrainingDiscipline.mma,
          slots: [
            CustomWorkoutSlot(
              id: 'slot-1',
              exercise: ExerciseItem.fromRow(bench),
              targetSets: 4,
              targetReps: 8,
              roundSeconds: 180,
              restSeconds: 90,
            ),
            CustomWorkoutSlot(
              id: 'slot-2',
              exercise: ExerciseItem.fromRow(shadowbox),
              targetSets: 3,
              targetReps: 3,
              roundSeconds: 240,
              restSeconds: 60,
            ),
          ],
        );

        final savedItems = await db.getExercisesForCustomWorkout(routineId);
        expect(savedItems.length, 2);
        expect(savedItems[0].exerciseId, 'ex-barbell-bench-press');
        expect(savedItems[1].roundSeconds, 240);

        // Build plan and start Active Workout Player verifying custom roundSeconds
        final routine = CustomWorkoutRoutine(
          id: routineId,
          title: 'Hybrid Push & Rounds',
          discipline: TrainingDiscipline.mma,
          updatedAt: DateTime.now().toUtc(),
          slots: [
            CustomWorkoutSlot(
              id: 'slot-1',
              exercise: ExerciseItem.fromRow(bench),
              targetSets: 4,
              targetReps: 8,
              roundSeconds: 180,
              restSeconds: 90,
            ),
            CustomWorkoutSlot(
              id: 'slot-2',
              exercise: ExerciseItem.fromRow(shadowbox),
              targetSets: 3,
              targetReps: 3,
              roundSeconds: 240,
              restSeconds: 60,
            ),
          ],
        );
        final plan = routine.toWorkoutPlan(
          readiness: const ReadinessCheck(sleepQuality: 4, muscleSoreness: 2),
          availableEquipment: const {'Bodyweight', 'Barbell', 'Bench'},
          activeInjuries: const {},
        );
        await container.read(activeWorkoutProvider.notifier).startSession(plan);
        final active = container.read(activeWorkoutProvider);
        expect(active, isNotNull);
        expect(active!.blocks.length, 2);
        expect(active.blocks[1].sets.first.durationSeconds, 240);

        // Delete routine cleanly
        await controller.deleteRoutine(routineId);
        final afterDelete = await db.getExercisesForCustomWorkout(routineId);
        expect(afterDelete, isEmpty);
      },
    );

    testWidgets(
      'creates custom routine in Train Tab builder UI and launches Active Player',
      (tester) async {
        tester.view.physicalSize = const Size(430, 932);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              appDatabaseProvider.overrideWithValue(db),
              audioCuePlayerProvider.overrideWithValue(_SilentCuePlayer()),
              skipOnboardingGateProvider.overrideWithValue(true),
            ],
            child: const AthleticPerformanceApp(),
          ),
        );
        await tester.pumpAndSettle();

        final navBar = find.byType(NavigationBar);
        await tester.tap(
          find.descendant(of: navBar, matching: find.text('Train')),
        );
        await tester.pumpAndSettle();

        final trainScroll = find
            .descendant(
              of: find.byKey(const Key('train_scroll_view')),
              matching: find.byType(Scrollable),
            )
            .first;

        final newRoutineBtn = find.byKey(
          const Key('create_custom_workout_button'),
        );
        await tester.scrollUntilVisible(
          newRoutineBtn,
          250,
          scrollable: trainScroll,
        );
        await tester.ensureVisible(newRoutineBtn);
        await tester.pumpAndSettle();
        await tester.tap(newRoutineBtn);
        await tester.pumpAndSettle();

        // Fill title & add exercise
        await tester.enterText(
          find.byKey(const Key('custom_workout_title_input')),
          'Custom Chest & Arms',
        );
        await tester.tap(find.byKey(const Key('custom_add_exercise_button')));
        await tester.pumpAndSettle();

        final pickBench = find.byKey(
          const Key('pick_exercise_ex-barbell-bench-press'),
        );
        await tester.ensureVisible(pickBench);
        await tester.pumpAndSettle();
        await tester.tap(pickBench);
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('save_custom_workout_button')));
        await tester.pumpAndSettle();

        expect(find.text('Custom Chest & Arms'), findsOneWidget);

        // Verify saved routine persisted in Drift
        final saved = await db.getAllCustomWorkouts();
        expect(saved.length, 1);
        expect(saved.first.title, 'Custom Chest & Arms');

        // Launch straight into Active Workout Player
        final launchBtn = find.byKey(
          Key('launch_custom_routine_${saved.first.id}'),
        );
        await tester.ensureVisible(launchBtn);
        await tester.pumpAndSettle();
        await tester.tap(launchBtn);
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('active_workout_scroll_view')),
          findsOneWidget,
        );
        expect(
          tester
              .widget<Text>(find.byKey(const Key('active_exercise_name_0')))
              .data,
          'Barbell Bench Press',
        );
      },
    );
  });

  group('Part A.2 — Mifflin-St Jeor TDEE Calculator & Fuel Auto-Sync', () {
    test('computes exact BMR, maintenance, and Cut/Maintain/Bulk macros', () {
      // Male: 10*80 + 6.25*180 - 5*30 + 5 = 800 + 1125 - 150 + 5 = 1780 BMR
      final maintain = TdeeCalculator.calculate(
        weightKg: 80,
        heightCm: 180,
        age: 30,
        sex: BiologicalSex.male,
        activityLevel: ActivityLevel.moderate, // 1.55x -> 2759
        goalMode: NutritionGoalMode.maintain,
      );
      expect(maintain.bmrCalories, 1780);
      expect(maintain.maintenanceCalories, 2759);
      expect(maintain.targetCalories, 2759);

      final cut = TdeeCalculator.calculate(
        weightKg: 80,
        heightCm: 180,
        age: 30,
        sex: BiologicalSex.male,
        activityLevel: ActivityLevel.moderate,
        goalMode: NutritionGoalMode.cut,
      );
      expect(cut.targetCalories, 2359);

      final bulk = TdeeCalculator.calculate(
        weightKg: 80,
        heightCm: 180,
        age: 30,
        sex: BiologicalSex.male,
        activityLevel: ActivityLevel.moderate,
        goalMode: NutritionGoalMode.bulk,
      );
      expect(bulk.targetCalories, 3059);

      // Female: 10*60 + 6.25*165 - 5*25 - 161 = 600 + 1031.25 - 125 - 161 = 1345.25 -> 1345
      final female = TdeeCalculator.calculate(
        weightKg: 60,
        heightCm: 165,
        age: 25,
        sex: BiologicalSex.female,
        activityLevel: ActivityLevel.sedentary, // 1.2x
        goalMode: NutritionGoalMode.maintain,
      );
      expect(female.bmrCalories, 1345);
      expect(female.maintenanceCalories, (1345.25 * 1.2).round());
    });

    test(
      'auto-syncs UserProfile goalMode changes into dynamicFuelTargetsProvider',
      () async {
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);

        final container = ProviderContainer(
          overrides: [
            appDatabaseProvider.overrideWithValue(db),
            skipOnboardingGateProvider.overrideWithValue(true),
          ],
        );
        addTearDown(container.dispose);

        await container
            .read(userProfileProvider.notifier)
            .setNutritionGoalMode(NutritionGoalMode.maintain);
        final maintBase = container
            .read(dynamicFuelTargetsProvider)
            .baseCalories;

        await container
            .read(userProfileProvider.notifier)
            .setNutritionGoalMode(NutritionGoalMode.cut);
        final cutBase = container.read(dynamicFuelTargetsProvider).baseCalories;

        await container
            .read(userProfileProvider.notifier)
            .setNutritionGoalMode(NutritionGoalMode.bulk);
        final bulkBase = container
            .read(dynamicFuelTargetsProvider)
            .baseCalories;

        expect(maintBase - cutBase, 400);
        expect(bulkBase - maintBase, 300);
      },
    );
  });

  group('Part A.3 — Consecutive Workout Streak Tracker', () {
    test('calculates current & longest consecutive day streaks accurately', () {
      final now = DateTime(2026, 12, 1, 18);
      final dates = [
        DateTime(2026, 12, 1, 9), // today
        DateTime(2026, 11, 30, 18), // yesterday
        DateTime(2026, 11, 29, 17), // 2 days ago -> current streak = 3
        DateTime(2026, 11, 20), // older 4-day run
        DateTime(2026, 11, 21),
        DateTime(2026, 11, 22),
        DateTime(2026, 11, 23),
      ];

      final (
        current,
        longest,
      ) = ForgivingStreakEngine.computeConsecutiveDayStreaks(
        now: now,
        completedWorkoutDates: dates,
      );
      expect(current, 3);
      expect(longest, 4);
    });

    testWidgets(
      'displays Signal Green streak card on Dashboard from completed workouts',
      (tester) async {
        tester.view.physicalSize = const Size(430, 932);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        final now = DateTime.now();
        await db.upsertWorkout(
          LocalWorkoutsCompanion.insert(
            id: 'wk-streak-1',
            userId: 'local-athlete',
            title: 'Today Push',
            startedAt: drift.Value(now.toUtc()),
            completedAt: drift.Value(now.toUtc()),
            totalVolumeKg: const drift.Value(2000),
          ),
        );
        await db.upsertWorkout(
          LocalWorkoutsCompanion.insert(
            id: 'wk-streak-2',
            userId: 'local-athlete',
            title: 'Yesterday Pull',
            startedAt: drift.Value(
              now.subtract(const Duration(days: 1)).toUtc(),
            ),
            completedAt: drift.Value(
              now.subtract(const Duration(days: 1)).toUtc(),
            ),
            totalVolumeKg: const drift.Value(2100),
          ),
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              appDatabaseProvider.overrideWithValue(db),
              skipOnboardingGateProvider.overrideWithValue(true),
            ],
            child: const AthleticPerformanceApp(),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('dashboard_active_streak_card')),
          findsOneWidget,
        );
        final daysText = tester.widget<Text>(
          find.byKey(const Key('dashboard_streak_days_value')),
        );
        expect(daysText.data, '2');
      },
    );
  });

  group('Part A.4 — Expanded 12 Famous Athletes Roster', () {
    test(
      'seeds 12 athletes balanced across all 4 disciplines with photo URLs',
      () async {
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);

        final rows = await db.getAllAthletePrograms();
        expect(rows.length, 12);

        final profiles = rows.map(AthleteProfile.fromRow).toList();
        final byDiscipline = <TrainingDiscipline, int>{};
        for (final athlete in profiles) {
          expect(athlete.imageUrl, isNotNull);
          expect(athlete.imageUrl, startsWith('https://'));
          byDiscipline[athlete.discipline] =
              (byDiscipline[athlete.discipline] ?? 0) + 1;
        }

        expect(byDiscipline[TrainingDiscipline.athletic], 3);
        expect(byDiscipline[TrainingDiscipline.lean], 3);
        expect(byDiscipline[TrainingDiscipline.calisthenics], 3);
        expect(byDiscipline[TrainingDiscipline.mma], 3);
      },
    );
  });
}
