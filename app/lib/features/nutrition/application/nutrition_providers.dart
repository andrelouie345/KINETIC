import 'dart:convert';

import 'package:drift/drift.dart' as drift;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../../../core/utils/id_generator.dart';
import '../../auth/auth_repository.dart';
import '../../profile/application/user_profile_provider.dart';
import '../../workouts/application/active_workout_controller.dart';
import '../data/nutrition_repository.dart';
import '../domain/fuel_train_bridge.dart';
import '../domain/nutrition_models.dart';

/// Today's meal logs from offline-first Drift SQLite.
final todayMealLogsProvider = FutureProvider<List<LocalMealLog>>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return db.getMealLogsForDate(DateTime.now());
});

/// Reusable local meals saved via the 1-tap "Save to My Local Meals" option.
final savedMealsProvider = FutureProvider<List<LocalSavedMeal>>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return db.getSavedMeals();
});

/// Today's workouts queried from Drift to drive the Fuel-to-Train Bridge.
final todayWorkoutsProvider = FutureProvider<List<LocalWorkout>>((ref) {
  final db = ref.watch(appDatabaseProvider);
  return db.getWorkoutsForDate(DateTime.now());
});

class FuelDayModeNotifier extends Notifier<FuelDayMode> {
  @override
  FuelDayMode build() => FuelDayMode.auto;

  void select(FuelDayMode mode) {
    state = mode;
  }
}

final fuelDayModeProvider = NotifierProvider<FuelDayModeNotifier, FuelDayMode>(
  FuelDayModeNotifier.new,
);

/// Live Fuel-to-Train Bridge targets reacting to user TDEE, today's workouts & active session.
final dynamicFuelTargetsProvider = Provider<DynamicFuelTargets>((ref) {
  final profile = ref.watch(userProfileProvider);
  final mode = ref.watch(fuelDayModeProvider);
  final workouts = ref.watch(todayWorkoutsProvider).asData?.value ?? const [];
  final activeSession = ref.watch(activeWorkoutProvider);

  return FuelTrainBridge.evaluate(
    base: profile.tdeeResult.toBaseFuelTargets(),
    mode: mode,
    todaysWorkouts: workouts,
    activeWorkoutDiscipline: activeSession?.discipline,
    activeWorkoutRecoveryMode: activeSession?.recoveryMode ?? false,
  );
});

@immutable
class DailyMacroSummary {
  const DailyMacroSummary({
    required this.consumed,
    required this.targets,
    required this.mealCount,
  });

  final MacroValues consumed;
  final DynamicFuelTargets targets;
  final int mealCount;

  int get remainingCalories =>
      (targets.adjustedCalories - consumed.calories.round());
}

final dailyMacroSummaryProvider = Provider<AsyncValue<DailyMacroSummary>>((
  ref,
) {
  final targets = ref.watch(dynamicFuelTargetsProvider);
  final logsAsync = ref.watch(todayMealLogsProvider);

  return logsAsync.whenData((logs) {
    final consumed = logs.fold<MacroValues>(
      const MacroValues.zero(),
      (sum, item) =>
          sum +
          MacroValues(
            calories: item.calories,
            proteinG: item.proteinG,
            carbsG: item.carbsG,
            fatG: item.fatG,
            fiberG: item.fiberG,
          ),
    );
    return DailyMacroSummary(
      consumed: consumed,
      targets: targets,
      mealCount: logs.length,
    );
  });
});

@immutable
class NutritionSearchState {
  const NutritionSearchState({
    this.isSearching = false,
    this.isAnalyzingPhoto = false,
    this.query = '',
    this.results = const [],
    this.errorMessage,
  });

  final bool isSearching;
  final bool isAnalyzingPhoto;
  final String query;
  final List<FoodLookupItem> results;
  final String? errorMessage;

  NutritionSearchState copyWith({
    bool? isSearching,
    bool? isAnalyzingPhoto,
    String? query,
    List<FoodLookupItem>? results,
    String? errorMessage,
    bool clearError = false,
  }) {
    return NutritionSearchState(
      isSearching: isSearching ?? this.isSearching,
      isAnalyzingPhoto: isAnalyzingPhoto ?? this.isAnalyzingPhoto,
      query: query ?? this.query,
      results: results ?? this.results,
      errorMessage: clearError ? null : (errorMessage ?? this.errorMessage),
    );
  }
}

class NutritionController extends Notifier<NutritionSearchState> {
  @override
  NutritionSearchState build() => const NutritionSearchState();

  Future<QuickTweakDraft?> lookupBarcode(String barcode) async {
    state = state.copyWith(isSearching: true, clearError: true);
    try {
      final item = await ref
          .read(nutritionRepositoryProvider)
          .lookupBarcode(barcode);
      state = state.copyWith(isSearching: false);
      if (item == null) {
        state = state.copyWith(
          errorMessage: 'No food found for barcode $barcode.',
        );
        return null;
      }
      return QuickTweakDraft.fromFoodLookup(item);
    } catch (e) {
      state = state.copyWith(isSearching: false, errorMessage: e.toString());
      return null;
    }
  }

  Future<void> searchFoods(String query) async {
    final trimmed = query.trim();
    if (trimmed.isEmpty) {
      state = state.copyWith(query: '', results: const [], clearError: true);
      return;
    }
    state = state.copyWith(query: trimmed, isSearching: true, clearError: true);
    try {
      final items = await ref
          .read(nutritionRepositoryProvider)
          .searchFoods(trimmed);
      state = state.copyWith(isSearching: false, results: items);
    } catch (e) {
      state = state.copyWith(isSearching: false, errorMessage: e.toString());
    }
  }

