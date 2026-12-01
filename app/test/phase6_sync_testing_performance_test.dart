import 'dart:typed_data';

import 'package:athletic_performance/app.dart';
import 'package:athletic_performance/core/database/app_database.dart';
import 'package:athletic_performance/core/database/database_provider.dart';
import 'package:athletic_performance/core/services/audio_cue_service.dart';
import 'package:athletic_performance/core/services/media_precache_service.dart';
import 'package:athletic_performance/core/sync/offline_sync_service.dart';
import 'package:athletic_performance/core/theme/app_theme.dart';
import 'package:athletic_performance/core/utils/unit_converter.dart';
import 'package:athletic_performance/features/athletes/domain/athlete_models.dart';
import 'package:athletic_performance/features/nutrition/data/nutrition_repository.dart';
import 'package:athletic_performance/features/nutrition/domain/fuel_train_bridge.dart';
import 'package:athletic_performance/features/nutrition/domain/nutrition_models.dart';
import 'package:athletic_performance/features/nutrition/presentation/widgets/quick_tweak_sheet.dart';
import 'package:athletic_performance/features/onboarding/presentation/onboarding_screen.dart';
import 'package:athletic_performance/features/profile/application/user_profile_provider.dart';
import 'package:athletic_performance/features/sharing/domain/muscle_load_calculator.dart';
import 'package:athletic_performance/features/sharing/presentation/widgets/body_silhouette_svg.dart';
import 'package:athletic_performance/features/workouts/application/active_workout_controller.dart';
import 'package:athletic_performance/features/workouts/application/workout_timers_controller.dart';
import 'package:athletic_performance/features/workouts/domain/workout_generator.dart';
import 'package:athletic_performance/features/workouts/domain/workout_models.dart';
import 'package:athletic_performance/features/workouts/presentation/active_workout_screen.dart';
import 'package:drift/drift.dart' as drift;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _SilentCuePlayer implements AudioCuePlayer {
  @override
  Future<void> play(TimerCue cue) async {}
}

class _FakeSyncGateway implements SyncRemoteGateway {
  _FakeSyncGateway({
    this.userId,
    this.failuresRemainingByKey = const {},
    this.remoteUpdatedAtByKey = const {},
  }) : _failuresLeft = Map<String, int>.from(failuresRemainingByKey);

  String? userId;
  final Map<String, int> failuresRemainingByKey;
  final Map<String, int> _failuresLeft;
  final Map<String, DateTime> remoteUpdatedAtByKey;
  final List<({String table, Map<String, dynamic> payload})> upserted = [];

  @override
  String? get authenticatedUserId => userId;

  @override
  Future<DateTime?> fetchRemoteUpdatedAt({
    required String table,
    required String id,
  }) async {
    return remoteUpdatedAtByKey['$table:$id'];
  }

