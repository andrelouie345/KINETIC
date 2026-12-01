import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../features/auth/auth_repository.dart';
import '../database/app_database.dart';
import '../database/database_provider.dart';

/// High-level sync status surfaced in the subtle AppBar indicator and Settings.
enum SyncIndicatorStatus { offline, synced, pending, syncing, retrying }

/// Last-Write-Wins (LWW) conflict decision between a local Drift record and
/// its remote Supabase row.
enum LwwResolution { localWins, remoteWins }

/// Configurable exponential backoff retry policy for flaky gym connectivity.
@immutable
class ExponentialRetryPolicy {
  const ExponentialRetryPolicy({
    this.maxAttempts = 3,
    this.baseDelay = const Duration(milliseconds: 500),
    this.maxDelay = const Duration(seconds: 30),
  });

  final int maxAttempts;
  final Duration baseDelay;
  final Duration maxDelay;

  /// Computes `baseDelay * 2^(attempt - 1)` clamped to [maxDelay].
  Duration delayForAttempt(int attempt) {
    if (attempt <= 0) return Duration.zero;
    final multiplier = math.pow(2, attempt - 1).toInt();
    final ms = math.min(
      baseDelay.inMilliseconds * multiplier,
      maxDelay.inMilliseconds,
    );
    return Duration(milliseconds: ms);
  }
}

/// Abstract remote persistence gateway enabling deterministic unit/widget tests
/// of exponential retry, LWW conflict resolution, and Guest migration.
abstract class SyncRemoteGateway {
  String? get authenticatedUserId;

  /// Fetches remote `updated_at` timestamp for Last-Write-Wins resolution.
  /// Returns `null` if the record does not yet exist remotely.
  Future<DateTime?> fetchRemoteUpdatedAt({
    required String table,
    required String id,
  });

  /// Idempotently upserts [payload] into [table].
  Future<void> upsertRecord({
    required String table,
    required Map<String, dynamic> payload,
    String? onConflict,
  });
}

/// Production [SyncRemoteGateway] backed by `supabase_flutter`.
class SupabaseSyncGateway implements SyncRemoteGateway {
  const SupabaseSyncGateway(this._client);

  final SupabaseClient? _client;

  @override
  String? get authenticatedUserId => _client?.auth.currentUser?.id;

  @override
  Future<DateTime?> fetchRemoteUpdatedAt({
    required String table,
    required String id,
  }) async {
    final client = _client;
    if (client == null) return null;
    try {
      final row = await client
          .from(table)
          .select('updated_at')
          .eq('id', id)
          .maybeSingle();
      if (row == null) return null;
      final raw = row['updated_at'];
      if (raw is String && raw.isNotEmpty) {
        return DateTime.tryParse(raw)?.toUtc();
      }
    } catch (_) {
      // If `updated_at` is unavailable or table is empty, fall through to upsert.
    }
    return null;
  }

  @override
  Future<void> upsertRecord({
    required String table,
    required Map<String, dynamic> payload,
    String? onConflict,
  }) async {
    final client = _client;
    if (client == null) {
      throw StateError('Supabase client is not configured.');
    }
    await client.from(table).upsert(payload, onConflict: onConflict);
  }
}

@immutable
class OfflineSyncReport {
  const OfflineSyncReport({
    required this.syncedCount,
    required this.failedCount,
    required this.skippedOffline,
    required this.message,
    this.migratedGuestCount = 0,
    this.remoteWinsCount = 0,
    this.retryAttemptsUsed = 0,
  });

  final int syncedCount;
  final int failedCount;
  final bool skippedOffline;
  final String message;
  final int migratedGuestCount;
  final int remoteWinsCount;
  final int retryAttemptsUsed;
}

/// Resilient, dependency-ordered offline sync engine with:
/// - **Exponential backoff retry** for transient gym/network drops
/// - **Last-Write-Wins (LWW)** conflict resolution using UTC `updated_at`
/// - **Seamless Guest-to-Authenticated migration** claiming `'local-athlete'` rows
///
/// Order:
///   0. Migrate `'local-athlete'` guest records to the authenticated user ID
///   1. `profiles` (user preferences, biometrics, units, accent)
///   2. `workouts` -> `workout_sets` (ensures parent workout FK exists first)
///   3. `saved_meals` -> `meal_logs` (ensures optional `saved_meal_id` FK exists)
///   4. `user_skill_progress` (Calisthenics & MMA tree milestones)
class OfflineSyncService {
  OfflineSyncService({
    required this.db,
    SupabaseClient? client,
    SyncRemoteGateway? gateway,
    this.retryPolicy = const ExponentialRetryPolicy(),
    Future<void> Function(Duration)? delayFn,
  }) : _gateway = gateway ?? SupabaseSyncGateway(client),
       _delayFn = delayFn ?? Future<void>.delayed;

