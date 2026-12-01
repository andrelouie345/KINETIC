import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/utils/id_generator.dart';
import '../../auth/auth_repository.dart';
import '../domain/nutrition_models.dart';

/// Injectable Edge Function invoker allowing deterministic tests of
/// unrecognized barcodes, blurry meal photos, HTTP 429 rate limits, and
/// offline transport failures.
typedef EdgeFunctionInvoker = Future<FunctionResponse> Function(
  String functionName, {
  required Map<String, dynamic> body,
});

/// Injectable Storage uploader for testing `analyze-meal-photo` end-to-end.
typedef MealPhotoUploader = Future<String> Function({
  required Uint8List bytes,
  required String fileName,
});

/// Nutrition API gateway routing barcode lookups (`lookup-food`), USDA text
/// queries (`lookup-food`), and Vision LLM meal analysis (`analyze-meal-photo`)
/// strictly through Supabase Edge Functions, with graceful Phase 6 fallbacks
/// for unrecognized barcodes, blurry meal photos, API rate limits, and offline mode.
class NutritionRepository {
  NutritionRepository(this._client, {this.edgeInvoker, this.photoUploader});

  final SupabaseClient? _client;
  final EdgeFunctionInvoker? edgeInvoker;
  final MealPhotoUploader? photoUploader;

  bool get isCloudConnected => _client != null || edgeInvoker != null;

  /// Queries the `lookup-food` Edge Function by barcode (Open Food Facts).
  /// Gracefully returns `null` for unrecognized barcodes or rate-limited calls
  /// rather than crashing, and falls back to the offline catalog when offline.
  Future<FoodLookupItem?> lookupBarcode(String barcode) async {
    final cleaned = barcode.trim();
    if (cleaned.isEmpty) return null;

    if (edgeInvoker != null || _client != null) {
      try {
        final response = await _invokeEdge(
          'lookup-food',
          body: <String, dynamic>{'barcode': cleaned},
        );
        if (response.status == 404 || response.status == 429) {
          return null;
        }
        final data = response.data;
        if (data is Map<String, dynamic>) {
          if (data['found'] == false) return null;
          final items = (data['items'] as List?) ?? const [];
          if (items.isNotEmpty && items.first is Map<String, dynamic>) {
            return FoodLookupItem.fromJson(items.first as Map<String, dynamic>);
          }
        }
        return null;
      } on FunctionException catch (e) {
        if (e.status == 404 || e.status == 429) {
          return null;
        }
        // Network/5xx outage degrades gracefully to local known barcodes.
        return _offlineBarcodes[cleaned];
      } catch (_) {
        // Offline socket drop degrades gracefully to local known barcodes.
        return _offlineBarcodes[cleaned];
      }
    }

    // Offline local mode deterministic barcode catalog
    return _offlineBarcodes[cleaned] ??
        FoodLookupItem(
          externalId: cleaned,
          name: 'Athletic Protein Bar',
          brand: 'Offline Barcode #$cleaned',
          barcode: cleaned,
          source: FoodSource.openFoodFacts,
          servingSizeG: 60,
          servingLabel: '1 bar (60g)',
          defaultBasis: 'per_serving',
          per100g: const MacroValues(
            calories: 367,
            proteinG: 33.3,
            carbsG: 35.0,
            fatG: 11.7,
            fiberG: 10.0,
          ),
          perServing: const MacroValues(
            calories: 220,
            proteinG: 20.0,
            carbsG: 21.0,
            fatG: 7.0,
            fiberG: 6.0,
          ),
        );
  }

  /// Queries the `lookup-food` Edge Function by text query (USDA FoodData Central).
  /// Falls back gracefully to the offline whole-food catalog on 429 rate limits
  /// or network drops so meal logging never blocks.
  Future<List<FoodLookupItem>> searchFoods(String query) async {
    final cleaned = query.trim();
    if (cleaned.isEmpty) return const [];

    if (edgeInvoker != null || _client != null) {
      try {
        final response = await _invokeEdge(
          'lookup-food',
          body: <String, dynamic>{'query': cleaned, 'limit': 12},
        );
        if (response.status == 429 || response.status >= 500) {
          return _searchOfflineFoods(cleaned);
        }
        final data = response.data;
        if (data is Map<String, dynamic>) {
          if (data['degraded'] == true &&
              ((data['items'] as List?)?.isEmpty ?? true)) {
            return _searchOfflineFoods(cleaned);
          }
          final items = (data['items'] as List?) ?? const [];
          return items
              .whereType<Map<String, dynamic>>()
              .map(FoodLookupItem.fromJson)
              .toList();
        }
        return const [];
      } catch (_) {
        return _searchOfflineFoods(cleaned);
      }
    }

    return _searchOfflineFoods(cleaned);
  }

