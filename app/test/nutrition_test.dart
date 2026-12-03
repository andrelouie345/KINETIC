import 'dart:typed_data';

import 'package:athletic_performance/app.dart';
import 'package:athletic_performance/core/database/app_database.dart';
import 'package:athletic_performance/core/database/database_provider.dart';
import 'package:athletic_performance/features/nutrition/domain/fuel_train_bridge.dart';
import 'package:athletic_performance/features/nutrition/domain/nutrition_models.dart';
import 'package:athletic_performance/features/nutrition/presentation/widgets/meal_photo_picker_service.dart';
import 'package:athletic_performance/features/profile/application/user_profile_provider.dart';
import 'package:athletic_performance/features/workouts/domain/workout_models.dart';
import 'package:drift/drift.dart' as drift;
import 'package:drift/native.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:image_picker/image_picker.dart';

class _FakeMealPhotoPicker implements MealPhotoPicker {
  @override
  Future<PickedMealPhoto?> pick(ImageSource source) async {
    return PickedMealPhoto(
      bytes: Uint8List.fromList([0xFF, 0xD8, 0xFF, 0xD9]),
      fileName: 'post_workout_bowl.jpg',
    );
  }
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

  group('Fuel-to-Train Bridge', () {
    test(
      'lowers carbs/calories on Rest Day and boosts on High-Intensity Day',
      () async {
        final db = AppDatabase(NativeDatabase.memory());
        addTearDown(db.close);

        final restTargets = FuelTrainBridge.evaluate(
          mode: FuelDayMode.auto,
          todaysWorkouts: const [],
        );
        expect(restTargets.classification, TrainingDayClassification.rest);
        expect(restTargets.carbDeltaG, lessThan(0));
        expect(restTargets.calorieDelta, lessThan(0));
        expect(restTargets.proteinG, 175);

        // Log a high-intensity MMA workout today in Drift
        await db.upsertWorkout(
          LocalWorkoutsCompanion.insert(
            id: 'wk-mma-today',
            userId: 'local-athlete',
            title: 'MMA Fight Conditioning',
            discipline: const drift.Value('MMA'),
            recoveryMode: const drift.Value(false),
            startedAt: drift.Value(DateTime.now().toUtc()),
            completedAt: drift.Value(DateTime.now().toUtc()),
            totalVolumeKg: const drift.Value(3200),
          ),
        );

        final todaysWorkouts = await db.getWorkoutsForDate(DateTime.now());
        final highTargets = FuelTrainBridge.evaluate(
          mode: FuelDayMode.auto,
          todaysWorkouts: todaysWorkouts,
        );

        expect(
          highTargets.classification,
          TrainingDayClassification.highIntensity,
        );
        expect(highTargets.carbDeltaG, greaterThan(0));
        expect(highTargets.calorieDelta, greaterThan(0));
        expect(
          highTargets.adjustedCalories,
          greaterThan(restTargets.adjustedCalories),
        );
        expect(
          highTargets.adjustedCarbsG,
          greaterThan(restTargets.adjustedCarbsG),
        );

        // Active Recovery Mode session holds moderate baseline
        final recoveryTargets = FuelTrainBridge.evaluate(
          mode: FuelDayMode.auto,
          todaysWorkouts: const [],
          activeWorkoutDiscipline: TrainingDiscipline.athletic,
          activeWorkoutRecoveryMode: true,
        );
        expect(
          recoveryTargets.classification,
          TrainingDayClassification.moderate,
        );
        expect(recoveryTargets.calorieDelta, 0);
      },
    );
  });

  group('Quick-Tweak & Nutrition Models', () {
    test('recomputes macros proportionally when tweaking ingredient grams', () {
      const chicken = DetectedIngredient(
        name: 'Chicken Breast',
        estimatedGrams: 100,
        minGrams: 50,
        maxGrams: 300,
        per100g: MacroValues(calories: 165, proteinG: 31, carbsG: 0, fatG: 3.6),
      );
      expect(chicken.macros.calories, 165);
      expect(chicken.macros.proteinG, 31);

      final larger = chicken.copyWith(estimatedGrams: 200);
      expect(larger.macros.calories, 330);
      expect(larger.macros.proteinG, 62);
    });

    test('supports per-serving vs per-100g switching and serving scaling', () {
      const yogurt = FoodLookupItem(
        externalId: '0737628064502',
        name: 'Greek Yogurt',
        source: FoodSource.openFoodFacts,
        servingSizeG: 170,
        servingLabel: '1 cup (170g)',
        defaultBasis: 'per_serving',
        per100g: MacroValues(
          calories: 59,
          proteinG: 10.3,
          carbsG: 3.6,
          fatG: 0.4,
        ),
        perServing: MacroValues(
          calories: 100,
          proteinG: 17.5,
          carbsG: 6.1,
          fatG: 0.7,
        ),
      );

      final draft = QuickTweakDraft.fromFoodLookup(yogurt);
      expect(draft.computedMacros.calories, 100);

      final doubled = draft.copyWith(servingsMultiplier: 2.0);
      expect(doubled.computedMacros.calories, 200);

      final per100 = draft.copyWith(usePer100gBasis: true);
      expect(per100.computedMacros.calories, 59);
    });
  });

  group('Phase 3 End-to-End Fuel UI Flows', () {
    testWidgets(
      'Snap Meal -> Quick-Tweak sliders -> Save to My Local Meals -> 1-tap re-log',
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
              mealPhotoPickerProvider.overrideWithValue(_FakeMealPhotoPicker()),
              skipOnboardingGateProvider.overrideWithValue(true),
            ],
            child: const AthleticPerformanceApp(),
          ),
        );
        await tester.pumpAndSettle();

