import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/editorial_primitives.dart';
import '../../workouts/domain/workout_models.dart';
import '../application/athlete_providers.dart';
import 'athlete_detail_screen.dart';
import 'widgets/athlete_editorial_card.dart';
import 'widgets/reality_scaler_toggle.dart';

/// Phase 2 Famous Athlete Hub:
/// - Live search by athlete name, sport, discipline, or focus tag
/// - Grayscale-filtered B&W cards with solid Signal Green discipline tags
/// - Global Reality Scaler toggle (Rookie / Amateur / Pro)
/// - Optional athlete fueling splits toggle
class AthletesTab extends ConsumerWidget {
  const AthletesTab({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final hub = ref.watch(athleteHubProvider);
    final controller = ref.read(athleteHubProvider.notifier);
    final athletesAsync = ref.watch(filteredAthletesProvider);

    return LayoutBuilder(
      builder: (context, constraints) {
        final width = constraints.maxWidth;
        final columns = width >= 1040
            ? 3
            : width >= 680
            ? 2
            : 1;
        final horizontalPad = width >= 900 ? 32.0 : 20.0;

        return Center(
          child: ConstrainedBox(
            constraints: const BoxConstraints(maxWidth: 1240),
            child: ListView(
              key: const Key('athletes_scroll_view'),
              padding: EdgeInsets.fromLTRB(
                horizontalPad,
                20,
                horizontalPad,
                36,
              ),
              children: [
                const Align(
                  alignment: Alignment.centerLeft,
                  child: SignalTag(label: 'Athlete Blueprints'),
                ),
                const SizedBox(height: 14),
                Text('FAMOUS\nATHLETES', style: textTheme.displaySmall),
                const SizedBox(height: 8),
                Text(
                  'Train like icons without burning out. Dial the Reality Scaler to '
                  'match your current volume capacity and recovery rest.',
                  style: textTheme.bodyMedium?.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
                const SizedBox(height: 18),

                // Search + Reality Scaler responsive controls
                if (width >= 760)
                  Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(
                        flex: 5,
                        child: TextField(
                          key: const Key('athlete_search_input'),
                          onChanged: controller.setSearchQuery,
                          decoration: InputDecoration(
                            hintText: 'Search athlete, sport, or focus (e.g. Kobe, MMA)...',
                            prefixIcon: Icon(
                              Icons.search_rounded,
                              size: 20,
                              color: colors.textSecondary,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 14),
                      Expanded(
                        flex: 4,
                        child: RealityScalerToggle(
                          selectedTier: hub.realityTier,
                          onChanged: controller.setRealityTier,
                        ),
                      ),
                    ],
                  )
                else ...[
                  TextField(
                    key: const Key('athlete_search_input'),
                    onChanged: controller.setSearchQuery,
                    decoration: InputDecoration(
                      hintText:
                          'Search athlete, sport, or focus (e.g. Kobe, MMA)...',
                      prefixIcon: Icon(
                        Icons.search_rounded,
                        size: 20,
                        color: colors.textSecondary,
                      ),
                    ),
                  ),
                  const SizedBox(height: 14),
                  RealityScalerToggle(
                    selectedTier: hub.realityTier,
                    onChanged: controller.setRealityTier,
                  ),
                ],
                const SizedBox(height: 14),

                // Discipline filters + optional fueling splits toggle
                if (width >= 880)
                  Row(
                    children: [
                      Expanded(child: _buildFilterChips(hub, controller)),
                      const SizedBox(width: 16),
                      SizedBox(
                        width: 320,
                        child: _buildFuelingSwitch(
                          colors,
                          textTheme,
                          hub,
                          controller,
                        ),
                      ),
                    ],
                  )
                else ...[
                  _buildFilterChips(hub, controller),
                  const SizedBox(height: 12),
                  _buildFuelingSwitch(colors, textTheme, hub, controller),
                ],
                const SizedBox(height: 20),

                athletesAsync.when(
                  loading: () => const Padding(
                    padding: EdgeInsets.symmetric(vertical: 32),
                    child: Center(child: CircularProgressIndicator()),
                  ),
                  error: (err, _) => EditorialCard(
                    child: Text('Unable to load athlete profiles: $err'),
                  ),
                  data: (athletes) {
                    if (athletes.isEmpty) {
                      return EditorialCard(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              'No athletes matched',
                              style: textTheme.titleMedium,
                            ),
                            const SizedBox(height: 4),
                            Text(
                              'Try clearing your search query or switching discipline filters.',
                              style: textTheme.bodySmall,
                            ),
                          ],
                        ),
                      );
                    }

                    return Column(
                      children: [
                        TechnicalCalloutLine(
                          index: '01',
                          label: 'Verified Blueprints',
                          trailing: '${athletes.length} Profiles',
                        ),
                        const SizedBox(height: 14),
                        if (columns == 1)
                          for (final athlete in athletes) ...[
                            RepaintBoundary(
                              child: AthleteEditorialCard(
                                athlete: athlete,
                                tier: hub.realityTier,
                                showFuelingSplit: hub.showFuelingSplits,
                                onTap: () => Navigator.of(context).push(
                                  MaterialPageRoute<void>(
                                    builder: (_) =>
                                        AthleteDetailScreen(athlete: athlete),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(height: 16),
                          ]
                        else
                          for (
                            var i = 0;
                            i < athletes.length;
                            i += columns
                          ) ...[
                            IntrinsicHeight(
                              child: Row(
                                crossAxisAlignment: CrossAxisAlignment.stretch,
                                children: [
                                  for (var col = 0; col < columns; col++) ...[
                                    if (col > 0) const SizedBox(width: 16),
                                    Expanded(
                                      child: i + col < athletes.length
                                          ? RepaintBoundary(
                                              child: AthleteEditorialCard(
                                                athlete: athletes[i + col],
                                                tier: hub.realityTier,
                                                showFuelingSplit:
                                                    hub.showFuelingSplits,
                                                onTap: () =>
                                                    Navigator.of(context).push(
                                                      MaterialPageRoute<void>(
                                                        builder: (_) =>
                                                            AthleteDetailScreen(
                                                              athlete:
                                                                  athletes[i +
                                                                      col],
                                                            ),
                                                      ),
                                                    ),
                                              ),
                                            )
                                          : const SizedBox.shrink(),
                                    ),
                                  ],
                                ],
                              ),
                            ),
                            const SizedBox(height: 16),
                          ],
                      ],
                    );
                  },
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildFilterChips(AthleteHubState hub, AthleteHubNotifier controller) {
    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: [
          ChoiceChip(
            key: const Key('athlete_filter_all'),
            label: const Text('All'),
            showCheckmark: false,
            selected: hub.disciplineFilter == null,
            onSelected: (_) => controller.selectDisciplineFilter(null),
          ),
          const SizedBox(width: 8),
          for (final discipline in TrainingDiscipline.values) ...[
            ChoiceChip(
              key: Key('athlete_filter_${discipline.label}'),
              label: Text(discipline.label),
              showCheckmark: false,
              selected: hub.disciplineFilter == discipline,
              onSelected: (_) => controller.selectDisciplineFilter(discipline),
            ),
            const SizedBox(width: 8),
          ],
        ],
      ),
    );
  }

  Widget _buildFuelingSwitch(
    AppColorsExtension colors,
    TextTheme textTheme,
    AthleteHubState hub,
    AthleteHubNotifier controller,
  ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 14, vertical: 8),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: colors.hairline),
      ),
      child: Row(
        children: [
          Icon(Icons.bolt_rounded, size: 17, color: colors.accent),
          const SizedBox(width: 8),
          Expanded(
            child: Text(
              'Show optional athlete fueling splits',
              style: textTheme.labelLarge,
            ),
          ),
          Switch.adaptive(
            key: const Key('hub_fueling_splits_toggle'),
            value: hub.showFuelingSplits,
            activeTrackColor: colors.accent,
            onChanged: controller.setShowFuelingSplits,
          ),
        ],
      ),
    );
  }
}
