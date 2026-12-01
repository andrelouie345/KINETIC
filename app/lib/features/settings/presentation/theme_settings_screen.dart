import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/accent_presets.dart';
import '../../../core/theme/app_theme.dart';
import '../../../core/theme/theme_controller.dart';
import '../../../core/widgets/editorial_primitives.dart';
import '../../sharing/domain/muscle_load_calculator.dart';
import '../../sharing/presentation/widgets/body_silhouette_svg.dart';

/// Phase 5 Theme Settings screen for swapping the 15% secondary accent color
/// (Signal Green, Kinetic Orange, Electric Blue, Crimson) while preserving our
/// 85% Monochrome Obsidian / Concrete base and updating charts & Muscle Heatmap
/// SVG shading reactively via Riverpod.
class ThemeSettingsScreen extends ConsumerWidget {
  const ThemeSettingsScreen({super.key});

  static final MuscleHeatmapResult _previewHeatmap =
      MuscleLoadCalculator.calculate(const [
        MuscleLoadInput(
          primaryMuscles: ['Pectoralis major', 'Quadriceps femoris'],
          secondaryMuscles: ['Triceps brachii', 'Gluteus maximus'],
          completedSets: 4,
        ),
        MuscleLoadInput(
          primaryMuscles: ['Latissimus dorsi'],
          secondaryMuscles: ['Biceps brachii', 'Rectus abdominis'],
          completedSets: 3,
        ),
      ]);

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final themeMode = ref.watch(themeModeProvider);
    final selectedPreset = ref.watch(accentPresetProvider);
    final isDark = themeMode == ThemeMode.dark;

    return Scaffold(
      appBar: AppBar(
        title: const Text('Theme & Accent Studio'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: colors.hairline),
        ),
      ),
      body: ListView(
        key: const Key('theme_settings_scroll_view'),
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
        children: [
          const Wrap(
            spacing: 8,
            runSpacing: 8,
            children: [
              SignalTag(label: '85% Monochrome'),
              SignalTag(label: '15% Dynamic Accent', muted: true),
            ],
          ),
          const SizedBox(height: 14),
          Text('KINETIC\nPALETTE', style: textTheme.displaySmall),
          const SizedBox(height: 8),
          Text(
            'Swap your secondary accent across buttons, telemetry charts, '
            'skill trees, and the Muscle Heatmap SVG ramp without breaking '
            'monochrome clarity.',
            style: textTheme.bodyMedium?.copyWith(color: colors.textSecondary),
          ),
          const SizedBox(height: 22),

          // 01 // BASE CANVAS MODE
          const TechnicalCalloutLine(
            index: '01',
            label: 'Monochrome Base',
            trailing: 'Obsidian / Concrete',
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: _BaseModeCard(
                  key: const Key('theme_mode_dark_card'),
                  title: 'Obsidian Dark',
                  subtitle: '#0A0A0A Canvas',
                  swatchColor: const Color(0xFF0A0A0A),
                  selected: isDark,
                  onTap: () => ref
                      .read(themeModeProvider.notifier)
                      .setThemeMode(ThemeMode.dark),
                ),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: _BaseModeCard(
                  key: const Key('theme_mode_light_card'),
                  title: 'Concrete Light',
                  subtitle: '#F4F5F4 Canvas',
                  swatchColor: const Color(0xFFF4F5F4),
                  selected: !isDark,
                  onTap: () => ref
                      .read(themeModeProvider.notifier)
                      .setThemeMode(ThemeMode.light),
                ),
              ),
            ],
          ),
          const SizedBox(height: 24),

          // 02 // ACCENT PRESETS
          TechnicalCalloutLine(
            index: '02',
            label: 'Secondary Accent',
            trailing: selectedPreset.label,
          ),
          const SizedBox(height: 12),
          GridView.count(
            crossAxisCount: 2,
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            mainAxisSpacing: 10,
            crossAxisSpacing: 10,
            childAspectRatio: 1.55,
            children: [
              for (final preset in AccentPreset.values)
                _AccentPresetCard(
                  preset: preset,
                  selected: selectedPreset == preset,
                  isDark: isDark,
                  onTap: () => ref
                      .read(accentPresetProvider.notifier)
                      .selectPreset(preset),
                ),
            ],
          ),
          const SizedBox(height: 24),