  Future<QuickTweakDraft?> analyzePhoto({
    required Uint8List bytes,
    required String fileName,
    MealType mealType = MealType.lunch,
  }) async {
    state = state.copyWith(isAnalyzingPhoto: true, clearError: true);
    try {
      final analysis = await ref
          .read(nutritionRepositoryProvider)
          .analyzeMealPhoto(
            imageBytes: bytes,
            fileName: fileName,
            mealType: mealType,
          );
      state = state.copyWith(isAnalyzingPhoto: false);
      return QuickTweakDraft.fromPhotoAnalysis(analysis, mealType: mealType);
    } catch (e) {
      state = state.copyWith(
        isAnalyzingPhoto: false,
        errorMessage: e.toString(),
      );
      return null;
    }
  }

  /// Persists a tweaked draft into Drift `LocalMealLogs` and optionally also
  /// saves it into `LocalSavedMeals` via the 1-tap "Save to My Local Meals" switch.
  Future<void> logQuickTweakDraft(
    QuickTweakDraft draft, {
    required bool saveToLocalMeals,
  }) async {
    final db = ref.read(appDatabaseProvider);
    final auth = ref.read(authRepositoryProvider).currentSnapshot;
    final userId = auth.user?.id ?? 'local-athlete';
    final now = DateTime.now().toUtc();
    final macros = draft.computedMacros;

    String? savedMealId;
    if (saveToLocalMeals) {
      savedMealId = IdGenerator.uuidV4();
      final savedSource = draft.source == FoodSource.savedMeal
          ? FoodSource.custom.dbValue
          : draft.source.dbValue;
      await db.upsertSavedMeal(
        LocalSavedMealsCompanion.insert(
          id: savedMealId,
          userId: userId,
          name: draft.name,
          barcode: drift.Value(draft.barcode),
          source: drift.Value(savedSource),
          externalFoodId: drift.Value(draft.externalFoodId),
          servingSizeG: drift.Value(draft.totalEstimatedGrams),
          servingLabel: drift.Value(
            draft.servingLabel ?? '${draft.totalEstimatedGrams.round()}g',
          ),
          calories: drift.Value(macros.calories),
          proteinG: drift.Value(macros.proteinG),
          carbsG: drift.Value(macros.carbsG),
          fatG: drift.Value(macros.fatG),
          fiberG: drift.Value(macros.fiberG),
          ingredientsJson: drift.Value(
            jsonEncode(draft.ingredients.map((i) => i.toJson()).toList()),
          ),
          isFavorite: const drift.Value(true),
          updatedAt: drift.Value(now),
        ),
      );
    }

    await db.upsertMealLog(
      LocalMealLogsCompanion.insert(
        id: IdGenerator.uuidV4(),
        userId: userId,
        savedMealId: drift.Value(savedMealId),
        mealType: drift.Value(draft.mealType.dbValue),
        name: draft.name,
        source: drift.Value(draft.source.dbValue),
        externalFoodId: drift.Value(draft.externalFoodId),
        barcode: drift.Value(draft.barcode),
        servings: drift.Value(
          draft.isMultiIngredient ? 1.0 : draft.servingsMultiplier,
        ),
        calories: drift.Value(macros.calories),
        proteinG: drift.Value(macros.proteinG),
        carbsG: drift.Value(macros.carbsG),
        fatG: drift.Value(macros.fatG),
        fiberG: drift.Value(macros.fiberG),
        photoUrl: drift.Value(draft.photoStoragePath),
        aiConfidence: drift.Value(draft.aiConfidence),
        loggedAt: drift.Value(now),
        updatedAt: drift.Value(now),
      ),
    );

    _invalidateNutritionProviders();
  }

  Future<void> quickLogSavedMeal(
    LocalSavedMeal meal, {
    MealType mealType = MealType.snack,
  }) async {
    final db = ref.read(appDatabaseProvider);
    final auth = ref.read(authRepositoryProvider).currentSnapshot;
    final userId = auth.user?.id ?? 'local-athlete';
    final now = DateTime.now().toUtc();

    await db.upsertMealLog(
      LocalMealLogsCompanion.insert(
        id: IdGenerator.uuidV4(),
        userId: userId,
        savedMealId: drift.Value(meal.id),
        mealType: drift.Value(mealType.dbValue),
        name: meal.name,
        source: drift.Value(FoodSource.savedMeal.dbValue),
        barcode: drift.Value(meal.barcode),
        calories: drift.Value(meal.calories),
        proteinG: drift.Value(meal.proteinG),
        carbsG: drift.Value(meal.carbsG),
        fatG: drift.Value(meal.fatG),
        fiberG: drift.Value(meal.fiberG),
        loggedAt: drift.Value(now),
        updatedAt: drift.Value(now),
      ),
    );

    _invalidateNutritionProviders();
  }

  Future<void> deleteMealLog(String id) async {
    await ref.read(appDatabaseProvider).deleteMealLog(id);
    _invalidateNutritionProviders();
  }

  Future<void> deleteSavedMeal(String id) async {
    await ref.read(appDatabaseProvider).deleteSavedMeal(id);
    _invalidateNutritionProviders();
  }

  void _invalidateNutritionProviders() {
    ref.invalidate(todayMealLogsProvider);
    ref.invalidate(savedMealsProvider);
    ref.invalidate(localCacheSummaryProvider);
  }
}

final nutritionControllerProvider =
    NotifierProvider<NutritionController, NutritionSearchState>(
      NutritionController.new,
    );