  @override
  Future<void> upsertRecord({
    required String table,
    required Map<String, dynamic> payload,
    String? onConflict,
  }) async {
    final key = '$table:${payload['id']}';
    final left = _failuresLeft[key] ?? 0;
    if (left > 0) {
      _failuresLeft[key] = left - 1;
      throw StateError('Simulated transient gym Wi-Fi drop for $key');
    }
    upserted.add((table: table, payload: Map<String, dynamic>.from(payload)));
  }
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('Phase 6: Resilient Offline Sync, Retry, LWW & Guest Migration', () {
    test('retries transient failures with exponential backoff and resolves LWW conflicts', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final baseTime = DateTime.utc(2026, 11, 28, 12);
      // Workout A: fails twice transiently -> succeeds on 3rd attempt
      await db.upsertWorkout(
        LocalWorkoutsCompanion.insert(
          id: 'wk-retry',
          userId: 'user-123',
          title: 'Basement Squat Session',
          completedAt: drift.Value(baseTime),
          updatedAt: drift.Value(baseTime),
        ),
      );
      // Workout B: remote has newer timestamp -> Remote wins (LWW)
      await db.upsertWorkout(
        LocalWorkoutsCompanion.insert(
          id: 'wk-remote-newer',
          userId: 'user-123',
          title: 'Stale Local Copy',
          completedAt: drift.Value(baseTime),
          updatedAt: drift.Value(baseTime),
        ),
      );

      final recordedDelays = <Duration>[];
      final gateway = _FakeSyncGateway(
        userId: 'user-123',
        failuresRemainingByKey: const {'workouts:wk-retry': 2},
        remoteUpdatedAtByKey: {
          'workouts:wk-remote-newer': baseTime.add(const Duration(minutes: 5)),
        },
      );

      final syncService = OfflineSyncService(
        db: db,
        gateway: gateway,
        retryPolicy: const ExponentialRetryPolicy(
          baseDelay: Duration(milliseconds: 250),
        ),
        delayFn: (d) async => recordedDelays.add(d),
      );

      final report = await syncService.syncPendingRecords();

      expect(report.failedCount, 0);
      expect(report.syncedCount, 2);
      expect(report.remoteWinsCount, 1);
      expect(report.retryAttemptsUsed, 2);
      expect(recordedDelays, const [
        Duration(milliseconds: 250),
        Duration(milliseconds: 500),
      ]);

      // Only `wk-retry` should have been upserted; `wk-remote-newer` was NOT overwritten!
      expect(gateway.upserted.length, 1);
      expect(gateway.upserted.first.payload['id'], 'wk-retry');
      expect(await db.countPendingSyncRecords(), 0);
    });

    test('seamlessly migrates Guest (`local-athlete`) workouts, PRs, meals, skills & profile on signup', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      await db.seedOfflineCatalogIfEmpty();

      final now = DateTime.now().toUtc();
      // User starts in "Continue Offline (Guest)" mode and logs data locally
      await db.upsertCachedProfile(
        CachedProfilesCompanion.insert(
          id: 'local-athlete',
          displayName: const drift.Value('Guest Sprinter'),
          unitSystem: const drift.Value('imperial'),
          onboardingCompleted: const drift.Value(true),
          syncStatus: const drift.Value('pending'),
          updatedAt: drift.Value(now),
        ),
      );
      await db.upsertWorkout(
        LocalWorkoutsCompanion.insert(
          id: 'guest-wk-1',
          userId: 'local-athlete',
          title: 'Guest Athletic Foundation',
          completedAt: drift.Value(now),
          totalVolumeKg: const drift.Value(2400),
          updatedAt: drift.Value(now),
        ),
      );
      await db.upsertWorkoutSet(
        LocalWorkoutSetsCompanion.insert(
          id: 'guest-set-1',
          workoutId: 'guest-wk-1',
          userId: 'local-athlete',
          exerciseId: 'ex-goblet-squat',
          setNumber: 1,
          reps: 8,
          weightKg: const drift.Value(32),
          e1rmKg: const drift.Value(40.53),
          isPr: const drift.Value(true),
          prType: const drift.Value('e1rm'),
          updatedAt: drift.Value(now),
        ),
      );
      await db.upsertSavedMeal(
        LocalSavedMealsCompanion.insert(
          id: 'guest-saved-1',
          userId: 'local-athlete',
          name: 'Guest Oats Bowl',
          calories: const drift.Value(480),
          updatedAt: drift.Value(now),
        ),
      );
      await db.upsertMealLog(
        LocalMealLogsCompanion.insert(
          id: 'guest-meal-1',
          userId: 'local-athlete',
          savedMealId: const drift.Value('guest-saved-1'),
          name: 'Guest Oats Bowl',
          calories: const drift.Value(480),
          updatedAt: drift.Value(now),
        ),
      );
      await db.upsertSkillProgress(
        LocalUserSkillProgressCompanion.insert(
          id: 'guest-skill-1',
          userId: 'local-athlete',
          skillNodeId: 'skill-cal-pushup',
          status: const drift.Value('mastered'),
          bestValue: const drift.Value(15),
          updatedAt: drift.Value(now),
        ),
      );

      expect(await db.countPendingSyncRecords(), 6);

      // User signs up -> receives real Supabase UUID -> automatic migration & sync
      const newSupabaseUserId = '550e8400-e29b-41d4-a716-446655440000';
      final gateway = _FakeSyncGateway(userId: newSupabaseUserId);
      final syncService = OfflineSyncService(
        db: db,
        gateway: gateway,
        delayFn: (_) async {},
      );

      final report = await syncService.migrateGuestAndSync();

      expect(report.migratedGuestCount, 6);
      expect(report.syncedCount, 6);
      expect(report.failedCount, 0);
      expect(await db.countPendingSyncRecords(), 0);

      // Verify strict dependency ordering: profiles -> workouts -> workout_sets -> saved_meals -> meal_logs -> user_skill_progress
      final tablesInOrder = gateway.upserted.map((e) => e.table).toList();
      expect(tablesInOrder, const [
        'profiles',
        'workouts',
        'workout_sets',
        'saved_meals',
        'meal_logs',
        'user_skill_progress',
      ]);

      // Verify every pushed record now carries the new Supabase user ID
      for (final entry in gateway.upserted) {
        final owner = entry.table == 'profiles'
            ? entry.payload['id']
            : entry.payload['user_id'];
        expect(owner, newSupabaseUserId);
      }
      expect(await db.getCachedProfile('local-athlete'), isNull);
      expect(await db.getCachedProfile(newSupabaseUserId), isNotNull);
    });
  });

  group('Phase 6: Core Unit Tests (e1RM/PR, Reality Scaler, Fuel Bridge, Heatmap, kg<->lb)', () {
    test('verifies e1RM/PR detection, Reality Scaler, Fuel Bridge, Heatmap & kg<->lb', () async {
      // 1. e1RM & PR detection
      expect(AppDatabase.calculateE1rm(weightKg: 100, reps: 5), 116.67);
      const prior = ExercisePreviousBest(
        bestWeightKg: 100,
        bestReps: 5,
        bestE1rmKg: 116.67,
        bestVolumeKg: 500,
        bestSetLabel: '100 kg × 5',
      );
      final pr = WorkoutEngine.evaluateSetPr(
        weightKg: 102.5,
        reps: 5,
        benchmark: prior,
      );
      expect(pr.isPr, isTrue);
      expect(pr.prType, 'e1rm');

      // 2. Reality Scaler multipliers
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      final athletes = (await db.getAllAthletePrograms())
          .map(AthleteProfile.fromRow)
          .toList();
      final kobe = athletes.firstWhere(
        (a) => a.slug == 'black-mamba-666-conditioning',
      );
      expect(kobe.volumeMultiplierFor(RealityTier.rookie), 0.65);
      expect(kobe.volumeMultiplierFor(RealityTier.amateur), 0.85);
      expect(kobe.volumeMultiplierFor(RealityTier.pro), 1.00);
      expect(
        kobe.totalWeeklyScaledSets(RealityTier.rookie),
        lessThan(kobe.totalWeeklyScaledSets(RealityTier.pro)),
      );

      // 3. Fuel-to-Train macro adjustments
      final restTargets = FuelTrainBridge.evaluate(
        mode: FuelDayMode.rest,
        todaysWorkouts: const [],
      );
      final highTargets = FuelTrainBridge.evaluate(
        mode: FuelDayMode.highIntensity,
        todaysWorkouts: const [],
      );
      expect(restTargets.carbDeltaG, lessThan(0));
      expect(highTargets.carbDeltaG, greaterThan(0));
      expect(
        highTargets.adjustedCalories,
        greaterThan(restTargets.adjustedCalories),
      );

      // 4. Muscle Heatmap intensity normalization + LRU SVG cache
      BodySilhouetteSvg.clearCache();
      final heatmap = MuscleLoadCalculator.calculate(const [
        MuscleLoadInput(
          primaryMuscles: ['Pectoralis major'],
          secondaryMuscles: ['Triceps brachii'],
          completedSets: 4,
        ),
      ]);
      expect(heatmap.intensityFor(MuscleRegion.chest), 1.0);
      expect(heatmap.intensityFor(MuscleRegion.triceps), 0.5);
      expect(heatmap.intensityFor(MuscleRegion.quads), 0.0);

      final svg1 = BodySilhouetteSvg.buildSvgMarkup(
        heatmap: heatmap,
        transparentMode: false,
      );
      final svg2 = BodySilhouetteSvg.buildSvgMarkup(
        heatmap: heatmap,
        transparentMode: false,
      );
      expect(identical(svg1, svg2), isTrue);
      expect(BodySilhouetteSvg.cachedSvgCount, 1);

      // 5. Canonical kg <-> lb conversions
      final lb = UnitConverter.kgToDisplay(80, WeightUnit.lb);
      expect(lb, closeTo(176.4, 0.1));
      expect(UnitConverter.displayToKg(lb, WeightUnit.lb), closeTo(80.0, 0.1));
    });
  });

  group('Phase 6: Edge Function Graceful Fallbacks', () {
    test('handles unrecognized barcode, blurry meal photo, HTTP 429 rate limits, and offline errors gracefully', () async {
      // 1. Unrecognized barcode -> returns null cleanly (no crash)
      final unknownBarcodeRepo = NutritionRepository(
        null,
        edgeInvoker: (fn, {required body}) async => const FunctionResponse(
          status: 404,
          data: {
            'found': false,
            'fallbackReason': 'barcode_not_found',
            'items': <dynamic>[],
          },
        ),
      );
      expect(await unknownBarcodeRepo.lookupBarcode('9999999999999'), isNull);

      // 2. Blurry meal photo -> returns editable fallback flagged needsRetake=true
      final blurryPhotoRepo = NutritionRepository(
        null,
        photoUploader: ({required bytes, required fileName}) async =>
            'user-1/blurry.jpg',
        edgeInvoker: (fn, {required body}) async => const FunctionResponse(
          status: 200,
          data: {
            'mealName': 'Unclear Meal Photo',
            'confidence': 0.22,
            'needsRetake': true,
            'warning': 'Photo appeared blurry or low-contrast. Retake in bright light.',
            'ingredients': <dynamic>[],
          },
        ),
      );
      final blurryResult = await blurryPhotoRepo.analyzeMealPhoto(
        imageBytes: Uint8List.fromList([1, 2, 3]),
        fileName: 'blurry.jpg',
        mealType: MealType.lunch,
      );
      expect(blurryResult.needsRetake, isTrue);
      expect(blurryResult.warningMessage, contains('blurry'));
      expect(blurryResult.ingredients, isNotEmpty);

      // 3. API rate limit (HTTP 429) -> degrades gracefully to offline catalog / warning
      final rateLimitedRepo = NutritionRepository(
        null,
        photoUploader: ({required bytes, required fileName}) async =>
            'user-1/meal.jpg',
        edgeInvoker: (fn, {required body}) async =>
            throw const FunctionException(
              status: 429,
              reasonPhrase: 'Too Many Requests',
            ),
      );
      expect(await rateLimitedRepo.lookupBarcode('0737628064502'), isNull);
      final fallbackFoods = await rateLimitedRepo.searchFoods('Chicken');
      expect(fallbackFoods, isNotEmpty);
      expect(fallbackFoods.first.name, contains('Chicken'));

      final rateLimitedPhoto = await rateLimitedRepo.analyzeMealPhoto(
        imageBytes: Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xD9]),
        fileName: 'lunch.jpg',
        mealType: MealType.lunch,
      );
      expect(rateLimitedPhoto.warningMessage, contains('rate limit'));
      expect(rateLimitedPhoto.ingredients, isNotEmpty);

      // 4. Offline network failure -> degrades cleanly without throwing
      final offlineErrorRepo = NutritionRepository(
        null,
        photoUploader: ({required bytes, required fileName}) async =>
            throw StateError('SocketException: No route to host'),
        edgeInvoker: (fn, {required body}) async =>
            throw StateError('SocketException: Failed host lookup'),
      );
      final offlineFoods = await offlineErrorRepo.searchFoods('Salmon');
      expect(offlineFoods, isNotEmpty);
      final offlinePhoto = await offlineErrorRepo.analyzeMealPhoto(
        imageBytes: Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xD9]),
        fileName: 'offline.jpg',
        mealType: MealType.dinner,
      );
      expect(offlinePhoto.isOfflineDemo, isTrue);
      expect(offlinePhoto.warningMessage, contains('Offline mode'));
    });
  });

  group('Phase 6: Hardened Widget Tests (430x932 Portrait)', () {
    testWidgets(
      '3-step onboarding flow persists goal, equipment & units to Drift',
      (WidgetTester tester) async {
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
              enableNetworkPrecacheProvider.overrideWithValue(false),
            ],
            child: MaterialApp(
              theme: AppTheme.dark(),
              home: const OnboardingScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('onboard_goal_MMA')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('onboard_next_button')));
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('onboard_next_button')));
        await tester.pumpAndSettle();

        await tester.tap(find.byKey(const Key('onboard_unit_lb')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('onboard_finish_button')));
        await tester.pumpAndSettle();

        expect(await db.getPreference('profile_primary_discipline'), 'MMA');
        expect(await db.getPreference('profile_unit_system'), 'imperial');
        expect(await db.getCachedProfile('local-athlete'), isNotNull);
      },
    );

    testWidgets(
      'Quick-Tweak sheet renders low-confidence blurry photo banner and recalculates slider macros',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(430, 932);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        const blurryDraft = QuickTweakDraft(
          name: 'Manual Quick-Tweak Meal',
          source: FoodSource.visionAi,
          mealType: MealType.lunch,
          aiConfidence: 0.25,
          needsRetake: true,
          warningMessage: 'Photo appeared blurry. Retake in bright lighting or tweak sliders.',
          ingredients: [
            DetectedIngredient(
              name: 'Chicken Breast',
              estimatedGrams: 150,
              minGrams: 50,
              maxGrams: 350,
              per100g: MacroValues(
                calories: 165,
                proteinG: 31,
                carbsG: 0,
                fatG: 3.6,
              ),
            ),
          ],
        );

        await tester.pumpWidget(
          MaterialApp(
            theme: AppTheme.dark(),
            home: const Scaffold(
              body: QuickTweakSheet(initialDraft: blurryDraft),
            ),
          ),
        );
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('quick_tweak_warning_banner')),
          findsOneWidget,
        );
        final kcalFinder = find.byKey(const Key('quick_tweak_calories'));
        final initialKcal = int.parse(tester.widget<Text>(kcalFinder).data!);

        await tester.drag(
          find.byKey(const Key('ingredient_slider_0')),
          const Offset(120, 0),
        );
        await tester.pumpAndSettle();

        final updatedKcal = int.parse(tester.widget<Text>(kcalFinder).data!);
        expect(updatedKcal, greaterThan(initialKcal));
      },
    );

    testWidgets(
      'Active Workout Player timers (Auto-Rest + MMA Round Timer) and 2-frame demo loop',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(430, 932);
        tester.view.devicePixelRatio = 1.0;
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
            skipOnboardingGateProvider.overrideWithValue(true),
            enableNetworkPrecacheProvider.overrideWithValue(false),
          ],
        );
        addTearDown(container.dispose);

        final catalog = (await db.getAllExercises())
            .map(ExerciseItem.fromRow)
            .toList();
        final plan = WorkoutEngine.generate(
          catalog: catalog,
          discipline: TrainingDiscipline.mma,
          availableEquipment: const {'Bodyweight', 'Kettlebell', 'Pull-Up Bar'},
          timeLimitMinutes: 30,
          injuryFlags: const {},
          readiness: const ReadinessCheck(sleepQuality: 4, muscleSoreness: 2),
        );
        await container.read(activeWorkoutProvider.notifier).startSession(plan);

        await tester.pumpWidget(
          UncontrolledProviderScope(
            container: container,
            child: MaterialApp(
              theme: AppTheme.dark(),
              home: const ActiveWorkoutScreen(),
            ),
          ),
        );
        await tester.pumpAndSettle();

        // 1. MMA Round Timer toggle 5m -> 3m and start/pause
        expect(find.byKey(const Key('mma_round_timer_panel')), findsOneWidget);
        await tester.tap(find.byKey(const Key('round_duration_3m')));
        await tester.pumpAndSettle();
        expect(find.text('03:00'), findsOneWidget);

        // 2. Auto-Rest countdown triggered deterministically & ticks cleanly
        container.read(workoutTimersProvider.notifier).startRest(60);
        await tester.pump();
        expect(find.byKey(const Key('auto_rest_dock')), findsOneWidget);
        expect(find.text('01:00'), findsOneWidget);
        container.read(workoutTimersProvider.notifier).tickOneSecond();
        await tester.pump();
        expect(find.text('00:59'), findsOneWidget);
        await tester.tap(find.byKey(const Key('skip_rest_button')));
        await tester.pumpAndSettle();

        // 3. 2-Frame Exercise Demo Switcher auto-loops after 900ms
        final playerScroll = find
            .descendant(
              of: find.byKey(const Key('active_workout_scroll_view')),
              matching: find.byType(Scrollable),
            )
            .first;
        final demoBtn = find.byKey(const Key('demo_exercise_0'));
        await tester.scrollUntilVisible(demoBtn, 200, scrollable: playerScroll);
        await tester.ensureVisible(demoBtn);
        await tester.pumpAndSettle();
        await tester.tap(demoBtn);
        await tester.pump(const Duration(milliseconds: 350));
        await tester.pump(const Duration(milliseconds: 350));

        expect(
          tester.widget<Text>(find.byKey(const Key('demo_frame_label'))).data,
          contains('01 //'),
        );
        // Advance past the 900ms periodic timer -> automatic AnimatedSwitcher flip to Frame 2!
        await tester.pump(const Duration(milliseconds: 950));
        await tester.pump(const Duration(milliseconds: 260));
        expect(
          tester.widget<Text>(find.byKey(const Key('demo_frame_label'))).data,
          contains('02 //'),
        );

        await tester.tap(find.byKey(const Key('close_demo_sheet_button')));
        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      'AppBar Sync Indicator reflects queued guest data and syncs cleanly with zero overflow',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(430, 932);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        await db.upsertWorkout(
          LocalWorkoutsCompanion.insert(
            id: 'wk-queued-1',
            userId: 'local-athlete',
            title: 'Offline Session',
            completedAt: drift.Value(DateTime.now().toUtc()),
          ),
        );

        final gateway = _FakeSyncGateway(userId: 'auth-uid-777');

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              appDatabaseProvider.overrideWithValue(db),
              syncRemoteGatewayProvider.overrideWithValue(gateway),
              skipOnboardingGateProvider.overrideWithValue(true),
              enableNetworkPrecacheProvider.overrideWithValue(false),
            ],
            child: const AthleticPerformanceApp(),
          ),
        );
        await tester.pumpAndSettle();

        // Subtle AppBar indicator shows 1 queued offline record
        expect(find.byKey(const Key('app_bar_sync_indicator')), findsOneWidget);
        expect(
          tester.widget<Text>(find.byKey(const Key('app_bar_sync_label'))).data,
          '1',
        );

        // Tap indicator -> migrates guest workout & syncs cleanly -> transitions to SYNCED
        await tester.tap(find.byKey(const Key('app_bar_sync_indicator')));
        await tester.pumpAndSettle();
        expect(
          tester.widget<Text>(find.byKey(const Key('app_bar_sync_label'))).data,
          'SYNCED',
        );
        expect(gateway.upserted.length, 1);
        expect(gateway.upserted.first.payload['user_id'], 'auth-uid-777');

        // Verify AthletesTab scrolls smoothly with pre-cached RepaintBoundary cards
        final navBar = find.byType(NavigationBar);
        await tester.tap(
          find.descendant(of: navBar, matching: find.text('Athletes')),
        );
        await tester.pumpAndSettle();
        final athletesScroll = find
            .descendant(
              of: find.byKey(const Key('athletes_scroll_view')),
              matching: find.byType(Scrollable),
            )
            .first;
        await tester.drag(athletesScroll, const Offset(0, -600));
        await tester.pumpAndSettle();
        expect(tester.takeException(), isNull);
      },
    );
  });
}