          // 03 // LIVE REACTIVE PREVIEW (CHARTS + MUSCLE HEATMAP SVG RAMP)
          TechnicalCalloutLine(
            index: '03',
            label: 'Live Reactive Preview',
            trailing: isDark ? selectedPreset.darkHex : selectedPreset.lightHex,
          ),
          const SizedBox(height: 12),
          EditorialCard(
            key: const Key('theme_live_preview_card'),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    SignalTag(label: selectedPreset.label),
                    const SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        'HEATMAP & CHART RAMP',
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        textAlign: TextAlign.right,
                        style: textTheme.labelSmall,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 14),
                // Mini telemetry chart bars reflecting active accent
                Row(
                  children: [
                    for (final bar in [0.42, 0.68, 0.55, 0.92, 0.78]) ...[
                      Expanded(
                        child: Padding(
                          padding: const EdgeInsets.symmetric(horizontal: 3),
                          child: Column(
                            children: [
                              Container(
                                height: 34,
                                alignment: Alignment.bottomCenter,
                                decoration: BoxDecoration(
                                  color: colors.muted,
                                  borderRadius: BorderRadius.circular(6),
                                ),
                                child: FractionallySizedBox(
                                  heightFactor: bar,
                                  child: Container(
                                    decoration: BoxDecoration(
                                      color: colors.accent,
                                      borderRadius: BorderRadius.circular(6),
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
                const SizedBox(height: 16),
                Container(
                  padding: const EdgeInsets.all(12),
                  decoration: BoxDecoration(
                    color: const Color(0xFF0A0A0A),
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(color: const Color(0xFF2A2C2A)),
                  ),
                  child: BodySilhouetteSvg(heatmap: _previewHeatmap),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _BaseModeCard extends StatelessWidget {
  const _BaseModeCard({
    required this.title,
    required this.subtitle,
    required this.swatchColor,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final String title;
  final String subtitle;
  final Color swatchColor;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return InkWell(
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? colors.accent : colors.hairline,
            width: selected ? 1.5 : 1,
          ),
        ),
        child: Row(
          children: [
            Container(
              width: 22,
              height: 22,
              decoration: BoxDecoration(
                color: swatchColor,
                shape: BoxShape.circle,
                border: Border.all(color: colors.hairline),
              ),
            ),
            const SizedBox(width: 10),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.titleSmall,
                  ),
                  Text(
                    subtitle,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall,
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

class _AccentPresetCard extends StatelessWidget {
  const _AccentPresetCard({
    required this.preset,
    required this.selected,
    required this.isDark,
    required this.onTap,
  });

  final AccentPreset preset;
  final bool selected;
  final bool isDark;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final swatch = isDark ? preset.darkColor : preset.lightColor;
    final hexLabel = isDark ? preset.darkHex : preset.lightHex;

    return InkWell(
      key: Key('accent_preset_${preset.keyName}'),
      borderRadius: BorderRadius.circular(16),
      onTap: onTap,
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.all(14),
        decoration: BoxDecoration(
          color: colors.surface,
          borderRadius: BorderRadius.circular(16),
          border: Border.all(
            color: selected ? swatch : colors.hairline,
            width: selected ? 1.8 : 1.0,
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Container(
                  width: 18,
                  height: 18,
                  decoration: BoxDecoration(
                    color: swatch,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 8),
                Expanded(
                  child: Text(
                    hexLabel,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.labelSmall,
                  ),
                ),
                if (selected)
                  Icon(Icons.check_circle_rounded, size: 16, color: swatch),
              ],
            ),
            Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  preset.label,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.titleSmall,
                ),
                Text(
                  preset.tagline,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: textTheme.bodySmall?.copyWith(fontSize: 11),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
