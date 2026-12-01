// Pure normalization utilities for Open Food Facts and USDA FoodData Central.

export interface MacroSet {
  calories: number;
  proteinG: number;
  carbsG: number;
  fatG: number;
  fiberG: number;
}

export interface NormalizedFoodItem {
  externalId: string;
  name: string;
  brand?: string;
  barcode?: string;
  source: "open_food_facts" | "usda" | "ai_estimate";
  servingSizeG: number;
  servingLabel: string;
  defaultBasis: "per_serving" | "per_100g";
  per100g: MacroSet;
  perServing: MacroSet;
  imageUrl?: string;
  aiConfidence?: number;
}

const KJ_PER_KCAL = 4.184;

export function round1(value: number): number {
  if (!Number.isFinite(value) || value < 0) return 0;
  return Math.round(value * 10) / 10;
}

export function kjToKcal(kj: number): number {
  if (!Number.isFinite(kj) || kj <= 0) return 0;
  return round1(kj / KJ_PER_KCAL);
}

export function toNumber(value: unknown): number | null {
  if (typeof value === "number" && Number.isFinite(value)) return value;
  if (typeof value === "string") {
    const parsed = Number.parseFloat(value.replace(",", "."));
    return Number.isFinite(parsed) ? parsed : null;
  }
  return null;
}

export function parseServingGrams(
  servingQuantity: unknown,
  servingSizeText?: unknown,
): number | null {
  const direct = toNumber(servingQuantity);
  if (direct !== null && direct > 0) return round1(direct);

  if (typeof servingSizeText === "string") {
    const match = servingSizeText.match(/(\d+(?:[.,]\d+)?)\s*(g|ml)\b/i);
    if (match) {
      const parsed = toNumber(match[1]);
      if (parsed !== null && parsed > 0) return round1(parsed);
    }
  }
  return null;
}

const FOOD_QUERY_STOP_WORDS = new Set([
  "a",
  "an",
  "and",
  "cooked",
  "food",
  "fresh",
  "of",
  "raw",
  "the",
  "with",
]);

function foodTokens(value: string): string[] {
  return value
    .normalize("NFD")
    .replace(/[\u0300-\u036f]/g, "")
    .toLowerCase()
    .replace(/[^a-z0-9]+/g, " ")
    .trim()
    .split(/\s+/)
    .filter((token) => token.length > 1 && !FOOD_QUERY_STOP_WORDS.has(token));
}

function differsByAtMostOneCharacter(left: string, right: string): boolean {
  if (Math.abs(left.length - right.length) > 1) return false;
  let leftIndex = 0;
  let rightIndex = 0;
  let differences = 0;

  while (leftIndex < left.length && rightIndex < right.length) {
    if (left[leftIndex] === right[rightIndex]) {
      leftIndex++;
      rightIndex++;
      continue;
    }
    differences++;
    if (differences > 1) return false;
    if (left.length > right.length) {
      leftIndex++;
    } else if (right.length > left.length) {
      rightIndex++;
    } else {
      leftIndex++;
      rightIndex++;
    }
  }
  return differences + (leftIndex < left.length || rightIndex < right.length ? 1 : 0) <= 1;
}

/**
 * Returns a confidence score only when enough query terms match the food name.
 * Requiring both terms for short queries prevents broad results such as plain
 * pork from being presented as a match for a regional pork dish.
 */
export function foodNameRelevanceScore(query: string, name: string): number {
  const queryTokens = foodTokens(query);
  const nameTokens = foodTokens(name);
  if (queryTokens.length === 0 || nameTokens.length === 0) return 0;

  const normalizedQuery = foodTokens(query).join(" ");
  const normalizedName = foodTokens(name).join(" ");
  if (normalizedName === normalizedQuery) return 1;

  const matchedCount = queryTokens.filter((queryToken) =>
    nameTokens.some(
      (nameToken) =>
        nameToken === queryToken ||
        nameToken.startsWith(queryToken) ||
        queryToken.startsWith(nameToken) ||
        differsByAtMostOneCharacter(queryToken, nameToken),
    )
  ).length;
  const matchRatio = matchedCount / queryTokens.length;
  const minimumRatio = queryTokens.length <= 2 ? 1 : 0.66;
  return matchRatio >= minimumRatio ? matchRatio : 0;
}