  /// Uploads a meal photo to private Supabase Storage (`meal-photos`) and
  /// invokes the `analyze-meal-photo` Vision LLM Edge Function.
  ///
  /// Gracefully handles blurry/low-confidence photos, HTTP 429 rate limits,
  /// and offline states by returning an editable Quick-Tweak draft with a clear
  /// warning banner instead of crashing.
  Future<MealPhotoAnalysis> analyzeMealPhoto({
    required Uint8List imageBytes,
    required String fileName,
    required MealType mealType,
  }) async {
    final client = _client;
    final user = client?.auth.currentUser;

    if (edgeInvoker != null || (client != null && user != null)) {
      try {
        String storagePath;
        if (photoUploader != null) {
          storagePath = await photoUploader!(
            bytes: imageBytes,
            fileName: fileName,
          );
        } else {
          final ext = fileName.toLowerCase().endsWith('.png') ? 'png' : 'jpg';
          final contentType = ext == 'png' ? 'image/png' : 'image/jpeg';
          storagePath = '${user!.id}/${IdGenerator.uuidV4()}.$ext';
          await client!.storage
              .from('meal-photos')
              .uploadBinary(
                storagePath,
                imageBytes,
                fileOptions: FileOptions(contentType: contentType),
              );
        }

        final response = await _invokeEdge(
          'analyze-meal-photo',
          body: <String, dynamic>{
            'storagePath': storagePath,
            'bucket': 'meal-photos',
            'mealType': mealType.dbValue,
          },
        );

        if (response.status == 429) {
          return _buildFallbackAnalysis(
            warning: 'Vision AI is temporarily rate-limited. Adjust portions manually with Quick-Tweak sliders.',
            needsRetake: false,
            confidence: 0.4,
          );
        }

        final data = response.data;
        if (data is Map<String, dynamic>) {
          final analysis = MealPhotoAnalysis.fromJson(data);
          if (analysis.ingredients.isEmpty) {
            return _buildFallbackAnalysis(
              warning: analysis.warningMessage ?? 'Photo appeared blurry or unclear. Retake in bright lighting or tweak portions below.',
              needsRetake: true,
              confidence: analysis.confidence,
            );
          }
          return analysis;
        }
        return _buildFallbackAnalysis(
          warning:
              'Could not parse photo analysis. Adjust portions manually below.',
          needsRetake: true,
          confidence: 0.35,
        );
      } on FunctionException catch (e) {
        final isRateLimit = e.status == 429;
        return _buildFallbackAnalysis(
          warning: isRateLimit
              ? 'Vision AI rate limit hit — retry shortly or adjust portions below.'
              : 'Vision AI temporarily unavailable (${e.status}). Offline Quick-Tweak template loaded.',
          needsRetake: !isRateLimit,
          confidence: 0.4,
        );
      } catch (_) {
        return _buildFallbackAnalysis(
          warning: 'Offline mode — photo upload skipped. Adjust the Quick-Tweak sliders to log locally.',
          needsRetake: false,
          confidence: 0.5,
        );
      }
    }

    // Offline / unauthenticated local mode preview so Quick-Tweak sliders
    // remain verifiable without cloud credentials.
    return const MealPhotoAnalysis(
      mealName: 'Grilled Chicken & Jasmine Rice Bowl',
      confidence: 0.89,
      isOfflineDemo: true,
      ingredients: _defaultFallbackIngredients,
    );
  }

  Future<FunctionResponse> _invokeEdge(
    String functionName, {
    required Map<String, dynamic> body,
  }) {
    final invoker = edgeInvoker;
    if (invoker != null) {
      return invoker(functionName, body: body);
    }
    return _client!.functions.invoke(functionName, body: body);
  }

  List<FoodLookupItem> _searchOfflineFoods(String cleaned) {
    final q = cleaned.toLowerCase();
    return _offlineUsdaFoods
        .where(
          (f) =>
              f.name.toLowerCase().contains(q) ||
              (f.brand?.toLowerCase().contains(q) ?? false),
        )
        .take(12)
        .toList();
  }

  static MealPhotoAnalysis _buildFallbackAnalysis({
    required String warning,
    required bool needsRetake,
    required double confidence,
  }) {
    return MealPhotoAnalysis(
      mealName: needsRetake
          ? 'Manual Quick-Tweak Meal'
          : 'Grilled Chicken & Jasmine Rice Bowl',
      confidence: confidence,
      isOfflineDemo: true,
      needsRetake: needsRetake,
      warningMessage: warning,
      ingredients: _defaultFallbackIngredients,
    );
  }

  static const List<DetectedIngredient> _defaultFallbackIngredients = [
    DetectedIngredient(
      name: 'Grilled Chicken Breast',
      estimatedGrams: 180,
      minGrams: 60,
      maxGrams: 400,
      per100g: MacroValues(calories: 165, proteinG: 31, carbsG: 0, fatG: 3.6),
    ),
    DetectedIngredient(
      name: 'Steamed Jasmine Rice',
      estimatedGrams: 200,
      minGrams: 50,
      maxGrams: 450,
      per100g: MacroValues(
        calories: 130,
        proteinG: 2.7,
        carbsG: 28.2,
        fatG: 0.3,
        fiberG: 0.4,
      ),
    ),
    DetectedIngredient(
      name: 'Sliced Avocado',
      estimatedGrams: 70,
      minGrams: 20,
      maxGrams: 200,
      per100g: MacroValues(
        calories: 160,
        proteinG: 2.0,
        carbsG: 8.5,
        fatG: 14.7,
        fiberG: 6.7,
      ),
    ),
  ];