  final AppDatabase db;
  final SyncRemoteGateway _gateway;
  final ExponentialRetryPolicy retryPolicy;
  final Future<void> Function(Duration) _delayFn;

  /// Pure Last-Write-Wins decision: remote wins strictly when remote's UTC
  /// `updated_at` timestamp is newer than local's UTC `updated_at`.
  static LwwResolution resolveConflict({
    required DateTime localUpdatedAt,
    required DateTime? remoteUpdatedAt,
  }) {
    if (remoteUpdatedAt == null) return LwwResolution.localWins;
    return remoteUpdatedAt.toUtc().isAfter(localUpdatedAt.toUtc())
        ? LwwResolution.remoteWins
        : LwwResolution.localWins;
  }

  /// Claims any local guest data created under `local-athlete` and immediately
  /// pushes it to the newly authenticated Supabase account.
  Future<OfflineSyncReport> migrateGuestAndSync() async {
    final userId = _gateway.authenticatedUserId;
    if (userId == null || userId.isEmpty) {
      return syncPendingRecords();
    }
    final migrated = await db.reassignGuestRecordsToUser(userId);
    final report = await syncPendingRecords();
    return OfflineSyncReport(
      syncedCount: report.syncedCount,
      failedCount: report.failedCount,
      skippedOffline: report.skippedOffline,
      migratedGuestCount: migrated,
      remoteWinsCount: report.remoteWinsCount,
      retryAttemptsUsed: report.retryAttemptsUsed,
      message: migrated > 0
          ? 'Migrated $migrated guest record${migrated == 1 ? '' : 's'} · ${report.message}'
          : report.message,
    );
  }

