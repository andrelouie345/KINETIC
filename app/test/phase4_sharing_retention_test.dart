import 'dart:convert';
import 'dart:typed_data';

import 'package:athletic_performance/app.dart';
import 'package:athletic_performance/core/database/app_database.dart';
import 'package:athletic_performance/core/database/database_provider.dart';
import 'package:athletic_performance/core/sync/offline_sync_service.dart';
import 'package:athletic_performance/features/profile/application/user_profile_provider.dart';
import 'package:athletic_performance/features/retention/domain/forgiving_streaks.dart';
import 'package:athletic_performance/features/settings/data/data_export_service.dart';
import 'package:athletic_performance/features/settings/data/health_sync_service.dart';
import 'package:athletic_performance/features/sharing/data/share_card_exporter.dart';
import 'package:athletic_performance/features/sharing/domain/muscle_load_calculator.dart';
import 'package:athletic_performance/features/sharing/presentation/widgets/body_silhouette_svg.dart';
import 'package:drift/drift.dart' as drift;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:health/health.dart';

class _RecordingShareExporter implements ShareCardExporter {
  Uint8List? lastSharedPng;
  String? lastPngFileName;
  final Map<String, String> sharedTextFiles = <String, String>{};

  @override
  Future<Uint8List> capturePng(
    GlobalKey boundaryKey, {
    double pixelRatio = 3.0,
  }) async {
    // Verify boundary is mounted and return valid PNG bytes for headless tests
    expect(boundaryKey.currentContext, isNotNull);
    return Uint8List.fromList([0x89, 0x50, 0x4E, 0x47, 0x0D, 0x0A, 0x1A, 0x0A]);
  }

  @override
  Future<void> sharePng({
    required Uint8List pngBytes,
    required String fileName,
    required String text,
  }) async {
    lastSharedPng = pngBytes;
    lastPngFileName = fileName;
  }

  @override
  Future<void> shareTextFile({
    required String content,
    required String fileName,
    required String mimeType,
    required String subject,
  }) async {
    sharedTextFiles[fileName] = content;
  }
}

class _FakeHealthGateway implements HealthPlatformGateway {
  List<HealthDataType> requestedTypes = const [];

  @override
  Future<bool> requestPermissions({
    required List<HealthDataType> types,
    required List<HealthDataAccess> permissions,
  }) async {
    requestedTypes = List<HealthDataType>.from(types);
    return true;
  }

  @override
  Future<double?> readRecentSleepHours() async => 7.6;
}

Finder _scrollableFor(Key listViewKey) {
  return find
      .descendant(
        of: find.byKey(listViewKey),
        matching: find.byType(Scrollable),
      )
      .first;
}

