import 'package:drift/drift.dart';
import 'package:drift_flutter/drift_flutter.dart';

import 'local_seed_data.dart';
import 'tables.dart';

part 'app_database.g.dart';

/// Offline-first SQLite database powered by Drift.
///
/// Acts as the local source of truth for gym mode, nutrition caching, and
/// instant preference persistence even with zero connectivity.
@DriftDatabase(
  tables: [
    CachedProfiles,
    CachedExercises,
    CachedAthletePrograms,
    CachedSkillNodes,
    CachedMmaTutorials,
    LocalUserSkillProgress,
    LocalWorkouts,
    LocalWorkoutSets,
    LocalCustomWorkouts,
    LocalCustomWorkoutExercises,
    LocalSavedMeals,
    LocalMealLogs,
    LocalPreferences,
  ],
)
class AppDatabase extends _$AppDatabase {
  AppDatabase([QueryExecutor? executor]) : super(executor ?? _openConnection());

  @override
  int get schemaVersion => 7;

  @override
  MigrationStrategy get migration => MigrationStrategy(
    onCreate: (m) async {
      await m.createAll();
    },
    onUpgrade: (m, from, to) async {
      if (from < 2) {
        await m.addColumn(cachedExercises, cachedExercises.disciplinesJson);
        await m.addColumn(
          cachedExercises,
          cachedExercises.contraindicatedInjuriesJson,
        );
        await m.addColumn(
          cachedAthletePrograms,
          cachedAthletePrograms.discipline,
        );
        await m.addColumn(
          cachedAthletePrograms,
          cachedAthletePrograms.restMultipliersJson,
        );
        await m.addColumn(
          cachedAthletePrograms,
          cachedAthletePrograms.fuelingSplitJson,
        );
        await m.addColumn(localWorkouts, localWorkouts.discipline);
        await m.addColumn(localWorkouts, localWorkouts.readinessSleep);
        await m.addColumn(localWorkouts, localWorkouts.readinessSoreness);
        await m.addColumn(localWorkouts, localWorkouts.recoveryMode);
      }
      if (from < 3) {
        await m.addColumn(cachedProfiles, cachedProfiles.accentPresetKey);
        await m.createTable(cachedSkillNodes);
        await m.createTable(localUserSkillProgress);
      }
      if (from < 4) {
        await m.addColumn(cachedProfiles, cachedProfiles.heightCm);
        await m.addColumn(cachedProfiles, cachedProfiles.weightKg);
        await m.addColumn(cachedProfiles, cachedProfiles.defaultRestSeconds);
        await m.addColumn(cachedProfiles, cachedProfiles.audioCuesEnabled);
        await m.addColumn(cachedProfiles, cachedProfiles.hapticCuesEnabled);
        await m.addColumn(cachedProfiles, cachedProfiles.onboardingCompleted);
        await m.addColumn(cachedExercises, cachedExercises.complexityTier);
        await m.addColumn(cachedExercises, cachedExercises.demoFramesJson);
        await m.addColumn(cachedExercises, cachedExercises.formCuesJson);
        await m.addColumn(
          cachedAthletePrograms,
          cachedAthletePrograms.imageUrl,
        );
      }
      if (from < 5) {
        await m.addColumn(cachedExercises, cachedExercises.trackingType);
        await m.addColumn(cachedExercises, cachedExercises.defaultRoundSeconds);
      }
      if (from < 6) {
        await m.createTable(cachedMmaTutorials);
      }
      if (from < 7) {
        await m.addColumn(cachedProfiles, cachedProfiles.age);
        await m.addColumn(cachedProfiles, cachedProfiles.sex);
        await m.addColumn(cachedProfiles, cachedProfiles.activityLevel);
        await m.addColumn(cachedProfiles, cachedProfiles.goalMode);
        await m.createTable(localCustomWorkouts);
        await m.createTable(localCustomWorkoutExercises);
      }
    },
  );

  static QueryExecutor _openConnection() {
    return driftDatabase(
      name: 'athletic_performance_db',
      web: DriftWebOptions(
        sqlite3Wasm: Uri.parse('sqlite3.wasm'),
        driftWorker: Uri.parse('drift_worker.js'),
      ),
    );
  }

