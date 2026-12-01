import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/editorial_primitives.dart';
import '../../domain/workout_models.dart';

/// 5-second Pre-Workout Readiness Check (sleep & soreness) that surfaces a
/// lower-volume Recovery Mode option whenever fatigue is detected.
class ReadinessCheckCard extends StatelessWidget {
  const ReadinessCheckCard({
    required this.readiness,
    required this.onSleepChanged,
    required this.onSorenessChanged,
    required this.onRecoveryModeChanged,
    super.key,
  });

  final ReadinessCheck readiness;
  final ValueChanged<int> onSleepChanged;
  final ValueChanged<int> onSorenessChanged;
  final ValueChanged<bool> onRecoveryModeChanged;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return EditorialCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      '5-SEC READINESS CHECK',
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: textTheme.labelMedium,
                    ),
                    const SizedBox(height: 4),
                    Row(
                      crossAxisAlignment: CrossAxisAlignment.baseline,
                      textBaseline: TextBaseline.alphabetic,
                      children: [
                        Text(
                          '${readiness.readinessScore}',
                          key: const Key('readiness_score_value'),
                          style: textTheme.displaySmall?.copyWith(
                            color: readiness.isFatigued
                                ? colors.warning
                                : colors.accent,
                          ),
                        ),
                        const SizedBox(width: 4),
                        Text('/ 100', style: textTheme.labelMedium),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(width: 8),
              SignalTag(
                label: readiness.statusLabel,
                muted: readiness.isFatigued,
              ),
            ],
          ),
          const SizedBox(height: 16),
          _RatingRow(
            label: 'SLEEP QUALITY',
            lowHint: '<5h Poor',
            highHint: '8h+ Peak',
            value: readiness.sleepQuality,
            keyPrefix: 'sleep_level',
            onChanged: onSleepChanged,
          ),
          const SizedBox(height: 14),
          _RatingRow(
            label: 'MUSCLE SORENESS',
            lowHint: 'Fresh',
            highHint: 'Wrecked',
            value: readiness.muscleSoreness,
            keyPrefix: 'soreness_level',
            invertHighlight: true,
            onChanged: onSorenessChanged,
          ),
          if (readiness.isFatigued) ...[
            const SizedBox(height: 16),
            Container(
              key: const Key('recovery_mode_banner'),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: colors.canvas,
                borderRadius: BorderRadius.circular(14),
                border: Border.all(
                  color: readiness.recoveryModeAccepted
                      ? colors.accent
                      : colors.warning,
                ),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Row(
                          children: [
                            Icon(
                              Icons.health_and_safety_outlined,
                              size: 16,
                              color: readiness.recoveryModeAccepted
                                  ? colors.accent
                                  : colors.warning,
                            ),
                            const SizedBox(width: 6),
                            Expanded(
                              child: Text(
                                'RECOVERY MODE AVAILABLE',
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.labelSmall?.copyWith(
                                  color: readiness.recoveryModeAccepted
                                      ? colors.accent
                                      : colors.warning,
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 6),
                        Text(
                          'Fatigue detected. Trim working sets by ~35%, extend '
                          'rest +25s, and hold load near 70–75% RPE 6.5.',
                          style: textTheme.bodySmall,
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 12),
                  Switch.adaptive(
                    key: const Key('recovery_mode_toggle'),
                    value: readiness.recoveryModeAccepted,
                    activeTrackColor: colors.accent,
                    onChanged: onRecoveryModeChanged,
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }
}

class _RatingRow extends StatelessWidget {
  const _RatingRow({
    required this.label,
    required this.lowHint,
    required this.highHint,
    required this.value,
    required this.keyPrefix,
    required this.onChanged,
    this.invertHighlight = false,
  });

  final String label;
  final String lowHint;
  final String highHint;
  final int value;
  final String keyPrefix;
  final ValueChanged<int> onChanged;
  final bool invertHighlight;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            Flexible(
              child: Text(
                label,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: textTheme.labelSmall,
              ),
            ),
            const SizedBox(width: 8),
            Flexible(
              child: Text(
                '$lowHint · $highHint',
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                textAlign: TextAlign.right,
                style: textTheme.bodySmall,
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        Row(
          children: [
            for (var level = 1; level <= 5; level++) ...[
              if (level > 1) const SizedBox(width: 8),
              Expanded(
                child: InkWell(
                  key: Key('${keyPrefix}_$level'),
                  borderRadius: BorderRadius.circular(10),
                  onTap: () => onChanged(level),
                  child: AnimatedContainer(
                    duration: const Duration(milliseconds: 140),
                    padding: const EdgeInsets.symmetric(vertical: 10),
                    alignment: Alignment.center,
                    decoration: BoxDecoration(
                      color: value == level
                          ? (invertHighlight && level >= 4
                                ? colors.warning
                                : colors.accent)
                          : colors.muted,
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: value == level
                            ? Colors.transparent
                            : colors.hairline,
                      ),
                    ),
                    child: Text(
                      '$level',
                      style: textTheme.labelLarge?.copyWith(
                        color: value == level
                            ? colors.onAccent
                            : colors.textPrimary,
                      ),
                    ),
                  ),
                ),
              ),
            ],
          ],
        ),
      ],
    );
  }
}
