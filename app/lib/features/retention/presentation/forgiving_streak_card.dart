import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/editorial_primitives.dart';
import '../application/forgiving_streak_provider.dart';
import '../domain/forgiving_streaks.dart';

/// Weekly "Forgiving Streaks" consistency card with 1-tap "Missed Today"
/// rescheduling that protects streaks and shifts daily fuel targets cleanly.
class ForgivingStreakCard extends ConsumerWidget {
  const ForgivingStreakCard({super.key});

  Future<void> _handleMissedToday(BuildContext context, WidgetRef ref) async {
    final shiftedDay = await ref
        .read(forgivingStreakProvider.notifier)
        .markMissedToday();
    if (!context.mounted) return;
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          'Streak protected · Workout shifted to $shiftedDay & Fuel set to Rest Day.',
        ),
        duration: const Duration(seconds: 2),
      ),
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final streakAsync = ref.watch(forgivingStreakProvider);

    return streakAsync.when(
      loading: () => const EditorialCard(
        padding: EdgeInsets.all(16),
        child: LinearProgressIndicator(),
      ),
      error: (_, _) => const SizedBox.shrink(),
      data: (snapshot) => EditorialCard(
        key: const Key('forgiving_streak_card'),
        padding: const EdgeInsets.all(16),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text('FORGIVING STREAK', style: textTheme.labelSmall),
                      const SizedBox(height: 3),
                      Text(
                        '${snapshot.completedThisWeek} / ${snapshot.weeklyTarget} THIS WEEK · '
                        '${snapshot.weeklyStreakCount} WK STREAK',
                        key: const Key('forgiving_streak_summary'),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: textTheme.titleMedium,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                SignalTag(
                  label: snapshot.goalMetThisWeek
                      ? 'Week Locked'
                      : (snapshot.todayForgiven ? 'Flex Shifted' : 'Protected'),
                  muted: !snapshot.goalMetThisWeek && !snapshot.todayForgiven,
                ),
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                for (var i = 0; i < snapshot.days.length; i++) ...[
                  if (i > 0) const SizedBox(width: 6),
                  Expanded(child: _DayPill(slot: snapshot.days[i])),
                ],
              ],
            ),
            const SizedBox(height: 14),
            Row(
              children: [
                Expanded(
                  child: Text(
                    snapshot.todayForgiven
                        ? 'Today marked as recovery flex'
                              '${snapshot.rescheduledToLabel != null ? ' · shifted to ${snapshot.rescheduledToLabel}' : ''}.'
                        : snapshot.goalMetThisWeek
                        ? 'Weekly consistency goal hit — extra sessions are pure bonus.'
                        : 'Busy day? Reschedule in 1 tap without resetting your streak.',
                    key: const Key('forgiving_streak_caption'),
                    style: textTheme.bodySmall,
                  ),
                ),
                if (snapshot.canTriggerMissedToday) ...[
                  const SizedBox(width: 10),
                  OutlinedButton(
                    key: const Key('missed_today_button'),
                    onPressed: () => _handleMissedToday(context, ref),
                    style: OutlinedButton.styleFrom(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 8,
                      ),
                    ),
                    child: Text(
                      'Missed Today',
                      style: textTheme.labelSmall?.copyWith(
                        color: colors.textPrimary,
                      ),
                    ),
                  ),
                ],
              ],
            ),
          ],
        ),
      ),
    );
  }
}

class _DayPill extends StatelessWidget {
  const _DayPill({required this.slot});

  final WeekDaySlot slot;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    final Color bg;
    final Color border;
    final Color fg;
    final IconData? badge;

    switch (slot.status) {
      case DayConsistencyStatus.completed:
        bg = colors.accent;
        border = colors.accent;
        fg = colors.onAccent;
        badge = Icons.check_rounded;
      case DayConsistencyStatus.rescheduled:
        bg = colors.canvas;
        border = colors.accent;
        fg = colors.accent;
        badge = Icons.schedule_rounded;
      case DayConsistencyStatus.forgivenFlex:
        bg = colors.muted;
        border = colors.hairline;
        fg = colors.textSecondary;
        badge = Icons.horizontal_rule_rounded;
      case DayConsistencyStatus.scheduled:
        bg = colors.canvas;
        border = slot.isToday ? colors.textPrimary : colors.hairline;
        fg = colors.textPrimary;
        badge = null;
      case DayConsistencyStatus.open:
        bg = colors.canvas;
        border = slot.isToday ? colors.textPrimary : colors.hairline;
        fg = colors.textSecondary;
        badge = null;
    }

    return Container(
      padding: const EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: bg,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: border, width: slot.isToday ? 1.5 : 1),
      ),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Text(
            slot.shortLabel,
            style: textTheme.labelSmall?.copyWith(color: fg),
          ),
          const SizedBox(height: 3),
          if (badge != null)
            Icon(badge, size: 12, color: fg)
          else
            Container(
              width: 4,
              height: 4,
              decoration: BoxDecoration(
                color: slot.status == DayConsistencyStatus.scheduled
                    ? colors.textSecondary
                    : Colors.transparent,
                shape: BoxShape.circle,
              ),
            ),
        ],
      ),
    );
  }
}