  /// Epley estimated 1RM formula matching the PostgreSQL generated column.
  static double calculateE1rm({required double weightKg, required int reps}) {
    if (reps <= 0 || weightKg <= 0) return 0;
    if (reps == 1) return double.parse(weightKg.toStringAsFixed(2));
    return double.parse((weightKg * (1 + reps / 30.0)).toStringAsFixed(2));
  }

  /// Ensures the offline wger exercise catalog and famous athlete blueprints
  /// exist locally without overwriting user edits or synced records.
  Future<void> seedOfflineCatalogIfEmpty() async {
    final existingExercises = await countCachedExercises();
    if (existingExercises == 0) {
      await batch((b) {
        b.insertAllOnConflictUpdate(cachedExercises, LocalSeedData.exercises());
      });
    } else {
      // Upgrade-safe refresh: if an older v1–v4 database upgraded without
      // authentic discipline pools or tracking_type metadata, replace built-in
      // non-custom rows cleanly while keeping custom user lifts untouched.
      final hasMmaDrills =
          await (select(cachedExercises)
                ..where((t) => t.id.equals('ex-flat-db-press'))
                ..limit(1))
              .get();
      final missingCues =
          await (select(cachedExercises)
                ..where(
                  (t) => t.isCustom.equals(false) & t.formCuesJson.equals('{}'),
                )
                ..limit(1))
              .get();
      if (missingCues.isNotEmpty || hasMmaDrills.isEmpty) {
        await (delete(
          cachedExercises,
        )..where((t) => t.isCustom.equals(false))).go();
        await batch((b) {
          b.insertAllOnConflictUpdate(
            cachedExercises,
            LocalSeedData.exercises(),
          );
        });
      }
    }

    final seededPrograms = LocalSeedData.athletePrograms();
    final existingPrograms = await select(cachedAthletePrograms).get();
    final existingBySlug = {for (final p in existingPrograms) p.slug: p};
    final needsProgramRefresh =
        existingPrograms.length < seededPrograms.length ||
        seededPrograms.any((s) {
          final existing = existingBySlug[s.slug.value];
          return existing == null ||
              existing.imageUrl != s.imageUrl.value ||
              existing.scheduleTemplateJson != s.scheduleTemplateJson.value;
        });
    if (needsProgramRefresh) {
      await batch((b) {
        b.insertAllOnConflictUpdate(cachedAthletePrograms, seededPrograms);
      });
    }

    final skillCount = await countCachedSkillNodes();
    if (skillCount == 0) {
      await batch((b) {
        b.insertAllOnConflictUpdate(
          cachedSkillNodes,
          LocalSeedData.skillNodes(),
        );
      });
    }

    final mmaTutorialCount = await (select(
      cachedMmaTutorials,
    ).get()).then((r) => r.length);
    if (mmaTutorialCount == 0) {
      await batch((b) {
        b.insertAllOnConflictUpdate(
          cachedMmaTutorials,
          LocalSeedMmaTutorials.mmaTutorials(),
        );
      });
    }
  }

  Stream<List<CachedMmaTutorial>> watchAllMmaTutorials() => (select(
    cachedMmaTutorials,
  )..orderBy([(t) => OrderingTerm.asc(t.id)])).watch();

  Future<List<CachedMmaTutorial>> getAllMmaTutorials() async {
    await seedOfflineCatalogIfEmpty();
    return (select(
      cachedMmaTutorials,
    )..orderBy([(t) => OrderingTerm.asc(t.id)])).get();
  }

  Future<String?> getPreference(String key) async {
    final row = await (select(
      localPreferences,
    )..where((t) => t.key.equals(key))).getSingleOrNull();
    return row?.value;
  }

  Stream<String?> watchPreference(String key) {
    return (select(localPreferences)..where((t) => t.key.equals(key)))
        .watchSingleOrNull()
        .map((row) => row?.value);
  }

  Future<void> setPreference(String key, String value) async {
    await into(localPreferences).insertOnConflictUpdate(
      LocalPreferencesCompanion.insert(
        key: key,
        value: value,
        updatedAt: Value(DateTime.now().toUtc()),
      ),
    );
  }

