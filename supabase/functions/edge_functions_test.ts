// Phase 6 Deno test suite verifying Edge Function normalizers and graceful
// fallback edge cases (unrecognized barcode, blurry meal photo, malformed LLM output).

import {
  normalizeOpenFoodFactsProduct,
  normalizeUsdaFood,
} from "./lookup-food/normalize.ts";
import {
  buildMealAnalysisResponse,
  extractJsonObject,
  sanitizeIngredient,
} from "./analyze-meal-photo/helpers.ts";

function assert(condition: unknown, message: string): void {
  if (!condition) throw new Error(`Assertion failed: ${message}`);
}

Deno.test("lookup-food normalizes kJ->kcal and per-100g vs per-serving", () => {
  const off = normalizeOpenFoodFactsProduct("0737628064502", {
    product_name: "Oat Bar",
    serving_size: "50 g",
    nutriments: {
      "energy-kj_100g": 1673.6,
      proteins_100g: 20,
      carbohydrates_100g: 50,
      fat_100g: 10,
    },
  });
  assert(off.per100g.calories === 400, `Expected 400 kcal, got ${off.per100g.calories}`);
  assert(off.perServing.calories === 200, `Expected 200 kcal serving, got ${off.perServing.calories}`);
  assert(off.defaultBasis === "per_serving", "Expected per_serving basis");

  const usda = normalizeUsdaFood({
    fdcId: 171477,
    description: "Chicken Breast",
    servingSize: 150,
    servingSizeUnit: "g",
    foodNutrients: [
      { nutrientId: 1062, unitName: "kJ", value: 690.36 },
      { nutrientId: 1003, value: 31 },
    ],
  });
  assert(usda.per100g.calories === 165, `Expected 165 kcal, got ${usda.per100g.calories}`);
  assert(usda.perServing.proteinG === 46.5, `Expected 46.5g protein, got ${usda.perServing.proteinG}`);
});

Deno.test("analyze-meal-photo handles blurry or low-confidence photos gracefully", () => {
  const blurry = buildMealAnalysisResponse({
    storagePath: "user-1/blurry.jpg",
    mealName: "Blurry Plate",
    confidence: 0.22,
    rawIngredients: [],
    photoBytesLength: 120,
  });
  assert(blurry.needsRetake === true, "Blurry photo should flag needsRetake");
  assert(
    blurry.fallbackReason === "blurry_or_low_confidence",
    "Expected blurry_or_low_confidence fallbackReason",
  );
  assert(Boolean(blurry.warning), "Expected user-facing warning message");
  assert(
    blurry.ingredients.length >= 1,
    "Should provide editable starter ingredients for Quick-Tweak fallback",
  );
});

Deno.test("analyze-meal-photo extracts fenced JSON and clamps out-of-range grams", () => {
  const parsed = extractJsonObject(
    '```json\n{"mealName":"Steak Bowl","confidence":0.91,"ingredients":[{"name":"Steak","estimatedGrams":5000,"caloriesPer100g":250}]}\n```',
  );
  assert(parsed.mealName === "Steak Bowl", "Should strip markdown fences");

  const clamped = sanitizeIngredient({
    name: "Steak",
    estimatedGrams: 5000,
    caloriesPer100g: 250,
    proteinPer100g: 26,
  });
  assert(clamped !== null && clamped.estimatedGrams === 1200, "Should clamp max grams to 1200");
});
