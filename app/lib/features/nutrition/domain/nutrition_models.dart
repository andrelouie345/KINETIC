import 'package:flutter/foundation.dart';

enum MealType {
  breakfast('breakfast', 'Breakfast'),
  lunch('lunch', 'Lunch'),
  dinner('dinner', 'Dinner'),
  preWorkout('pre_workout', 'Pre-Workout'),
  postWorkout('post_workout', 'Post-Workout'),
  snack('snack', 'Snack');

  const MealType(this.dbValue, this.label);

  final String dbValue;
  final String label;

  static MealType fromDb(String value) {
    return MealType.values.firstWhere(
      (m) => m.dbValue == value,
      orElse: () => MealType.snack,
    );
  }
}

enum FoodSource {
  openFoodFacts('open_food_facts', 'Verified Nutrition'),
  usda('usda', 'Verified Nutrition'),
  aiEstimate('ai_estimate', 'AI Estimate'),
  visionAi('vision_ai', 'AI Estimate'),
  savedMeal('saved_meal', 'Saved Meal'),
  custom('custom', 'Custom');

  const FoodSource(this.dbValue, this.label);

  final String dbValue;
  final String label;

  static FoodSource fromDb(String value) {
    return FoodSource.values.firstWhere(
      (s) => s.dbValue == value,
      orElse: () => FoodSource.custom,
    );
  }
}

@immutable
class MacroValues {
  const MacroValues({
    required this.calories,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
    this.fiberG = 0,
  });

  const MacroValues.zero()
    : calories = 0,
      proteinG = 0,
      carbsG = 0,
      fatG = 0,
      fiberG = 0;

  factory MacroValues.fromJson(Map<String, dynamic> json) {
    return MacroValues(
      calories: (json['calories'] as num?)?.toDouble() ?? 0,
      proteinG: (json['proteinG'] as num?)?.toDouble() ?? 0,
      carbsG: (json['carbsG'] as num?)?.toDouble() ?? 0,
      fatG: (json['fatG'] as num?)?.toDouble() ?? 0,
      fiberG: (json['fiberG'] as num?)?.toDouble() ?? 0,
    );
  }

  final double calories;
  final double proteinG;
  final double carbsG;
  final double fatG;
  final double fiberG;

  MacroValues scale(double multiplier) {
    final safe = multiplier < 0 ? 0.0 : multiplier;
    return MacroValues(
      calories: _round1(calories * safe),
      proteinG: _round1(proteinG * safe),
      carbsG: _round1(carbsG * safe),
      fatG: _round1(fatG * safe),
      fiberG: _round1(fiberG * safe),
    );
  }

  MacroValues operator +(MacroValues other) {
    return MacroValues(
      calories: _round1(calories + other.calories),
      proteinG: _round1(proteinG + other.proteinG),
      carbsG: _round1(carbsG + other.carbsG),
      fatG: _round1(fatG + other.fatG),
      fiberG: _round1(fiberG + other.fiberG),
    );
  }

  static double _round1(double v) => (v * 10).roundToDouble() / 10;
}

/// Normalized product/whole-food result returned by the `lookup-food` Edge Function.
@immutable
class FoodLookupItem {
  const FoodLookupItem({
    required this.externalId,
    required this.name,
    required this.source,
    required this.servingSizeG,
    required this.servingLabel,
    required this.defaultBasis,
    required this.per100g,
    required this.perServing,
    this.brand,
    this.barcode,
    this.imageUrl,
    this.aiConfidence,
  });

  factory FoodLookupItem.fromJson(Map<String, dynamic> json) {
    return FoodLookupItem(
      externalId: (json['externalId'] as String?) ?? '',
      name: (json['name'] as String?) ?? 'Food Item',
      brand: json['brand'] as String?,
      barcode: json['barcode'] as String?,
      source: FoodSource.fromDb((json['source'] as String?) ?? 'usda'),
      servingSizeG: (json['servingSizeG'] as num?)?.toDouble() ?? 100,
      servingLabel: (json['servingLabel'] as String?) ?? '100g',
      defaultBasis: (json['defaultBasis'] as String?) ?? 'per_serving',
      per100g: MacroValues.fromJson(
        (json['per100g'] as Map<String, dynamic>?) ?? const {},
      ),
      perServing: MacroValues.fromJson(
        (json['perServing'] as Map<String, dynamic>?) ?? const {},
      ),
      imageUrl: json['imageUrl'] as String?,
      aiConfidence: (json['aiConfidence'] as num?)?.toDouble(),
    );
  }