void main() {
  setUpAll(() {
    GoogleFonts.config.allowRuntimeFetching = false;
  });

  group('MuscleLoadCalculator & Front/Back SVG Generation', () {
    test('weights primary=1.0 and secondary=0.5 normalized to 0.0–1.0', () {
      final result = MuscleLoadCalculator.calculate(const [
        MuscleLoadInput(
          primaryMuscles: ['Quadriceps femoris', 'Gluteus maximus'],
          secondaryMuscles: ['Biceps femoris', 'Erector spinae'],
          completedSets: 4,
        ),
      ]);

      expect(result.rawLoads[MuscleRegion.quads], 4.0);
      expect(result.rawLoads[MuscleRegion.glutes], 4.0);
      expect(result.rawLoads[MuscleRegion.hamstrings], 2.0);
      expect(result.rawLoads[MuscleRegion.lowerBack], 2.0);

      expect(result.intensityFor(MuscleRegion.quads), 1.0);
      expect(result.intensityFor(MuscleRegion.glutes), 1.0);
      expect(result.intensityFor(MuscleRegion.hamstrings), 0.5);
      expect(result.intensityFor(MuscleRegion.lowerBack), 0.5);
      expect(result.intensityFor(MuscleRegion.chest), 0.0);
      expect(result.topMuscles.length, 4);

      final darkSvg = BodySilhouetteSvg.buildSvgMarkup(
        heatmap: result,
        transparentMode: false,
      );
      expect(darkSvg, contains('ANTERIOR'));
      expect(darkSvg, contains('POSTERIOR'));
      expect(darkSvg, contains('#00E676'));

      final stickerSvg = BodySilhouetteSvg.buildSvgMarkup(
        heatmap: result,
        transparentMode: true,
      );
      expect(stickerSvg, contains('stroke="#FFFFFF"'));
    });
  });

  group('Forgiving Streaks Engine', () {
    test(
      'preserves multi-week streak and picks next open day on Missed Today',
      () {
        final wednesday = DateTime(2026, 11, 25); // Wednesday
        final completed = [
          // Current week: Mon, Tue
          DateTime(2026, 11, 23),
          DateTime(2026, 11, 24),
          // Prior week: 4 sessions -> streak 1
          DateTime(2026, 11, 16),
          DateTime(2026, 11, 17),
          DateTime(2026, 11, 19),
          DateTime(2026, 11, 20),
        ];

        final snapshot = ForgivingStreakEngine.evaluate(
          now: wednesday,
          completedWorkoutDates: completed,
          weeklyTarget: 4,
          forgivenDateKeys: const {'2026-11-25'},
          rescheduledDateKeys: const {'2026-11-26'},
        );

        expect(snapshot.completedThisWeek, 2);
        expect(snapshot.weeklyStreakCount, 1);
        expect(snapshot.todayForgiven, isTrue);
        expect(snapshot.rescheduledToLabel, 'Thu');

        final nextOpen = ForgivingStreakEngine.pickNextRescheduleDate(
          today: wednesday,
          occupiedDateKeys: const {'2026-11-25', '2026-11-26'},
        );
        expect(ForgivingStreakEngine.dateKey(nextOpen), '2026-11-27');
      },
    );
  });

  group('Offline Sync, CSV/JSON Export & Account Deletion', () {
    test('exports valid JSON/CSV, queues sync safely offline, and wipes local user data', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);
      await db.seedOfflineCatalogIfEmpty();

      await db.upsertWorkout(
        LocalWorkoutsCompanion.insert(
          id: 'wk-export-1',
          userId: 'local-athlete',
          title: 'Explosive Lower',
          completedAt: drift.Value(DateTime.now().toUtc()),
          totalVolumeKg: const drift.Value(4200),
        ),
      );
      await db.upsertWorkoutSet(
        LocalWorkoutSetsCompanion.insert(
          id: 'set-export-1',
          workoutId: 'wk-export-1',
          userId: 'local-athlete',
          exerciseId: 'ex-barbell-back-squat',
          setNumber: 1,
          reps: 5,
          weightKg: const drift.Value(120),
          e1rmKg: const drift.Value(140),
          isPr: const drift.Value(true),
          prType: const drift.Value('e1rm'),
        ),
      );
      await db.upsertMealLog(
        LocalMealLogsCompanion.insert(
          id: 'meal-export-1',
          userId: 'local-athlete',
          name: 'Chicken, Rice & Greens',
          calories: const drift.Value(620),
          proteinG: const drift.Value(54),
          carbsG: const drift.Value(68),
          fatG: const drift.Value(12),
        ),
      );

      // Offline sync keeps records safely pending when unauthenticated
      final syncReport = await OfflineSyncService(db: db).syncPendingRecords();
      expect(syncReport.skippedOffline, isTrue);
      expect(await db.countPendingSyncRecords(), 3);

      // JSON & CSV export
      final dataControl = DataControlService(db: db, client: null);
      final jsonStr = await dataControl.buildJsonExport();
      final decoded = jsonDecode(jsonStr) as Map<String, dynamic>;
      expect(decoded['schema'], 'athletic-performance-export-v1');
      expect((decoded['workouts'] as List).length, 1);
      expect((decoded['workoutSets'] as List).length, 1);
      expect((decoded['mealLogs'] as List).length, 1);

      final csvStr = await dataControl.buildCsvExport();
      expect(csvStr, contains('workout_set,set-export-1'));
      expect(csvStr, contains('"Chicken, Rice & Greens"'));

      // 1-tap account deletion wipes all personal data while preserving global catalog
      final delResult = await dataControl.deleteAccountAndLocalData();
      expect(delResult.localWiped, isTrue);
      expect(await db.getAllWorkouts(), isEmpty);
      expect(await db.getAllWorkoutSets(), isEmpty);
      expect(await db.getAllMealLogs(), isEmpty);
      expect(await db.countCachedExercises(), greaterThan(0));
    });
  });

  group('Phase 4 End-to-End UI Flows', () {
    testWidgets(
      'Muscle Heatmap Share Card toggle & PNG export + Forgiving Streaks Missed Today',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(430, 932);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        final exporter = _RecordingShareExporter();

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              appDatabaseProvider.overrideWithValue(db),
              shareCardExporterProvider.overrideWithValue(exporter),
              skipOnboardingGateProvider.overrideWithValue(true),
            ],
            child: const AthleticPerformanceApp(),
          ),
        );
        await tester.pumpAndSettle();

        // 1. Trigger 1-tap "Missed Today" rescheduler on Forgiving Streaks card
        expect(find.byKey(const Key('forgiving_streak_card')), findsOneWidget);
        final missedBtn = find.byKey(const Key('missed_today_button'));
        await tester.ensureVisible(missedBtn);
        await tester.pumpAndSettle();
        await tester.tap(missedBtn);
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('missed_today_button')), findsNothing);
        expect(
          tester
              .widget<Text>(find.byKey(const Key('forgiving_streak_caption')))
              .data,
          contains('recovery flex'),
        );

        // 2. Open Muscle Heatmap Share Card from Dashboard
        final dashScroll = _scrollableFor(const Key('dashboard_scroll_view'));
        final shareBtn = find.byKey(
          const Key('dashboard_share_heatmap_button'),
        );
        await tester.scrollUntilVisible(shareBtn, -200, scrollable: dashScroll);
        await tester.ensureVisible(shareBtn);
        await tester.pumpAndSettle();
        await tester.tap(shareBtn);
        await tester.pumpAndSettle();

        // Default is Solid Dark Card -> toggle to Transparent Sticker
        expect(
          find.byKey(const Key('share_poster_solid_dark')),
          findsOneWidget,
        );
        await tester.tap(find.byKey(const Key('share_mode_sticker')));
        await tester.pumpAndSettle();
        expect(
          find.byKey(const Key('share_poster_transparent')),
          findsOneWidget,
        );

        // Export PNG via RepaintBoundary + share_plus
        final exportBtn = find.byKey(const Key('export_share_png_button'));
        await tester.ensureVisible(exportBtn);
        await tester.pumpAndSettle();
        await tester.tap(exportBtn);
        await tester.pumpAndSettle();

        expect(exporter.lastPngFileName, 'kinetic_muscle_heatmap_sticker.png');
        expect(exporter.lastSharedPng, isNotNull);
        expect(exporter.lastSharedPng!.take(4).toList(), [
          0x89,
          0x50,
          0x4E,
          0x47,
        ]);
      },
    );

    testWidgets(
      'Privacy & Data Control: Health opt-in toggles, CSV/JSON export & account deletion',
      (WidgetTester tester) async {
        tester.view.physicalSize = const Size(430, 932);
        tester.view.devicePixelRatio = 1.0;
        addTearDown(() {
          tester.view.resetPhysicalSize();
          tester.view.resetDevicePixelRatio();
        });

        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);
        await db.upsertMealLog(
          LocalMealLogsCompanion.insert(
            id: 'meal-to-wipe',
            userId: 'local-athlete',
            name: 'Pre-Workout Oats',
            calories: const drift.Value(340),
          ),
        );

        final exporter = _RecordingShareExporter();
        final healthGateway = _FakeHealthGateway();

        await tester.pumpWidget(
          ProviderScope(
            overrides: [
              appDatabaseProvider.overrideWithValue(db),
              shareCardExporterProvider.overrideWithValue(exporter),
              healthPlatformGatewayProvider.overrideWithValue(healthGateway),
              skipOnboardingGateProvider.overrideWithValue(true),
            ],
            child: const AthleticPerformanceApp(),
          ),
        );
        await tester.pumpAndSettle();

        // Open Privacy & Data Control Settings screen
        await tester.tap(find.byKey(const Key('settings_button')));
        await tester.pumpAndSettle();

        final settingsScroll = _scrollableFor(
          const Key('settings_scroll_view'),
        );

        // Enable HealthKit / Health Connect opt-in toggles & authorize
        for (final keyName in [
          'health_toggle_workouts',
          'health_toggle_sleep',
          'health_toggle_nutrition',
        ]) {
          final toggle = find.byKey(Key(keyName));
          await tester.scrollUntilVisible(
            toggle,
            200,
            scrollable: settingsScroll,
          );
          await tester.ensureVisible(toggle);
          await tester.pumpAndSettle();
          await tester.tap(toggle);
          await tester.pumpAndSettle();
        }

        final authHealthBtn = find.byKey(const Key('health_authorize_button'));
        await tester.scrollUntilVisible(
          authHealthBtn,
          200,
          scrollable: settingsScroll,
        );
        await tester.ensureVisible(authHealthBtn);
        await tester.pumpAndSettle();
        await tester.tap(authHealthBtn);
        await tester.pumpAndSettle();

        expect(healthGateway.requestedTypes, contains(HealthDataType.WORKOUT));
        expect(
          healthGateway.requestedTypes,
          contains(HealthDataType.SLEEP_ASLEEP),
        );
        expect(
          healthGateway.requestedTypes,
          contains(HealthDataType.NUTRITION),
        );

        // Export JSON & CSV
        final jsonBtn = find.byKey(const Key('export_json_button'));
        await tester.scrollUntilVisible(
          jsonBtn,
          200,
          scrollable: settingsScroll,
        );
        await tester.ensureVisible(jsonBtn);
        await tester.pumpAndSettle();
        await tester.tap(jsonBtn);
        await tester.pumpAndSettle();

        final csvBtn = find.byKey(const Key('export_csv_button'));
        await tester.tap(csvBtn);
        await tester.pumpAndSettle();

        expect(
          exporter.sharedTextFiles.containsKey(
            'athletic_performance_export.json',
          ),
          isTrue,
        );
        expect(
          exporter.sharedTextFiles.containsKey(
            'athletic_performance_export.csv',
          ),
          isTrue,
        );

        // Trigger 1-tap Account & Data Deletion flow
        final deleteBtn = find.byKey(const Key('delete_account_button'));
        await tester.scrollUntilVisible(
          deleteBtn,
          200,
          scrollable: settingsScroll,
        );
        await tester.ensureVisible(deleteBtn);
        await tester.pumpAndSettle();
        await tester.tap(deleteBtn);
        await tester.pumpAndSettle();

        await tester.tap(
          find.byKey(const Key('confirm_delete_account_button')),
        );
        await tester.pumpAndSettle();

        expect(await db.getAllMealLogs(), isEmpty);
      },
    );
  });
}