  Future<OfflineSyncReport> syncPendingRecords() async {
    final userId = _gateway.authenticatedUserId;
    if (userId == null || userId.isEmpty) {
      final pending = await db.countPendingSyncRecords();
      return OfflineSyncReport(
        syncedCount: 0,
        failedCount: 0,
        skippedOffline: true,
        message: pending == 0
            ? 'All local records up to date (offline mode).'
            : '$pending record${pending == 1 ? '' : 's'} safely queued offline in Drift until sign-in.',
      );
    }

    // Automatically claim any guest records before flushing the queue.
    final migratedGuestCount = await db.reassignGuestRecordsToUser(userId);

    var synced = 0;
    var failed = 0;
    var remoteWins = 0;
    var totalRetries = 0;
    final syncedWorkoutIds = <String>{};
    final syncedSavedMealIds = <String>{};

    Future<bool> pushWithLwwAndRetry({
      required String table,
      required String recordId,
      required DateTime localUpdatedAt,
      required Map<String, dynamic> payload,
      required Future<void> Function() markSynced,
      String? onConflict,
    }) async {
      for (var attempt = 1; attempt <= retryPolicy.maxAttempts; attempt++) {
        try {
          final remoteUpdatedAt = await _gateway.fetchRemoteUpdatedAt(
            table: table,
            id: recordId,
          );
          final resolution = resolveConflict(
            localUpdatedAt: localUpdatedAt,
            remoteUpdatedAt: remoteUpdatedAt,
          );
          if (resolution == LwwResolution.remoteWins) {
            await markSynced();
            remoteWins++;
            synced++;
            return true;
          }

          await _gateway.upsertRecord(
            table: table,
            payload: payload,
            onConflict: onConflict,
          );
          await markSynced();
          synced++;
          return true;
        } catch (e) {
          debugPrint('OfflineSyncService error on $table/$recordId: $e');
          if (attempt < retryPolicy.maxAttempts) {
            totalRetries++;
            await _delayFn(retryPolicy.delayForAttempt(attempt));
          }
        }
      }
      failed++;
      return false;
    }

    // 1. Sync pending profile updates
    final pendingProfiles = await db.getPendingSyncProfiles();
    for (final p in pendingProfiles) {
      await pushWithLwwAndRetry(
        table: 'profiles',
        recordId: userId,
        localUpdatedAt: p.updatedAt,
        payload: <String, dynamic>{
          'id': userId,
          'display_name': p.displayName,
          'avatar_url': p.avatarUrl,
          'unit_system': p.unitSystem,
          'height_cm': p.heightCm,
          'weight_kg': p.weightKg,
          'primary_goal': p.primaryGoal,
          'available_equipment': _tryDecodeStringList(p.availableEquipmentJson),
          'injury_flags': _tryDecodeStringList(p.injuryFlagsJson),
          'default_rest_seconds': p.defaultRestSeconds,
          'audio_cues_enabled': p.audioCuesEnabled,
          'haptic_cues_enabled': p.hapticCuesEnabled,
          'onboarding_completed': p.onboardingCompleted,
          'theme_preference': p.themePreference,
          'accent_preset_key': p.accentPresetKey,
          'accent_color_hex': p.accentColorHex,
          'updated_at': p.updatedAt.toUtc().toIso8601String(),
        },
        markSynced: () => db.markProfileSynced(p.id),
      );
    }

    // 2. Sync pending workouts
    final pendingWorkouts = await db.getPendingSyncWorkouts();
    for (final w in pendingWorkouts) {
      final ok = await pushWithLwwAndRetry(
        table: 'workouts',
        recordId: w.id,
        localUpdatedAt: w.updatedAt,
        payload: <String, dynamic>{
          'id': w.id,
          'user_id': userId,
          'program_id': w.programId,
          'title': w.title,
          'discipline': w.discipline,
          'notes': w.notes,
          'difficulty_tier': w.difficultyTier,
          'readiness_sleep': w.readinessSleep,
          'readiness_soreness': w.readinessSoreness,
          'recovery_mode': w.recoveryMode,
          'started_at': w.startedAt.toUtc().toIso8601String(),
          'completed_at': w.completedAt?.toUtc().toIso8601String(),
          'duration_seconds': w.durationSeconds,
          'total_volume_kg': w.totalVolumeKg,
          'updated_at': w.updatedAt.toUtc().toIso8601String(),
        },
        markSynced: () => db.markWorkoutSynced(w.id),
      );
      if (ok) syncedWorkoutIds.add(w.id);
    }

    // 3. Sync pending workout sets & PRs (skipping sets whose parent workout failed)
    final failedWorkoutIds = pendingWorkouts
        .map((w) => w.id)
        .where((id) => !syncedWorkoutIds.contains(id))
        .toSet();
    final pendingSets = await db.getPendingSyncWorkoutSets();
    for (final s in pendingSets) {
      if (failedWorkoutIds.contains(s.workoutId)) {
        failed++;
        continue;
      }
      await pushWithLwwAndRetry(
        table: 'workout_sets',
        recordId: s.id,
        localUpdatedAt: s.updatedAt,
        payload: <String, dynamic>{
          'id': s.id,
          'workout_id': s.workoutId,
          'user_id': userId,
          'exercise_id': s.exerciseId,
          'set_number': s.setNumber,
          'set_type': s.setType,
          'reps': s.reps,
          'weight_kg': s.weightKg,
          'rpe': s.rpe,
          'rest_seconds': s.restSeconds,
          'is_pr': s.isPr,
          'pr_type': s.prType,
          'completed_at': s.completedAt.toUtc().toIso8601String(),
          'updated_at': s.updatedAt.toUtc().toIso8601String(),
        },
        markSynced: () => db.markWorkoutSetSynced(s.id),
      );
    }

    // 4. Sync pending saved meals
    final pendingSavedMeals = await db.getPendingSyncSavedMeals();
    for (final m in pendingSavedMeals) {
      final ok = await pushWithLwwAndRetry(
        table: 'saved_meals',
        recordId: m.id,
        localUpdatedAt: m.updatedAt,
        payload: <String, dynamic>{
          'id': m.id,
          'user_id': userId,
          'name': m.name,
          'description': m.description,
          'barcode': m.barcode,
          'source': m.source,
          'external_food_id': m.externalFoodId,
          'serving_size_g': m.servingSizeG,
          'serving_label': m.servingLabel,
          'calories': m.calories,
          'protein_g': m.proteinG,
          'carbs_g': m.carbsG,
          'fat_g': m.fatG,
          'fiber_g': m.fiberG,
          'ingredients': _tryDecodeJson(m.ingredientsJson),
          'image_url': m.imageUrl,
          'is_favorite': m.isFavorite,
          'updated_at': m.updatedAt.toUtc().toIso8601String(),
        },
        markSynced: () => db.markSavedMealSynced(m.id),
      );
      if (ok) syncedSavedMealIds.add(m.id);
    }

    // 5. Sync pending meal logs
    final failedSavedIds = pendingSavedMeals
        .map((m) => m.id)
        .where((id) => !syncedSavedMealIds.contains(id))
        .toSet();
    final pendingMealLogs = await db.getPendingSyncMealLogs();
    for (final l in pendingMealLogs) {
      if (l.savedMealId != null && failedSavedIds.contains(l.savedMealId)) {
        failed++;
        continue;
      }
      await pushWithLwwAndRetry(
        table: 'meal_logs',
        recordId: l.id,
        localUpdatedAt: l.updatedAt,
        payload: <String, dynamic>{
          'id': l.id,
          'user_id': userId,
          'saved_meal_id': l.savedMealId,
          'meal_type': l.mealType,
          'name': l.name,
          'source': l.source,
          'external_food_id': l.externalFoodId,
          'barcode': l.barcode,
          'servings': l.servings,
          'calories': l.calories,
          'protein_g': l.proteinG,
          'carbs_g': l.carbsG,
          'fat_g': l.fatG,
          'fiber_g': l.fiberG,
          'photo_url': l.photoUrl,
          'ai_confidence': l.aiConfidence,
          'logged_at': l.loggedAt.toUtc().toIso8601String(),
          'notes': l.notes,
          'updated_at': l.updatedAt.toUtc().toIso8601String(),
        },
        markSynced: () => db.markMealLogSynced(l.id),
      );
    }

    // 6. Sync pending skill tree progression milestones
    final pendingSkills = await db.getPendingSyncSkillProgress();
    for (final sp in pendingSkills) {
      await pushWithLwwAndRetry(
        table: 'user_skill_progress',
        recordId: sp.id,
        localUpdatedAt: sp.updatedAt,
        payload: <String, dynamic>{
          'id': sp.id,
          'user_id': userId,
          'skill_node_id': sp.skillNodeId,
          'status': sp.status,
          'best_value': sp.bestValue,
          'unlocked_at': sp.unlockedAt?.toUtc().toIso8601String(),
          'mastered_at': sp.masteredAt?.toUtc().toIso8601String(),
          'source_workout_id': sp.sourceWorkoutId,
          'updated_at': sp.updatedAt.toUtc().toIso8601String(),
        },
        onConflict: 'user_id,skill_node_id',
        markSynced: () => db.markSkillProgressSynced(sp.id),
      );
    }

    return OfflineSyncReport(
      syncedCount: synced,
      failedCount: failed,
      skippedOffline: false,
      migratedGuestCount: migratedGuestCount,
      remoteWinsCount: remoteWins,
      retryAttemptsUsed: totalRetries,
      message: failed == 0
          ? 'Synced $synced record${synced == 1 ? '' : 's'} to Supabase.'
          : 'Synced $synced; $failed queued for exponential retry.',
    );
  }

