import 'package:athletic_performance/app.dart';
import 'package:athletic_performance/core/database/app_database.dart';
import 'package:athletic_performance/core/database/database_provider.dart';
import 'package:athletic_performance/core/database/local_seed_data.dart';
import 'package:athletic_performance/core/services/media_precache_service.dart';
import 'package:athletic_performance/core/sync/offline_sync_service.dart';
import 'package:athletic_performance/core/widgets/kinetic_gradient_hero.dart';
import 'package:athletic_performance/core/widgets/profile_avatar.dart';
import 'package:athletic_performance/features/athletes/domain/athlete_models.dart';
import 'package:athletic_performance/features/nutrition/data/food_directory_catalog.dart';
import 'package:athletic_performance/features/nutrition/data/nutrition_repository.dart';
import 'package:athletic_performance/features/nutrition/domain/nutrition_models.dart';
import 'package:athletic_performance/features/onboarding/presentation/landing_screen.dart';
import 'package:athletic_performance/features/profile/application/user_profile_provider.dart';
import 'package:athletic_performance/features/workouts/domain/workout_generator.dart';
import 'package:athletic_performance/features/workouts/domain/workout_models.dart';
import 'package:athletic_performance/features/workouts/presentation/widgets/exercise_demo_sheet.dart';
import 'package:athletic_performance/features/workouts/presentation/widgets/mma_motion_player.dart';
import 'package:drift/drift.dart' as drift;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

class _GuestSyncGateway implements SyncRemoteGateway {
  @override
  String? get authenticatedUserId => null;

  @override
  Future<DateTime?> fetchRemoteUpdatedAt({
    required String table,
    required String id,
  }) async => null;

  @override
  Future<void> upsertRecord({
    required String table,
    required Map<String, dynamic> payload,
    String? onConflict,
  }) async {}
}

class _PullAndErrorSyncGateway implements SyncRemoteGateway, PullSyncGateway {
  _PullAndErrorSyncGateway({
    required this.userId,
    this.remoteRowsByTable = const {},
    this.failTable,
  });

  final String userId;
  final Map<String, List<Map<String, dynamic>>> remoteRowsByTable;
  final String? failTable;
  final List<Map<String, dynamic>> upsertedMeals = [];

  @override
  String? get authenticatedUserId => userId;

  @override
  Future<DateTime?> fetchRemoteUpdatedAt({
    required String table,
    required String id,
  }) async => null;

  @override
  Future<void> upsertRecord({
    required String table,
    required Map<String, dynamic> payload,
    String? onConflict,
  }) async {
    if (failTable == table) {
      throw const PostgrestException(
        message: 'permission denied for table workouts',
        code: '42501',
      );
    }
    if (table == 'meal_logs') {
      upsertedMeals.add(Map<String, dynamic>.from(payload));
    }
  }

  @override
  Future<List<Map<String, dynamic>>> fetchUserRows({
    required String table,
    required String userId,
    String userIdColumn = 'user_id',
  }) async {
    return remoteRowsByTable[table] ?? const [];
  }
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('Part B.1 & B.3 — KineticGradientHero & Production UI Copy', () {
    test('uses clean production FoodSource labels', () {
      expect(FoodSource.usda.label, 'Verified Nutrition');
      expect(FoodSource.openFoodFacts.label, 'Verified Nutrition');
      expect(FoodSource.aiEstimate.label, 'AI Estimate');
      expect(FoodSource.visionAi.label, 'AI Estimate');
    });

    testWidgets(
      'renders KineticGradientHero on LandingScreen with clean guest copy',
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
              enableNetworkPrecacheProvider.overrideWithValue(false),
            ],
            child: const MaterialApp(home: LandingScreen()),
          ),
        );
        await tester.pumpAndSettle();

