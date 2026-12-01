import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../domain/athlete_models.dart';

/// 3-way Kinetic Editorial Reality Scaler toggle (Rookie / Amateur / Pro)
/// that scales athlete program volume and recovery rest intervals in real time.
class RealityScalerToggle extends StatelessWidget {
  const RealityScalerToggle({
    required this.selectedTier,
    required this.onChanged,
    super.key,
  });

  final RealityTier selectedTier;
  final ValueChanged<RealityTier> onChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Container(
      padding: const EdgeInsets.all(14),
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: colors.hairline),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text('REALITY SCALER', style: textTheme.labelSmall),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  selectedTier.description.toUpperCase(),
                  key: const Key('reality_scaler_caption'),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  textAlign: TextAlign.right,
                  style: textTheme.labelSmall?.copyWith(color: colors.accent),
                ),
              ),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: [
              for (var i = 0; i < RealityTier.values.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: _TierPill(
                    key: Key('reality_tier_${RealityTier.values[i].keyName}'),
                    tier: RealityTier.values[i],
                    selected: selectedTier == RealityTier.values[i],
                    onTap: () => onChanged(RealityTier.values[i]),
                  ),
                ),
              ],
            ],
          ),
        ],
      ),
    );
  }
}

class _TierPill extends StatelessWidget {
  const _TierPill({
    required this.tier,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final RealityTier tier;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 140),
        padding: const EdgeInsets.symmetric(vertical: 10),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: selected ? colors.accent : colors.muted,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(color: selected ? colors.accent : colors.hairline),
        ),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 4),
          child: FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              '${tier.label.toUpperCase()} ${(tier.defaultVolumeMultiplier * 100).round()}%',
              maxLines: 1,
              style: textTheme.labelSmall?.copyWith(
                color: selected ? colors.onAccent : colors.textPrimary,
                letterSpacing: 0.4,
              ),
            ),
          ),
        ),
      ),
    );
  }
}
