import 'package:drift/drift.dart';

/// Offline-first local mirror of `public.profiles`.
class CachedProfiles extends Table {
  TextColumn get id => text()();
  TextColumn get displayName => text().nullable()();
  TextColumn get avatarUrl => text().nullable()();
  TextColumn get unitSystem => text().withDefault(const Constant('metric'))();
  RealColumn get heightCm => real().nullable()();
  RealColumn get weightKg => real().nullable()();
  IntColumn get age => integer().withDefault(const Constant(26))();
  TextColumn get sex => text().withDefault(const Constant('male'))();
  TextColumn get activityLevel =>
      text().withDefault(const Constant('moderate'))();
  TextColumn get goalMode => text().withDefault(const Constant('maintain'))();
  TextColumn get primaryGoal =>
      text().withDefault(const Constant('athletic_performance'))();
  TextColumn get secondaryGoalsJson =>
      text().withDefault(const Constant('[]'))();
  TextColumn get availableEquipmentJson =>
      text().withDefault(const Constant('[]'))();
  TextColumn get injuryFlagsJson => text().withDefault(const Constant('[]'))();
  IntColumn get defaultRestSeconds =>
      integer().withDefault(const Constant(90))();
  BoolColumn get audioCuesEnabled =>
      boolean().withDefault(const Constant(true))();
  BoolColumn get hapticCuesEnabled =>
      boolean().withDefault(const Constant(true))();
  BoolColumn get onboardingCompleted =>
      boolean().withDefault(const Constant(false))();
  IntColumn get dailyCalorieTarget => integer().nullable()();
  IntColumn get dailyProteinG => integer().nullable()();
  IntColumn get dailyCarbsG => integer().nullable()();
  IntColumn get dailyFatG => integer().nullable()();
  TextColumn get themePreference =>
      text().withDefault(const Constant('dark'))();
  TextColumn get accentPresetKey =>
      text().withDefault(const Constant('signal_green'))();
  TextColumn get accentColorHex => text().nullable()();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  TextColumn get syncStatus => text().withDefault(const Constant('synced'))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Offline-first local mirror of `public.exercises` (wger taxonomy).
class CachedExercises extends Table {
  TextColumn get id => text()();
  IntColumn get wgerId => integer().nullable()();
  TextColumn get wgerUuid => text().nullable()();
  TextColumn get name => text()();
  TextColumn get description => text().withDefault(const Constant(''))();
  TextColumn get category => text()();
  TextColumn get primaryMusclesJson =>
      text().withDefault(const Constant('[]'))();
  TextColumn get secondaryMusclesJson =>
      text().withDefault(const Constant('[]'))();
  TextColumn get equipmentJson => text().withDefault(const Constant('[]'))();
  TextColumn get disciplinesJson =>
      text().withDefault(const Constant('["Athletic"]'))();
  TextColumn get contraindicatedInjuriesJson =>
      text().withDefault(const Constant('[]'))();
  TextColumn get complexityTier =>
      text().withDefault(const Constant('foundation'))();
  TextColumn get trackingType =>
      text().withDefault(const Constant('weighted_reps'))();
  IntColumn get defaultRoundSeconds =>
      integer().withDefault(const Constant(180))();
  TextColumn get demoFramesJson => text().withDefault(const Constant('[]'))();
  TextColumn get formCuesJson => text().withDefault(const Constant('{}'))();
  TextColumn get imageUrl => text().nullable()();
  BoolColumn get isCustom => boolean().withDefault(const Constant(false))();
  TextColumn get createdBy => text().nullable()();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  TextColumn get syncStatus => text().withDefault(const Constant('synced'))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Offline-first local mirror of `public.athlete_programs`.
class CachedAthletePrograms extends Table {
  TextColumn get id => text()();
  TextColumn get slug => text()();
  TextColumn get athleteName => text()();
  TextColumn get title => text()();
  TextColumn get sport => text()();
  TextColumn get discipline => text().withDefault(const Constant('Athletic'))();
  TextColumn get summary => text()();
  TextColumn get imageUrl => text().nullable()();
  TextColumn get heroImageUrl => text().nullable()();
  IntColumn get durationWeeks => integer()();
  IntColumn get daysPerWeek => integer()();
  TextColumn get difficultyTier =>
      text().withDefault(const Constant('amateur'))();
  RealColumn get difficultyMultiplier =>
      real().withDefault(const Constant(0.85))();
  TextColumn get tierMultipliersJson => text().withDefault(
    const Constant('{"rookie":0.65,"amateur":0.85,"pro":1.00}'),
  )();
  TextColumn get restMultipliersJson => text().withDefault(
    const Constant('{"rookie":1.25,"amateur":1.10,"pro":1.00}'),
  )();
  TextColumn get focusTagsJson => text().withDefault(const Constant('[]'))();
  TextColumn get requiredEquipmentJson =>
      text().withDefault(const Constant('[]'))();
  TextColumn get scheduleTemplateJson =>
      text().withDefault(const Constant('[]'))();
  TextColumn get fuelingSplitJson => text().withDefault(const Constant('{}'))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Offline-first local mirror of `public.workouts`.
class LocalWorkouts extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get programId => text().nullable()();
  TextColumn get title => text()();
  TextColumn get discipline => text().withDefault(const Constant('Athletic'))();
  TextColumn get notes => text().nullable()();
  TextColumn get difficultyTier => text().nullable()();
  IntColumn get readinessSleep => integer().nullable()();
  IntColumn get readinessSoreness => integer().nullable()();
  BoolColumn get recoveryMode => boolean().withDefault(const Constant(false))();
  DateTimeColumn get startedAt => dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get completedAt => dateTime().nullable()();
  IntColumn get durationSeconds => integer().nullable()();
  RealColumn get totalVolumeKg => real().withDefault(const Constant(0.0))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  TextColumn get syncStatus => text().withDefault(const Constant('pending'))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Offline-first local mirror of `public.workout_sets` with e1RM and PR flags.
class LocalWorkoutSets extends Table {
  TextColumn get id => text()();
  TextColumn get workoutId => text()();
  TextColumn get userId => text()();
  TextColumn get exerciseId => text()();
  IntColumn get setNumber => integer()();
  TextColumn get setType => text().withDefault(const Constant('working'))();
  IntColumn get reps => integer()();
  RealColumn get weightKg => real().withDefault(const Constant(0.0))();
  RealColumn get rpe => real().nullable()();
  IntColumn get restSeconds => integer().nullable()();
  RealColumn get e1rmKg => real().withDefault(const Constant(0.0))();
  BoolColumn get isPr => boolean().withDefault(const Constant(false))();
  TextColumn get prType => text().nullable()();
  DateTimeColumn get completedAt =>
      dateTime().withDefault(currentDateAndTime)();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  TextColumn get syncStatus => text().withDefault(const Constant('pending'))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Offline-first local mirror of `public.saved_meals`.
class LocalSavedMeals extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get name => text()();
  TextColumn get description => text().nullable()();
  TextColumn get barcode => text().nullable()();
  TextColumn get source => text().withDefault(const Constant('custom'))();
  TextColumn get externalFoodId => text().nullable()();
  RealColumn get servingSizeG => real().nullable()();
  TextColumn get servingLabel => text().nullable()();
  RealColumn get calories => real().withDefault(const Constant(0.0))();
  RealColumn get proteinG => real().withDefault(const Constant(0.0))();
  RealColumn get carbsG => real().withDefault(const Constant(0.0))();
  RealColumn get fatG => real().withDefault(const Constant(0.0))();
  RealColumn get fiberG => real().withDefault(const Constant(0.0))();
  TextColumn get ingredientsJson => text().withDefault(const Constant('[]'))();
  TextColumn get imageUrl => text().nullable()();
  BoolColumn get isFavorite => boolean().withDefault(const Constant(false))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  TextColumn get syncStatus => text().withDefault(const Constant('pending'))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Offline-first local mirror of `public.meal_logs`.
class LocalMealLogs extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get savedMealId => text().nullable()();
  TextColumn get mealType => text().withDefault(const Constant('snack'))();
  TextColumn get name => text()();
  TextColumn get source => text().withDefault(const Constant('custom'))();
  TextColumn get externalFoodId => text().nullable()();
  TextColumn get barcode => text().nullable()();
  RealColumn get servings => real().withDefault(const Constant(1.0))();
  RealColumn get calories => real().withDefault(const Constant(0.0))();
  RealColumn get proteinG => real().withDefault(const Constant(0.0))();
  RealColumn get carbsG => real().withDefault(const Constant(0.0))();
  RealColumn get fatG => real().withDefault(const Constant(0.0))();
  RealColumn get fiberG => real().withDefault(const Constant(0.0))();
  TextColumn get photoUrl => text().nullable()();
  RealColumn get aiConfidence => real().nullable()();
  DateTimeColumn get loggedAt => dateTime().withDefault(currentDateAndTime)();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  TextColumn get syncStatus => text().withDefault(const Constant('pending'))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Key-value local store for instant offline app preferences (theme, accent).
class LocalPreferences extends Table {
  TextColumn get key => text()();
  TextColumn get value => text()();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => {key};
}

/// Offline-first mirror of `public.skill_nodes` (Calisthenics & MMA trees).
class CachedSkillNodes extends Table {
  TextColumn get id => text()();
  TextColumn get slug => text()();
  TextColumn get discipline => text()();
  TextColumn get branch => text()();
  IntColumn get tierOrder => integer()();
  TextColumn get parentNodeId => text().nullable()();
  TextColumn get exerciseId => text().nullable()();
  TextColumn get title => text()();
  TextColumn get description => text().withDefault(const Constant(''))();
  TextColumn get metricType => text().withDefault(const Constant('reps'))();
  IntColumn get targetValue => integer()();
  TextColumn get matchKeywordsJson =>
      text().withDefault(const Constant('[]'))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Offline-first mirror of `public.user_skill_progress` with sync queue status.
class LocalUserSkillProgress extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get skillNodeId => text()();
  TextColumn get status => text().withDefault(const Constant('unlocked'))();
  IntColumn get bestValue => integer().withDefault(const Constant(0))();
  DateTimeColumn get unlockedAt => dateTime().nullable()();
  DateTimeColumn get masteredAt => dateTime().nullable()();
  TextColumn get sourceWorkoutId => text().nullable()();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  TextColumn get syncStatus => text().withDefault(const Constant('pending'))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Offline-first local mirror of `public.mma_tutorials`.
class CachedMmaTutorials extends Table {
  TextColumn get id => text()();
  TextColumn get title => text()();
  TextColumn get category => text()();
  TextColumn get difficulty => text().withDefault(const Constant('Beginner'))();
  TextColumn get stanceNotes => text().withDefault(const Constant(''))();
  TextColumn get demoFramesJson => text().withDefault(const Constant('[]'))();
  TextColumn get stepByStepJson => text().withDefault(const Constant('[]'))();
  TextColumn get commonMistakesJson =>
      text().withDefault(const Constant('[]'))();
  TextColumn get recommendedDrill =>
      text().withDefault(const Constant('3 × 3:00 Shadowboxing'))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Offline-first local mirror of `public.custom_workouts`.
class LocalCustomWorkouts extends Table {
  TextColumn get id => text()();
  TextColumn get userId => text()();
  TextColumn get title => text()();
  TextColumn get discipline => text().withDefault(const Constant('Athletic'))();
  TextColumn get notes => text().nullable()();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  TextColumn get syncStatus => text().withDefault(const Constant('pending'))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}

/// Offline-first local mirror of `public.custom_workout_exercises`.
class LocalCustomWorkoutExercises extends Table {
  TextColumn get id => text()();
  TextColumn get customWorkoutId => text()();
  TextColumn get userId => text()();
  TextColumn get exerciseId => text()();
  IntColumn get sortOrder => integer().withDefault(const Constant(0))();
  IntColumn get targetSets => integer().withDefault(const Constant(3))();
  IntColumn get targetReps => integer().withDefault(const Constant(10))();
  IntColumn get roundSeconds => integer().withDefault(const Constant(180))();
  IntColumn get restSeconds => integer().withDefault(const Constant(90))();
  DateTimeColumn get updatedAt => dateTime().withDefault(currentDateAndTime)();
  TextColumn get syncStatus => text().withDefault(const Constant('pending'))();

  @override
  Set<Column<Object>> get primaryKey => {id};
}