        expect(find.byType(KineticGradientHero), findsOneWidget);
        expect(find.text('READY TO TRAIN'), findsOneWidget);
        expect(find.text('Continue as Guest'), findsOneWidget);
        expect(find.textContaining('Drift'), findsNothing);
      },
    );
  });

  group('Part B.2 & B.4 — Redesigned Settings Cards & Guest Sync Hygiene', () {
    testWidgets(
      'hides pending sync counter in Guest mode and renders 4 clean Settings cards',
      (tester) async {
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
            id: 'wk-guest-queued',
            userId: 'local-athlete',
            title: 'Guest Session',
            completedAt: drift.Value(DateTime.now().toUtc()),
          ),
        );

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              appDatabaseProvider.overrideWithValue(db),
              syncRemoteGatewayProvider.overrideWithValue(_GuestSyncGateway()),
              skipOnboardingGateProvider.overrideWithValue(true),
              enableNetworkPrecacheProvider.overrideWithValue(false),
            ],
            child: const AthleticPerformanceApp(),
          ),
        );
        await tester.pumpAndSettle();

        // AppBar shows GUEST instead of raw pending counter when unauthenticated
        expect(
          tester.widget<Text>(find.byKey(const Key('app_bar_sync_label'))).data,
          'GUEST',
        );
        expect(find.byType(KineticGradientHero), findsWidgets);
        expect(find.textContaining('DRIFT'), findsNothing);
        expect(find.textContaining('PENDING'), findsNothing);

        // Open Settings and verify 4 clean cards with zero overflow
        await tester.tap(find.byKey(const Key('settings_button')));
        await tester.pumpAndSettle();

        expect(find.text('ATHLETE PROFILE'), findsOneWidget);
        expect(find.text('BODY METRICS & TDEE'), findsOneWidget);
        expect(
          find.byKey(const Key('settings_tdee_summary_box')),
          findsOneWidget,
        );

        final settingsScroll = find
            .descendant(
              of: find.byKey(const Key('settings_scroll_view')),
              matching: find.byType(Scrollable),
            )
            .first;

        await tester.scrollUntilVisible(
          find.text('TRAINING & UNITS'),
          250,
          scrollable: settingsScroll,
        );
        expect(find.text('TRAINING & UNITS'), findsOneWidget);

        await tester.scrollUntilVisible(
          find.text('APPEARANCE & ACCOUNT'),
          300,
          scrollable: settingsScroll,
        );
        expect(find.text('APPEARANCE & ACCOUNT'), findsOneWidget);
        expect(find.textContaining('Drift'), findsNothing);
        expect(find.textContaining('SQLite'), findsNothing);
        expect(find.textContaining('Supabase'), findsNothing);
        expect(tester.takeException(), isNull);
      },
    );
  });

  group('Polish — Athlete Action Cards, MMA Motion Animations & Food Directory', () {
    test(
      'seeds 12 sports-action athlete URLs and 40+ categorized directory foods',
      () async {
        final programs = LocalSeedData.athletePrograms();
        expect(programs.length, 12);
        for (final p in programs) {
          final url = p.imageUrl.value ?? '';
          expect(url, startsWith('https://'));
          expect(url, isNot(contains('images.unsplash.com')));
          expect(url, isNot(contains('Invited_Guest.jpg')));
          expect(url, isNot(contains('Khabib_nurmagomedov.jpg')));
        }

        expect(FoodDirectoryCatalog.entries.length, greaterThanOrEqualTo(40));
        final categories = FoodDirectoryCatalog.entries
            .map((e) => e.category)
            .toSet();
        expect(categories.length, FoodDirectoryCategory.values.length);

        final repo = NutritionRepository(null);
        final adoboMatches = await repo.searchFoods('adobo');
        expect(
          adoboMatches.any((f) => f.name.contains('Chicken Adobo')),
          isTrue,
        );
        final wheyMatches = await repo.searchFoods('whey');
        expect(wheyMatches.any((f) => f.name.contains('Whey Protein')), isTrue);
      },
    );

    testWidgets(
      'renders upgraded athlete cards, interactive MMA motion player, and browsable food directory',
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
              skipOnboardingGateProvider.overrideWithValue(true),
              enableNetworkPrecacheProvider.overrideWithValue(false),
            ],
            child: const AthleticPerformanceApp(),
          ),
        );
        await tester.pumpAndSettle();

        final navBar = find.byType(NavigationBar);

        // 1. Athletes tab: improved action card layout without overflow
        await tester.tap(
          find.descendant(of: navBar, matching: find.text('Athletes')),
        );
        await tester.pumpAndSettle();
        expect(find.text('OPEN BLUEPRINT'), findsWidgets);
        expect(tester.takeException(), isNull);

        // 2. Train tab -> open MMA tutorial motion animation player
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
        final mmaCard = find.byKey(const Key('discipline_MMA'));
        await tester.scrollUntilVisible(mmaCard, 200, scrollable: trainScroll);
        await tester.ensureVisible(mmaCard);
        await tester.pumpAndSettle();
        await tester.tap(mmaCard);
        await tester.pumpAndSettle();

        final jabTile = find.text('Jab (1)');
        await tester.scrollUntilVisible(
          jabTile,
          300,
          scrollable: trainScroll,
          maxScrolls: 60,
        );
        await tester.ensureVisible(jabTile);
        await tester.pumpAndSettle();
        expect(find.byType(MmaMotionCanvas), findsWidgets);

        await tester.tap(jabTile);
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('mma_motion_player')), findsOneWidget);
        expect(find.text('LOOPING MOTION'), findsOneWidget);

        await tester.tap(find.byKey(const Key('mma_motion_speed_chip')));
        await tester.pumpAndSettle();
        expect(find.text('0.5X SLOW-MO'), findsOneWidget);

        await tester.tap(find.byKey(const Key('mma_motion_play_pause')));
        await tester.pumpAndSettle();
        expect(find.text('PAUSED'), findsOneWidget);

        // Handoff to Practice in Round Timer from MMA Tutorial sheet
        final sheetScroll = find.descendant(
          of: find.byType(DraggableScrollableSheet),
          matching: find.byType(Scrollable),
        );
        final practiceBtn = find.textContaining('Practice in Round Timer');
        await tester.scrollUntilVisible(
          practiceBtn,
          200,
          scrollable: sheetScroll,
        );
        await tester.ensureVisible(practiceBtn);
        await tester.pumpAndSettle();
        await tester.tap(practiceBtn);
        await tester.pumpAndSettle();
        expect(
          find.textContaining('Round Timer started: Jab (1)'),
          findsOneWidget,
        );

        // 3. Fuel tab -> browse Food Directory by category and launch Quick-Tweak
        await tester.tap(
          find.descendant(of: navBar, matching: find.text('Fuel')),
        );
        await tester.pumpAndSettle();

        final fuelScroll = find
            .descendant(
              of: find.byKey(const Key('fuel_scroll_view')),
              matching: find.byType(Scrollable),
            )
            .first;
        final filipinoChip = find.byKey(const Key('food_dir_filter_filipino'));
        await tester.scrollUntilVisible(
          filipinoChip,
          250,
          scrollable: fuelScroll,
        );
        await tester.ensureVisible(filipinoChip);
        await tester.pumpAndSettle();
        await tester.tap(filipinoChip);
        await tester.pumpAndSettle();

        final adoboRow = find.byKey(
          const Key('directory_food_item_dir-chicken-adobo'),
        );
        await tester.ensureVisible(adoboRow);
        await tester.pumpAndSettle();
        await tester.tap(adoboRow);
        await tester.pumpAndSettle();

        expect(find.text('Quick-Tweak Portion'), findsOneWidget);
        expect(find.textContaining('Chicken Adobo, Braised'), findsWidgets);
        expect(tester.takeException(), isNull);
      },
    );
  });

  group('Backend Sync Hardening — Pull Sync & Postgrest Error Diagnostics', () {
    test('normalizes ai_estimate, pulls remote cloud workouts, and surfaces 42501 permission errors', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final now = DateTime.now().toUtc();
      await db.upsertMealLog(
        LocalMealLogsCompanion.insert(
          id: 'meal-ai-1',
          userId: 'user-cloud-1',
          name: 'Grilled Bowl',
          source: const drift.Value('ai_estimate'),
          updatedAt: drift.Value(now),
        ),
      );

      final gateway = _PullAndErrorSyncGateway(
        userId: 'user-cloud-1',
        remoteRowsByTable: {
          'workouts': [
            {
              'id': 'remote-wk-1',
              'user_id': 'user-cloud-1',
              'title': 'Cloud Pulled Workout',
              'discipline': 'MMA',
              'recovery_mode': false,
              'started_at': now.toIso8601String(),
              'completed_at': now.toIso8601String(),
              'duration_seconds': 1800,
              'total_volume_kg': 1200.0,
              'updated_at': now.toIso8601String(),
            },
          ],
        },
      );

      final syncService = OfflineSyncService(
        db: db,
        gateway: gateway,
        delayFn: (_) async {},
      );
      final report = await syncService.syncPendingRecords();
      expect(report.failedCount, 0);
      expect(report.pulledCount, 1);
      expect(gateway.upsertedMeals.single['source'], 'vision_ai');
      final allWorkouts = await db.getAllWorkouts();
      expect(allWorkouts.any((w) => w.id == 'remote-wk-1'), isTrue);

      // Verify Postgrest 42501 permission error surfaces cleanly
      await db.upsertWorkout(
        LocalWorkoutsCompanion.insert(
          id: 'wk-perm-test',
          userId: 'user-cloud-1',
          title: 'Permission Denied Test',
          updatedAt: drift.Value(now),
        ),
      );
      final blockedService = OfflineSyncService(
        db: db,
        gateway: _PullAndErrorSyncGateway(
          userId: 'user-cloud-1',
          failTable: 'workouts',
        ),
        delayFn: (_) async {},
      );
      final blockedReport = await blockedService.syncPendingRecords();
      expect(blockedReport.failedCount, 1);
      expect(blockedReport.lastError, contains('42501'));
      expect(blockedReport.message, contains('Permission denied on workouts'));
    });
  });

  group('Responsive Athlete Hub, Profile Photo, Progressive Days & Accurate Demos', () {
    test('ensures 3-day splits on all 12 athletes, progressive variation across days, and accurate demos', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      await db.seedOfflineCatalogIfEmpty();

      final rows = await db.getAllAthletePrograms();
      final athletes = rows.map(AthleteProfile.fromRow).toList();
      expect(athletes.length, 12);
      for (final athlete in athletes) {
        expect(
          athlete.days.length,
          greaterThanOrEqualTo(3),
          reason:
              '${athlete.athleteName} should have >= 3 progressive training days',
        );
      }

      // Verify all 18 MMA tutorials map to real MP4 demonstration videos + posters
      final mmaRows = await db.getAllMmaTutorials();
      expect(mmaRows.length, 18);
      for (final tut in mmaRows) {
        final spec = MmaMotionCanvas.videoSpecFor(tut.id);
        expect(spec.videoUrl, startsWith('https://'));
        expect(spec.videoUrl, endsWith('.mp4'));
        expect(spec.posterUrl, startsWith('https://'));
      }

      // Verify exercise demo mappings never silently misroute to Pushups
      final exRows = await db.getAllExercises();
      final catalog = exRows.map(ExerciseItem.fromRow).toList();
      expect(catalog.length, greaterThan(40));
      for (final ex in catalog) {
        final mmaId = ExerciseDemoSheet.resolveMmaMotionId(ex.id);
        final url = ExerciseDemoSheet.resolveDemoUrl(ex.id, ex.name);
        expect(url, isNotNull, reason: 'Missing demo URL for ${ex.id}');
        if (mmaId == null && ex.id != 'ex-tempo-pushup') {
          expect(
            url,
            isNot(contains('/Pushups/')),
            reason: '${ex.id} (${ex.name}) fell back to generic Pushups!',
          );
        }
      }

      // Verify Day 1 vs Day 2 produces exercise variation + progressive overload
      final equip = {
        'Bodyweight',
        'Barbell',
        'Dumbbells',
        'Cable / Band',
        'Pull-Up Bar',
        'Bench',
      };
      final day1 = WorkoutEngine.generate(
        catalog: catalog,
        discipline: TrainingDiscipline.lean,
        availableEquipment: equip,
        timeLimitMinutes: 45,
        injuryFlags: const {},
        readiness: const ReadinessCheck(sleepQuality: 4, muscleSoreness: 2),
      );
      final day2 = WorkoutEngine.generate(
        catalog: catalog,
        discipline: TrainingDiscipline.lean,
        availableEquipment: equip,
        timeLimitMinutes: 45,
        injuryFlags: const {},
        readiness: const ReadinessCheck(sleepQuality: 4, muscleSoreness: 2),
        dayIndex: 1,
        previousBests: {
          day1.exercises.first.exercise.id: ExercisePreviousBest(
            bestWeightKg: 60,
            bestReps: day1.exercises.first.targetReps,
            bestE1rmKg: 76,
            bestVolumeKg: 480,
            bestSetLabel: '60 kg × 8',
            headlineWeightKg: 60,
            headlineReps: day1.exercises.first.targetReps,
          ),
        },
      );

      final day1Ids = day1.exercises.map((e) => e.exercise.id).toSet();
      final day2Ids = day2.exercises.map((e) => e.exercise.id).toSet();
      expect(day2Ids, isNot(equals(day1Ids)));

      final day2AgainWithPrevFirst = WorkoutEngine.generate(
        catalog: catalog,
        discipline: TrainingDiscipline.lean,
        availableEquipment: equip,
        timeLimitMinutes: 45,
        injuryFlags: const {},
        readiness: const ReadinessCheck(sleepQuality: 4, muscleSoreness: 2),
        previousBests: {
          day1.exercises.first.exercise.id: ExercisePreviousBest(
            bestWeightKg: 60,
            bestReps: day1.exercises.first.targetReps,
            bestE1rmKg: 76,
            bestVolumeKg: 480,
            bestSetLabel: '60 kg × 8',
            headlineWeightKg: 60,
            headlineReps: day1.exercises.first.targetReps,
          ),
        },
      );
      expect(
        day2AgainWithPrevFirst.exercises.first.loadGuidance,
        contains('+2.5 kg'),
      );
    });

    testWidgets(
      'Dashboard jumps directly to Athletes, responsive wide layout renders cleanly, and profile photo updates header & settings',
      (tester) async {
        tester.view.physicalSize = const Size(1200, 900);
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
              skipOnboardingGateProvider.overrideWithValue(true),
              enableNetworkPrecacheProvider.overrideWithValue(false),
            ],
            child: const AthleticPerformanceApp(),
          ),
        );
        await tester.pumpAndSettle();

        // Dashboard replaced Training Profile with Athlete Profiles shortcut
        expect(find.text('Training Profile'), findsNothing);
        final athleteShortcut = find.byKey(
          const Key('dashboard_athletes_shortcut_button'),
        );
        await tester.ensureVisible(athleteShortcut);
        await tester.pumpAndSettle();
        await tester.tap(athleteShortcut);
        await tester.pumpAndSettle();

        // Responsive desktop Athletes hub renders cleanly without overflow
        expect(find.byKey(const Key('athletes_scroll_view')), findsOneWidget);
        expect(find.byType(ProfileAvatar), findsOneWidget);
        expect(tester.takeException(), isNull);

        // Open Settings -> select an athletic profile photo preset
        await tester.tap(find.byKey(const Key('settings_button')));
        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(const Key('settings_avatar_picker_button')),
        );
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('avatar_preset_Sprint')));
        await tester.pumpAndSettle();

        expect(find.text('Profile photo set to Sprint.'), findsOneWidget);
        final savedAvatar = await db.getPreference('profile_avatar_url');
        expect(savedAvatar, contains('Usain_Bolt'));
        expect(tester.takeException(), isNull);
      },
    );
  });
}
