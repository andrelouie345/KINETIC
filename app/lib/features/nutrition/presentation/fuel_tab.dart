import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:image_picker/image_picker.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/editorial_empty_state.dart';
import '../../../core/widgets/editorial_primitives.dart';
import '../../profile/application/user_profile_provider.dart';
import '../application/nutrition_providers.dart';
import '../data/food_directory_catalog.dart';
import '../domain/fuel_train_bridge.dart';
import '../domain/nutrition_models.dart';
import '../domain/tdee_calculator.dart';
import 'widgets/barcode_scanner_sheet.dart';
import 'widgets/meal_photo_picker_service.dart';
import 'widgets/custom_food_sheet.dart';
import 'widgets/quick_tweak_sheet.dart';

/// Phase 3 Fuel Tab:
/// - Quick-action pill buttons for Scan Barcode (`mobile_scanner`) and Snap Meal (`image_picker`)
/// - Fuel-to-Train Bridge dynamically shifting daily carb & calorie targets
/// - USDA / Open Food Facts search routed through Supabase Edge Functions
/// - 2-second Quick-Tweak confirmation sheet + 1-tap "Save to My Local Meals"
class FuelTab extends ConsumerStatefulWidget {
  const FuelTab({super.key});

  @override
  ConsumerState<FuelTab> createState() => _FuelTabState();
}