  static dynamic _tryDecodeJson(String raw) {
    try {
      return jsonDecode(raw);
    } catch (_) {
      return const <dynamic>[];
    }
  }

  static List<String> _tryDecodeStringList(String raw) {
    final decoded = _tryDecodeJson(raw);
    if (decoded is List) {
      return decoded.map((e) => e.toString()).toList();
    }
    return const <String>[];
  }
}

/// Live UI state powering the subtle AppBar sync indicator & Settings status.
@immutable
class SyncQueueState {
  const SyncQueueState({
    this.status = SyncIndicatorStatus.offline,
    this.pendingCount = 0,
    this.consecutiveFailures = 0,
    this.lastSyncedAt,
    this.lastMessage,
  });

  final SyncIndicatorStatus status;
  final int pendingCount;
  final int consecutiveFailures;
  final DateTime? lastSyncedAt;
  final String? lastMessage;

  SyncQueueState copyWith({
    SyncIndicatorStatus? status,
    int? pendingCount,
    int? consecutiveFailures,
    DateTime? lastSyncedAt,
    String? lastMessage,
  }) {
    return SyncQueueState(
      status: status ?? this.status,
      pendingCount: pendingCount ?? this.pendingCount,
      consecutiveFailures: consecutiveFailures ?? this.consecutiveFailures,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      lastMessage: lastMessage ?? this.lastMessage,
    );
  }
}

/// Resilient background sync queue controller that:
/// - Tracks pending Drift record counts reactively
/// - Automatically migrates offline Guest data when auth transitions to signed-in
/// - Schedules exponential backoff retries on transient sync failures
class SyncQueueNotifier extends Notifier<SyncQueueState> {
  Timer? _retryTimer;
  String? _lastMigratedUserId;
  DateTime? _lastSyncedAt;
  String? _lastMessage;
  int _consecutiveFailures = 0;
  bool _isSyncing = false;

