// Pure validation, sanitization & graceful fallback helpers for `analyze-meal-photo`.

export interface RawIngredient {
  name?: string;
  estimatedGrams?: number;
  caloriesPer100g?: number;
  proteinPer100g?: number;
  carbsPer100g?: number;
  fatPer100g?: number;
  fiberPer100g?: number;
}

export interface DetectedIngredientPayload {
  name: string;
  estimatedGrams: number;
  minGrams: number;
  maxGrams: number;
  caloriesPer100g: number;
  proteinPer100g: number;
  carbsPer100g: number;
  fatPer100g: number;
  fiberPer100g: number;
  calories: number;
  proteinG: number;
  carbsG: number;
  fatG: number;
  fiberG: number;
}

export interface MealAnalysisResponse {
  source: "vision_ai";
  storagePath: string;
  mealName: string;
  confidence: number;
  needsRetake: boolean;
  fallbackReason?: string;
  warning?: string;
  ingredients: DetectedIngredientPayload[];
  totals: {
    calories: number;
    proteinG: number;
    carbsG: number;
    fatG: number;
    fiberG: number;
  };
}

export const MIN_CONFIDENCE_THRESHOLD = 0.45;
export const MIN_PHOTO_BYTES = 256;

export function round1(val: number): number {
  if (!Number.isFinite(val) || val < 0) return 0;
  return Math.round(val * 10) / 10;
}

export function sanitizeIngredient(
  raw: RawIngredient,
): DetectedIngredientPayload | null {
  const name = typeof raw.name === "string" ? raw.name.trim() : "";
  if (!name) return null;

  const estimatedGrams = Math.max(
    10,
    Math.min(1200, Math.round(Number(raw.estimatedGrams ?? 100) || 100)),
  );
  const caloriesPer100g = round1(Number(raw.caloriesPer100g ?? 0));
  const proteinPer100g = round1(Number(raw.proteinPer100g ?? 0));
  const carbsPer100g = round1(Number(raw.carbsPer100g ?? 0));
  const fatPer100g = round1(Number(raw.fatPer100g ?? 0));
  const fiberPer100g = round1(Number(raw.fiberPer100g ?? 0));

  const factor = estimatedGrams / 100;
  const minGrams = Math.max(10, Math.round((estimatedGrams * 0.35) / 5) * 5);
  const maxGrams = Math.max(
    estimatedGrams + 50,
    Math.min(1000, Math.round((estimatedGrams * 2.2) / 5) * 5),
  );

  return {
    name,
    estimatedGrams,
    minGrams,
    maxGrams,
    caloriesPer100g,
    proteinPer100g,
    carbsPer100g,
    fatPer100g,
    fiberPer100g,
    calories: round1(caloriesPer100g * factor),
    proteinG: round1(proteinPer100g * factor),
    carbsG: round1(carbsPer100g * factor),
    fatG: round1(fatPer100g * factor),
    fiberG: round1(fiberPer100g * factor),
  };
}

export function extractJsonObject(text: string): Record<string, unknown> {
  const stripped = text
    .replace(/^```(?:json)?\s*/i, "")
    .replace(/\s*```$/i, "")
    .trim();
  const start = stripped.indexOf("{");
  const end = stripped.lastIndexOf("}");
  if (start === -1 || end === -1 || end <= start) {
    throw new Error("Vision LLM did not return a JSON object.");
  }
  return JSON.parse(stripped.slice(start, end + 1)) as Record<string, unknown>;
}

export function sumIngredientTotals(ingredients: DetectedIngredientPayload[]) {
  return ingredients.reduce(
    (acc, item) => ({
      calories: round1(acc.calories + item.calories),
      proteinG: round1(acc.proteinG + item.proteinG),
      carbsG: round1(acc.carbsG + item.carbsG),
      fatG: round1(acc.fatG + item.fatG),
      fiberG: round1(acc.fiberG + item.fiberG),
    }),
    { calories: 0, proteinG: 0, carbsG: 0, fatG: 0, fiberG: 0 },
  );
}

/**
 * Classifies photo clarity/confidence and builds a safe Quick-Tweak editable
 * fallback whenever the photo is too blurry, dark, or lacks detectable foods.
 */
export function buildMealAnalysisResponse(params: {
  storagePath: string;
  mealName?: unknown;
  confidence?: unknown;
  rawIngredients: RawIngredient[];
  photoBytesLength?: number;
}): MealAnalysisResponse {
  const confidence = Math.max(
    0,
    Math.min(1, Number(params.confidence ?? 0.82) || 0),
  );
  const parsedIngredients = params.rawIngredients
    .map(sanitizeIngredient)
    .filter((item): item is DetectedIngredientPayload => item !== null);

  const isTinyFile =
    params.photoBytesLength !== undefined &&
    params.photoBytesLength < MIN_PHOTO_BYTES;
  const isLowConfidence =
    isTinyFile ||
    confidence < MIN_CONFIDENCE_THRESHOLD ||
    parsedIngredients.length === 0;

  const fallbackStarter: DetectedIngredientPayload[] = [
    sanitizeIngredient({
      name: "Lean Protein Source",
      estimatedGrams: 150,
      caloriesPer100g: 165,
      proteinPer100g: 31,
      carbsPer100g: 0,
      fatPer100g: 3.6,
    })!,
    sanitizeIngredient({
      name: "Complex Carbohydrate",
      estimatedGrams: 180,
      caloriesPer100g: 130,
      proteinPer100g: 2.7,
      carbsPer100g: 28,
      fatPer100g: 0.4,
    })!,
  ];

  const finalIngredients =
    parsedIngredients.length > 0 ? parsedIngredients : fallbackStarter;

  return {
    source: "vision_ai",
    storagePath: params.storagePath,
    mealName:
      typeof params.mealName === "string" && params.mealName.trim().length > 0
        ? params.mealName.trim()
        : isLowConfidence
        ? "Manual Quick-Tweak Meal"
        : "Analyzed Meal",
    confidence: Math.round(confidence * 1000) / 1000,
    needsRetake: isLowConfidence,
    fallbackReason: isLowConfidence ? "blurry_or_low_confidence" : undefined,
    warning: isLowConfidence
      ? "Photo appeared blurry or low-contrast. Retake in bright light or tweak the gram sliders below."
      : undefined,
    ingredients: finalIngredients,
    totals: sumIngredientTotals(finalIngredients),
  };
}