export function rankRelevantFoods<T extends { name: string }>(
  query: string,
  foods: T[],
  limit: number,
): T[] {
  const ranked = foods
    .map((food) => ({ food, score: foodNameRelevanceScore(query, food.name) }))
    .filter((match) => match.score > 0)
    .sort((left, right) => right.score - left.score);
  const seenNames = new Set<string>();
  const relevant: T[] = [];

  for (const match of ranked) {
    const key = foodTokens(match.food.name).join(" ");
    if (seenNames.has(key)) continue;
    seenNames.add(key);
    relevant.push(match.food);
    if (relevant.length >= limit) break;
  }
  return relevant;
}

function scaleMacros(per100g: MacroSet, grams: number): MacroSet {
  const factor = grams / 100;
  return {
    calories: round1(per100g.calories * factor),
    proteinG: round1(per100g.proteinG * factor),
    carbsG: round1(per100g.carbsG * factor),
    fatG: round1(per100g.fatG * factor),
    fiberG: round1(per100g.fiberG * factor),
  };
}

/**
 * Normalizes an Open Food Facts `nutriments` object handling:
 *  - kJ vs kcal energy fields (`energy-kcal_*`, `energy-kj_*`, `energy_*` + `energy_unit`)
 *  - per-100g vs per-serving values with automatic fallback scaling
 */
export function normalizeOpenFoodFactsProduct(
  barcode: string,
  product: Record<string, unknown>,
): NormalizedFoodItem {
  const nutriments = (product.nutriments as Record<string, unknown>) ?? {};
  const energyUnit = String(nutriments["energy_unit"] ?? "").toLowerCase();

  const resolveEnergyKcal = (suffix: "_100g" | "_serving"): number | null => {
    const kcalDirect = toNumber(nutriments[`energy-kcal${suffix}`]);
    if (kcalDirect !== null) return round1(kcalDirect);

    const kjDirect = toNumber(nutriments[`energy-kj${suffix}`]);
    if (kjDirect !== null) return kjToKcal(kjDirect);

    const generic = toNumber(nutriments[`energy${suffix}`]);
    if (generic !== null) {
      // Open Food Facts stores `energy_100g` in kJ unless `energy_unit` is kcal.
      if (energyUnit === "kcal") return round1(generic);
      return kjToKcal(generic);
    }
    return null;
  };

  const servingGrams = parseServingGrams(
    product.serving_quantity,
    product.serving_size,
  );

  const raw100Calories = resolveEnergyKcal("_100g");
  const rawServingCalories = resolveEnergyKcal("_serving");

  const protein100 = toNumber(nutriments["proteins_100g"]);
  const carbs100 = toNumber(nutriments["carbohydrates_100g"]);
  const fat100 = toNumber(nutriments["fat_100g"]);
  const fiber100 = toNumber(nutriments["fiber_100g"]);

  const proteinServ = toNumber(nutriments["proteins_serving"]);
  const carbsServ = toNumber(nutriments["carbohydrates_serving"]);
  const fatServ = toNumber(nutriments["fat_serving"]);
  const fiberServ = toNumber(nutriments["fiber_serving"]);

  const effectiveServingG = servingGrams ?? 100;
  const invFactor = effectiveServingG > 0 ? 100 / effectiveServingG : 1;

  const per100g: MacroSet = {
    calories: round1(
      raw100Calories ??
        (rawServingCalories !== null ? rawServingCalories * invFactor : 0),
    ),
    proteinG: round1(
      protein100 ?? (proteinServ !== null ? proteinServ * invFactor : 0),
    ),
    carbsG: round1(
      carbs100 ?? (carbsServ !== null ? carbsServ * invFactor : 0),
    ),
    fatG: round1(fat100 ?? (fatServ !== null ? fatServ * invFactor : 0)),
    fiberG: round1(
      fiber100 ?? (fiberServ !== null ? fiberServ * invFactor : 0),
    ),
  };

  const hasExplicitServing =
    servingGrams !== null ||
    rawServingCalories !== null ||
    proteinServ !== null;

  const scaledServing = scaleMacros(per100g, effectiveServingG);
  const perServing: MacroSet = {
    calories: round1(rawServingCalories ?? scaledServing.calories),
    proteinG: round1(proteinServ ?? scaledServing.proteinG),
    carbsG: round1(carbsServ ?? scaledServing.carbsG),
    fatG: round1(fatServ ?? scaledServing.fatG),
    fiberG: round1(fiberServ ?? scaledServing.fiberG),
  };

  const name =
    String(
      product.product_name ??
        product.product_name_en ??
        product.generic_name ??
        "Packaged Food",
    ).trim() || "Packaged Food";

  const brand =
    typeof product.brands === "string" && product.brands.trim().length > 0
      ? product.brands.split(",")[0].trim()
      : undefined;

  const servingLabel =
    typeof product.serving_size === "string" &&
      product.serving_size.trim().length > 0
      ? product.serving_size.trim()
      : `${effectiveServingG}g`;

  const imageUrl =
    typeof product.image_front_small_url === "string"
      ? product.image_front_small_url
      : typeof product.image_url === "string"
      ? product.image_url
      : undefined;

  return {
    externalId: String(product.code ?? barcode),
    name,
    brand,
    barcode: String(product.code ?? barcode),
    source: "open_food_facts",
    servingSizeG: effectiveServingG,
    servingLabel,
    defaultBasis: hasExplicitServing ? "per_serving" : "per_100g",
    per100g,
    perServing,
    imageUrl,
  };
}