  @override
  SyncQueueState build() {
    ref.onDispose(() {
      _retryTimer?.cancel();
      _retryTimer = null;
    });

    final gateway = ref.watch(syncRemoteGatewayProvider);
    final auth =
        ref.watch(authSnapshotProvider).asData?.value ??
        ref.read(authRepositoryProvider).currentSnapshot;
    final pending =
        ref.watch(localCacheSummaryProvider).asData?.value.pendingSyncCount ??
        0;
    final hasCloudSession =
        auth.status == AuthStatus.authenticated ||
        (gateway.authenticatedUserId?.isNotEmpty ?? false);

    // Trigger automatic Guest-to-Authenticated migration on sign-in transition.
    final signedInUserId = auth.status == AuthStatus.authenticated
        ? auth.user?.id
        : null;
    if (signedInUserId != null && signedInUserId != _lastMigratedUserId) {
      _lastMigratedUserId = signedInUserId;
      Future<void>.microtask(syncNow);
    }

    final status = _isSyncing
        ? SyncIndicatorStatus.syncing
        : !hasCloudSession
        ? SyncIndicatorStatus.offline
        : (_consecutiveFailures > 0 && pending > 0)
        ? SyncIndicatorStatus.retrying
        : pending > 0
        ? SyncIndicatorStatus.pending
        : SyncIndicatorStatus.synced;

    return SyncQueueState(
      status: status,
      pendingCount: pending,
      consecutiveFailures: _consecutiveFailures,
      lastSyncedAt: _lastSyncedAt,
      lastMessage: _lastMessage,
    );
  }

  /// Executes an immediate sync pass (migrating any Guest records first when
  /// authenticated) and schedules exponential backoff retry if failures occur.
  Future<OfflineSyncReport> syncNow({
    bool scheduleRetryOnFailure = true,
  }) async {
    if (_isSyncing) {
      return const OfflineSyncReport(
        syncedCount: 0,
        failedCount: 0,
        skippedOffline: false,
        message: 'Sync already in progress.',
      );
    }

    _retryTimer?.cancel();
    _retryTimer = null;
    _isSyncing = true;
    state = state.copyWith(status: SyncIndicatorStatus.syncing);

    try {
      final service = ref.read(offlineSyncServiceProvider);
      final report = await service.migrateGuestAndSync();
      final db = ref.read(appDatabaseProvider);
      final remaining = await db.countPendingSyncRecords();
      _lastMessage = report.message;

      if (report.skippedOffline) {
        state = state.copyWith(
          status: remaining > 0
              ? SyncIndicatorStatus.pending
              : SyncIndicatorStatus.offline,
          pendingCount: remaining,
          lastMessage: report.message,
        );
      } else if (report.failedCount > 0) {
        _consecutiveFailures += 1;
        state = state.copyWith(
          status: SyncIndicatorStatus.retrying,
          pendingCount: remaining,
          consecutiveFailures: _consecutiveFailures,
          lastMessage: report.message,
        );
        if (scheduleRetryOnFailure) {
          _scheduleBackoffRetry(_consecutiveFailures);
        }
      } else {
        final now = DateTime.now().toUtc();
        _lastSyncedAt = now;
        _consecutiveFailures = 0;
        state = state.copyWith(
          status: remaining > 0
              ? SyncIndicatorStatus.pending
              : SyncIndicatorStatus.synced,
          pendingCount: remaining,
          consecutiveFailures: 0,
          lastSyncedAt: now,
          lastMessage: report.message,
        );
      }

      ref.invalidate(localCacheSummaryProvider);
      return report;
    } finally {
      _isSyncing = false;
    }
  }

  void _scheduleBackoffRetry(int failureCount) {
    const policy = ExponentialRetryPolicy(
      maxAttempts: 5,
      baseDelay: Duration(seconds: 4),
      maxDelay: Duration(seconds: 60),
    );
    final wait = policy.delayForAttempt(failureCount.clamp(1, 5));
    _retryTimer?.cancel();
    _retryTimer = Timer(wait, () {
      unawaited(syncNow(scheduleRetryOnFailure: failureCount < 5));
    });
  }
}

final syncRemoteGatewayProvider = Provider<SyncRemoteGateway>((ref) {
  return SupabaseSyncGateway(ref.watch(supabaseClientProvider));
});

final offlineSyncServiceProvider = Provider<OfflineSyncService>((ref) {
  return OfflineSyncService(
    db: ref.watch(appDatabaseProvider),
    gateway: ref.watch(syncRemoteGatewayProvider),
  );
});

final syncQueueProvider = NotifierProvider<SyncQueueNotifier, SyncQueueState>(
  SyncQueueNotifier.new,
);
