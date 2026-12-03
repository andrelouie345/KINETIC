import 'package:flutter/foundation.dart';

import '../domain/nutrition_models.dart';

enum FoodDirectoryCategory {
  proteins('Lean Proteins'),
  carbs('Clean Carbs'),
  dairy('Dairy & Whey'),
  fats('Healthy Fats'),
  produce('Fruits & Greens'),
  filipino('Filipino & Meals');

  const FoodDirectoryCategory(this.label);
  final String label;
}

@immutable
class FoodDirectoryEntry {
  const FoodDirectoryEntry({required this.category, required this.item});

  final FoodDirectoryCategory category;
  final FoodLookupItem item;
}

/// Curated offline-first Food Directory with verified per-100g and per-serving
/// macros spanning Lean Proteins, Clean Carbs, Dairy & Whey, Healthy Fats,
/// Fruits & Greens, and everyday Filipino / Asian kitchen meals.
abstract final class FoodDirectoryCatalog {
  static const List<FoodDirectoryEntry> entries = [
    // =========================================================================
    // LEAN PROTEINS
    // =========================================================================
    FoodDirectoryEntry(
      category: FoodDirectoryCategory.proteins,
      item: FoodLookupItem(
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
    ),
    FoodDirectoryEntry(
      category: FoodDirectoryCategory.proteins,
      item: FoodLookupItem(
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
    ),
    FoodDirectoryEntry(
      category: FoodDirectoryCategory.proteins,
      item: FoodLookupItem(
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
    ),
    FoodDirectoryEntry(
      category: FoodDirectoryCategory.proteins,
      item: FoodLookupItem(
        externalId: 'dir-egg-whites',
        name: 'Egg Whites, Liquid',
        source: FoodSource.usda,
        servingSizeG: 150,
        servingLabel: '1/2 cup+ (150g)',
        defaultBasis: 'per_serving',
        per100g: MacroValues(
          calories: 52,
          proteinG: 10.9,
          carbsG: 0.7,
          fatG: 0.2,
        ),
        perServing: MacroValues(
          calories: 78,
          proteinG: 16.4,
          carbsG: 1.1,
          fatG: 0.3,
        ),
      ),
    ),
    FoodDirectoryEntry(
      category: FoodDirectoryCategory.proteins,
      item: FoodLookupItem(
        externalId: 'dir-lean-beef-93',
        name: 'Lean Ground Beef (93/7)',
        source: FoodSource.usda,
        servingSizeG: 140,
        servingLabel: '1 cooked patty (140g)',
        defaultBasis: 'per_serving',
        per100g: MacroValues(
          calories: 193,
          proteinG: 26.2,
          carbsG: 0,
          fatG: 9.0,
        ),
        perServing: MacroValues(
          calories: 270,
          proteinG: 36.7,
          carbsG: 0,
          fatG: 12.6,
        ),
      ),
    ),
    FoodDirectoryEntry(
      category: FoodDirectoryCategory.proteins,
      item: FoodLookupItem(
        externalId: 'dir-tuna-water',
        name: 'Skipjack Tuna, Canned in Water',
        source: FoodSource.usda,
        servingSizeG: 120,
        servingLabel: '1 drained can (120g)',
        defaultBasis: 'per_serving',
        per100g: MacroValues(
          calories: 116,
          proteinG: 25.5,
          carbsG: 0,
          fatG: 0.8,
        ),
        perServing: MacroValues(
          calories: 139,
          proteinG: 30.6,
          carbsG: 0,
          fatG: 1.0,
        ),
      ),
    ),
    FoodDirectoryEntry(
      category: FoodDirectoryCategory.proteins,
      item: FoodLookupItem(
        externalId: 'dir-tilapia-grilled',
        name: 'Tilapia Fillet, Grilled',
        source: FoodSource.usda,
        servingSizeG: 150,
        servingLabel: '1 medium fillet (150g)',
        defaultBasis: 'per_serving',
        per100g: MacroValues(
          calories: 128,
          proteinG: 26.2,
          carbsG: 0,
          fatG: 2.7,
        ),
        perServing: MacroValues(
          calories: 192,
          proteinG: 39.3,
          carbsG: 0,
          fatG: 4.1,
        ),
      ),
    ),
    FoodDirectoryEntry(
      category: FoodDirectoryCategory.proteins,
      item: FoodLookupItem(
        externalId: 'dir-pork-tenderloin',
        name: 'Pork Tenderloin, Roasted',
        source: FoodSource.usda,
        servingSizeG: 150,
        servingLabel: '150g cooked',
        defaultBasis: 'per_serving',
        per100g: MacroValues(
          calories: 143,
          proteinG: 26.2,
          carbsG: 0,
          fatG: 3.5,
        ),
        perServing: MacroValues(
          calories: 215,
          proteinG: 39.3,
          carbsG: 0,
          fatG: 5.3,
        ),
      ),
    ),
    FoodDirectoryEntry(
      category: FoodDirectoryCategory.proteins,
      item: FoodLookupItem(
        externalId: 'dir-turkey-breast',
        name: 'Roast Turkey Breast',
        source: FoodSource.usda,
        servingSizeG: 120,
        servingLabel: '4 slices / 120g',
        defaultBasis: 'per_serving',
        per100g: MacroValues(
          calories: 135,
          proteinG: 29.0,
          carbsG: 0.5,
          fatG: 1.5,
        ),
        perServing: MacroValues(
          calories: 162,
          proteinG: 34.8,
          carbsG: 0.6,
          fatG: 1.8,
        ),
      ),
    ),
    FoodDirectoryEntry(
      category: FoodDirectoryCategory.proteins,
      item: FoodLookupItem(
        externalId: 'dir-firm-tofu',
        name: 'Extra Firm Tofu, Pan-Seared',
        source: FoodSource.usda,
        servingSizeG: 150,
        servingLabel: '1/2 block (150g)',
        defaultBasis: 'per_serving',
        per100g: MacroValues(
          calories: 144,
          proteinG: 17.3,
          carbsG: 2.8,
          fatG: 8.7,
          fiberG: 2.3,
        ),
        perServing: MacroValues(
          calories: 216,
          proteinG: 26.0,
          carbsG: 4.2,
          fatG: 13.1,
          fiberG: 3.5,
        ),
      ),
    ),
    FoodDirectoryEntry(
      category: FoodDirectoryCategory.proteins,
      item: FoodLookupItem(
        externalId: 'dir-edamame',
        name: 'Steamed Edamame Pods',
        source: FoodSource.usda,
        servingSizeG: 155,
        servingLabel: '1 cup shelled (155g)',
        defaultBasis: 'per_serving',
        per100g: MacroValues(
          calories: 121,
          proteinG: 11.9,
          carbsG: 8.9,
          fatG: 5.2,
          fiberG: 5.2,
        ),
        perServing: MacroValues(
          calories: 188,
          proteinG: 18.4,
          carbsG: 13.8,
          fatG: 8.1,
          fiberG: 8.1,
        ),
      ),
    ),

    // =========================================================================
    // CLEAN CARBS & GRAINS
    // =========================================================================
    FoodDirectoryEntry(
      category: FoodDirectoryCategory.carbs,
      item: FoodLookupItem(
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
    ),
    FoodDirectoryEntry(
      category: FoodDirectoryCategory.carbs,
      item: FoodLookupItem(
        externalId: 'dir-brown-rice',
        name: 'Brown Rice, Steamed',
        source: FoodSource.usda,
        servingSizeG: 195,
        servingLabel: '1 cup cooked (195g)',
        defaultBasis: 'per_serving',
        per100g: MacroValues(
          calories: 123,
          proteinG: 2.7,
          carbsG: 25.6,
          fatG: 1.0,
          fiberG: 1.6,
        ),
        perServing: MacroValues(
          calories: 240,
          proteinG: 5.3,
          carbsG: 49.9,
          fatG: 2.0,
          fiberG: 3.1,
        ),
      ),
    ),
    FoodDirectoryEntry(
      category: FoodDirectoryCategory.carbs,
      item: FoodLookupItem(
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
    ),
    FoodDirectoryEntry(
      category: FoodDirectoryCategory.carbs,
      item: FoodLookupItem(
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
    ),
    FoodDirectoryEntry(
      category: FoodDirectoryCategory.carbs,
      item: FoodLookupItem(
        externalId: 'dir-quinoa-cooked',
        name: 'Quinoa, Cooked',
        source: FoodSource.usda,
        servingSizeG: 185,
        servingLabel: '1 cup cooked (185g)',
        defaultBasis: 'per_serving',
        per100g: MacroValues(
          calories: 120,
          proteinG: 4.4,
          carbsG: 21.3,
          fatG: 1.9,
          fiberG: 2.8,
        ),
        perServing: MacroValues(
          calories: 222,
          proteinG: 8.1,
          carbsG: 39.4,
          fatG: 3.5,
          fiberG: 5.2,
        ),
      ),
    ),
    FoodDirectoryEntry(
      category: FoodDirectoryCategory.carbs,
      item: FoodLookupItem(
        externalId: 'dir-sourdough',
        name: 'Sourdough Bread, Toasted',
        source: FoodSource.usda,
        servingSizeG: 64,
        servingLabel: '2 slices (64g)',
        defaultBasis: 'per_serving',
        per100g: MacroValues(
          calories: 274,
          proteinG: 10.8,
          carbsG: 53.6,
          fatG: 1.8,
          fiberG: 2.5,
        ),
        perServing: MacroValues(
          calories: 175,
          proteinG: 6.9,
          carbsG: 34.3,
          fatG: 1.2,
          fiberG: 1.6,
        ),
      ),
    ),
    FoodDirectoryEntry(
      category: FoodDirectoryCategory.carbs,
      item: FoodLookupItem(
        externalId: 'dir-whole-wheat-pasta',
        name: 'Whole Wheat Pasta, Cooked',
        source: FoodSource.usda,
        servingSizeG: 160,
        servingLabel: '1 bowl (160g cooked)',
        defaultBasis: 'per_serving',
        per100g: MacroValues(
          calories: 124,
          proteinG: 5.3,
          carbsG: 26.5,
          fatG: 0.5,
          fiberG: 3.9,
        ),
        perServing: MacroValues(
          calories: 198,
          proteinG: 8.5,
          carbsG: 42.4,
          fatG: 0.8,
          fiberG: 6.2,
        ),
      ),
    ),
    FoodDirectoryEntry(
      category: FoodDirectoryCategory.carbs,
      item: FoodLookupItem(
        externalId: 'dir-rice-cakes',
        name: 'Brown Rice Cakes, Unsalted',
        source: FoodSource.usda,
        servingSizeG: 27,
        servingLabel: '3 cakes (27g)',
        defaultBasis: 'per_serving',
        per100g: MacroValues(
          calories: 387,
          proteinG: 8.2,
          carbsG: 81.5,
          fatG: 2.8,
          fiberG: 4.2,
        ),
        perServing: MacroValues(
          calories: 105,
          proteinG: 2.2,
          carbsG: 22.0,
          fatG: 0.8,
          fiberG: 1.1,
        ),
      ),
    ),

    // =========================================================================
    // DAIRY & WHEY RECOVERY
    // =========================================================================
    FoodDirectoryEntry(
      category: FoodDirectoryCategory.dairy,
      item: FoodLookupItem(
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
    ),
    FoodDirectoryEntry(
      category: FoodDirectoryCategory.dairy,
      item: FoodLookupItem(
        externalId: 'dir-whey-isolate',
        name: 'Whey Protein Isolate Shake',
        source: FoodSource.usda,
        servingSizeG: 32,
        servingLabel: '1 level scoop (32g)',
        defaultBasis: 'per_serving',
        per100g: MacroValues(
          calories: 375,
          proteinG: 84.4,
          carbsG: 6.3,
          fatG: 1.6,
        ),
        perServing: MacroValues(
          calories: 120,
          proteinG: 27.0,
          carbsG: 2.0,
          fatG: 0.5,
        ),
      ),
    ),
    FoodDirectoryEntry(
      category: FoodDirectoryCategory.dairy,
      item: FoodLookupItem(
        externalId: 'dir-cottage-cheese',
        name: 'Low-Fat Cottage Cheese (2%)',
        source: FoodSource.usda,
        servingSizeG: 170,
        servingLabel: '3/4 cup (170g)',
        defaultBasis: 'per_serving',
        per100g: MacroValues(
          calories: 81,
          proteinG: 10.5,
          carbsG: 4.3,
          fatG: 2.3,
        ),
        perServing: MacroValues(
          calories: 138,
          proteinG: 17.9,
          carbsG: 7.3,
          fatG: 3.9,
        ),
      ),
    ),
    FoodDirectoryEntry(
      category: FoodDirectoryCategory.dairy,
      item: FoodLookupItem(
        externalId: 'dir-skim-milk',
        name: 'Reduced Fat Milk (2%)',
        source: FoodSource.usda,
        servingSizeG: 244,
        servingLabel: '1 glass (244g)',
        defaultBasis: 'per_serving',
        per100g: MacroValues(
          calories: 50,
          proteinG: 3.3,
          carbsG: 4.8,
          fatG: 2.0,
        ),
        perServing: MacroValues(
          calories: 122,
          proteinG: 8.1,
          carbsG: 11.7,
          fatG: 4.9,
        ),
      ),
    ),
    FoodDirectoryEntry(
      category: FoodDirectoryCategory.dairy,
      item: FoodLookupItem(
        externalId: 'dir-casein-pudding',
        name: 'Soy Milk, Unsweetened Fortified',
        source: FoodSource.usda,
        servingSizeG: 240,
        servingLabel: '1 cup (240g)',
        defaultBasis: 'per_serving',
        per100g: MacroValues(
          calories: 33,
          proteinG: 3.3,
          carbsG: 1.2,
          fatG: 1.8,
        ),
        perServing: MacroValues(
          calories: 79,
          proteinG: 7.9,
          carbsG: 2.9,
          fatG: 4.3,
        ),
      ),
    ),

    // =========================================================================
    // HEALTHY FATS & SEEDS
    // =========================================================================
    FoodDirectoryEntry(
      category: FoodDirectoryCategory.fats,
      item: FoodLookupItem(
        externalId: 'dir-avocado',
        name: 'Hass Avocado, Sliced',
        source: FoodSource.usda,
        servingSizeG: 100,
        servingLabel: '2/3 medium (100g)',
        defaultBasis: 'per_serving',
        per100g: MacroValues(
          calories: 160,
          proteinG: 2.0,
          carbsG: 8.5,
          fatG: 14.7,
          fiberG: 6.7,
        ),
        perServing: MacroValues(
          calories: 160,
          proteinG: 2.0,
          carbsG: 8.5,
          fatG: 14.7,
          fiberG: 6.7,
        ),
      ),
    ),
    FoodDirectoryEntry(
      category: FoodDirectoryCategory.fats,
      item: FoodLookupItem(
        externalId: 'dir-peanut-butter',
        name: 'Natural Peanut Butter',
        source: FoodSource.usda,
        servingSizeG: 32,
        servingLabel: '2 tbsp (32g)',
        defaultBasis: 'per_serving',
        per100g: MacroValues(
          calories: 588,
          proteinG: 25.1,
          carbsG: 20.0,
          fatG: 50.0,
          fiberG: 6.0,
        ),
        perServing: MacroValues(
          calories: 188,
          proteinG: 8.0,
          carbsG: 6.4,
          fatG: 16.0,
          fiberG: 1.9,
        ),
      ),
    ),
    FoodDirectoryEntry(
      category: FoodDirectoryCategory.fats,
      item: FoodLookupItem(
        externalId: 'dir-almonds',
        name: 'Raw Whole Almonds',
        source: FoodSource.usda,
        servingSizeG: 28,
        servingLabel: '1 handful / 28g',
        defaultBasis: 'per_serving',
        per100g: MacroValues(
          calories: 579,
          proteinG: 21.2,
          carbsG: 21.6,
          fatG: 49.9,
          fiberG: 12.5,
        ),
        perServing: MacroValues(
          calories: 162,
          proteinG: 5.9,
          carbsG: 6.0,
          fatG: 14.0,
          fiberG: 3.5,
        ),
      ),
    ),
    FoodDirectoryEntry(
      category: FoodDirectoryCategory.fats,
      item: FoodLookupItem(
        externalId: 'dir-olive-oil',
        name: 'Extra Virgin Olive Oil',
        source: FoodSource.usda,
        servingSizeG: 14,
        servingLabel: '1 tbsp (14g)',
        defaultBasis: 'per_serving',
        per100g: MacroValues(
          calories: 884,
          proteinG: 0,
          carbsG: 0,
          fatG: 100.0,
        ),
        perServing: MacroValues(
          calories: 124,
          proteinG: 0,
          carbsG: 0,
          fatG: 14.0,
        ),
      ),
    ),
    FoodDirectoryEntry(
      category: FoodDirectoryCategory.fats,
      item: FoodLookupItem(
        externalId: 'dir-chia-seeds',
        name: 'Organic Chia Seeds',
        source: FoodSource.usda,
        servingSizeG: 28,
        servingLabel: '2 tbsp (28g)',
        defaultBasis: 'per_serving',
        per100g: MacroValues(
          calories: 486,
          proteinG: 16.5,
          carbsG: 42.1,
          fatG: 30.7,
          fiberG: 34.4,
        ),
        perServing: MacroValues(
          calories: 136,
          proteinG: 4.6,
          carbsG: 11.8,
          fatG: 8.6,
          fiberG: 9.6,
        ),
      ),
    ),

    // =========================================================================
    // FRUITS & GREENS
    // =========================================================================
    FoodDirectoryEntry(
      category: FoodDirectoryCategory.produce,
      item: FoodLookupItem(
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
    ),
    FoodDirectoryEntry(
      category: FoodDirectoryCategory.produce,
      item: FoodLookupItem(
        externalId: 'dir-blueberries',
        name: 'Fresh Blueberries',
        source: FoodSource.usda,
        servingSizeG: 148,
        servingLabel: '1 cup (148g)',
        defaultBasis: 'per_serving',
        per100g: MacroValues(
          calories: 57,
          proteinG: 0.7,
          carbsG: 14.5,
          fatG: 0.3,
          fiberG: 2.4,
        ),
        perServing: MacroValues(
          calories: 84,
          proteinG: 1.0,
          carbsG: 21.5,
          fatG: 0.4,
          fiberG: 3.6,
        ),
      ),
    ),
    FoodDirectoryEntry(
      category: FoodDirectoryCategory.produce,
      item: FoodLookupItem(
        externalId: 'dir-apple',
        name: 'Crisp Apple, Medium',
        source: FoodSource.usda,
        servingSizeG: 182,
        servingLabel: '1 medium (182g)',
        defaultBasis: 'per_serving',
        per100g: MacroValues(
          calories: 52,
          proteinG: 0.3,
          carbsG: 13.8,
          fatG: 0.2,
          fiberG: 2.4,
        ),
        perServing: MacroValues(
          calories: 95,
          proteinG: 0.5,
          carbsG: 25.1,
          fatG: 0.4,
          fiberG: 4.4,
        ),
      ),
    ),
    FoodDirectoryEntry(
      category: FoodDirectoryCategory.produce,
      item: FoodLookupItem(
        externalId: 'dir-broccoli',
        name: 'Steamed Broccoli Florets',
        source: FoodSource.usda,
        servingSizeG: 150,
        servingLabel: '1.5 cups (150g)',
        defaultBasis: 'per_serving',
        per100g: MacroValues(
          calories: 35,
          proteinG: 2.4,
          carbsG: 7.2,
          fatG: 0.4,
          fiberG: 3.3,
        ),
        perServing: MacroValues(
          calories: 53,
          proteinG: 3.6,
          carbsG: 10.8,
          fatG: 0.6,
          fiberG: 5.0,
        ),
      ),
    ),
    FoodDirectoryEntry(
      category: FoodDirectoryCategory.produce,
      item: FoodLookupItem(
        externalId: 'dir-spinach',
        name: 'Baby Spinach, Fresh',
        source: FoodSource.usda,
        servingSizeG: 85,
        servingLabel: '3 cups (85g)',
        defaultBasis: 'per_serving',
        per100g: MacroValues(
          calories: 23,
          proteinG: 2.9,
          carbsG: 3.6,
          fatG: 0.4,
          fiberG: 2.2,
        ),
        perServing: MacroValues(
          calories: 20,
          proteinG: 2.5,
          carbsG: 3.1,
          fatG: 0.3,
          fiberG: 1.9,
        ),
      ),
    ),
    FoodDirectoryEntry(
      category: FoodDirectoryCategory.produce,
      item: FoodLookupItem(
        externalId: 'dir-mango',
        name: 'Ripe Mango, Sliced',
        source: FoodSource.usda,
        servingSizeG: 165,
        servingLabel: '1 cup cubed (165g)',
        defaultBasis: 'per_serving',
        per100g: MacroValues(
          calories: 60,
          proteinG: 0.8,
          carbsG: 15.0,
          fatG: 0.4,
          fiberG: 1.6,
        ),
        perServing: MacroValues(
          calories: 99,
          proteinG: 1.3,
          carbsG: 24.8,
          fatG: 0.7,
          fiberG: 2.6,
        ),
      ),
    ),

    // =========================================================================
    // FILIPINO & EVERYDAY KITCHEN MEALS
    // =========================================================================
    FoodDirectoryEntry(
      category: FoodDirectoryCategory.filipino,
      item: FoodLookupItem(
        externalId: 'dir-chicken-adobo',
        name: 'Chicken Adobo, Braised',
        source: FoodSource.usda,
        servingSizeG: 200,
        servingLabel: '1 serving (200g)',
        defaultBasis: 'per_serving',
        per100g: MacroValues(
          calories: 175,
          proteinG: 19.5,
          carbsG: 3.5,
          fatG: 9.2,
        ),
        perServing: MacroValues(
          calories: 350,
          proteinG: 39.0,
          carbsG: 7.0,
          fatG: 18.4,
        ),
      ),
    ),
    FoodDirectoryEntry(
      category: FoodDirectoryCategory.filipino,
      item: FoodLookupItem(
        externalId: 'dir-pork-sisig',
        name: 'Pork Sisig, Grilled',
        source: FoodSource.usda,
        servingSizeG: 180,
        servingLabel: '1 plate serving (180g)',
        defaultBasis: 'per_serving',
        per100g: MacroValues(
          calories: 245,
          proteinG: 18.0,
          carbsG: 3.0,
          fatG: 17.8,
        ),
        perServing: MacroValues(
          calories: 441,
          proteinG: 32.4,
          carbsG: 5.4,
          fatG: 32.0,
        ),
      ),
    ),
    FoodDirectoryEntry(
      category: FoodDirectoryCategory.filipino,
      item: FoodLookupItem(
        externalId: 'dir-beef-tapa',
        name: 'Beef Tapa, Lean Pan-Seared',
        source: FoodSource.usda,
        servingSizeG: 160,
        servingLabel: '1 serving (160g)',
        defaultBasis: 'per_serving',
        per100g: MacroValues(
          calories: 198,
          proteinG: 25.0,
          carbsG: 5.2,
          fatG: 8.4,
        ),
        perServing: MacroValues(
          calories: 317,
          proteinG: 40.0,
          carbsG: 8.3,
          fatG: 13.4,
        ),
      ),
    ),
    FoodDirectoryEntry(
      category: FoodDirectoryCategory.filipino,
      item: FoodLookupItem(
        externalId: 'dir-chicken-inasal',
        name: 'Chicken Inasal (Leg/Thigh Quarter)',
        source: FoodSource.usda,
        servingSizeG: 190,
        servingLabel: '1 grilled quarter (190g)',
        defaultBasis: 'per_serving',
        per100g: MacroValues(
          calories: 178,
          proteinG: 22.8,
          carbsG: 2.1,
          fatG: 8.6,
        ),
        perServing: MacroValues(
          calories: 338,
          proteinG: 43.3,
          carbsG: 4.0,
          fatG: 16.3,
        ),
      ),
    ),
    FoodDirectoryEntry(
      category: FoodDirectoryCategory.filipino,
      item: FoodLookupItem(
        externalId: 'dir-grilled-bangus',
        name: 'Grilled Bangus (Milkfish) Fillet',
        source: FoodSource.usda,
        servingSizeG: 170,
        servingLabel: '1 fillet (170g)',
        defaultBasis: 'per_serving',
        per100g: MacroValues(
          calories: 190,
          proteinG: 20.5,
          carbsG: 0.4,
          fatG: 11.4,
        ),
        perServing: MacroValues(
          calories: 323,
          proteinG: 34.9,
          carbsG: 0.7,
          fatG: 19.4,
        ),
      ),
    ),
    FoodDirectoryEntry(
      category: FoodDirectoryCategory.filipino,
      item: FoodLookupItem(
        externalId: 'dir-sinangag',
        name: 'Sinangag (Garlic Fried Rice)',
        source: FoodSource.usda,
        servingSizeG: 180,
        servingLabel: '1 cup (180g)',
        defaultBasis: 'per_serving',
        per100g: MacroValues(
          calories: 162,
          proteinG: 2.9,
          carbsG: 28.5,
          fatG: 3.9,
          fiberG: 0.5,
        ),
        perServing: MacroValues(
          calories: 292,
          proteinG: 5.2,
          carbsG: 51.3,
          fatG: 7.0,
          fiberG: 0.9,
        ),
      ),
    ),
    FoodDirectoryEntry(
      category: FoodDirectoryCategory.filipino,
      item: FoodLookupItem(
        externalId: 'dir-pancit-bihon',
        name: 'Pancit Bihon with Chicken & Veggies',
        source: FoodSource.usda,
        servingSizeG: 230,
        servingLabel: '1 bowl (230g)',
        defaultBasis: 'per_serving',
        per100g: MacroValues(
          calories: 142,
          proteinG: 8.6,
          carbsG: 18.8,
          fatG: 3.5,
          fiberG: 1.6,
        ),
        perServing: MacroValues(
          calories: 327,
          proteinG: 19.8,
          carbsG: 43.2,
          fatG: 8.1,
          fiberG: 3.7,
        ),
      ),
    ),
    FoodDirectoryEntry(
      category: FoodDirectoryCategory.filipino,
      item: FoodLookupItem(
        externalId: 'dir-chicken-tinola',
        name: 'Chicken Tinola Soup Bowl',
        source: FoodSource.usda,
        servingSizeG: 280,
        servingLabel: '1 deep bowl (280g)',
        defaultBasis: 'per_serving',
        per100g: MacroValues(
          calories: 88,
          proteinG: 9.8,
          carbsG: 3.8,
          fatG: 3.6,
          fiberG: 0.9,
        ),
        perServing: MacroValues(
          calories: 246,
          proteinG: 27.4,
          carbsG: 10.6,
          fatG: 10.1,
          fiberG: 2.5,
        ),
      ),
    ),
  ];

  static List<FoodLookupItem> get allItems =>
      entries.map((e) => e.item).toList(growable: false);
}
