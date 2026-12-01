import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/editorial_primitives.dart';
import '../../application/workout_timers_controller.dart';

/// MMA / HIIT Round Timer supporting 3-minute or 5-minute rounds with
/// corner-rest transitions and audible/haptic bell & 10-second clapper cues.
class RoundTimerPanel extends ConsumerWidget {
  const RoundTimerPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final timerState = ref.watch(workoutTimersProvider);
    final controller = ref.read(workoutTimersProvider.notifier);

    final phaseLabel = switch (timerState.roundPhase) {
      RoundTimerPhase.idle =>
        'READY · ${timerState.roundDurationMinutes}M ROUNDS',
      RoundTimerPhase.fight =>
        timerState.isTenSecondWarning
            ? '10S CLAPPER · RD ${timerState.currentRound}/${timerState.totalRounds}'
            : 'FIGHT · RD ${timerState.currentRound}/${timerState.totalRounds}',
      RoundTimerPhase.cornerRest =>
        'CORNER REST · NEXT RD ${timerState.currentRound + 1}',
      RoundTimerPhase.finished => 'FIGHT COMPLETE',
    };

    final accentColor = switch (timerState.roundPhase) {
      RoundTimerPhase.fight when timerState.isTenSecondWarning =>
        colors.warning,
      RoundTimerPhase.fight => colors.accent,
      RoundTimerPhase.cornerRest => colors.textSecondary,
      _ => colors.textPrimary,
    };

    return EditorialCard(
      key: const Key('mma_round_timer_panel'),
      padding: const EdgeInsets.all(16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Wrap(
                  spacing: 6,
                  runSpacing: 6,
                  crossAxisAlignment: WrapCrossAlignment.center,
                  children: [
                    SignalTag(
                      label: phaseLabel,
                      muted: timerState.roundPhase != RoundTimerPhase.fight,
                    ),
                    if (timerState.activeDrillName != null)
                      SignalTag(
                        key: const Key('round_timer_active_drill'),
                        label: timerState.activeDrillName!,
                        muted: true,
                      ),
                  ],
                ),
              ),
              IconButton(
                key: const Key('round_timer_audio_toggle'),
                tooltip: timerState.audioEnabled
                    ? 'Mute audio cues'
                    : 'Enable audio cues',
                visualDensity: VisualDensity.compact,
                onPressed: controller.toggleAudio,
                icon: Icon(
                  timerState.audioEnabled
                      ? Icons.volume_up_rounded
                      : Icons.volume_off_rounded,
                  size: 18,
                  color: timerState.audioEnabled
                      ? colors.accent
                      : colors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.end,
            children: [
              Text(
                WorkoutTimersNotifier.formatClock(
                  timerState.roundRemainingSeconds,
                ),
                key: const Key('round_timer_clock'),
                style: textTheme.displayMedium?.copyWith(color: accentColor),
              ),
              const SizedBox(width: 10),
              Expanded(
                child: timerState.lastCueLabel != null
                    ? Padding(
                        padding: const EdgeInsets.only(bottom: 6),
                        child: Text(
                          timerState.lastCueLabel!,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.labelSmall?.copyWith(
                            color: colors.accent,
                          ),
                        ),
                      )
                    : const SizedBox.shrink(),
              ),
              const SizedBox(width: 8),
              // 3 min / 5 min round toggle
              _MiniSegmentButton(
                key: const Key('round_duration_3m'),
                label: '3 MIN',
                selected: timerState.roundDurationMinutes == 3,
                onTap: () => controller.configureRoundMinutes(3),
              ),
              const SizedBox(width: 6),
              _MiniSegmentButton(
                key: const Key('round_duration_5m'),
                label: '5 MIN',
                selected: timerState.roundDurationMinutes == 5,
                onTap: () => controller.configureRoundMinutes(5),
              ),
            ],
          ),
          const SizedBox(height: 12),
          ClipRRect(
            borderRadius: BorderRadius.circular(999),
            child: LinearProgressIndicator(
              value: timerState.roundProgress,
              minHeight: 3,
              backgroundColor: colors.muted,
              valueColor: AlwaysStoppedAnimation<Color>(accentColor),
            ),
          ),
          const SizedBox(height: 14),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            crossAxisAlignment: WrapCrossAlignment.center,
            alignment: WrapAlignment.spaceBetween,
            children: [
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  _MiniSegmentButton(
                    key: const Key('round_count_3'),
                    label: '3 RDS',
                    selected: timerState.totalRounds == 3,
                    onTap: () => controller.configureTotalRounds(3),
                  ),
                  const SizedBox(width: 6),
                  _MiniSegmentButton(
                    key: const Key('round_count_5'),
                    label: '5 RDS',
                    selected: timerState.totalRounds == 5,
                    onTap: () => controller.configureTotalRounds(5),
                  ),
                ],
              ),
              Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  OutlinedButton(
                    key: const Key('round_timer_reset_button'),
                    onPressed: controller.resetRoundTimer,
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                    child: const Text('Reset'),
                  ),
                  const SizedBox(width: 8),
                  FilledButton(
                    key: const Key('round_timer_start_button'),
                    onPressed: timerState.isRoundRunning
                        ? controller.pauseRoundTimer
                        : controller.startOrResumeRoundTimer,
                    style: FilledButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 16,
                        vertical: 8,
                      ),
                    ),
                    child: Text(timerState.isRoundRunning ? 'Pause' : 'Start'),
                  ),
                ],
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _MiniSegmentButton extends StatelessWidget {
  const _MiniSegmentButton({
    required this.label,
    required this.selected,
    required this.onTap,
    super.key,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return InkWell(
      onTap: onTap,
      borderRadius: BorderRadius.circular(999),
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
        decoration: BoxDecoration(
          color: selected ? colors.accent : colors.muted,
          borderRadius: BorderRadius.circular(999),
          border: Border.all(
            color: selected ? Colors.transparent : colors.hairline,
          ),
        ),
        child: Text(
          label,
          style: textTheme.labelSmall?.copyWith(
            color: selected ? colors.onAccent : colors.textPrimary,
          ),
        ),
      ),
    );
  }
}