  final String externalId;
  final String name;
  final String? brand;
  final String? barcode;
  final FoodSource source;
  final double servingSizeG;
  final String servingLabel;
  final String defaultBasis;
  final MacroValues per100g;
  final MacroValues perServing;
  final String? imageUrl;
  final double? aiConfidence;
}

/// Individual ingredient detected by `analyze-meal-photo` with adjustable gram slider.
@immutable
class DetectedIngredient {
  const DetectedIngredient({
    required this.name,
    required this.estimatedGrams,
    required this.minGrams,
    required this.maxGrams,
    required this.per100g,
  });

  factory DetectedIngredient.fromJson(Map<String, dynamic> json) {
    final grams = ((json['estimatedGrams'] as num?)?.toDouble() ?? 100).clamp(
      10.0,
      1200.0,
    );
    final minG = ((json['minGrams'] as num?)?.toDouble() ?? (grams * 0.35))
        .clamp(5.0, grams);
    final maxG = ((json['maxGrams'] as num?)?.toDouble() ?? (grams * 2.2))
        .clamp(grams + 20, 1200.0);

    return DetectedIngredient(
      name: (json['name'] as String?) ?? 'Ingredient',
      estimatedGrams: grams,
      minGrams: minG,
      maxGrams: maxG,
      per100g: MacroValues(
        calories: (json['caloriesPer100g'] as num?)?.toDouble() ?? 0,
        proteinG: (json['proteinPer100g'] as num?)?.toDouble() ?? 0,
        carbsG: (json['carbsPer100g'] as num?)?.toDouble() ?? 0,
        fatG: (json['fatPer100g'] as num?)?.toDouble() ?? 0,
        fiberG: (json['fiberPer100g'] as num?)?.toDouble() ?? 0,
      ),
    );
  }

  final String name;
  final double estimatedGrams;
  final double minGrams;
  final double maxGrams;
  final MacroValues per100g;

  MacroValues get macros => per100g.scale(estimatedGrams / 100.0);

  DetectedIngredient copyWith({double? estimatedGrams}) {
    return DetectedIngredient(
      name: name,
      estimatedGrams: (estimatedGrams ?? this.estimatedGrams).clamp(
        minGrams,
        maxGrams,
      ),
      minGrams: minGrams,
      maxGrams: maxGrams,
      per100g: per100g,
    );
  }

  Map<String, dynamic> toJson() => {
    'name': name,
    'grams': estimatedGrams.round(),
    'calories': macros.calories,
    'proteinG': macros.proteinG,
    'carbsG': macros.carbsG,
    'fatG': macros.fatG,
  };
}

/// Structured Vision LLM response from `analyze-meal-photo`.
@immutable
class MealPhotoAnalysis {
  const MealPhotoAnalysis({
    required this.mealName,
    required this.confidence,
    required this.ingredients,
    this.storagePath,
    this.isOfflineDemo = false,
    this.needsRetake = false,
    this.warningMessage,
  });

  factory MealPhotoAnalysis.fromJson(Map<String, dynamic> json) {
    final raw = (json['ingredients'] as List?) ?? const [];
    final confidence = ((json['confidence'] as num?)?.toDouble() ?? 0.85).clamp(
      0.0,
      1.0,
    );
    final ingredients = raw
        .whereType<Map<String, dynamic>>()
        .map(DetectedIngredient.fromJson)
        .toList();
    final needsRetake =
        (json['needsRetake'] as bool?) ??
        (confidence < 0.45 || ingredients.isEmpty);
    return MealPhotoAnalysis(
      mealName: (json['mealName'] as String?) ?? 'Analyzed Meal',
      confidence: confidence,
      storagePath: json['storagePath'] as String?,
      needsRetake: needsRetake,
      warningMessage:
          (json['warning'] as String?) ??
          (needsRetake
              ? 'Photo appeared blurry or unclear. Retake in bright lighting or adjust sliders below.'
              : null),
      ingredients: ingredients,
    );
  }

  final String mealName;
  final double confidence;
  final List<DetectedIngredient> ingredients;
  final String? storagePath;
  final bool isOfflineDemo;
  final bool needsRetake;
  final String? warningMessage;

