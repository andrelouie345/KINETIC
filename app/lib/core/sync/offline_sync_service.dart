import 'dart:async';
import 'dart:convert';
import 'dart:math' as math;

import 'package:drift/drift.dart' as drift;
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

/// Optional pull capability allowing gateways backed by Supabase to hydrate
/// remote user records into Drift SQLite when signing in on a new device.
abstract interface class PullSyncGateway {
  Future<List<Map<String, dynamic>>> fetchUserRows({
    required String table,
    required String userId,
    String userIdColumn = 'user_id',
  });
}

/// Production [SyncRemoteGateway] backed by `supabase_flutter`.
class SupabaseSyncGateway implements SyncRemoteGateway, PullSyncGateway {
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
      throw StateError('Cloud sync is unavailable in offline mode.');
    }
    await client.from(table).upsert(payload, onConflict: onConflict);
  }

  @override
  Future<List<Map<String, dynamic>>> fetchUserRows({
    required String table,
    required String userId,
    String userIdColumn = 'user_id',
  }) async {
    final client = _client;
    if (client == null) return const [];
    final rows = await client.from(table).select().eq(userIdColumn, userId);
    return (rows as List)
        .whereType<Map<dynamic, dynamic>>()
        .map((r) => Map<String, dynamic>.from(r))
        .toList();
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
    this.pulledCount = 0,
    this.lastError,
  });

  final int syncedCount;
  final int failedCount;
  final bool skippedOffline;
  final String message;
  final int migratedGuestCount;
  final int remoteWinsCount;
  final int retryAttemptsUsed;
  final int pulledCount;
  final String? lastError;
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
      return const OfflineSyncReport(
        syncedCount: 0,
        failedCount: 0,
        skippedOffline: true,
        message: 'Training in Guest mode — sign in anytime to back up across devices.',
      );
    }

    // Automatically claim any guest records before flushing the queue.
    final migratedGuestCount = await db.reassignGuestRecordsToUser(userId);

    var synced = 0;
    var failed = 0;
    var remoteWins = 0;
    var totalRetries = 0;
    var pulledCount = 0;
    String? firstError;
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
      Object? lastCaught;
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
          lastCaught = e;
          debugPrint('OfflineSyncService error on $table/$recordId: $e');
          if (attempt < retryPolicy.maxAttempts) {
            totalRetries++;
            await _delayFn(retryPolicy.delayForAttempt(attempt));
          }
        }
      }
      if (lastCaught != null) {
        firstError ??= _formatSyncError(lastCaught, table);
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
          'age': p.age,
          'sex': p.sex,
          'activity_level': p.activityLevel,
          'goal_mode': p.goalMode,
          'daily_calorie_target': p.dailyCalorieTarget,
          'daily_protein_g': p.dailyProteinG,
          'daily_carbs_g': p.dailyCarbsG,
          'daily_fat_g': p.dailyFatG,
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
          'source': _normalizeSavedMealSource(m.source),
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
          'source': _normalizeMealLogSource(l.source),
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

    // 7. Sync pending custom workout routines
    final syncedCustomIds = <String>{};
    final pendingCustomWorkouts = await db.getPendingSyncCustomWorkouts();
    for (final cw in pendingCustomWorkouts) {
      final ok = await pushWithLwwAndRetry(
        table: 'custom_workouts',
        recordId: cw.id,
        localUpdatedAt: cw.updatedAt,
        payload: <String, dynamic>{
          'id': cw.id,
          'user_id': userId,
          'title': cw.title,
          'discipline': cw.discipline,
          'notes': cw.notes,
          'updated_at': cw.updatedAt.toUtc().toIso8601String(),
        },
        markSynced: () => db.markCustomWorkoutSynced(cw.id),
      );
      if (ok) syncedCustomIds.add(cw.id);
    }

    // 8. Sync pending custom workout exercise slots
    final failedCustomIds = pendingCustomWorkouts
        .map((c) => c.id)
        .where((id) => !syncedCustomIds.contains(id))
        .toSet();
    final pendingCustomItems = await db.getPendingSyncCustomWorkoutExercises();
    for (final item in pendingCustomItems) {
      if (failedCustomIds.contains(item.customWorkoutId)) {
        failed++;
        continue;
      }
      await pushWithLwwAndRetry(
        table: 'custom_workout_exercises',
        recordId: item.id,
        localUpdatedAt: item.updatedAt,
        payload: <String, dynamic>{
          'id': item.id,
          'custom_workout_id': item.customWorkoutId,
          'user_id': userId,
          'exercise_id': item.exerciseId,
          'sort_order': item.sortOrder,
          'target_sets': item.targetSets,
          'target_reps': item.targetReps,
          'round_seconds': item.roundSeconds,
          'rest_seconds': item.restSeconds,
          'updated_at': item.updatedAt.toUtc().toIso8601String(),
        },
        markSynced: () => db.markCustomWorkoutExerciseSynced(item.id),
      );
    }

    // 9. Pull newer remote cloud records into Drift for multi-device sync
    if (_gateway case final PullSyncGateway pullGateway) {
      try {
        pulledCount = await _pullRemoteRecords(pullGateway, userId);
      } catch (e) {
        debugPrint('OfflineSyncService pull error: $e');
        firstError ??= _formatSyncError(e, 'cloud pull');
      }
    }

    final totalSynced = synced + pulledCount;
    final message = failed == 0
        ? (pulledCount > 0 && synced == 0
              ? 'Synced $pulledCount cloud record${pulledCount == 1 ? '' : 's'} to device.'
              : 'Backed up $synced record${synced == 1 ? '' : 's'} to cloud.')
        : (firstError != null
              ? 'Sync failed ($failed pending): $firstError'
              : 'Backed up $synced; $failed queued for automatic retry.');

    return OfflineSyncReport(
      syncedCount: totalSynced,
      failedCount: failed,
      skippedOffline: false,
      migratedGuestCount: migratedGuestCount,
      remoteWinsCount: remoteWins,
      retryAttemptsUsed: totalRetries,
      pulledCount: pulledCount,
      lastError: firstError,
      message: message,
    );
  }

  Future<int> _pullRemoteRecords(
    PullSyncGateway pullGateway,
    String userId,
  ) async {
    var pulled = 0;

    DateTime? parseTs(dynamic raw) =>
        raw is String && raw.isNotEmpty ? DateTime.tryParse(raw)?.toUtc() : null;

    // Profiles
    final remoteProfiles = await pullGateway.fetchUserRows(
      table: 'profiles',
      userIdColumn: 'id',
      userId: userId,
    );
    for (final row in remoteProfiles) {
      final remoteUpdated = parseTs(row['updated_at']) ?? DateTime.now().toUtc();
      final local = await db.getCachedProfile(userId);
      if (local == null ||
          (local.syncStatus == 'synced' &&
              remoteUpdated.isAfter(local.updatedAt.toUtc()))) {
        await db.upsertCachedProfile(
          CachedProfilesCompanion.insert(
            id: userId,
            displayName: drift.Value(row['display_name'] as String?),
            avatarUrl: drift.Value(row['avatar_url'] as String?),
            unitSystem: drift.Value(
              (row['unit_system'] as String?) ?? 'metric',
            ),
            heightCm: drift.Value((row['height_cm'] as num?)?.toDouble()),
            weightKg: drift.Value((row['weight_kg'] as num?)?.toDouble()),
            age: drift.Value((row['age'] as num?)?.toInt() ?? 26),
            sex: drift.Value((row['sex'] as String?) ?? 'male'),
            activityLevel: drift.Value(
              (row['activity_level'] as String?) ?? 'moderate',
            ),
            goalMode: drift.Value((row['goal_mode'] as String?) ?? 'maintain'),
            primaryGoal: drift.Value(
              (row['primary_goal'] as String?) ?? 'athletic_performance',
            ),
            availableEquipmentJson: drift.Value(
              jsonEncode((row['available_equipment'] as List?) ?? const []),
            ),
            injuryFlagsJson: drift.Value(
              jsonEncode((row['injury_flags'] as List?) ?? const []),
            ),
            defaultRestSeconds: drift.Value(
              (row['default_rest_seconds'] as num?)?.toInt() ?? 90,
            ),
            audioCuesEnabled: drift.Value(
              (row['audio_cues_enabled'] as bool?) ?? true,
            ),
            hapticCuesEnabled: drift.Value(
              (row['haptic_cues_enabled'] as bool?) ?? true,
            ),
            onboardingCompleted: drift.Value(
              (row['onboarding_completed'] as bool?) ?? false,
            ),
            dailyCalorieTarget: drift.Value(
              (row['daily_calorie_target'] as num?)?.toInt(),
            ),
            dailyProteinG: drift.Value((row['daily_protein_g'] as num?)?.toInt()),
            dailyCarbsG: drift.Value((row['daily_carbs_g'] as num?)?.toInt()),
            dailyFatG: drift.Value((row['daily_fat_g'] as num?)?.toInt()),
            themePreference: drift.Value(
              (row['theme_preference'] as String?) ?? 'dark',
            ),
            accentPresetKey: drift.Value(
              (row['accent_preset_key'] as String?) ?? 'signal_green',
            ),
            accentColorHex: drift.Value(row['accent_color_hex'] as String?),
            updatedAt: drift.Value(remoteUpdated),
            syncStatus: const drift.Value('synced'),
          ),
        );
        pulled++;
      }
    }

    // Workouts
    final localWorkouts = await db.getAllWorkouts();
    final localWorkoutById = {for (final w in localWorkouts) w.id: w};
    final remoteWorkouts = await pullGateway.fetchUserRows(
      table: 'workouts',
      userId: userId,
    );
    for (final row in remoteWorkouts) {
      final id = row['id']?.toString();
      if (id == null || id.isEmpty) continue;
      final remoteUpdated = parseTs(row['updated_at']) ?? DateTime.now().toUtc();
      final local = localWorkoutById[id];
      if (local == null ||
          (local.syncStatus == 'synced' &&
              remoteUpdated.isAfter(local.updatedAt.toUtc()))) {
        await db.upsertWorkout(
          LocalWorkoutsCompanion.insert(
            id: id,
            userId: userId,
            programId: drift.Value(row['program_id']?.toString()),
            title: (row['title'] as String?) ?? 'Workout',
            discipline: drift.Value((row['discipline'] as String?) ?? 'Athletic'),
            notes: drift.Value(row['notes'] as String?),
            difficultyTier: drift.Value(row['difficulty_tier'] as String?),
            readinessSleep: drift.Value((row['readiness_sleep'] as num?)?.toInt()),
            readinessSoreness: drift.Value(
              (row['readiness_soreness'] as num?)?.toInt(),
            ),
            recoveryMode: drift.Value((row['recovery_mode'] as bool?) ?? false),
            startedAt: drift.Value(
              parseTs(row['started_at']) ?? DateTime.now().toUtc(),
            ),
            completedAt: drift.Value(parseTs(row['completed_at'])),
            durationSeconds: drift.Value(
              (row['duration_seconds'] as num?)?.toInt(),
            ),
            totalVolumeKg: drift.Value(
              (row['total_volume_kg'] as num?)?.toDouble() ?? 0.0,
            ),
            updatedAt: drift.Value(remoteUpdated),
            syncStatus: const drift.Value('synced'),
          ),
        );
        pulled++;
      }
    }

    // Workout sets
    final localSets = await db.getAllWorkoutSets();
    final localSetById = {for (final s in localSets) s.id: s};
    final remoteSets = await pullGateway.fetchUserRows(
      table: 'workout_sets',
      userId: userId,
    );
    for (final row in remoteSets) {
      final id = row['id']?.toString();
      final workoutId = row['workout_id']?.toString();
      if (id == null || id.isEmpty || workoutId == null || workoutId.isEmpty) {
        continue;
      }
      final remoteUpdated = parseTs(row['updated_at']) ?? DateTime.now().toUtc();
      final local = localSetById[id];
      if (local == null ||
          (local.syncStatus == 'synced' &&
              remoteUpdated.isAfter(local.updatedAt.toUtc()))) {
        await db.upsertWorkoutSet(
          LocalWorkoutSetsCompanion.insert(
            id: id,
            workoutId: workoutId,
            userId: userId,
            exerciseId: (row['exercise_id'] as String?) ?? 'ex-unknown',
            setNumber: (row['set_number'] as num?)?.toInt() ?? 1,
            setType: drift.Value((row['set_type'] as String?) ?? 'working'),
            reps: (row['reps'] as num?)?.toInt() ?? 0,
            weightKg: drift.Value((row['weight_kg'] as num?)?.toDouble() ?? 0.0),
            rpe: drift.Value((row['rpe'] as num?)?.toDouble()),
            restSeconds: drift.Value((row['rest_seconds'] as num?)?.toInt()),
            e1rmKg: drift.Value((row['e1rm_kg'] as num?)?.toDouble() ?? 0.0),
            isPr: drift.Value((row['is_pr'] as bool?) ?? false),
            prType: drift.Value(row['pr_type'] as String?),
            completedAt: drift.Value(
              parseTs(row['completed_at']) ?? DateTime.now().toUtc(),
            ),
            updatedAt: drift.Value(remoteUpdated),
            syncStatus: const drift.Value('synced'),
          ),
        );
        pulled++;
      }
    }

    // Saved meals
    final localSavedMeals = await db.getSavedMeals();
    final localSavedById = {for (final m in localSavedMeals) m.id: m};
    final remoteSavedMeals = await pullGateway.fetchUserRows(
      table: 'saved_meals',
      userId: userId,
    );
    for (final row in remoteSavedMeals) {
      final id = row['id']?.toString();
      if (id == null || id.isEmpty) continue;
      final remoteUpdated = parseTs(row['updated_at']) ?? DateTime.now().toUtc();
      final local = localSavedById[id];
      if (local == null ||
          (local.syncStatus == 'synced' &&
              remoteUpdated.isAfter(local.updatedAt.toUtc()))) {
        await db.upsertSavedMeal(
          LocalSavedMealsCompanion.insert(
            id: id,
            userId: userId,
            name: (row['name'] as String?) ?? 'Saved Meal',
            description: drift.Value(row['description'] as String?),
            barcode: drift.Value(row['barcode'] as String?),
            source: drift.Value((row['source'] as String?) ?? 'custom'),
            externalFoodId: drift.Value(row['external_food_id'] as String?),
            servingSizeG: drift.Value(
              (row['serving_size_g'] as num?)?.toDouble(),
            ),
            servingLabel: drift.Value(row['serving_label'] as String?),
            calories: drift.Value((row['calories'] as num?)?.toDouble() ?? 0.0),
            proteinG: drift.Value((row['protein_g'] as num?)?.toDouble() ?? 0.0),
            carbsG: drift.Value((row['carbs_g'] as num?)?.toDouble() ?? 0.0),
            fatG: drift.Value((row['fat_g'] as num?)?.toDouble() ?? 0.0),
            fiberG: drift.Value((row['fiber_g'] as num?)?.toDouble() ?? 0.0),
            ingredientsJson: drift.Value(
              jsonEncode((row['ingredients'] as List?) ?? const []),
            ),
            imageUrl: drift.Value(row['image_url'] as String?),
            isFavorite: drift.Value((row['is_favorite'] as bool?) ?? false),
            updatedAt: drift.Value(remoteUpdated),
            syncStatus: const drift.Value('synced'),
          ),
        );
        pulled++;
      }
    }

    // Meal logs
    final localMealLogs = await db.getAllMealLogs();
    final localMealById = {for (final l in localMealLogs) l.id: l};
    final remoteMealLogs = await pullGateway.fetchUserRows(
      table: 'meal_logs',
      userId: userId,
    );
    for (final row in remoteMealLogs) {
      final id = row['id']?.toString();
      if (id == null || id.isEmpty) continue;
      final remoteUpdated = parseTs(row['updated_at']) ?? DateTime.now().toUtc();
      final local = localMealById[id];
      if (local == null ||
          (local.syncStatus == 'synced' &&
              remoteUpdated.isAfter(local.updatedAt.toUtc()))) {
        await db.upsertMealLog(
          LocalMealLogsCompanion.insert(
            id: id,
            userId: userId,
            savedMealId: drift.Value(row['saved_meal_id']?.toString()),
            mealType: drift.Value((row['meal_type'] as String?) ?? 'snack'),
            name: (row['name'] as String?) ?? 'Meal',
            source: drift.Value((row['source'] as String?) ?? 'custom'),
            externalFoodId: drift.Value(row['external_food_id'] as String?),
            barcode: drift.Value(row['barcode'] as String?),
            servings: drift.Value(
              (row['servings'] as num?)?.toDouble() ?? 1.0,
            ),
            calories: drift.Value((row['calories'] as num?)?.toDouble() ?? 0.0),
            proteinG: drift.Value((row['protein_g'] as num?)?.toDouble() ?? 0.0),
            carbsG: drift.Value((row['carbs_g'] as num?)?.toDouble() ?? 0.0),
            fatG: drift.Value((row['fat_g'] as num?)?.toDouble() ?? 0.0),
            fiberG: drift.Value((row['fiber_g'] as num?)?.toDouble() ?? 0.0),
            photoUrl: drift.Value(row['photo_url'] as String?),
            aiConfidence: drift.Value(
              (row['ai_confidence'] as num?)?.toDouble(),
            ),
            loggedAt: drift.Value(
              parseTs(row['logged_at']) ?? DateTime.now().toUtc(),
            ),
            notes: drift.Value(row['notes'] as String?),
            updatedAt: drift.Value(remoteUpdated),
            syncStatus: const drift.Value('synced'),
          ),
        );
        pulled++;
      }
    }

    // Skill progress
    final localSkills = await db.getAllSkillProgress();
    final localSkillById = {for (final s in localSkills) s.id: s};
    final remoteSkills = await pullGateway.fetchUserRows(
      table: 'user_skill_progress',
      userId: userId,
    );
    for (final row in remoteSkills) {
      final id = row['id']?.toString();
      final nodeId = row['skill_node_id']?.toString();
      if (id == null || id.isEmpty || nodeId == null || nodeId.isEmpty) {
        continue;
      }
      final remoteUpdated = parseTs(row['updated_at']) ?? DateTime.now().toUtc();
      final local = localSkillById[id];
      if (local == null ||
          (local.syncStatus == 'synced' &&
              remoteUpdated.isAfter(local.updatedAt.toUtc()))) {
        await db.upsertSkillProgress(
          LocalUserSkillProgressCompanion.insert(
            id: id,
            userId: userId,
            skillNodeId: nodeId,
            status: drift.Value((row['status'] as String?) ?? 'unlocked'),
            bestValue: drift.Value((row['best_value'] as num?)?.toInt() ?? 0),
            unlockedAt: drift.Value(parseTs(row['unlocked_at'])),
            masteredAt: drift.Value(parseTs(row['mastered_at'])),
            sourceWorkoutId: drift.Value(row['source_workout_id']?.toString()),
            updatedAt: drift.Value(remoteUpdated),
            syncStatus: const drift.Value('synced'),
          ),
        );
        pulled++;
      }
    }

    // Custom workouts & exercises
    final localCustom = await db.getAllCustomWorkouts();
    final localCustomById = {for (final c in localCustom) c.id: c};
    final remoteCustom = await pullGateway.fetchUserRows(
      table: 'custom_workouts',
      userId: userId,
    );
    for (final row in remoteCustom) {
      final id = row['id']?.toString();
      if (id == null || id.isEmpty) continue;
      final remoteUpdated = parseTs(row['updated_at']) ?? DateTime.now().toUtc();
      final local = localCustomById[id];
      if (local == null ||
          (local.syncStatus == 'synced' &&
              remoteUpdated.isAfter(local.updatedAt.toUtc()))) {
        await db.upsertCustomWorkout(
          LocalCustomWorkoutsCompanion.insert(
            id: id,
            userId: userId,
            title: (row['title'] as String?) ?? 'Custom Routine',
            discipline: drift.Value((row['discipline'] as String?) ?? 'Athletic'),
            notes: drift.Value(row['notes'] as String?),
            updatedAt: drift.Value(remoteUpdated),
            syncStatus: const drift.Value('synced'),
          ),
        );
        pulled++;
      }
    }

    final localCustomEx = await db.getAllCustomWorkoutExercises();
    final localCustomExById = {for (final e in localCustomEx) e.id: e};
    final remoteCustomEx = await pullGateway.fetchUserRows(
      table: 'custom_workout_exercises',
      userId: userId,
    );
    for (final row in remoteCustomEx) {
      final id = row['id']?.toString();
      final parentId = row['custom_workout_id']?.toString();
      final exId = row['exercise_id']?.toString();
      if (id == null || parentId == null || exId == null) continue;
      final remoteUpdated = parseTs(row['updated_at']) ?? DateTime.now().toUtc();
      final local = localCustomExById[id];
      if (local == null ||
          (local.syncStatus == 'synced' &&
              remoteUpdated.isAfter(local.updatedAt.toUtc()))) {
        await db.upsertCustomWorkoutExercise(
          LocalCustomWorkoutExercisesCompanion.insert(
            id: id,
            customWorkoutId: parentId,
            userId: userId,
            exerciseId: exId,
            sortOrder: drift.Value((row['sort_order'] as num?)?.toInt() ?? 0),
            targetSets: drift.Value((row['target_sets'] as num?)?.toInt() ?? 3),
            targetReps: drift.Value((row['target_reps'] as num?)?.toInt() ?? 10),
            roundSeconds: drift.Value(
              (row['round_seconds'] as num?)?.toInt() ?? 180,
            ),
            restSeconds: drift.Value(
              (row['rest_seconds'] as num?)?.toInt() ?? 90,
            ),
            updatedAt: drift.Value(remoteUpdated),
            syncStatus: const drift.Value('synced'),
          ),
        );
        pulled++;
      }
    }

    return pulled;
  }

  static String _normalizeSavedMealSource(String raw) =>
      raw == 'ai_estimate' ? 'vision_ai' : raw;

  static String _normalizeMealLogSource(String raw) =>
      raw == 'ai_estimate' ? 'vision_ai' : raw;

  static String _formatSyncError(Object error, String table) {
    if (error is PostgrestException) {
      if (error.code == '42501') {
        return 'Permission denied on $table (42501). Please sign in again or retry later.';
      }
      if (error.code == '22P02' || error.code == 'PGRST204') {
        return 'Cloud sync schema mismatch on $table (${error.code}). Please update the app or retry later.';
      }
      return '${error.code ?? 'DB'}: ${error.message}';
    }
    if (error is AuthException) {
      return error.message;
    }
    return error.toString();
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
    this.lastError,
  });

  final SyncIndicatorStatus status;
  final int pendingCount;
  final int consecutiveFailures;
  final DateTime? lastSyncedAt;
  final String? lastMessage;
  final String? lastError;

  SyncQueueState copyWith({
    SyncIndicatorStatus? status,
    int? pendingCount,
    int? consecutiveFailures,
    DateTime? lastSyncedAt,
    String? lastMessage,
    String? lastError,
    bool clearError = false,
  }) {
    return SyncQueueState(
      status: status ?? this.status,
      pendingCount: pendingCount ?? this.pendingCount,
      consecutiveFailures: consecutiveFailures ?? this.consecutiveFailures,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
      lastMessage: lastMessage ?? this.lastMessage,
      lastError: clearError ? null : (lastError ?? this.lastError),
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
  String? _lastError;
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
      pendingCount: hasCloudSession ? pending : 0,
      consecutiveFailures: _consecutiveFailures,
      lastSyncedAt: _lastSyncedAt,
      lastMessage: _lastMessage,
      lastError: _lastError,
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
      _lastError = report.lastError;

      if (report.skippedOffline) {
        state = state.copyWith(
          status: SyncIndicatorStatus.offline,
          pendingCount: 0,
          lastMessage: report.message,
          clearError: true,
        );
      } else if (report.failedCount > 0) {
        _consecutiveFailures += 1;
        state = state.copyWith(
          status: SyncIndicatorStatus.retrying,
          pendingCount: remaining,
          consecutiveFailures: _consecutiveFailures,
          lastMessage: report.message,
          lastError: report.lastError,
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
          clearError: true,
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