  Future<int> countCachedExercises() async {
    final countExp = cachedExercises.id.count();
    final query = selectOnly(cachedExercises)..addColumns([countExp]);
    final row = await query.getSingle();
    return row.read(countExp) ?? 0;
  }

  Future<int> countCachedAthletePrograms() async {
    final countExp = cachedAthletePrograms.id.count();
    final query = selectOnly(cachedAthletePrograms)..addColumns([countExp]);
    final row = await query.getSingle();
    return row.read(countExp) ?? 0;
  }

  Future<List<CachedExercise>> getAllExercises() async {
    await seedOfflineCatalogIfEmpty();
    return (select(
      cachedExercises,
    )..orderBy([(t) => OrderingTerm.asc(t.name)])).get();
  }

  Future<List<CachedAthleteProgram>> getAllAthletePrograms() async {
    await seedOfflineCatalogIfEmpty();
    return (select(
      cachedAthletePrograms,
    )..orderBy([(t) => OrderingTerm.asc(t.athleteName)])).get();
  }

  Future<void> upsertWorkout(LocalWorkoutsCompanion workout) async {
    await into(localWorkouts).insertOnConflictUpdate(workout);
  }

  Future<void> upsertWorkoutSet(LocalWorkoutSetsCompanion workoutSet) async {
    await into(localWorkoutSets).insertOnConflictUpdate(workoutSet);
  }

  Future<void> deleteWorkoutSet(String setId) async {
    await (delete(localWorkoutSets)..where((t) => t.id.equals(setId))).go();
  }

  Future<List<LocalWorkoutSet>> getHistoricalSetsForExercise(
    String exerciseId, {
    String? excludeWorkoutId,
  }) {
    final query = select(localWorkoutSets)
      ..where((t) {
        final byExercise = t.exerciseId.equals(exerciseId);
        if (excludeWorkoutId == null) return byExercise;
        return byExercise & t.workoutId.isNotValue(excludeWorkoutId);
      })
      ..orderBy([(t) => OrderingTerm.desc(t.completedAt)]);
    return query.get();
  }

  Future<List<LocalWorkout>> getRecentCompletedWorkouts({int limit = 10}) {
    return (select(localWorkouts)
          ..where((t) => t.completedAt.isNotNull())
          ..orderBy([(t) => OrderingTerm.desc(t.completedAt)])
          ..limit(limit))
        .get();
  }

  Future<List<LocalWorkout>> getAllCompletedWorkouts() {
    return (select(localWorkouts)
          ..where((t) => t.completedAt.isNotNull())
          ..orderBy([(t) => OrderingTerm.desc(t.completedAt)]))
        .get();
  }

  Stream<List<LocalWorkout>> watchRecentCompletedWorkouts({int limit = 10}) {
    return (select(localWorkouts)
          ..where((t) => t.completedAt.isNotNull())
          ..orderBy([(t) => OrderingTerm.desc(t.completedAt)])
          ..limit(limit))
        .watch();
  }

  Future<int> countCompletedWorkouts() async {
    final countExp = localWorkouts.id.count();
    final query = selectOnly(localWorkouts)
      ..addColumns([countExp])
      ..where(localWorkouts.completedAt.isNotNull());
    final row = await query.getSingle();
    return row.read(countExp) ?? 0;
  }

  Future<int> countPrSets() async {
    final countExp = localWorkoutSets.id.count();
    final query = selectOnly(localWorkoutSets)
      ..addColumns([countExp])
      ..where(localWorkoutSets.isPr.equals(true));
    final row = await query.getSingle();
    return row.read(countExp) ?? 0;
  }

  Future<double> sumCompletedVolumeKg() async {
    final sumExp = localWorkouts.totalVolumeKg.sum();
    final query = selectOnly(localWorkouts)
      ..addColumns([sumExp])
      ..where(localWorkouts.completedAt.isNotNull());
    final row = await query.getSingle();
    return row.read(sumExp) ?? 0.0;
  }

  // ---- Phase 3: Offline Nutrition & Fuel-to-Train Bridge Queries ----

