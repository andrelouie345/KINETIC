import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/editorial_primitives.dart';
import '../../domain/nutrition_models.dart';

class QuickTweakResult {
  const QuickTweakResult({required this.draft, required this.saveToLocalMeals});

  final QuickTweakDraft draft;
  final bool saveToLocalMeals;
}

/// 2-second "Quick-Tweak" confirmation sheet letting athletes slide AI
/// ingredient gram estimates (or barcode/USDA servings) before logging, with a
/// 1-tap "Save to My Local Meals" switch.
class QuickTweakSheet extends StatefulWidget {
  const QuickTweakSheet({required this.initialDraft, super.key});

  final QuickTweakDraft initialDraft;

  @override
  State<QuickTweakSheet> createState() => _QuickTweakSheetState();
}

class _QuickTweakSheetState extends State<QuickTweakSheet> {
  late QuickTweakDraft _draft;
  bool _saveToLocalMeals = false;

  @override
  void initState() {
    super.initState();
    _draft = widget.initialDraft;
  }

  void _updateIngredientGrams(int index, double grams) {
    final next = List<DetectedIngredient>.from(_draft.ingredients);
    next[index] = next[index].copyWith(estimatedGrams: grams);
    setState(() => _draft = _draft.copyWith(ingredients: next));
  }