  MacroValues get totalMacros => ingredients.fold<MacroValues>(
    const MacroValues.zero(),
    (sum, item) => sum + item.macros,
  );
}

/// Unified draft consumed by the 2-second "Quick-Tweak" confirmation sheet.
@immutable
class QuickTweakDraft {
  const QuickTweakDraft({
    required this.name,
    required this.source,
    required this.mealType,
    required this.ingredients,
    this.brand,
    this.barcode,
    this.externalFoodId,
    this.servingLabel,
    this.servingSizeG,
    this.usePer100gBasis = false,
    this.servingsMultiplier = 1.0,
    this.singleFoodItem,
    this.photoStoragePath,
    this.aiConfidence,
    this.isOfflinePreview = false,
    this.needsRetake = false,
    this.warningMessage,
  });

  factory QuickTweakDraft.fromFoodLookup(
    FoodLookupItem item, {
    MealType mealType = MealType.snack,
  }) {
    return QuickTweakDraft(
      name: item.brand != null ? '${item.name} (${item.brand})' : item.name,
      brand: item.brand,
      barcode: item.barcode,
      externalFoodId: item.externalId,
      source: item.source,
      mealType: mealType,
      servingLabel: item.servingLabel,
      servingSizeG: item.servingSizeG,
      usePer100gBasis: item.defaultBasis == 'per_100g',
      singleFoodItem: item,
      ingredients: const [],
      aiConfidence: item.aiConfidence,
    );
  }

  factory QuickTweakDraft.fromPhotoAnalysis(
    MealPhotoAnalysis analysis, {
    MealType mealType = MealType.lunch,
  }) {
    return QuickTweakDraft(
      name: analysis.mealName,
      source: FoodSource.visionAi,
      mealType: mealType,
      ingredients: analysis.ingredients,
      photoStoragePath: analysis.storagePath,
      aiConfidence: analysis.confidence,
      isOfflinePreview: analysis.isOfflineDemo,
      needsRetake: analysis.needsRetake,
      warningMessage: analysis.warningMessage,
    );
  }

  final String name;
  final String? brand;
  final String? barcode;
  final String? externalFoodId;
  final FoodSource source;
  final MealType mealType;
  final List<DetectedIngredient> ingredients;
  final String? servingLabel;
  final double? servingSizeG;
  final bool usePer100gBasis;
  final double servingsMultiplier;
  final FoodLookupItem? singleFoodItem;
  final String? photoStoragePath;
  final double? aiConfidence;
  final bool isOfflinePreview;
  final bool needsRetake;
  final String? warningMessage;

  bool get isMultiIngredient => ingredients.isNotEmpty;

  MacroValues get computedMacros {
    if (isMultiIngredient) {
      return ingredients.fold<MacroValues>(
        const MacroValues.zero(),
        (sum, item) => sum + item.macros,
      );
    }
    final food = singleFoodItem;
    if (food == null) return const MacroValues.zero();
    final basis = usePer100gBasis ? food.per100g : food.perServing;
    return basis.scale(servingsMultiplier);
  }

  double get totalEstimatedGrams {
    if (isMultiIngredient) {
      return ingredients.fold<double>(0, (sum, i) => sum + i.estimatedGrams);
    }
    final baseG = usePer100gBasis ? 100.0 : (servingSizeG ?? 100.0);
    return baseG * servingsMultiplier;
  }

  QuickTweakDraft copyWith({
    String? name,
    MealType? mealType,
    List<DetectedIngredient>? ingredients,
    bool? usePer100gBasis,
    double? servingsMultiplier,
  }) {
    return QuickTweakDraft(
      name: name ?? this.name,
      brand: brand,
      barcode: barcode,
      externalFoodId: externalFoodId,
      source: source,
      mealType: mealType ?? this.mealType,
      ingredients: ingredients ?? this.ingredients,
      servingLabel: servingLabel,
      servingSizeG: servingSizeG,
      usePer100gBasis: usePer100gBasis ?? this.usePer100gBasis,
      servingsMultiplier: servingsMultiplier ?? this.servingsMultiplier,
      singleFoodItem: singleFoodItem,
      photoStoragePath: photoStoragePath,
      aiConfidence: aiConfidence,
      isOfflinePreview: isOfflinePreview,
      needsRetake: needsRetake,
      warningMessage: warningMessage,
    );
  }
}
