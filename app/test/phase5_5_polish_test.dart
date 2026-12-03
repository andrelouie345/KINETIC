import 'package:athletic_performance/app.dart';
import 'package:athletic_performance/core/database/app_database.dart';
import 'package:athletic_performance/core/database/database_provider.dart';
import 'package:athletic_performance/core/services/audio_cue_service.dart';
import 'package:athletic_performance/core/utils/unit_converter.dart';
import 'package:athletic_performance/features/athletes/domain/athlete_models.dart';
import 'package:athletic_performance/features/profile/application/user_profile_provider.dart';
import 'package:athletic_performance/features/workouts/domain/workout_generator.dart';
import 'package:athletic_performance/features/workouts/domain/workout_models.dart';
import 'package:athletic_performance/features/workouts/presentation/widgets/dynamic_warmup_card.dart';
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

  group('Phase 5.5 Unit & Library Verification', () {
    test('UnitConverter converts canonical kg <-> lb accurately', () {
      expect(UnitConverter.kgToDisplay(100, WeightUnit.kg), 100);
      expect(
        UnitConverter.kgToDisplay(100, WeightUnit.lb),
        closeTo(220.46, 0.05),
      );
      expect(
        UnitConverter.displayToKg(220.462262, WeightUnit.lb),
        closeTo(100.0, 0.01),
      );
      expect(UnitConverter.formatWeight(100, WeightUnit.kg), '100 kg');
      expect(UnitConverter.formatWeight(100, WeightUnit.lb), '220.5 lb');
      expect(UnitConverter.formatVolume(1000, WeightUnit.lb), '2205 lb');
      expect(UnitConverter.formatE1rm(100, WeightUnit.lb), '220.5 lb');
    });

    test('simplified library has 8–10 foundation staples per discipline, 2-frame demos, 3-line cues & athlete photos', () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      final exerciseRows = await db.getAllExercises();
      final catalog = exerciseRows.map(ExerciseItem.fromRow).toList();

      for (final discipline in TrainingDiscipline.values) {
        final foundationCount = catalog
            .where(
              (ex) =>
                  ex.isFoundation &&
                  ex.disciplines.any(
                    (d) => d.toLowerCase() == discipline.label.toLowerCase(),
                  ),
            )
            .length;
        expect(
          foundationCount,
          greaterThanOrEqualTo(8),
          reason:
              '${discipline.label} should have at least 8 foundation staples (found $foundationCount)',
        );
      }

      // Verify every exercise has 2 demo frames & 3-line form cues
      for (final ex in catalog) {
        expect(ex.demoFrames.length, greaterThanOrEqualTo(2));
        expect(ex.formCues.setup, isNotEmpty);
        expect(ex.formCues.execution, isNotEmpty);
        expect(ex.formCues.breathing, isNotEmpty);
      }

      // Verify default generator uses foundation only; Pro unlocks advanced
      final fullGear = {for (final e in EquipmentOption.values) e.label};
      final foundationPlan = WorkoutEngine.generate(
        catalog: catalog,
        discipline: TrainingDiscipline.athletic,
        availableEquipment: fullGear,
        timeLimitMinutes: 60,
        injuryFlags: const {},
        readiness: const ReadinessCheck(sleepQuality: 4, muscleSoreness: 2),
      );
      expect(foundationPlan.exercises, isNotEmpty);
      expect(
        foundationPlan.exercises.every((p) => p.exercise.isFoundation),
        isTrue,
      );

      final proPlan = WorkoutEngine.generate(
        catalog: catalog,
        discipline: TrainingDiscipline.athletic,
        availableEquipment: fullGear,
        timeLimitMinutes: 60,
        injuryFlags: const {},
        readiness: const ReadinessCheck(sleepQuality: 4, muscleSoreness: 2),
        includeAdvanced: true,
      );
      expect(proPlan.exercises.any((p) => !p.exercise.isFoundation), isTrue);

      // Verify warm-up generator always returns 3 targeted moves
      final warmupMoves = DynamicWarmupGenerator.buildForSession(
        foundationPlan.exercises
            .map(
              (p) => ActiveExerciseBlock(
                exercise: p.exercise,
                restSeconds: p.restSeconds,
                previousBest: const ExercisePreviousBest.none(),
                sets: const [],
                swapAlternativesCount: 0,
              ),
            )
            .toList(),
      );
      expect(warmupMoves.length, 3);

      // Verify all 12 famous athletes include photo URLs
      final athletes = (await db.getAllAthletePrograms())
          .map(AthleteProfile.fromRow)
          .toList();
      expect(athletes.length, 12);
      for (final athlete in athletes) {
        expect(athlete.imageUrl, isNotNull);
        expect(athlete.imageUrl, startsWith('https://'));
      }
    });
  });

  group('Phase 5.5 End-to-End UI Flows', () {
    testWidgets(
      'Cold-start Landing -> Sign In (Email/Google/Apple) -> 3-Step Onboarding -> Tailored HomeShell & Empty States',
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
            ],
            child: const AthleticPerformanceApp(),
          ),
        );
        await tester.pumpAndSettle();

        // 1. Lands on full-bleed Kinetic Landing Screen
        expect(find.byKey(const Key('landing_screen')), findsOneWidget);
        expect(
          find.byKey(const Key('landing_get_started_button')),
          findsOneWidget,
        );
        expect(find.byKey(const Key('landing_sign_in_button')), findsOneWidget);
        expect(find.byKey(const Key('landing_guest_button')), findsOneWidget);

        // 2. Tap Sign In -> verify Email, Google & Apple sign-in controls -> Continue Offline Guest
        await tester.tap(find.byKey(const Key('landing_sign_in_button')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('auth_screen')), findsOneWidget);
        expect(find.byKey(const Key('auth_google_button')), findsOneWidget);
        expect(find.byKey(const Key('auth_apple_button')), findsOneWidget);
        expect(find.byKey(const Key('auth_email_input')), findsOneWidget);

        final continueGuest = find.byKey(
          const Key('auth_continue_guest_button'),
        );
        await tester.ensureVisible(continueGuest);
        await tester.pumpAndSettle();
        await tester.tap(continueGuest);
        await tester.pumpAndSettle();

        // 3. 3-Step Onboarding: Goal (Calisthenics) -> Equipment -> Units (lb) + Name
        expect(find.byKey(const Key('onboarding_screen')), findsOneWidget);
        await tester.tap(find.byKey(const Key('onboard_goal_Calisthenics')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('onboard_next_button')));
        await tester.pumpAndSettle();

        // Step 2: Equipment
        expect(find.text('WHAT DO YOU\nTRAIN WITH?'), findsOneWidget);
        await tester.tap(find.byKey(const Key('onboard_next_button')));
        await tester.pumpAndSettle();

        // Step 3: Preferred Units (lb) + Display Name
        await tester.tap(find.byKey(const Key('onboard_unit_lb')));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const Key('onboard_name_input')),
          'Jordan Reid',
        );
        await tester.tap(find.byKey(const Key('onboard_finish_button')));
        await tester.pumpAndSettle();

        // 4. Arrives at HomeShell tailored immediately with initials "JR" & Imperial LB
        expect(find.byKey(const Key('profile_avatar_button')), findsOneWidget);
        expect(find.text('JR'), findsOneWidget);
        expect(await db.getPreference('profile_onboarding_completed'), 'true');
        expect(await db.getPreference('profile_unit_system'), 'imperial');
        expect(
          await db.getPreference('profile_primary_discipline'),
          'Calisthenics',
        );

        // Verify Dashboard Empty State & LB volume header
        final dashScroll = _scrollableFor(const Key('dashboard_scroll_view'));
        await tester.scrollUntilVisible(
          find.byKey(const Key('dashboard_empty_state')),
          200,
          scrollable: dashScroll,
        );
        expect(find.byKey(const Key('dashboard_empty_state')), findsOneWidget);
        expect(find.text('VOLUME (LB)'), findsOneWidget);

        // Verify Fuel Empty State
        final navBar = find.byType(NavigationBar);
        await tester.tap(
          find.descendant(of: navBar, matching: find.text('Fuel')),
        );
        await tester.pumpAndSettle();
        final fuelScroll = _scrollableFor(const Key('fuel_scroll_view'));
        await tester.scrollUntilVisible(
          find.byKey(const Key('fuel_empty_state')),
          250,
          scrollable: fuelScroll,
        );
        expect(find.byKey(const Key('fuel_empty_state')), findsOneWidget);
      },
    );

    testWidgets(
      '5-Section Settings Hub, Global lb->kg Drift storage, 3-Min Warm-Up, 2-Frame Demo & History Calendar Heatmap re-share',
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

        // 1. Open Unified 5-Section Settings Hub via top-right Profile Avatar
        await tester.tap(find.byKey(const Key('settings_button')));
        await tester.pumpAndSettle();

        // Switch global unit from KG -> LB & sync timestamp check
        final settingsScroll = _scrollableFor(
          const Key('settings_scroll_view'),
        );
        final lbToggle = find.byKey(const Key('global_unit_toggle_lb'));
        await tester.scrollUntilVisible(
          lbToggle,
          250,
          scrollable: settingsScroll,
        );
        await tester.ensureVisible(lbToggle);
        await tester.pumpAndSettle();
        await tester.tap(lbToggle);
        await tester.pumpAndSettle();

        final syncBtn = find.byKey(const Key('sync_now_button'));
        await tester.scrollUntilVisible(
          syncBtn,
          250,
          scrollable: settingsScroll,
        );
        await tester.ensureVisible(syncBtn);
        await tester.pumpAndSettle();
        await tester.tap(syncBtn);
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<Text>(find.byKey(const Key('settings_last_synced_label')))
              .data,
          isNot(contains('Never synced')),
        );

        // Return to Dashboard -> Navigate to Train tab
        await tester.pageBack();
        await tester.pumpAndSettle();

        final navBar = find.byType(NavigationBar);
        await tester.tap(
          find.descendant(of: navBar, matching: find.text('Train')),
        );
        await tester.pumpAndSettle();

        // Launch generated Foundation workout
        final trainScroll = _scrollableFor(const Key('train_scroll_view'));
        final startBtn = find.byKey(
          const Key('start_generated_workout_button'),
        );
        await tester.scrollUntilVisible(startBtn, 250, scrollable: trainScroll);
        await tester.ensureVisible(startBtn);
        await tester.pumpAndSettle();
        await tester.tap(startBtn);
        await tester.pumpAndSettle();

        // 2. Expand & check off 3-Minute Dynamic Warm-Up Card
        expect(find.byKey(const Key('dynamic_warmup_card')), findsOneWidget);
        await tester.tap(find.byKey(const Key('warmup_collapse_toggle')));
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('warmup_move_0')), findsOneWidget);
        await tester.tap(find.byKey(const Key('warmup_move_0')));
        await tester.pumpAndSettle();

        // 3. Open 2-Frame AnimatedSwitcher Exercise Demo + 3-Line Form Cues
        final playerScroll = _scrollableFor(
          const Key('active_workout_scroll_view'),
        );
        final demoBtn = find.byKey(const Key('demo_exercise_0'));
        await tester.scrollUntilVisible(demoBtn, 200, scrollable: playerScroll);
        await tester.ensureVisible(demoBtn);
        await tester.pumpAndSettle();
        await tester.tap(demoBtn);
        await tester.pump(const Duration(milliseconds: 350));
        await tester.pump(const Duration(milliseconds: 350));

        expect(find.byKey(const Key('exercise_demo_sheet')), findsOneWidget);
        expect(find.byKey(const Key('demo_animated_switcher')), findsOneWidget);
        expect(find.byKey(const Key('form_cue_setup')), findsOneWidget);
        expect(find.byKey(const Key('form_cue_execution')), findsOneWidget);
        expect(find.byKey(const Key('form_cue_breathing')), findsOneWidget);

        // Toggle to Frame 2 and verify label updates
        final frame1Btn = find.byKey(const Key('demo_frame_1'));
        await tester.ensureVisible(frame1Btn);
        await tester.pump(const Duration(milliseconds: 100));
        await tester.tap(frame1Btn);
        await tester.pump(const Duration(milliseconds: 300));
        expect(
          tester.widget<Text>(find.byKey(const Key('demo_frame_label'))).data,
          contains('02 //'),
        );

        // Close Demo sheet cleanly
        await tester.tap(find.byKey(const Key('close_demo_sheet_button')));
        await tester.pumpAndSettle();

        // 4. Verify LB header, enter 100 lb via Quick Numeric Sheet -> stored canonically as ~45.36 kg in Drift
        final weightHeader0 = find.byKey(const Key('weight_header_0'));
        await tester.scrollUntilVisible(
          weightHeader0,
          200,
          scrollable: playerScroll,
        );
        expect(tester.widget<Text>(weightHeader0).data, contains('(LB)'));
        final weightValue = find.byKey(const Key('weight_value_0_0'));
        await tester.scrollUntilVisible(
          weightValue,
          200,
          scrollable: playerScroll,
        );
        await tester.ensureVisible(weightValue);
        await tester.pumpAndSettle();
        await tester.tap(weightValue);
        await tester.pumpAndSettle();
        expect(find.byKey(const Key('quick_numeric_sheet')), findsOneWidget);
        await tester.enterText(
          find.byKey(const Key('numeric_sheet_input')),
          '100',
        );
        await tester.tap(find.byKey(const Key('numeric_sheet_apply')));
        await tester.pumpAndSettle();

        final completeSet0 = find.byKey(const Key('complete_set_0_0'));
        await tester.tap(completeSet0);
        await tester.pump(const Duration(milliseconds: 250));

        final savedSets = await db.getAllWorkoutSets();
        expect(savedSets.length, 1);
        expect(savedSets.first.weightKg, closeTo(45.36, 0.05));

        // Skip rest and finish workout
        await tester.tap(find.byKey(const Key('skip_rest_button')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('finish_workout_button')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('close_summary_button')));
        await tester.pumpAndSettle();

        // 5. Open Workout History Calendar -> tap today -> inspect sets & re-open Muscle Heatmap Card in LB
        await tester.scrollUntilVisible(
          find.byKey(const Key('train_open_history_button')),
          -300,
          scrollable: trainScroll,
        );
        await tester.tap(find.byKey(const Key('train_open_history_button')));
        await tester.pumpAndSettle();

        expect(find.byKey(const Key('workout_history_screen')), findsOneWidget);
        expect(
          tester
              .widget<Text>(find.byKey(const Key('history_session_volume_0')))
              .data,
          contains('lb'),
        );

        final historyScroll = _scrollableFor(const Key('history_scroll_view'));
        final reopenHeatmapBtn = find.byKey(
          const Key('history_reopen_heatmap_0'),
        );
        await tester.scrollUntilVisible(
          reopenHeatmapBtn,
          200,
          scrollable: historyScroll,
        );
        await tester.ensureVisible(reopenHeatmapBtn);
        await tester.pumpAndSettle();
        await tester.tap(reopenHeatmapBtn);
        await tester.pumpAndSettle();

        expect(
          find.byKey(const Key('share_poster_solid_dark')),
          findsOneWidget,
        );
      },
    );
  });
}
