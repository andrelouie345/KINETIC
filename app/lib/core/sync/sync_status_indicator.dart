import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../theme/app_theme.dart';
import 'offline_sync_service.dart';

/// Subtle, non-intrusive AppBar sync indicator reflecting the live Drift <->
/// Supabase offline queue state (`LOCAL`, queued count, `SYNCING`, `RETRY`, `SYNCED`).
class SyncStatusIndicator extends ConsumerWidget {
  const SyncStatusIndicator({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final syncState = ref.watch(syncQueueProvider);

    final (
      IconData icon,
      Color tint,
      String label,
      String tooltip,
    ) = switch (syncState.status) {
      SyncIndicatorStatus.syncing => (
        Icons.sync_rounded,
        colors.accent,
        'SYNC',
        'Backing up your workouts and meals...',
      ),
      SyncIndicatorStatus.synced => (
        Icons.cloud_done_outlined,
        colors.accent,
        'SYNCED',
        'All workouts, meals, and metrics backed up',
      ),
      SyncIndicatorStatus.retrying => (
        Icons.sync_problem_rounded,
        colors.warning,
        'RETRY',
        'Connection paused — automatic retry scheduled',
      ),
      SyncIndicatorStatus.pending => (
        Icons.cloud_upload_outlined,
        colors.accent,
        '${syncState.pendingCount}',
        '${syncState.pendingCount} item(s) waiting for backup — tap to sync',
      ),
      SyncIndicatorStatus.offline => (
        Icons.cloud_off_rounded,
        colors.textSecondary,
        'GUEST',
        'Guest mode — sign in anytime to back up across devices',
      ),
    };

    return Tooltip(
      message: tooltip,
      child: InkWell(
        key: const Key('app_bar_sync_indicator'),
        borderRadius: BorderRadius.circular(999),
        onTap: () async {
          final report = await ref
              .read(syncQueueProvider.notifier)
              .syncNow(scheduleRetryOnFailure: false);
          if (!context.mounted) return;
          ScaffoldMessenger.of(context)
            ..hideCurrentSnackBar()
            ..showSnackBar(
              SnackBar(
                content: Text(report.message),
                duration: const Duration(seconds: 2),
              ),
            );
        },
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 7, vertical: 5),
          decoration: BoxDecoration(
            color: colors.surface,
            borderRadius: BorderRadius.circular(999),
            border: Border.all(
              color: syncState.status == SyncIndicatorStatus.retrying
                  ? colors.warning
                  : colors.hairline,
            ),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (syncState.status == SyncIndicatorStatus.syncing)
                SizedBox(
                  width: 12,
                  height: 12,
                  child: CircularProgressIndicator(
                    strokeWidth: 1.8,
                    valueColor: AlwaysStoppedAnimation<Color>(colors.accent),
                  ),
                )
              else
                Icon(icon, size: 13, color: tint),
              const SizedBox(width: 4),
              Text(
                label,
                key: const Key('app_bar_sync_label'),
                style: textTheme.labelSmall?.copyWith(
                  fontSize: 10,
                  color: syncState.status == SyncIndicatorStatus.offline
                      ? colors.textSecondary
                      : colors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