  void _removeIngredient(int index) {
    if (_draft.ingredients.length <= 1) return;
    final next = List<DetectedIngredient>.from(_draft.ingredients)
      ..removeAt(index);
    setState(() => _draft = _draft.copyWith(ingredients: next));
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final macros = _draft.computedMacros;

    return SafeArea(
      top: false,
      child: SingleChildScrollView(
        padding: EdgeInsets.only(
          left: 20,
          right: 20,
          top: 16,
          bottom: MediaQuery.of(context).viewInsets.bottom + 24,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Center(
              child: Container(
                width: 40,
                height: 4,
                decoration: BoxDecoration(
                  color: colors.hairline,
                  borderRadius: BorderRadius.circular(999),
                ),
              ),
            ),
            const SizedBox(height: 16),
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      SignalTag(label: _draft.source.label),
                      if (_draft.aiConfidence != null)
                        SignalTag(
                          label:
                              '${(_draft.aiConfidence! * 100).round()}% Conf',
                          muted: true,
                        ),
                      if (_draft.isOfflinePreview)
                        const SignalTag(label: 'Offline Preview', muted: true),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  visualDensity: VisualDensity.compact,
                  onPressed: () => Navigator.of(context).pop(),
                  icon: Icon(Icons.close_rounded, color: colors.textSecondary),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(
              'Quick-Tweak Portion',
              style: textTheme.labelSmall?.copyWith(color: colors.accent),
            ),
            const SizedBox(height: 4),
            Text(_draft.name, style: textTheme.headlineSmall),
            if (_draft.warningMessage != null) ...[
              const SizedBox(height: 10),
              Container(
                key: const Key('quick_tweak_warning_banner'),
                width: double.infinity,
                padding: const EdgeInsets.all(12),
                decoration: BoxDecoration(
                  color: colors.canvas,
                  borderRadius: BorderRadius.circular(12),
                  border: Border.all(color: colors.warning),
                ),
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Icon(
                      Icons.warning_amber_rounded,
                      size: 18,
                      color: colors.warning,
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        _draft.warningMessage!,
                        style: textTheme.bodySmall?.copyWith(
                          color: colors.textPrimary,
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
            const SizedBox(height: 14),

            // Live Macro Summary Bar
            Container(
              width: double.infinity,
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: colors.canvas,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(color: colors.hairline),
              ),
              child: Row(
                children: [
                  _LiveMacroCol(
                    label: 'KCAL',
                    value: '${macros.calories.round()}',
                    valueKey: const Key('quick_tweak_calories'),
                    accent: true,
                  ),
                  _LiveMacroCol(
                    label: 'PROTEIN',
                    value: '${macros.proteinG.round()}g',
                    valueKey: const Key('quick_tweak_protein'),
                  ),
                  _LiveMacroCol(
                    label: 'CARBS',
                    value: '${macros.carbsG.round()}g',
                    valueKey: const Key('quick_tweak_carbs'),
                  ),
                  _LiveMacroCol(
                    label: 'FAT',
                    value: '${macros.fatG.round()}g',
                    valueKey: const Key('quick_tweak_fat'),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            // Portion Sliders (AI multi-ingredient OR single-food servings)
            if (_draft.isMultiIngredient) ...[
              Text('ADJUST DETECTED GRAMS', style: textTheme.labelSmall),
              const SizedBox(height: 10),
              for (var i = 0; i < _draft.ingredients.length; i++) ...[
                _IngredientSliderTile(
                  index: i,
                  ingredient: _draft.ingredients[i],
                  canRemove: _draft.ingredients.length > 1,
                  onChanged: (val) => _updateIngredientGrams(i, val),
                  onRemove: () => _removeIngredient(i),
                ),
                const SizedBox(height: 10),
              ],
            ] else ...[
              Text('PORTION BASIS', style: textTheme.labelSmall),
              const SizedBox(height: 8),
              Wrap(
                spacing: 8,
                runSpacing: 8,
                children: [
                  ChoiceChip(
                    key: const Key('basis_serving'),
                    label: Text(_draft.servingLabel ?? 'Serving'),
                    showCheckmark: false,
                    selected: !_draft.usePer100gBasis,
                    onSelected: (_) => setState(
                      () => _draft = _draft.copyWith(usePer100gBasis: false),
                    ),
                  ),
                  ChoiceChip(
                    key: const Key('basis_100g'),
                    label: const Text('Per 100g'),
                    showCheckmark: false,
                    selected: _draft.usePer100gBasis,
                    onSelected: (_) => setState(
                      () => _draft = _draft.copyWith(usePer100gBasis: true),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Row(
                children: [
                  Text('SERVINGS', style: textTheme.labelSmall),
                  const Spacer(),
                  Text(
                    '${_draft.servingsMultiplier.toStringAsFixed(2)}× · '
                    '${_draft.totalEstimatedGrams.round()}g',
                    key: const Key('serving_multiplier_label'),
                    style: textTheme.labelLarge?.copyWith(color: colors.accent),
                  ),
                ],
              ),
              Slider(
                key: const Key('serving_slider'),
                value: _draft.servingsMultiplier.clamp(0.25, 3.0),
                min: 0.25,
                max: 3.0,
                divisions: 11,
                activeColor: colors.accent,
                inactiveColor: colors.muted,
                onChanged: (val) => setState(
                  () => _draft = _draft.copyWith(servingsMultiplier: val),
                ),
              ),
            ],

            const SizedBox(height: 8),
            Text('MEAL SLOT', style: textTheme.labelSmall),
            const SizedBox(height: 8),
            Wrap(
              spacing: 8,
              runSpacing: 8,
              children: [
                for (final slot in MealType.values)
                  ChoiceChip(
                    key: Key('meal_slot_${slot.dbValue}'),
                    label: Text(slot.label),
                    showCheckmark: false,
                    selected: _draft.mealType == slot,
                    onSelected: (_) => setState(
                      () => _draft = _draft.copyWith(mealType: slot),
                    ),
                  ),
              ],
            ),
            const SizedBox(height: 14),

            // 1-tap Save to My Local Meals toggle
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
              decoration: BoxDecoration(
                color: colors.canvas,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: _saveToLocalMeals ? colors.accent : colors.hairline,
                ),
              ),
              child: Row(
                children: [
                  Icon(
                    Icons.bookmark_add_outlined,
                    size: 18,
                    color: _saveToLocalMeals
                        ? colors.accent
                        : colors.textSecondary,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          'Save to My Local Meals',
                          style: textTheme.titleSmall,
                        ),
                        Text(
                          'Reuse this tweaked meal offline in 1 tap',
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  Switch.adaptive(
                    key: const Key('save_to_local_meals_toggle'),
                    value: _saveToLocalMeals,
                    activeTrackColor: colors.accent,
                    onChanged: (val) => setState(() => _saveToLocalMeals = val),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 16),

            SizedBox(
              width: double.infinity,
              child: FilledButton.icon(
                key: const Key('confirm_log_meal_button'),
                onPressed: () => Navigator.of(context).pop(
                  QuickTweakResult(
                    draft: _draft,
                    saveToLocalMeals: _saveToLocalMeals,
                  ),
                ),
                icon: const Icon(Icons.check_rounded, size: 18),
                label: Text(
                  _saveToLocalMeals
                      ? 'Log & Save Local Meal'
                      : 'Confirm & Log Meal',
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _IngredientSliderTile extends StatelessWidget {
  const _IngredientSliderTile({
    required this.index,
    required this.ingredient,
    required this.canRemove,
    required this.onChanged,
    required this.onRemove,
  });

  final int index;
  final DetectedIngredient ingredient;
  final bool canRemove;
  final ValueChanged<double> onChanged;
  final VoidCallback onRemove;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final macros = ingredient.macros;

    return Container(
      padding: const EdgeInsets.fromLTRB(12, 10, 12, 6),
      decoration: BoxDecoration(
        color: colors.canvas,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  ingredient.name,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleSmall,
                ),
              ),
              const SizedBox(width: 8),
              Text(
                '${ingredient.estimatedGrams.round()}g · ${macros.calories.round()} kcal',
                key: Key('ingredient_grams_$index'),
                style: textTheme.labelMedium?.copyWith(color: colors.accent),
              ),
              if (canRemove) ...[
                const SizedBox(width: 4),
                InkWell(
                  onTap: onRemove,
                  borderRadius: BorderRadius.circular(999),
                  child: Padding(
                    padding: const EdgeInsets.all(4),
                    child: Icon(
                      Icons.close_rounded,
                      size: 15,
                      color: colors.textSecondary,
                    ),
                  ),
                ),
              ],
            ],
          ),
          Slider(
            key: Key('ingredient_slider_$index'),
            value: ingredient.estimatedGrams.clamp(
              ingredient.minGrams,
              ingredient.maxGrams,
            ),
            min: ingredient.minGrams,
            max: ingredient.maxGrams,
            activeColor: colors.accent,
            inactiveColor: colors.muted,
            onChanged: (val) => onChanged((val / 5).round() * 5.0),
          ),
        ],
      ),
    );
  }
}

class _LiveMacroCol extends StatelessWidget {
  const _LiveMacroCol({
    required this.label,
    required this.value,
    this.valueKey,
    this.accent = false,
  });

  final String label;
  final String value;
  final Key? valueKey;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Expanded(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(label, style: textTheme.labelSmall),
          const SizedBox(height: 2),
          Text(
            value,
            key: valueKey,
            style: textTheme.titleMedium?.copyWith(
              color: accent ? colors.accent : colors.textPrimary,
            ),
          ),
        ],
      ),
    );
  }
}