  Future<List<LocalWorkout>> getWorkoutsForDate(DateTime localDate) async {
    final startUtc = DateTime(
      localDate.year,
      localDate.month,
      localDate.day,
    ).toUtc();
    final endUtc = DateTime(
      localDate.year,
      localDate.month,
      localDate.day + 1,
    ).toUtc();

    return (select(localWorkouts)
          ..where(
            (t) =>
                t.startedAt.isBiggerOrEqualValue(startUtc) &
                t.startedAt.isSmallerThanValue(endUtc),
          )
          ..orderBy([(t) => OrderingTerm.desc(t.startedAt)]))
        .get();
  }

  Future<List<LocalMealLog>> getMealLogsForDate(DateTime localDate) async {
    final startUtc = DateTime(
      localDate.year,
      localDate.month,
      localDate.day,
    ).toUtc();
    final endUtc = DateTime(
      localDate.year,
      localDate.month,
      localDate.day + 1,
    ).toUtc();

    return (select(localMealLogs)
          ..where(
            (t) =>
                t.loggedAt.isBiggerOrEqualValue(startUtc) &
                t.loggedAt.isSmallerThanValue(endUtc),
          )
          ..orderBy([(t) => OrderingTerm.desc(t.loggedAt)]))
        .get();
  }

  Future<void> upsertMealLog(LocalMealLogsCompanion entry) async {
    await into(localMealLogs).insertOnConflictUpdate(entry);
  }

  Future<void> deleteMealLog(String id) async {
    await (delete(localMealLogs)..where((t) => t.id.equals(id))).go();
  }

  Future<List<LocalSavedMeal>> getSavedMeals() {
    return (select(localSavedMeals)..orderBy([
          (t) => OrderingTerm.desc(t.isFavorite),
          (t) => OrderingTerm.desc(t.updatedAt),
        ]))
        .get();
  }

  Future<void> upsertSavedMeal(LocalSavedMealsCompanion entry) async {
    await into(localSavedMeals).insertOnConflictUpdate(entry);
  }

  Future<void> deleteSavedMeal(String id) async {
    await (delete(localSavedMeals)..where((t) => t.id.equals(id))).go();
  }

  Future<double> sumTodayCalories(DateTime localDate) async {
    final logs = await getMealLogsForDate(localDate);
    return logs.fold<double>(0.0, (sum, item) => sum + item.calories);
  }

  // ---- Phase 4: Streaks, Offline Sync, Data Export & Account Deletion ----

  Future<List<LocalWorkout>> getCompletedWorkoutsSince(DateTime sinceUtc) {
    return (select(localWorkouts)
          ..where(
            (t) =>
                t.completedAt.isNotNull() &
                t.completedAt.isBiggerOrEqualValue(sinceUtc),
          )
          ..orderBy([(t) => OrderingTerm.desc(t.completedAt)]))
        .get();
  }

  Future<List<LocalWorkoutSet>> getSetsForWorkout(String workoutId) {
    return (select(localWorkoutSets)
          ..where((t) => t.workoutId.equals(workoutId))
          ..orderBy([(t) => OrderingTerm.asc(t.setNumber)]))
        .get();
  }

  Future<List<LocalWorkout>> getAllWorkouts() => (select(
    localWorkouts,
  )..orderBy([(t) => OrderingTerm.desc(t.startedAt)])).get();

  Future<List<LocalWorkoutSet>> getAllWorkoutSets() => (select(
    localWorkoutSets,
  )..orderBy([(t) => OrderingTerm.desc(t.completedAt)])).get();

  Future<List<LocalMealLog>> getAllMealLogs() => (select(
    localMealLogs,
  )..orderBy([(t) => OrderingTerm.desc(t.loggedAt)])).get();

  Future<List<LocalWorkout>> getPendingSyncWorkouts() => (select(
    localWorkouts,
  )..where((t) => t.syncStatus.isNotValue('synced'))).get();

  Future<List<LocalWorkoutSet>> getPendingSyncWorkoutSets() => (select(
    localWorkoutSets,
  )..where((t) => t.syncStatus.isNotValue('synced'))).get();

  Future<List<LocalSavedMeal>> getPendingSyncSavedMeals() => (select(
    localSavedMeals,
  )..where((t) => t.syncStatus.isNotValue('synced'))).get();