  static const Map<String, FoodLookupItem> _offlineBarcodes = {
    '0737628064502': FoodLookupItem(
      externalId: '0737628064502',
      name: 'Greek Strained Yogurt 0%',
      brand: 'Kinetic Dairy',
      barcode: '0737628064502',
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
    ),
    '3017620422003': FoodLookupItem(
      externalId: '3017620422003',
      name: 'Rolled Athletic Oats',
      brand: 'Nordic Grain',
      barcode: '3017620422003',
      source: FoodSource.openFoodFacts,
      servingSizeG: 80,
      servingLabel: '1 bowl (80g dry)',
      defaultBasis: 'per_serving',
      per100g: MacroValues(
        calories: 379,
        proteinG: 13.2,
        carbsG: 67.7,
        fatG: 6.5,
        fiberG: 10.1,
      ),
      perServing: MacroValues(
        calories: 303,
        proteinG: 10.6,
        carbsG: 54.2,
        fatG: 5.2,
        fiberG: 8.1,
      ),
    ),
  };

  static const List<FoodLookupItem> _offlineUsdaFoods = [
    FoodLookupItem(
      externalId: '171477',
      name: 'Chicken Breast, Grilled',
      source: FoodSource.usda,
      servingSizeG: 150,
      servingLabel: '1 breast (150g)',
      defaultBasis: 'per_serving',
      per100g: MacroValues(calories: 165, proteinG: 31, carbsG: 0, fatG: 3.6),
      perServing: MacroValues(
        calories: 247.5,
        proteinG: 46.5,
        carbsG: 0,
        fatG: 5.4,
      ),
    ),
    FoodLookupItem(
      externalId: '169756',
      name: 'White Rice, Cooked',
      source: FoodSource.usda,
      servingSizeG: 180,
      servingLabel: '1 cup cooked (180g)',
      defaultBasis: 'per_serving',
      per100g: MacroValues(
        calories: 130,
        proteinG: 2.7,
        carbsG: 28.2,
        fatG: 0.3,
        fiberG: 0.4,
      ),
      perServing: MacroValues(
        calories: 234,
        proteinG: 4.9,
        carbsG: 50.8,
        fatG: 0.5,
        fiberG: 0.7,
      ),
    ),
    FoodLookupItem(
      externalId: '175168',
      name: 'Atlantic Salmon, Baked',
      source: FoodSource.usda,
      servingSizeG: 150,
      servingLabel: '1 fillet (150g)',
      defaultBasis: 'per_serving',
      per100g: MacroValues(
        calories: 206,
        proteinG: 22.1,
        carbsG: 0,
        fatG: 12.4,
      ),
      perServing: MacroValues(
        calories: 309,
        proteinG: 33.2,
        carbsG: 0,
        fatG: 18.6,
      ),
    ),
    FoodLookupItem(
      externalId: '173904',
      name: 'Banana, Raw',
      source: FoodSource.usda,
      servingSizeG: 118,
      servingLabel: '1 medium (118g)',
      defaultBasis: 'per_serving',
      per100g: MacroValues(
        calories: 89,
        proteinG: 1.1,
        carbsG: 22.8,
        fatG: 0.3,
        fiberG: 2.6,
      ),
      perServing: MacroValues(
        calories: 105,
        proteinG: 1.3,
        carbsG: 26.9,
        fatG: 0.4,
        fiberG: 3.1,
      ),
    ),
    FoodLookupItem(
      externalId: '171287',
      name: 'Whole Eggs, Large',
      source: FoodSource.usda,
      servingSizeG: 100,
      servingLabel: '2 large eggs (100g)',
      defaultBasis: 'per_serving',
      per100g: MacroValues(
        calories: 143,
        proteinG: 12.6,
        carbsG: 0.7,
        fatG: 9.5,
      ),
      perServing: MacroValues(
        calories: 143,
        proteinG: 12.6,
        carbsG: 0.7,
        fatG: 9.5,
      ),
    ),
    FoodLookupItem(
      externalId: '168482',
      name: 'Sweet Potato, Roasted',
      source: FoodSource.usda,
      servingSizeG: 200,
      servingLabel: '1 medium potato (200g)',
      defaultBasis: 'per_serving',
      per100g: MacroValues(
        calories: 90,
        proteinG: 2.0,
        carbsG: 20.7,
        fatG: 0.2,
        fiberG: 3.3,
      ),
      perServing: MacroValues(
        calories: 180,
        proteinG: 4.0,
        carbsG: 41.4,
        fatG: 0.4,
        fiberG: 6.6,
      ),
    ),
  ];
}

final nutritionRepositoryProvider = Provider<NutritionRepository>((ref) {
  return NutritionRepository(ref.watch(supabaseClientProvider));
});
