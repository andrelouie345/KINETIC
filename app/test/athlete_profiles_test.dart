import 'package:athletic_performance/app.dart';
import 'package:athletic_performance/core/database/app_database.dart';
import 'package:athletic_performance/core/database/database_provider.dart';
import 'package:athletic_performance/core/services/audio_cue_service.dart';
import 'package:athletic_performance/features/athletes/domain/athlete_models.dart';
import 'package:athletic_performance/features/profile/application/user_profile_provider.dart';
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';

class _SilentCuePlayer implements AudioCuePlayer {
  @override
  Future<void> play(TimerCue cue) async {}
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

  group('Reality Scaler & Athlete Fueling Models', () {
    test(
      'scales volume down and rest up from Pro -> Amateur -> Rookie',
      () async {
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);

        final rows = await db.getAllAthletePrograms();
        final kobe = rows
            .map(AthleteProfile.fromRow)
            .firstWhere((a) => a.slug == 'black-mamba-666-conditioning');

        final rookieVol = kobe.totalWeeklyScaledSets(RealityTier.rookie);
        final amateurVol = kobe.totalWeeklyScaledSets(RealityTier.amateur);
        final proVol = kobe.totalWeeklyScaledSets(RealityTier.pro);

        expect(rookieVol, lessThan(amateurVol));
        expect(amateurVol, lessThan(proVol));

        final rookieRest = kobe.averageScaledRestSeconds(RealityTier.rookie);
        final proRest = kobe.averageScaledRestSeconds(RealityTier.pro);
        expect(rookieRest, greaterThan(proRest));

        final rookieFuel = kobe.fuelingSplit.scaledForTier(RealityTier.rookie);
        final proFuel = kobe.fuelingSplit.scaledForTier(RealityTier.pro);
        expect(rookieFuel.dailyCalories, lessThan(proFuel.dailyCalories));
      },
    );
  });

  group('Phase 2 End-to-End UI Flows', () {
    testWidgets(
      'Train flow: readiness -> Recovery Mode -> Active Player swap, PR & auto-rest -> Drift save',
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
              audioCuePlayerProvider.overrideWithValue(_SilentCuePlayer()),
              skipOnboardingGateProvider.overrideWithValue(true),
            ],
            child: const AthleticPerformanceApp(),
          ),
        );
        await tester.pumpAndSettle();

        // Go to Train tab
        final navBar = find.byType(NavigationBar);
        await tester.tap(
          find.descendant(of: navBar, matching: find.text('Train')),
        );
        await tester.pumpAndSettle();

        final trainScrollable = _scrollableFor(const Key('train_scroll_view'));

        // Pick MMA discipline
        await tester.scrollUntilVisible(
          find.byKey(const Key('discipline_MMA')),
          150,
          scrollable: trainScrollable,
        );
        await tester.tap(find.byKey(const Key('discipline_MMA')));
        await tester.pumpAndSettle();

        // Trigger fatigue in 5-sec Readiness Check (soreness = 5)
        final soreness5 = find.byKey(const Key('soreness_level_5'));
        await tester.scrollUntilVisible(
          soreness5,
          200,
          scrollable: trainScrollable,
        );
        await tester.ensureVisible(soreness5);
        await tester.pumpAndSettle();
        await tester.tap(soreness5);
        await tester.pumpAndSettle();

        // Recovery Mode banner appears -> enable it
        final recoveryToggle = find.byKey(const Key('recovery_mode_toggle'));
        await tester.scrollUntilVisible(
          recoveryToggle,
          150,
          scrollable: trainScrollable,
        );
        await tester.ensureVisible(recoveryToggle);
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('recovery_mode_banner')), findsOneWidget);
        await tester.tap(recoveryToggle);
        await tester.pumpAndSettle();

        // Launch Active Workout Player
        final startBtn = find.byKey(
          const Key('start_generated_workout_button'),
        );
        await tester.scrollUntilVisible(
          startBtn,
          250,
          scrollable: trainScrollable,
        );
        await tester.ensureVisible(startBtn);
        await tester.pumpAndSettle();
        await tester.tap(startBtn);
        await tester.pumpAndSettle();

        // MMA Round Timer auto-visible with 3m / 5m toggles
        expect(find.byKey(const Key('mma_round_timer_panel')), findsOneWidget);
        await tester.tap(find.byKey(const Key('round_duration_3m')));
        await tester.pumpAndSettle();
        expect(find.text('03:00'), findsOneWidget);

        final playerScrollable = _scrollableFor(
          const Key('active_workout_scroll_view'),
        );

        // 1-tap Swap Exercise on first block
        final firstExerciseFinder = find.byKey(
          const Key('active_exercise_name_0'),
        );
        final swapBtn = find.byKey(const Key('swap_exercise_0'));
        await tester.scrollUntilVisible(
          swapBtn,
          200,
          scrollable: playerScrollable,
        );
        await tester.ensureVisible(swapBtn);
        await tester.pumpAndSettle();
        final originalName = tester.widget<Text>(firstExerciseFinder).data;
        await tester.tap(swapBtn);
        await tester.pumpAndSettle();
        final swappedName = tester.widget<Text>(firstExerciseFinder).data;
        expect(swappedName, isNot(equals(originalName)));

        // Complete first set -> triggers Auto-Rest dock & PR badge & Drift write
        final completeSet0 = find.byKey(const Key('complete_set_0_0'));
        await tester.scrollUntilVisible(
          completeSet0,
          150,
          scrollable: playerScrollable,
        );
        await tester.ensureVisible(completeSet0);
        await tester.pumpAndSettle();
        await tester.tap(completeSet0);
        await tester.pump(const Duration(milliseconds: 250));

        expect(find.byKey(const Key('auto_rest_dock')), findsOneWidget);
        expect(find.byKey(const Key('pr_badge_0_0')), findsOneWidget);

        // Skip rest and finish workout
        await tester.tap(find.byKey(const Key('skip_rest_button')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('finish_workout_button')));
        await tester.pumpAndSettle();

        expect(find.text('SESSION LOGGED OFFLINE'), findsOneWidget);
        expect(await db.countCompletedWorkouts(), 1);
        expect(await db.countPrSets(), 1);

        await tester.tap(find.byKey(const Key('close_summary_button')));
        await tester.pumpAndSettle();
      },
    );

    testWidgets(
      'Athletes hub: search, grayscale B&W cards, Reality Scaler & fueling splits',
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
              audioCuePlayerProvider.overrideWithValue(_SilentCuePlayer()),
              skipOnboardingGateProvider.overrideWithValue(true),
            ],
            child: const AthleticPerformanceApp(),
          ),
        );
        await tester.pumpAndSettle();

        final navBar = find.byType(NavigationBar);
        await tester.tap(
          find.descendant(of: navBar, matching: find.text('Athletes')),
        );
        await tester.pumpAndSettle();

        final athletesScrollable = _scrollableFor(
          const Key('athletes_scroll_view'),
        );

        // Search for Kobe Bryant
        await tester.enterText(
          find.byKey(const Key('athlete_search_input')),
          'Kobe',
        );
        await tester.pumpAndSettle();

        await tester.scrollUntilVisible(
          find.text('KOBE BRYANT'),
          200,
          scrollable: athletesScrollable,
        );
        expect(find.text('KOBE BRYANT'), findsOneWidget);
        expect(
          find.byKey(const Key('grayscale_hero_black-mamba-666-conditioning')),
          findsOneWidget,
        );

        // Toggle Reality Scaler between Rookie and Pro and verify dynamic scaling
        final volumeFinder = find.byKey(
          const Key('athlete_volume_black-mamba-666-conditioning'),
        );
        final restFinder = find.byKey(
          const Key('athlete_rest_black-mamba-666-conditioning'),
        );

        await tester.scrollUntilVisible(
          find.byKey(const Key('reality_tier_rookie')),
          -200,
          scrollable: athletesScrollable,
        );
        await tester.tap(find.byKey(const Key('reality_tier_rookie')));
        await tester.pumpAndSettle();

        await tester.scrollUntilVisible(
          volumeFinder,
          200,
          scrollable: athletesScrollable,
        );
        final rookieVolumeText = tester.widget<Text>(volumeFinder).data;
        final rookieRestText = tester.widget<Text>(restFinder).data;

        await tester.scrollUntilVisible(
          find.byKey(const Key('reality_tier_pro')),
          -200,
          scrollable: athletesScrollable,
        );
        await tester.tap(find.byKey(const Key('reality_tier_pro')));
        await tester.pumpAndSettle();

        // Toggle optional fueling splits on
        await tester.tap(find.byKey(const Key('hub_fueling_splits_toggle')));
        await tester.pumpAndSettle();

        await tester.scrollUntilVisible(
          find.byKey(
            const Key('athlete_fueling_preview_black-mamba-666-conditioning'),
          ),
          200,
          scrollable: athletesScrollable,
        );
        final proVolumeText = tester.widget<Text>(volumeFinder).data;
        final proRestText = tester.widget<Text>(restFinder).data;

        expect(rookieVolumeText, isNot(equals(proVolumeText)));
        expect(rookieRestText, isNot(equals(proRestText)));
        expect(
          find.byKey(
            const Key('athlete_fueling_preview_black-mamba-666-conditioning'),
          ),
          findsOneWidget,
        );
      },
    );
  });
}
