import 'package:athletic_performance/core/database/app_database.dart';
import 'package:drift/drift.dart' hide isNotNull, isNull;
import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await db.close();
  });

  group('AppDatabase (Drift offline cache)', () {
    test('persists and retrieves local preferences', () async {
      expect(await db.getPreference('theme_preference'), isNull);

      await db.setPreference('theme_preference', 'light');
      expect(await db.getPreference('theme_preference'), 'light');

      await db.setPreference('theme_preference', 'dark');
      expect(await db.getPreference('theme_preference'), 'dark');
    });

    test('caches exercises and tracks pending offline sync records', () async {
      await db
          .into(db.cachedExercises)
          .insert(
            CachedExercisesCompanion.insert(
              id: 'ex-squat',
              wgerId: const Value(111),
              name: 'Barbell Back Squat',
              category: 'Legs',
              primaryMusclesJson: const Value(
                '["Quadriceps femoris","Gluteus maximus"]',
              ),
              secondaryMusclesJson: const Value('["Biceps femoris"]'),
            ),
          );

      await db
          .into(db.localWorkouts)
          .insert(
            LocalWorkoutsCompanion.insert(
              id: 'wk-1',
              userId: 'user-1',
              title: 'Lower Power',
            ),
          );

      await db
          .into(db.localWorkoutSets)
          .insert(
            LocalWorkoutSetsCompanion.insert(
              id: 'set-1',
              workoutId: 'wk-1',
              userId: 'user-1',
              exerciseId: 'ex-squat',
              setNumber: 1,
              reps: 5,
              weightKg: const Value(140.0),
              e1rmKg: Value(AppDatabase.calculateE1rm(weightKg: 140, reps: 5)),
              isPr: const Value(true),
              prType: const Value('e1rm'),
            ),
          );

      expect(await db.countCachedExercises(), 1);
      expect(await db.countPendingSyncRecords(), 2);

      final savedSet = await (db.select(
        db.localWorkoutSets,
      )..where((t) => t.id.equals('set-1'))).getSingle();
      expect(savedSet.e1rmKg, 163.33);
      expect(savedSet.isPr, isTrue);
    });

    test('calculateE1rm matches PostgreSQL Epley formula', () {
      expect(AppDatabase.calculateE1rm(weightKg: 0, reps: 5), 0);
      expect(AppDatabase.calculateE1rm(weightKg: 100, reps: 0), 0);
      expect(AppDatabase.calculateE1rm(weightKg: 100, reps: 1), 100.0);
      expect(AppDatabase.calculateE1rm(weightKg: 100, reps: 10), 133.33);
    });
  });
}