  Future<List<LocalMealLog>> getPendingSyncMealLogs() => (select(
    localMealLogs,
  )..where((t) => t.syncStatus.isNotValue('synced'))).get();

  Future<void> markWorkoutSynced(String id) async {
    await (update(localWorkouts)..where((t) => t.id.equals(id))).write(
      const LocalWorkoutsCompanion(syncStatus: Value('synced')),
    );
  }

  Future<void> markWorkoutSetSynced(String id) async {
    await (update(localWorkoutSets)..where((t) => t.id.equals(id))).write(
      const LocalWorkoutSetsCompanion(syncStatus: Value('synced')),
    );
  }

  Future<void> markSavedMealSynced(String id) async {
    await (update(localSavedMeals)..where((t) => t.id.equals(id))).write(
      const LocalSavedMealsCompanion(syncStatus: Value('synced')),
    );
  }

  Future<void> markMealLogSynced(String id) async {
    await (update(localMealLogs)..where((t) => t.id.equals(id))).write(
      const LocalMealLogsCompanion(syncStatus: Value('synced')),
    );
  }

  // ---- Phase 6: Profile Sync Queue & Guest-to-Authenticated Migration ----

  Future<void> upsertCachedProfile(CachedProfilesCompanion entry) async {
    await into(cachedProfiles).insertOnConflictUpdate(entry);
  }

  Future<CachedProfile?> getCachedProfile(String id) {
    return (select(
      cachedProfiles,
    )..where((t) => t.id.equals(id))).getSingleOrNull();
  }

  Future<List<CachedProfile>> getPendingSyncProfiles() => (select(
    cachedProfiles,
  )..where((t) => t.syncStatus.isNotValue('synced'))).get();

  Future<void> markProfileSynced(String id) async {
    await (update(cachedProfiles)..where((t) => t.id.equals(id))).write(
      const CachedProfilesCompanion(syncStatus: Value('synced')),
    );
  }

  /// Seamlessly claims all offline Guest (`local-athlete`) records in Drift
  /// when a user signs up or signs into Supabase, marking them `pending` so
  /// the sync queue pushes them automatically to the authenticated account.
  Future<int> reassignGuestRecordsToUser(
    String newUserId, {
    String guestUserId = 'local-athlete',
  }) async {
    if (newUserId.isEmpty || newUserId == guestUserId) return 0;

    var migratedCount = 0;
    final now = DateTime.now().toUtc();

    await transaction(() async {
      migratedCount +=
          await (update(
            localWorkouts,
          )..where((t) => t.userId.equals(guestUserId))).write(
            LocalWorkoutsCompanion(
              userId: Value(newUserId),
              syncStatus: const Value('pending'),
              updatedAt: Value(now),
            ),
          );

      migratedCount +=
          await (update(
            localWorkoutSets,
          )..where((t) => t.userId.equals(guestUserId))).write(
            LocalWorkoutSetsCompanion(
              userId: Value(newUserId),
              syncStatus: const Value('pending'),
              updatedAt: Value(now),
            ),
          );

      migratedCount +=
          await (update(
            localSavedMeals,
          )..where((t) => t.userId.equals(guestUserId))).write(
            LocalSavedMealsCompanion(
              userId: Value(newUserId),
              syncStatus: const Value('pending'),
              updatedAt: Value(now),
            ),
          );

      migratedCount +=
          await (update(
            localMealLogs,
          )..where((t) => t.userId.equals(guestUserId))).write(
            LocalMealLogsCompanion(
              userId: Value(newUserId),
              syncStatus: const Value('pending'),
              updatedAt: Value(now),
            ),
          );

      migratedCount +=
          await (update(
            localUserSkillProgress,
          )..where((t) => t.userId.equals(guestUserId))).write(
            LocalUserSkillProgressCompanion(
              userId: Value(newUserId),
              syncStatus: const Value('pending'),
              updatedAt: Value(now),
            ),
          );

      migratedCount +=
          await (update(
            localCustomWorkouts,
          )..where((t) => t.userId.equals(guestUserId))).write(
            LocalCustomWorkoutsCompanion(
              userId: Value(newUserId),
              syncStatus: const Value('pending'),
              updatedAt: Value(now),
            ),
          );

      migratedCount +=
          await (update(
            localCustomWorkoutExercises,
          )..where((t) => t.userId.equals(guestUserId))).write(
            LocalCustomWorkoutExercisesCompanion(
              userId: Value(newUserId),
              syncStatus: const Value('pending'),
              updatedAt: Value(now),
            ),
          );

      final guestProfile = await getCachedProfile(guestUserId);
      if (guestProfile != null) {
        await into(cachedProfiles).insertOnConflictUpdate(
          guestProfile
              .copyWith(id: newUserId, syncStatus: 'pending', updatedAt: now)
              .toCompanion(true),
        );
        await (delete(
          cachedProfiles,
        )..where((t) => t.id.equals(guestUserId))).go();
        migratedCount += 1;
      }
    });

    return migratedCount;
  }