class _FuelTabState extends ConsumerState<FuelTab> {
  final _searchController = TextEditingController();
  FoodDirectoryCategory? _directoryCategory;
  bool _showAllDirectoryFoods = false;

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  Future<void> _openQuickTweak(QuickTweakDraft draft) async {
    final result = await showModalBottomSheet<QuickTweakResult>(
      context: context,
      isScrollControlled: true,
      builder: (_) => QuickTweakSheet(initialDraft: draft),
    );
    if (result == null || !mounted) return;

    await ref
        .read(nutritionControllerProvider.notifier)
        .logQuickTweakDraft(
          result.draft,
          saveToLocalMeals: result.saveToLocalMeals,
        );

    if (!mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          result.saveToLocalMeals
              ? 'Logged "${result.draft.name}" & saved to My Local Meals'
              : 'Logged "${result.draft.name}"',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  Future<void> _handleScanBarcode() async {
    final barcode = await showModalBottomSheet<String>(
      context: context,
      isScrollControlled: true,
      builder: (_) => const BarcodeScannerSheet(),
    );
    if (barcode == null || barcode.trim().isEmpty || !mounted) return;

    final draft = await ref
        .read(nutritionControllerProvider.notifier)
        .lookupBarcode(barcode);
    if (draft != null && mounted) {
      await _openQuickTweak(draft);
    }
  }

  Future<void> _handleSnapMeal() async {
    final source = await showModalBottomSheet<ImageSource>(
      context: context,
      builder: (sheetContext) {
        final colors = sheetContext.appColors;
        final textTheme = Theme.of(sheetContext).textTheme;
        return SafeArea(
          top: false,
          child: Padding(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 24),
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
                const SignalTag(label: 'AI Meal Scanner'),
                const SizedBox(height: 10),
                Text('Snap Meal Photo', style: textTheme.headlineSmall),
                const SizedBox(height: 6),
                Text(
                  'Securely analyzes your meal photo and estimates ingredient '
                  'portions for instant macro tracking.',
                  style: textTheme.bodySmall,
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: FilledButton.icon(
                        key: const Key('snap_meal_camera_option'),
                        onPressed: () =>
                            Navigator.of(sheetContext).pop(ImageSource.camera),
                        icon: const Icon(Icons.photo_camera_rounded, size: 18),
                        label: const Text('Camera'),
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: OutlinedButton.icon(
                        key: const Key('snap_meal_gallery_option'),
                        onPressed: () =>
                            Navigator.of(sheetContext).pop(ImageSource.gallery),
                        icon: const Icon(Icons.photo_library_rounded, size: 18),
                        label: const Text('Gallery'),
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );

    if (source == null || !mounted) return;
    final picked = await ref.read(mealPhotoPickerProvider).pick(source);
    if (picked == null || !mounted) return;

    final draft = await ref
        .read(nutritionControllerProvider.notifier)
        .analyzePhoto(bytes: picked.bytes, fileName: picked.fileName);
    if (draft != null && mounted) {
      await _openQuickTweak(draft);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final summaryAsync = ref.watch(dailyMacroSummaryProvider);
    final targets = ref.watch(dynamicFuelTargetsProvider);
    final dayMode = ref.watch(fuelDayModeProvider);
    final searchState = ref.watch(nutritionControllerProvider);
    final savedMealsAsync = ref.watch(savedMealsProvider);
    final todayLogsAsync = ref.watch(todayMealLogsProvider);
    final profile = ref.watch(userProfileProvider);
    final tdee = profile.tdeeResult;

    return ListView(
      key: const Key('fuel_scroll_view'),
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 36),
      children: [
        const Row(
          children: [
            SignalTag(label: 'Smart Macros'),
            SizedBox(width: 8),
            SignalTag(label: 'Verified Nutrition', muted: true),
          ],
        ),
        const SizedBox(height: 14),
        Text('PRECISION\nFUELING', style: textTheme.displaySmall),
        const SizedBox(height: 14),

        // Quick-Action Pill Buttons: Scan Barcode & Snap Meal
        Row(
          children: [
            Expanded(
              child: FilledButton.icon(
                key: const Key('scan_barcode_button'),
                onPressed: searchState.isSearching ? null : _handleScanBarcode,
                icon: const Icon(Icons.qr_code_scanner_rounded, size: 18),
                label: const Text('Scan Barcode'),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: OutlinedButton.icon(
                key: const Key('snap_meal_button'),
                onPressed: searchState.isAnalyzingPhoto
                    ? null
                    : _handleSnapMeal,
                icon: Icon(
                  Icons.photo_camera_rounded,
                  size: 18,
                  color: colors.accent,
                ),
                label: Text(
                  searchState.isAnalyzingPhoto ? 'Analyzing...' : 'Snap Meal',
                ),
              ),
            ),
          ],
        ),
        if (searchState.errorMessage != null) ...[
          const SizedBox(height: 10),
          Text(
            searchState.errorMessage!,
            style: textTheme.bodySmall?.copyWith(color: colors.danger),
          ),
        ],
        const SizedBox(height: 24),

        // 01 // FUEL-TO-TRAIN BRIDGE
        TechnicalCalloutLine(
          index: '01',
          label: 'Fuel-to-Train Bridge',
          trailing: targets.calorieDelta == 0
              ? 'Baseline'
              : '${targets.calorieDelta > 0 ? '+' : ''}${targets.calorieDelta} kcal',
        ),
        const SizedBox(height: 12),
        EditorialCard(
          key: const Key('fuel_train_bridge_card'),
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  SignalTag(
                    label: targets.classification.badgeLabel,
                    muted:
                        targets.classification !=
                        TrainingDayClassification.highIntensity,
                  ),
                  const SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      targets.carbDeltaG == 0
                          ? 'CARBS BASELINE'
                          : '${targets.carbDeltaG > 0 ? '+' : ''}${targets.carbDeltaG}G CARBS',
                      key: const Key('bridge_carb_delta'),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      textAlign: TextAlign.right,
                      style: textTheme.labelSmall?.copyWith(
                        color: targets.carbDeltaG > 0
                            ? colors.accent
                            : colors.textSecondary,
                      ),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 10),
              Text(targets.rationale, style: textTheme.bodySmall),
              const SizedBox(height: 12),
              Row(
                children: [
                  for (var i = 0; i < FuelDayMode.values.length; i++) ...[
                    if (i > 0) const SizedBox(width: 6),
                    Expanded(
                      child: InkWell(
                        key: Key('fuel_day_mode_${FuelDayMode.values[i].name}'),
                        borderRadius: BorderRadius.circular(999),
                        onTap: () => ref
                            .read(fuelDayModeProvider.notifier)
                            .select(FuelDayMode.values[i]),
                        child: AnimatedContainer(
                          duration: const Duration(milliseconds: 140),
                          padding: const EdgeInsets.symmetric(
                            horizontal: 4,
                            vertical: 8,
                          ),
                          alignment: Alignment.center,
                          decoration: BoxDecoration(
                            color: dayMode == FuelDayMode.values[i]
                                ? colors.accent
                                : colors.muted,
                            borderRadius: BorderRadius.circular(999),
                          ),
                          child: FittedBox(
                            fit: BoxFit.scaleDown,
                            child: Text(
                              FuelDayMode.values[i].label.toUpperCase(),
                              maxLines: 1,
                              style: textTheme.labelSmall?.copyWith(
                                color: dayMode == FuelDayMode.values[i]
                                    ? colors.onAccent
                                    : colors.textPrimary,
                              ),
                            ),
                          ),
                        ),
                      ),
                    ),
                  ],
                ],
              ),
            ],
          ),
        ),
        const SizedBox(height: 22),

        // 02 // DAILY MACRO TELEMETRY
        TechnicalCalloutLine(
          index: '02',
          label: 'Daily Macros',
          trailing: 'TDEE ${tdee.maintenanceCalories} kcal',
        ),
        const SizedBox(height: 12),
        summaryAsync.when(
          loading: () => const EditorialCard(
            child: Center(child: CircularProgressIndicator()),
          ),
          error: (err, _) => EditorialCard(child: Text('Macro error: $err')),
          data: (summary) => EditorialCard(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    for (
                      var i = 0;
                      i < NutritionGoalMode.values.length;
                      i++
                    ) ...[
                      if (i > 0) const SizedBox(width: 6),
                      Expanded(
                        child: InkWell(
                          key: Key(
                            'fuel_goal_mode_${NutritionGoalMode.values[i].dbValue}',
                          ),
                          borderRadius: BorderRadius.circular(999),
                          onTap: () => ref
                              .read(userProfileProvider.notifier)
                              .setNutritionGoalMode(
                                NutritionGoalMode.values[i],
                              ),
                          child: AnimatedContainer(
                            duration: const Duration(milliseconds: 140),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 4,
                              vertical: 7,
                            ),
                            alignment: Alignment.center,
                            decoration: BoxDecoration(
                              color:
                                  profile.goalMode ==
                                      NutritionGoalMode.values[i]
                                  ? colors.accent
                                  : colors.muted,
                              borderRadius: BorderRadius.circular(999),
                            ),
                            child: FittedBox(
                              fit: BoxFit.scaleDown,
                              child: Text(
                                switch (NutritionGoalMode.values[i]) {
                                  NutritionGoalMode.cut => 'CUT (-400)',
                                  NutritionGoalMode.maintain => 'MAINTAIN',
                                  NutritionGoalMode.bulk => 'BULK (+300)',
                                },
                                maxLines: 1,
                                style: textTheme.labelSmall?.copyWith(
                                  color:
                                      profile.goalMode ==
                                          NutritionGoalMode.values[i]
                                      ? colors.onAccent
                                      : colors.textPrimary,
                                ),
                              ),
                            ),
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 14),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.baseline,
                  textBaseline: TextBaseline.alphabetic,
                  children: [
                    Text(
                      '${summary.consumed.calories.round()}',
                      key: const Key('fuel_consumed_calories'),
                      style: textTheme.displaySmall,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        '/ ${summary.targets.adjustedCalories} kcal',
                        key: const Key('fuel_target_calories'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleMedium?.copyWith(
                          color: colors.textSecondary,
                        ),
                      ),
                    ),
                    Text(
                      '${summary.remainingCalories} left',
                      style: textTheme.labelMedium?.copyWith(
                        color: colors.accent,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                _MacroProgressBar(
                  label: 'PROTEIN',
                  consumed: summary.consumed.proteinG,
                  target: summary.targets.proteinG,
                  accent: true,
                ),
                const SizedBox(height: 10),
                _MacroProgressBar(
                  label: 'CARBS',
                  valueKey: const Key('fuel_target_carbs'),
                  consumed: summary.consumed.carbsG,
                  target: summary.targets.adjustedCarbsG,
                ),
                const SizedBox(height: 10),
                _MacroProgressBar(
                  label: 'FAT',
                  consumed: summary.consumed.fatG,
                  target: summary.targets.fatG,
                ),
              ],
            ),
          ),
        ),
        const SizedBox(height: 22),

        // 03 // FOOD DIRECTORY & SMART SEARCH
        TechnicalCalloutLine(
          index: '03',
          label: 'Food Directory',
          trailing: '${FoodDirectoryCatalog.entries.length} Foods · AI',
        ),
        const SizedBox(height: 12),
        Row(
          children: [
            Expanded(
              child: TextField(
                key: const Key('food_search_input'),
                controller: _searchController,
                decoration: InputDecoration(
                  hintText:
                      'Search any food or dish (e.g. Adobo, whey, salmon)...',
                  isDense: true,
                  suffixIcon: searchState.query.isNotEmpty
                      ? IconButton(
                          tooltip: 'Clear search',
                          icon: const Icon(Icons.close_rounded, size: 18),
                          onPressed: () {
                            _searchController.clear();
                            ref
                                .read(nutritionControllerProvider.notifier)
                                .searchFoods('');
                          },
                        )
                      : null,
                ),
                onSubmitted: (val) => ref
                    .read(nutritionControllerProvider.notifier)
                    .searchFoods(val),
              ),
            ),
            const SizedBox(width: 8),
            FilledButton(
              key: const Key('food_search_submit'),
              onPressed: searchState.isSearching
                  ? null
                  : () => ref
                        .read(nutritionControllerProvider.notifier)
                        .searchFoods(_searchController.text),
              style: FilledButton.styleFrom(
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 14,
                ),
              ),
              child: const Text('Find'),
            ),
          ],
        ),
        if (searchState.results.isNotEmpty) ...[
          const SizedBox(height: 12),
          EditorialCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              children: [
                for (var i = 0; i < searchState.results.length; i++) ...[
                  if (i > 0)
                    const Padding(
                      padding: EdgeInsets.symmetric(vertical: 8),
                      child: Divider(),
                    ),
                  InkWell(
                    key: Key('search_food_result_$i'),
                    onTap: () => _openQuickTweak(
                      QuickTweakDraft.fromFoodLookup(searchState.results[i]),
                    ),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(vertical: 4),
                      child: Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Text(
                                  searchState.results[i].name,
                                  style: textTheme.titleSmall,
                                ),
                                Text(
                                  '${searchState.results[i].source.label.toUpperCase()} · '
                                  '${searchState.results[i].servingLabel}',
                                  style: textTheme.labelSmall,
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 8),
                          Text(
                            '${searchState.results[i].perServing.calories.round()} kcal',
                            style: textTheme.labelLarge?.copyWith(
                              color: colors.accent,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
                const Padding(
                  padding: EdgeInsets.symmetric(vertical: 8),
                  child: Divider(),
                ),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    key: const Key('search_add_custom_food_button'),
                    onPressed: () => showModalBottomSheet<void>(
                      context: context,
                      isScrollControlled: true,
                      builder: (_) => CustomFoodSheet(
                        initialName: _searchController.text.trim(),
                      ),
                    ),
                    icon: Icon(
                      Icons.add_rounded,
                      size: 16,
                      color: colors.accent,
                    ),
                    label: const Text('+ Add Custom Food'),
                  ),
                ),
              ],
            ),
          ),
        ] else if (_searchController.text.trim().isNotEmpty &&
            !searchState.isSearching) ...[
          const SizedBox(height: 12),
          EditorialCard(
            padding: const EdgeInsets.all(14),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'No database match found for "${_searchController.text.trim()}".',
                  style: textTheme.bodySmall?.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(height: 10),
                SizedBox(
                  width: double.infinity,
                  child: OutlinedButton.icon(
                    key: const Key('search_empty_add_custom_food_button'),
                    onPressed: () => showModalBottomSheet<void>(
                      context: context,
                      isScrollControlled: true,
                      builder: (_) => CustomFoodSheet(
                        initialName: _searchController.text.trim(),
                      ),
                    ),
                    icon: Icon(
                      Icons.add_rounded,
                      size: 16,
                      color: colors.accent,
                    ),
                    label: const Text('+ Add Custom Food'),
                  ),
                ),
              ],
            ),
          ),
        ] else ...[
          const SizedBox(height: 12),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              children: [
                ChoiceChip(
                  key: const Key('food_dir_filter_all'),
                  label: Text('All (${FoodDirectoryCatalog.entries.length})'),
                  showCheckmark: false,
                  selected: _directoryCategory == null,
                  onSelected: (_) => setState(() => _directoryCategory = null),
                ),
                const SizedBox(width: 8),
                for (final cat in FoodDirectoryCategory.values) ...[
                  ChoiceChip(
                    key: Key('food_dir_filter_${cat.name}'),
                    label: Text(cat.label),
                    showCheckmark: false,
                    selected: _directoryCategory == cat,
                    onSelected: (_) => setState(() => _directoryCategory = cat),
                  ),
                  const SizedBox(width: 8),
                ],
              ],
            ),
          ),
          const SizedBox(height: 10),
          Builder(
            builder: (context) {
              final allMatching = _directoryCategory == null
                  ? FoodDirectoryCatalog.entries
                  : FoodDirectoryCatalog.entries
                        .where((e) => e.category == _directoryCategory)
                        .toList(growable: false);
              final showAll =
                  _directoryCategory != null || _showAllDirectoryFoods;
              final visibleEntries = showAll
                  ? allMatching
                  : allMatching.take(8).toList(growable: false);

              return EditorialCard(
                key: const Key('food_directory_card'),
                padding: const EdgeInsets.all(14),
                child: Column(
                  children: [
                    for (var i = 0; i < visibleEntries.length; i++) ...[
                      if (i > 0)
                        const Padding(
                          padding: EdgeInsets.symmetric(vertical: 8),
                          child: Divider(height: 1),
                        ),
                      InkWell(
                        key: Key(
                          'directory_food_item_${visibleEntries[i].item.externalId}',
                        ),
                        borderRadius: BorderRadius.circular(10),
                        onTap: () => _openQuickTweak(
                          QuickTweakDraft.fromFoodLookup(
                            visibleEntries[i].item,
                          ),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.symmetric(vertical: 4),
                          child: Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      visibleEntries[i].item.name,
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: textTheme.titleSmall,
                                    ),
                                    const SizedBox(height: 2),
                                    Text(
                                      '${visibleEntries[i].category.label.toUpperCase()} · '
                                      '${visibleEntries[i].item.servingLabel} · '
                                      '${visibleEntries[i].item.perServing.proteinG.round()}P '
                                      '${visibleEntries[i].item.perServing.carbsG.round()}C '
                                      '${visibleEntries[i].item.perServing.fatG.round()}F',
                                      maxLines: 1,
                                      overflow: TextOverflow.ellipsis,
                                      style: textTheme.labelSmall?.copyWith(
                                        color: colors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Column(
                                crossAxisAlignment: CrossAxisAlignment.end,
                                children: [
                                  Text(
                                    '${visibleEntries[i].item.perServing.calories.round()} kcal',
                                    style: textTheme.labelLarge?.copyWith(
                                      color: colors.accent,
                                      fontWeight: FontWeight.w800,
                                    ),
                                  ),
                                ],
                              ),
                              const SizedBox(width: 6),
                              Icon(
                                Icons.add_circle_outline_rounded,
                                size: 18,
                                color: colors.accent,
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                    if (_directoryCategory == null &&
                        allMatching.length > 8) ...[
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 8),
                        child: Divider(height: 1),
                      ),
                      SizedBox(
                        width: double.infinity,
                        child: TextButton.icon(
                          key: const Key('toggle_full_food_directory_button'),
                          onPressed: () => setState(
                            () => _showAllDirectoryFoods =
                                !_showAllDirectoryFoods,
                          ),
                          icon: Icon(
                            _showAllDirectoryFoods
                                ? Icons.expand_less_rounded
                                : Icons.restaurant_menu_rounded,
                            size: 16,
                            color: colors.accent,
                          ),
                          label: Text(
                            _showAllDirectoryFoods
                                ? 'Show Top Favorites Only'
                                : 'Browse All ${allMatching.length} Directory Foods',
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              );
            },
          ),
        ],

        // 04 // MY LOCAL MEALS (SAVED MEALS)
        savedMealsAsync.when(
          loading: () => const SizedBox.shrink(),
          error: (_, _) => const SizedBox.shrink(),
          data: (savedMeals) {
            if (savedMeals.isEmpty) return const SizedBox.shrink();
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const SizedBox(height: 22),
                TechnicalCalloutLine(
                  index: '04',
                  label: 'My Local Meals',
                  trailing: '${savedMeals.length} Saved',
                ),
                const SizedBox(height: 12),
                EditorialCard(
                  padding: const EdgeInsets.all(14),
                  child: Column(
                    children: [
                      for (var i = 0; i < savedMeals.length; i++) ...[
                        if (i > 0)
                          const Padding(
                            padding: EdgeInsets.symmetric(vertical: 10),
                            child: Divider(),
                          ),
                        Row(
                          children: [
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Text(
                                    savedMeals[i].name,
                                    key: Key('saved_meal_name_$i'),
                                    style: textTheme.titleSmall,
                                  ),
                                  Text(
                                    '${savedMeals[i].calories.round()} kcal · '
                                    '${savedMeals[i].proteinG.round()}P / '
                                    '${savedMeals[i].carbsG.round()}C / '
                                    '${savedMeals[i].fatG.round()}F',
                                    style: textTheme.bodySmall,
                                  ),
                                ],
                              ),
                            ),
                            const SizedBox(width: 8),
                            OutlinedButton(
                              key: Key('quick_log_saved_meal_$i'),
                              onPressed: () => ref
                                  .read(nutritionControllerProvider.notifier)
                                  .quickLogSavedMeal(savedMeals[i]),
                              style: OutlinedButton.styleFrom(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 12,
                                  vertical: 8,
                                ),
                              ),
                              child: const Text('+ Log'),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ],
            );
          },
        ),

        // 04 or 05 // TODAY'S FUEL LOG (continuous numbering)
        const SizedBox(height: 22),
        todayLogsAsync.when(
          loading: () => const SizedBox.shrink(),
          error: (_, _) => const SizedBox.shrink(),
          data: (logs) {
            final hasSavedMeals =
                savedMealsAsync.asData?.value.isNotEmpty ?? false;
            return Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                TechnicalCalloutLine(
                  index: hasSavedMeals ? '05' : '04',
                  label: "Today's Fuel Log",
                  trailing: '${logs.length} Entries',
                ),
                const SizedBox(height: 12),
                if (logs.isEmpty)
                  EditorialEmptyState(
                    key: const Key('fuel_empty_state'),
                    icon: Icons.restaurant_rounded,
                    tag: 'Zero Entries Today',
                    title: 'FUEL YOUR TRAINING DAY',
                    subtitle:
                        'Scan a nutrition barcode, snap a meal photo, or search '
                        'verified foods to hit your adaptive carb targets.',
                    ctaLabel: 'Scan First Barcode',
                    ctaKey: const Key('fuel_empty_cta'),
                    onCtaPressed: _handleScanBarcode,
                  )
                else
                  EditorialCard(
                    padding: const EdgeInsets.all(14),
                    child: Column(
                      children: [
                        for (var i = 0; i < logs.length; i++) ...[
                          if (i > 0)
                            const Padding(
                              padding: EdgeInsets.symmetric(vertical: 10),
                              child: Divider(),
                            ),
                          Row(
                            children: [
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      logs[i].name,
                                      style: textTheme.titleSmall,
                                    ),
                                    Text(
                                      '${MealType.fromDb(logs[i].mealType).label.toUpperCase()} · '
                                      '${FoodSource.fromDb(logs[i].source).label.toUpperCase()} · '
                                      '${logs[i].proteinG.round()}P / ${logs[i].carbsG.round()}C / ${logs[i].fatG.round()}F',
                                      style: textTheme.labelSmall,
                                    ),
                                  ],
                                ),
                              ),
                              const SizedBox(width: 8),
                              Text(
                                '${logs[i].calories.round()} kcal',
                                style: textTheme.labelLarge?.copyWith(
                                  color: colors.accent,
                                ),
                              ),
                              IconButton(
                                visualDensity: VisualDensity.compact,
                                onPressed: () => ref
                                    .read(nutritionControllerProvider.notifier)
                                    .deleteMealLog(logs[i].id),
                                icon: Icon(
                                  Icons.delete_outline_rounded,
                                  size: 18,
                                  color: colors.textSecondary,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
                  ),
              ],
            );
          },
        ),
      ],
    );
  }
}

class _MacroProgressBar extends StatelessWidget {
  const _MacroProgressBar({
    required this.label,
    required this.consumed,
    required this.target,
    this.valueKey,
    this.accent = false,
  });

  final String label;
  final double consumed;
  final int target;
  final Key? valueKey;
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final progress = target <= 0 ? 0.0 : (consumed / target).clamp(0.0, 1.0);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Text(label, style: textTheme.labelSmall),
            const Spacer(),
            Text(
              '${consumed.round()}g / ${target}g',
              key: valueKey,
              style: textTheme.labelMedium?.copyWith(
                color: accent ? colors.accent : colors.textPrimary,
              ),
            ),
          ],
        ),
        const SizedBox(height: 6),
        ClipRRect(
          borderRadius: BorderRadius.circular(999),
          child: LinearProgressIndicator(
            value: progress,
            minHeight: 5,
            backgroundColor: colors.muted,
            valueColor: AlwaysStoppedAnimation<Color>(
              accent ? colors.accent : colors.textPrimary,
            ),
          ),
        ),
      ],
    );
  }
}