        // Navigate to Fuel tab
        final navBar = find.byType(NavigationBar);
        await tester.tap(
          find.descendant(of: navBar, matching: find.text('Fuel')),
        );
        await tester.pumpAndSettle();

        // Tap Snap Meal quick action -> Camera -> opens Quick-Tweak sheet
        await tester.tap(find.byKey(const Key('snap_meal_button')));
        await tester.pumpAndSettle();
        await tester.tap(find.byKey(const Key('snap_meal_camera_option')));
        await tester.pumpAndSettle();

        expect(find.text('Quick-Tweak Portion'), findsOneWidget);
        final kcalFinder = find.byKey(const Key('quick_tweak_calories'));
        final initialKcal = int.parse(tester.widget<Text>(kcalFinder).data!);

        // Slide first detected ingredient (Chicken Breast) upward
        final slider0 = find.byKey(const Key('ingredient_slider_0'));
        await tester.drag(slider0, const Offset(120, 0));
        await tester.pumpAndSettle();
        final tweakedKcal = int.parse(tester.widget<Text>(kcalFinder).data!);
        expect(tweakedKcal, greaterThan(initialKcal));

        // Enable 1-tap "Save to My Local Meals" and confirm
        final saveToggle = find.byKey(const Key('save_to_local_meals_toggle'));
        await tester.ensureVisible(saveToggle);
        await tester.pumpAndSettle();
        await tester.tap(saveToggle);
        await tester.pumpAndSettle();

        final confirmBtn = find.byKey(const Key('confirm_log_meal_button'));
        await tester.ensureVisible(confirmBtn);
        await tester.pumpAndSettle();
        await tester.tap(confirmBtn);
        await tester.pumpAndSettle();

        // Verify persisted in Drift LocalMealLogs AND LocalSavedMeals
        expect((await db.getMealLogsForDate(DateTime.now())).length, 1);
        expect((await db.getSavedMeals()).length, 1);

        // Scroll to My Local Meals and 1-tap "+ Log"
        final fuelScroll = _scrollableFor(const Key('fuel_scroll_view'));
        final quickLogBtn = find.byKey(const Key('quick_log_saved_meal_0'));
        await tester.scrollUntilVisible(
          quickLogBtn,
          200,
          scrollable: fuelScroll,
        );
        await tester.ensureVisible(quickLogBtn);
        await tester.pumpAndSettle();
        await tester.tap(quickLogBtn);
        await tester.pumpAndSettle();

        expect((await db.getMealLogsForDate(DateTime.now())).length, 2);
      },
    );

    testWidgets(
      'Barcode lookup, USDA text search, and Fuel-to-Train Bridge dynamic targets',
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
              skipOnboardingGateProvider.overrideWithValue(true),
            ],
            child: const AthleticPerformanceApp(),
          ),
        );
        await tester.pumpAndSettle();

        final navBar = find.byType(NavigationBar);
        await tester.tap(
          find.descendant(of: navBar, matching: find.text('Fuel')),
        );
        await tester.pumpAndSettle();

        // Verify Fuel-to-Train Bridge shifts calorie & carb targets Rest -> High Day
        await tester.tap(find.byKey(const Key('fuel_day_mode_rest')));
        await tester.pumpAndSettle();
        final restTargetText = tester
            .widget<Text>(find.byKey(const Key('fuel_target_calories')))
            .data;

        await tester.tap(find.byKey(const Key('fuel_day_mode_highIntensity')));
        await tester.pumpAndSettle();
        final highTargetText = tester
            .widget<Text>(find.byKey(const Key('fuel_target_calories')))
            .data;

        expect(restTargetText, isNot(equals(highTargetText)));
        expect(highTargetText, contains('2969'));
        expect(restTargetText, contains('2449'));

        // Scan Barcode -> manual barcode entry -> Quick-Tweak per-100g vs serving
        await tester.tap(find.byKey(const Key('scan_barcode_button')));
        await tester.pumpAndSettle();
        await tester.enterText(
          find.byKey(const Key('manual_barcode_input')),
          '0737628064502',
        );
        await tester.tap(find.byKey(const Key('submit_manual_barcode_button')));
        await tester.pumpAndSettle();

        expect(
          find.text('Greek Strained Yogurt 0% (Kinetic Dairy)'),
          findsOneWidget,
        );
        expect(
          tester
              .widget<Text>(find.byKey(const Key('quick_tweak_calories')))
              .data,
          '100',
        );

        await tester.tap(find.byKey(const Key('basis_100g')));
        await tester.pumpAndSettle();
        expect(
          tester
              .widget<Text>(find.byKey(const Key('quick_tweak_calories')))
              .data,
          '59',
        );

        final confirmBtn = find.byKey(const Key('confirm_log_meal_button'));
        await tester.ensureVisible(confirmBtn);
        await tester.pumpAndSettle();
        await tester.tap(confirmBtn);
        await tester.pumpAndSettle();

        // Search USDA whole food
        final fuelScroll = _scrollableFor(const Key('fuel_scroll_view'));
        final searchInput = find.byKey(const Key('food_search_input'));
        await tester.scrollUntilVisible(
          searchInput,
          200,
          scrollable: fuelScroll,
        );
        await tester.ensureVisible(searchInput);
        await tester.pumpAndSettle();
        await tester.enterText(searchInput, 'Salmon');
        await tester.tap(find.byKey(const Key('food_search_submit')));
        await tester.pumpAndSettle();

        expect(find.text('Atlantic Salmon, Baked'), findsOneWidget);
      },
    );
  });
}
