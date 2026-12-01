import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_database.dart';

/// Provides the singleton offline-first [AppDatabase].
///
/// Override in tests with `AppDatabase(NativeDatabase.memory())`.
final appDatabaseProvider = Provider<AppDatabase>((ref) {
  final db = AppDatabase();
  ref.onDispose(db.close);
  return db;
});

/// Snapshot of offline SQLite cache readiness, training, and daily fuel telemetry.
final localCacheSummaryProvider = FutureProvider<LocalCacheSummary>((
  ref,
) async {
  final db = ref.watch(appDatabaseProvider);
  await db.seedOfflineCatalogIfEmpty();
  final exercises = await db.countCachedExercises();
  final programs = await db.countCachedAthletePrograms();
  final pendingSync = await db.countPendingSyncRecords();
  final completedWorkouts = await db.countCompletedWorkouts();
  final prCount = await db.countPrSets();
  final totalVolumeKg = await db.sumCompletedVolumeKg();
  final todayCalories = await db.sumTodayCalories(DateTime.now());

  return LocalCacheSummary(
    cachedExercises: exercises,
    cachedPrograms: programs,
    pendingSyncCount: pendingSync,
    completedWorkouts: completedWorkouts,
    prCount: prCount,
    totalVolumeKg: totalVolumeKg,
    todayCalories: todayCalories,
  );
});

class LocalCacheSummary {
  const LocalCacheSummary({
    required this.cachedExercises,
    required this.cachedPrograms,
    required this.pendingSyncCount,
    required this.completedWorkouts,
    required this.prCount,
    required this.totalVolumeKg,
    required this.todayCalories,
  });

  final int cachedExercises;
  final int cachedPrograms;
  final int pendingSyncCount;
  final int completedWorkouts;
  final int prCount;
  final double totalVolumeKg;
  final double todayCalories;
}