  /// Purges all personal user data locally (retaining global wger/athlete/skill catalogs).
  Future<void> deleteAllUserData() async {
    await transaction(() async {
      await delete(localCustomWorkoutExercises).go();
      await delete(localCustomWorkouts).go();
      await delete(localWorkoutSets).go();
      await delete(localWorkouts).go();
      await delete(localMealLogs).go();
      await delete(localSavedMeals).go();
      await delete(localUserSkillProgress).go();
      await delete(cachedProfiles).go();
      await delete(localPreferences).go();
    });
  }

  // ---- Final Phase Part A: Custom Workout Builder Queries ----

  Stream<List<LocalCustomWorkout>> watchAllCustomWorkouts() {
    return (select(
      localCustomWorkouts,
    )..orderBy([(t) => OrderingTerm.desc(t.updatedAt)])).watch();
  }

  Future<List<LocalCustomWorkout>> getAllCustomWorkouts() {
    return (select(
      localCustomWorkouts,
    )..orderBy([(t) => OrderingTerm.desc(t.updatedAt)])).get();
  }

  Stream<List<LocalCustomWorkoutExercise>> watchAllCustomWorkoutExercises() {
    return (select(
      localCustomWorkoutExercises,
    )..orderBy([(t) => OrderingTerm.asc(t.sortOrder)])).watch();
  }

  Future<List<LocalCustomWorkoutExercise>> getAllCustomWorkoutExercises() {
    return (select(
      localCustomWorkoutExercises,
    )..orderBy([(t) => OrderingTerm.asc(t.sortOrder)])).get();
  }

  Future<List<LocalCustomWorkoutExercise>> getExercisesForCustomWorkout(
    String customWorkoutId,
  ) {
    return (select(localCustomWorkoutExercises)
          ..where((t) => t.customWorkoutId.equals(customWorkoutId))
          ..orderBy([(t) => OrderingTerm.asc(t.sortOrder)]))
        .get();
  }

  Future<void> saveCustomWorkoutRoutine({
    required LocalCustomWorkoutsCompanion routine,
    required List<LocalCustomWorkoutExercisesCompanion> items,
  }) async {
    final routineId = routine.id.value;
    await transaction(() async {
      await into(localCustomWorkouts).insertOnConflictUpdate(routine);
      await (delete(
        localCustomWorkoutExercises,
      )..where((t) => t.customWorkoutId.equals(routineId))).go();
      for (final item in items) {
        await into(localCustomWorkoutExercises).insertOnConflictUpdate(item);
      }
    });
  }

  Future<void> upsertCustomWorkout(LocalCustomWorkoutsCompanion entry) async {
    await into(localCustomWorkouts).insertOnConflictUpdate(entry);
  }

  Future<void> upsertCustomWorkoutExercise(
    LocalCustomWorkoutExercisesCompanion entry,
  ) async {
    await into(localCustomWorkoutExercises).insertOnConflictUpdate(entry);
  }

  Future<void> deleteCustomWorkoutRoutine(String customWorkoutId) async {
    await transaction(() async {
      await (delete(
        localCustomWorkoutExercises,
      )..where((t) => t.customWorkoutId.equals(customWorkoutId))).go();
      await (delete(
        localCustomWorkouts,
      )..where((t) => t.id.equals(customWorkoutId))).go();
    });
  }

  Future<List<LocalCustomWorkout>> getPendingSyncCustomWorkouts() => (select(
    localCustomWorkouts,
  )..where((t) => t.syncStatus.isNotValue('synced'))).get();