interface UsdaFoodNutrient {
  nutrientId?: number;
  nutrientNumber?: string;
  nutrientName?: string;
  unitName?: string;
  value?: number;
}

/**
 * Normalizes a USDA FoodData Central search item into our unified schema.
 * USDA search nutrients are reported per 100g; scales cleanly when servingSize exists.
 */
export function normalizeUsdaFood(
  food: Record<string, unknown>,
): NormalizedFoodItem {
  const nutrients = Array.isArray(food.foodNutrients)
    ? (food.foodNutrients as UsdaFoodNutrient[])
    : [];

  const findNutrient = (ids: number[], numbers: string[]): UsdaFoodNutrient | undefined =>
    nutrients.find(
      (n) =>
        (n.nutrientId !== undefined && ids.includes(n.nutrientId)) ||
        (n.nutrientNumber !== undefined && numbers.includes(n.nutrientNumber)),
    );

  const kcalNutrient = findNutrient([1008, 2047, 2048], ["208", "957", "958"]);
  const kjNutrient = findNutrient([1062], ["268"]);
  const proteinNutrient = findNutrient([1003], ["203"]);
  const carbsNutrient = findNutrient([1005], ["205"]);
  const fatNutrient = findNutrient([1004], ["204"]);
  const fiberNutrient = findNutrient([1079], ["291"]);

  let calories100 = 0;
  if (kcalNutrient?.value !== undefined) {
    calories100 =
      String(kcalNutrient.unitName ?? "").toLowerCase() === "kj"
        ? kjToKcal(kcalNutrient.value)
        : round1(kcalNutrient.value);
  } else if (kjNutrient?.value !== undefined) {
    calories100 = kjToKcal(kjNutrient.value);
  }

  const per100g: MacroSet = {
    calories: calories100,
    proteinG: round1(proteinNutrient?.value ?? 0),
    carbsG: round1(carbsNutrient?.value ?? 0),
    fatG: round1(fatNutrient?.value ?? 0),
    fiberG: round1(fiberNutrient?.value ?? 0),
  };

  const rawServingSize = toNumber(food.servingSize);
  const servingUnit = String(food.servingSizeUnit ?? "g").toLowerCase();
  const hasGramServing =
    rawServingSize !== null &&
    rawServingSize > 0 &&
    (servingUnit === "g" || servingUnit === "grm" || servingUnit === "ml");

  const servingSizeG = hasGramServing ? round1(rawServingSize!) : 100;
  const perServing = scaleMacros(per100g, servingSizeG);

  const household =
    typeof food.householdServingFullText === "string" &&
      food.householdServingFullText.trim().length > 0
      ? `${food.householdServingFullText.trim()} (${servingSizeG}g)`
      : `${servingSizeG}g`;

  return {
    externalId: String(food.fdcId ?? ""),
    name: String(food.description ?? "Whole Food").trim(),
    brand:
      typeof food.brandOwner === "string" && food.brandOwner.trim().length > 0
        ? food.brandOwner.trim()
        : undefined,
    barcode:
      typeof food.gtinUpc === "string" && food.gtinUpc.trim().length > 0
        ? food.gtinUpc.trim()
        : undefined,
    source: "usda",
    servingSizeG,
    servingLabel: household,
    defaultBasis: hasGramServing ? "per_serving" : "per_100g",
    per100g,
    perServing,
  };
}