  Future<List<LocalCustomWorkoutExercise>>
  getPendingSyncCustomWorkoutExercises() => (select(
    localCustomWorkoutExercises,
  )..where((t) => t.syncStatus.isNotValue('synced'))).get();

  Future<void> markCustomWorkoutSynced(String id) async {
    await (update(localCustomWorkouts)..where((t) => t.id.equals(id))).write(
      const LocalCustomWorkoutsCompanion(syncStatus: Value('synced')),
    );
  }

  Future<void> markCustomWorkoutExerciseSynced(String id) async {
    await (update(
      localCustomWorkoutExercises,
    )..where((t) => t.id.equals(id))).write(
      const LocalCustomWorkoutExercisesCompanion(syncStatus: Value('synced')),
    );
  }

  // ---- Phase 5: Skill Progression Tree Queries ----

  Future<int> countCachedSkillNodes() async {
    final countExp = cachedSkillNodes.id.count();
    final query = selectOnly(cachedSkillNodes)..addColumns([countExp]);
    final row = await query.getSingle();
    return row.read(countExp) ?? 0;
  }

  Future<List<CachedSkillNode>> getAllSkillNodes() async {
    await seedOfflineCatalogIfEmpty();
    return (select(cachedSkillNodes)..orderBy([
          (t) => OrderingTerm.asc(t.discipline),
          (t) => OrderingTerm.asc(t.branch),
          (t) => OrderingTerm.asc(t.tierOrder),
        ]))
        .get();
  }

  Future<List<LocalUserSkillProgressData>> getAllSkillProgress() {
    return select(localUserSkillProgress).get();
  }

  Future<void> upsertSkillProgress(
    LocalUserSkillProgressCompanion entry,
  ) async {
    await into(localUserSkillProgress).insertOnConflictUpdate(entry);
  }

  Future<List<LocalUserSkillProgressData>> getPendingSyncSkillProgress() {
    return (select(
      localUserSkillProgress,
    )..where((t) => t.syncStatus.isNotValue('synced'))).get();
  }

  Future<void> markSkillProgressSynced(String id) async {
    await (update(localUserSkillProgress)..where((t) => t.id.equals(id))).write(
      const LocalUserSkillProgressCompanion(syncStatus: Value('synced')),
    );
  }

  Future<int> countPendingSyncRecords() async {
    final workoutsCount = await _countPending(
      localWorkouts,
      localWorkouts.id,
      localWorkouts.syncStatus,
    );
    final setsCount = await _countPending(
      localWorkoutSets,
      localWorkoutSets.id,
      localWorkoutSets.syncStatus,
    );
    final mealsCount = await _countPending(
      localMealLogs,
      localMealLogs.id,
      localMealLogs.syncStatus,
    );
    final savedMealsCount = await _countPending(
      localSavedMeals,
      localSavedMeals.id,
      localSavedMeals.syncStatus,
    );
    final skillProgressCount = await _countPending(
      localUserSkillProgress,
      localUserSkillProgress.id,
      localUserSkillProgress.syncStatus,
    );
    final profileCount = await _countPending(
      cachedProfiles,
      cachedProfiles.id,
      cachedProfiles.syncStatus,
    );
    final customWorkoutsCount = await _countPending(
      localCustomWorkouts,
      localCustomWorkouts.id,
      localCustomWorkouts.syncStatus,
    );
    final customExercisesCount = await _countPending(
      localCustomWorkoutExercises,
      localCustomWorkoutExercises.id,
      localCustomWorkoutExercises.syncStatus,
    );
    return workoutsCount +
        setsCount +
        mealsCount +
        savedMealsCount +
        skillProgressCount +
        profileCount +
        customWorkoutsCount +
        customExercisesCount;
  }

  Future<int> _countPending<T extends Table, D>(
    TableInfo<T, D> table,
    TextColumn idColumn,
    TextColumn syncStatusColumn,
  ) async {
    final countExp = idColumn.count();
    final query = selectOnly(table)
      ..addColumns([countExp])
      ..where(syncStatusColumn.isNotValue('synced'));
    final row = await query.getSingle();
    return row.read(countExp) ?? 0;
  }
}
