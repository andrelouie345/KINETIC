// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'app_database.dart';

// ignore_for_file: type=lint
class $CachedProfilesTable extends CachedProfiles
    with TableInfo<$CachedProfilesTable, CachedProfile> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedProfilesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _displayNameMeta = const VerificationMeta(
    'displayName',
  );
  @override
  late final GeneratedColumn<String> displayName = GeneratedColumn<String>(
    'display_name',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _avatarUrlMeta = const VerificationMeta(
    'avatarUrl',
  );
  @override
  late final GeneratedColumn<String> avatarUrl = GeneratedColumn<String>(
    'avatar_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _unitSystemMeta = const VerificationMeta(
    'unitSystem',
  );
  @override
  late final GeneratedColumn<String> unitSystem = GeneratedColumn<String>(
    'unit_system',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('metric'),
  );
  static const VerificationMeta _heightCmMeta = const VerificationMeta(
    'heightCm',
  );
  @override
  late final GeneratedColumn<double> heightCm = GeneratedColumn<double>(
    'height_cm',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _weightKgMeta = const VerificationMeta(
    'weightKg',
  );
  @override
  late final GeneratedColumn<double> weightKg = GeneratedColumn<double>(
    'weight_kg',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _ageMeta = const VerificationMeta('age');
  @override
  late final GeneratedColumn<int> age = GeneratedColumn<int>(
    'age',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(26),
  );
  static const VerificationMeta _sexMeta = const VerificationMeta('sex');
  @override
  late final GeneratedColumn<String> sex = GeneratedColumn<String>(
    'sex',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('male'),
  );
  static const VerificationMeta _activityLevelMeta = const VerificationMeta(
    'activityLevel',
  );
  @override
  late final GeneratedColumn<String> activityLevel = GeneratedColumn<String>(
    'activity_level',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('moderate'),
  );
  static const VerificationMeta _goalModeMeta = const VerificationMeta(
    'goalMode',
  );
  @override
  late final GeneratedColumn<String> goalMode = GeneratedColumn<String>(
    'goal_mode',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('maintain'),
  );
  static const VerificationMeta _primaryGoalMeta = const VerificationMeta(
    'primaryGoal',
  );
  @override
  late final GeneratedColumn<String> primaryGoal = GeneratedColumn<String>(
    'primary_goal',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('athletic_performance'),
  );
  static const VerificationMeta _secondaryGoalsJsonMeta =
      const VerificationMeta('secondaryGoalsJson');
  @override
  late final GeneratedColumn<String> secondaryGoalsJson =
      GeneratedColumn<String>(
        'secondary_goals_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      );
  static const VerificationMeta _availableEquipmentJsonMeta =
      const VerificationMeta('availableEquipmentJson');
  @override
  late final GeneratedColumn<String> availableEquipmentJson =
      GeneratedColumn<String>(
        'available_equipment_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      );
  static const VerificationMeta _injuryFlagsJsonMeta = const VerificationMeta(
    'injuryFlagsJson',
  );
  @override
  late final GeneratedColumn<String> injuryFlagsJson = GeneratedColumn<String>(
    'injury_flags_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _defaultRestSecondsMeta =
      const VerificationMeta('defaultRestSeconds');
  @override
  late final GeneratedColumn<int> defaultRestSeconds = GeneratedColumn<int>(
    'default_rest_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(90),
  );
  static const VerificationMeta _audioCuesEnabledMeta = const VerificationMeta(
    'audioCuesEnabled',
  );
  @override
  late final GeneratedColumn<bool> audioCuesEnabled = GeneratedColumn<bool>(
    'audio_cues_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("audio_cues_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _hapticCuesEnabledMeta = const VerificationMeta(
    'hapticCuesEnabled',
  );
  @override
  late final GeneratedColumn<bool> hapticCuesEnabled = GeneratedColumn<bool>(
    'haptic_cues_enabled',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("haptic_cues_enabled" IN (0, 1))',
    ),
    defaultValue: const Constant(true),
  );
  static const VerificationMeta _onboardingCompletedMeta =
      const VerificationMeta('onboardingCompleted');
  @override
  late final GeneratedColumn<bool> onboardingCompleted = GeneratedColumn<bool>(
    'onboarding_completed',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("onboarding_completed" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _dailyCalorieTargetMeta =
      const VerificationMeta('dailyCalorieTarget');
  @override
  late final GeneratedColumn<int> dailyCalorieTarget = GeneratedColumn<int>(
    'daily_calorie_target',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dailyProteinGMeta = const VerificationMeta(
    'dailyProteinG',
  );
  @override
  late final GeneratedColumn<int> dailyProteinG = GeneratedColumn<int>(
    'daily_protein_g',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dailyCarbsGMeta = const VerificationMeta(
    'dailyCarbsG',
  );
  @override
  late final GeneratedColumn<int> dailyCarbsG = GeneratedColumn<int>(
    'daily_carbs_g',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _dailyFatGMeta = const VerificationMeta(
    'dailyFatG',
  );
  @override
  late final GeneratedColumn<int> dailyFatG = GeneratedColumn<int>(
    'daily_fat_g',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _themePreferenceMeta = const VerificationMeta(
    'themePreference',
  );
  @override
  late final GeneratedColumn<String> themePreference = GeneratedColumn<String>(
    'theme_preference',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('dark'),
  );
  static const VerificationMeta _accentPresetKeyMeta = const VerificationMeta(
    'accentPresetKey',
  );
  @override
  late final GeneratedColumn<String> accentPresetKey = GeneratedColumn<String>(
    'accent_preset_key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('signal_green'),
  );
  static const VerificationMeta _accentColorHexMeta = const VerificationMeta(
    'accentColorHex',
  );
  @override
  late final GeneratedColumn<String> accentColorHex = GeneratedColumn<String>(
    'accent_color_hex',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('synced'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    displayName,
    avatarUrl,
    unitSystem,
    heightCm,
    weightKg,
    age,
    sex,
    activityLevel,
    goalMode,
    primaryGoal,
    secondaryGoalsJson,
    availableEquipmentJson,
    injuryFlagsJson,
    defaultRestSeconds,
    audioCuesEnabled,
    hapticCuesEnabled,
    onboardingCompleted,
    dailyCalorieTarget,
    dailyProteinG,
    dailyCarbsG,
    dailyFatG,
    themePreference,
    accentPresetKey,
    accentColorHex,
    updatedAt,
    syncStatus,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_profiles';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedProfile> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('display_name')) {
      context.handle(
        _displayNameMeta,
        displayName.isAcceptableOrUnknown(
          data['display_name']!,
          _displayNameMeta,
        ),
      );
    }
    if (data.containsKey('avatar_url')) {
      context.handle(
        _avatarUrlMeta,
        avatarUrl.isAcceptableOrUnknown(data['avatar_url']!, _avatarUrlMeta),
      );
    }
    if (data.containsKey('unit_system')) {
      context.handle(
        _unitSystemMeta,
        unitSystem.isAcceptableOrUnknown(data['unit_system']!, _unitSystemMeta),
      );
    }
    if (data.containsKey('height_cm')) {
      context.handle(
        _heightCmMeta,
        heightCm.isAcceptableOrUnknown(data['height_cm']!, _heightCmMeta),
      );
    }
    if (data.containsKey('weight_kg')) {
      context.handle(
        _weightKgMeta,
        weightKg.isAcceptableOrUnknown(data['weight_kg']!, _weightKgMeta),
      );
    }
    if (data.containsKey('age')) {
      context.handle(
        _ageMeta,
        age.isAcceptableOrUnknown(data['age']!, _ageMeta),
      );
    }
    if (data.containsKey('sex')) {
      context.handle(
        _sexMeta,
        sex.isAcceptableOrUnknown(data['sex']!, _sexMeta),
      );
    }
    if (data.containsKey('activity_level')) {
      context.handle(
        _activityLevelMeta,
        activityLevel.isAcceptableOrUnknown(
          data['activity_level']!,
          _activityLevelMeta,
        ),
      );
    }
    if (data.containsKey('goal_mode')) {
      context.handle(
        _goalModeMeta,
        goalMode.isAcceptableOrUnknown(data['goal_mode']!, _goalModeMeta),
      );
    }
    if (data.containsKey('primary_goal')) {
      context.handle(
        _primaryGoalMeta,
        primaryGoal.isAcceptableOrUnknown(
          data['primary_goal']!,
          _primaryGoalMeta,
        ),
      );
    }
    if (data.containsKey('secondary_goals_json')) {
      context.handle(
        _secondaryGoalsJsonMeta,
        secondaryGoalsJson.isAcceptableOrUnknown(
          data['secondary_goals_json']!,
          _secondaryGoalsJsonMeta,
        ),
      );
    }
    if (data.containsKey('available_equipment_json')) {
      context.handle(
        _availableEquipmentJsonMeta,
        availableEquipmentJson.isAcceptableOrUnknown(
          data['available_equipment_json']!,
          _availableEquipmentJsonMeta,
        ),
      );
    }
    if (data.containsKey('injury_flags_json')) {
      context.handle(
        _injuryFlagsJsonMeta,
        injuryFlagsJson.isAcceptableOrUnknown(
          data['injury_flags_json']!,
          _injuryFlagsJsonMeta,
        ),
      );
    }
    if (data.containsKey('default_rest_seconds')) {
      context.handle(
        _defaultRestSecondsMeta,
        defaultRestSeconds.isAcceptableOrUnknown(
          data['default_rest_seconds']!,
          _defaultRestSecondsMeta,
        ),
      );
    }
    if (data.containsKey('audio_cues_enabled')) {
      context.handle(
        _audioCuesEnabledMeta,
        audioCuesEnabled.isAcceptableOrUnknown(
          data['audio_cues_enabled']!,
          _audioCuesEnabledMeta,
        ),
      );
    }
    if (data.containsKey('haptic_cues_enabled')) {
      context.handle(
        _hapticCuesEnabledMeta,
        hapticCuesEnabled.isAcceptableOrUnknown(
          data['haptic_cues_enabled']!,
          _hapticCuesEnabledMeta,
        ),
      );
    }
    if (data.containsKey('onboarding_completed')) {
      context.handle(
        _onboardingCompletedMeta,
        onboardingCompleted.isAcceptableOrUnknown(
          data['onboarding_completed']!,
          _onboardingCompletedMeta,
        ),
      );
    }
    if (data.containsKey('daily_calorie_target')) {
      context.handle(
        _dailyCalorieTargetMeta,
        dailyCalorieTarget.isAcceptableOrUnknown(
          data['daily_calorie_target']!,
          _dailyCalorieTargetMeta,
        ),
      );
    }
    if (data.containsKey('daily_protein_g')) {
      context.handle(
        _dailyProteinGMeta,
        dailyProteinG.isAcceptableOrUnknown(
          data['daily_protein_g']!,
          _dailyProteinGMeta,
        ),
      );
    }
    if (data.containsKey('daily_carbs_g')) {
      context.handle(
        _dailyCarbsGMeta,
        dailyCarbsG.isAcceptableOrUnknown(
          data['daily_carbs_g']!,
          _dailyCarbsGMeta,
        ),
      );
    }
    if (data.containsKey('daily_fat_g')) {
      context.handle(
        _dailyFatGMeta,
        dailyFatG.isAcceptableOrUnknown(data['daily_fat_g']!, _dailyFatGMeta),
      );
    }
    if (data.containsKey('theme_preference')) {
      context.handle(
        _themePreferenceMeta,
        themePreference.isAcceptableOrUnknown(
          data['theme_preference']!,
          _themePreferenceMeta,
        ),
      );
    }
    if (data.containsKey('accent_preset_key')) {
      context.handle(
        _accentPresetKeyMeta,
        accentPresetKey.isAcceptableOrUnknown(
          data['accent_preset_key']!,
          _accentPresetKeyMeta,
        ),
      );
    }
    if (data.containsKey('accent_color_hex')) {
      context.handle(
        _accentColorHexMeta,
        accentColorHex.isAcceptableOrUnknown(
          data['accent_color_hex']!,
          _accentColorHexMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CachedProfile map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedProfile(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      displayName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}display_name'],
      ),
      avatarUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}avatar_url'],
      ),
      unitSystem: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}unit_system'],
      )!,
      heightCm: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}height_cm'],
      ),
      weightKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}weight_kg'],
      ),
      age: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}age'],
      )!,
      sex: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sex'],
      )!,
      activityLevel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}activity_level'],
      )!,
      goalMode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}goal_mode'],
      )!,
      primaryGoal: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}primary_goal'],
      )!,
      secondaryGoalsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}secondary_goals_json'],
      )!,
      availableEquipmentJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}available_equipment_json'],
      )!,
      injuryFlagsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}injury_flags_json'],
      )!,
      defaultRestSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}default_rest_seconds'],
      )!,
      audioCuesEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}audio_cues_enabled'],
      )!,
      hapticCuesEnabled: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}haptic_cues_enabled'],
      )!,
      onboardingCompleted: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}onboarding_completed'],
      )!,
      dailyCalorieTarget: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}daily_calorie_target'],
      ),
      dailyProteinG: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}daily_protein_g'],
      ),
      dailyCarbsG: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}daily_carbs_g'],
      ),
      dailyFatG: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}daily_fat_g'],
      ),
      themePreference: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}theme_preference'],
      )!,
      accentPresetKey: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}accent_preset_key'],
      )!,
      accentColorHex: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}accent_color_hex'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
    );
  }

  @override
  $CachedProfilesTable createAlias(String alias) {
    return $CachedProfilesTable(attachedDatabase, alias);
  }
}

class CachedProfile extends DataClass implements Insertable<CachedProfile> {
  final String id;
  final String? displayName;
  final String? avatarUrl;
  final String unitSystem;
  final double? heightCm;
  final double? weightKg;
  final int age;
  final String sex;
  final String activityLevel;
  final String goalMode;
  final String primaryGoal;
  final String secondaryGoalsJson;
  final String availableEquipmentJson;
  final String injuryFlagsJson;
  final int defaultRestSeconds;
  final bool audioCuesEnabled;
  final bool hapticCuesEnabled;
  final bool onboardingCompleted;
  final int? dailyCalorieTarget;
  final int? dailyProteinG;
  final int? dailyCarbsG;
  final int? dailyFatG;
  final String themePreference;
  final String accentPresetKey;
  final String? accentColorHex;
  final DateTime updatedAt;
  final String syncStatus;
  const CachedProfile({
    required this.id,
    this.displayName,
    this.avatarUrl,
    required this.unitSystem,
    this.heightCm,
    this.weightKg,
    required this.age,
    required this.sex,
    required this.activityLevel,
    required this.goalMode,
    required this.primaryGoal,
    required this.secondaryGoalsJson,
    required this.availableEquipmentJson,
    required this.injuryFlagsJson,
    required this.defaultRestSeconds,
    required this.audioCuesEnabled,
    required this.hapticCuesEnabled,
    required this.onboardingCompleted,
    this.dailyCalorieTarget,
    this.dailyProteinG,
    this.dailyCarbsG,
    this.dailyFatG,
    required this.themePreference,
    required this.accentPresetKey,
    this.accentColorHex,
    required this.updatedAt,
    required this.syncStatus,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || displayName != null) {
      map['display_name'] = Variable<String>(displayName);
    }
    if (!nullToAbsent || avatarUrl != null) {
      map['avatar_url'] = Variable<String>(avatarUrl);
    }
    map['unit_system'] = Variable<String>(unitSystem);
    if (!nullToAbsent || heightCm != null) {
      map['height_cm'] = Variable<double>(heightCm);
    }
    if (!nullToAbsent || weightKg != null) {
      map['weight_kg'] = Variable<double>(weightKg);
    }
    map['age'] = Variable<int>(age);
    map['sex'] = Variable<String>(sex);
    map['activity_level'] = Variable<String>(activityLevel);
    map['goal_mode'] = Variable<String>(goalMode);
    map['primary_goal'] = Variable<String>(primaryGoal);
    map['secondary_goals_json'] = Variable<String>(secondaryGoalsJson);
    map['available_equipment_json'] = Variable<String>(availableEquipmentJson);
    map['injury_flags_json'] = Variable<String>(injuryFlagsJson);
    map['default_rest_seconds'] = Variable<int>(defaultRestSeconds);
    map['audio_cues_enabled'] = Variable<bool>(audioCuesEnabled);
    map['haptic_cues_enabled'] = Variable<bool>(hapticCuesEnabled);
    map['onboarding_completed'] = Variable<bool>(onboardingCompleted);
    if (!nullToAbsent || dailyCalorieTarget != null) {
      map['daily_calorie_target'] = Variable<int>(dailyCalorieTarget);
    }
    if (!nullToAbsent || dailyProteinG != null) {
      map['daily_protein_g'] = Variable<int>(dailyProteinG);
    }
    if (!nullToAbsent || dailyCarbsG != null) {
      map['daily_carbs_g'] = Variable<int>(dailyCarbsG);
    }
    if (!nullToAbsent || dailyFatG != null) {
      map['daily_fat_g'] = Variable<int>(dailyFatG);
    }
    map['theme_preference'] = Variable<String>(themePreference);
    map['accent_preset_key'] = Variable<String>(accentPresetKey);
    if (!nullToAbsent || accentColorHex != null) {
      map['accent_color_hex'] = Variable<String>(accentColorHex);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['sync_status'] = Variable<String>(syncStatus);
    return map;
  }

  CachedProfilesCompanion toCompanion(bool nullToAbsent) {
    return CachedProfilesCompanion(
      id: Value(id),
      displayName: displayName == null && nullToAbsent
          ? const Value.absent()
          : Value(displayName),
      avatarUrl: avatarUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(avatarUrl),
      unitSystem: Value(unitSystem),
      heightCm: heightCm == null && nullToAbsent
          ? const Value.absent()
          : Value(heightCm),
      weightKg: weightKg == null && nullToAbsent
          ? const Value.absent()
          : Value(weightKg),
      age: Value(age),
      sex: Value(sex),
      activityLevel: Value(activityLevel),
      goalMode: Value(goalMode),
      primaryGoal: Value(primaryGoal),
      secondaryGoalsJson: Value(secondaryGoalsJson),
      availableEquipmentJson: Value(availableEquipmentJson),
      injuryFlagsJson: Value(injuryFlagsJson),
      defaultRestSeconds: Value(defaultRestSeconds),
      audioCuesEnabled: Value(audioCuesEnabled),
      hapticCuesEnabled: Value(hapticCuesEnabled),
      onboardingCompleted: Value(onboardingCompleted),
      dailyCalorieTarget: dailyCalorieTarget == null && nullToAbsent
          ? const Value.absent()
          : Value(dailyCalorieTarget),
      dailyProteinG: dailyProteinG == null && nullToAbsent
          ? const Value.absent()
          : Value(dailyProteinG),
      dailyCarbsG: dailyCarbsG == null && nullToAbsent
          ? const Value.absent()
          : Value(dailyCarbsG),
      dailyFatG: dailyFatG == null && nullToAbsent
          ? const Value.absent()
          : Value(dailyFatG),
      themePreference: Value(themePreference),
      accentPresetKey: Value(accentPresetKey),
      accentColorHex: accentColorHex == null && nullToAbsent
          ? const Value.absent()
          : Value(accentColorHex),
      updatedAt: Value(updatedAt),
      syncStatus: Value(syncStatus),
    );
  }

  factory CachedProfile.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedProfile(
      id: serializer.fromJson<String>(json['id']),
      displayName: serializer.fromJson<String?>(json['displayName']),
      avatarUrl: serializer.fromJson<String?>(json['avatarUrl']),
      unitSystem: serializer.fromJson<String>(json['unitSystem']),
      heightCm: serializer.fromJson<double?>(json['heightCm']),
      weightKg: serializer.fromJson<double?>(json['weightKg']),
      age: serializer.fromJson<int>(json['age']),
      sex: serializer.fromJson<String>(json['sex']),
      activityLevel: serializer.fromJson<String>(json['activityLevel']),
      goalMode: serializer.fromJson<String>(json['goalMode']),
      primaryGoal: serializer.fromJson<String>(json['primaryGoal']),
      secondaryGoalsJson: serializer.fromJson<String>(
        json['secondaryGoalsJson'],
      ),
      availableEquipmentJson: serializer.fromJson<String>(
        json['availableEquipmentJson'],
      ),
      injuryFlagsJson: serializer.fromJson<String>(json['injuryFlagsJson']),
      defaultRestSeconds: serializer.fromJson<int>(json['defaultRestSeconds']),
      audioCuesEnabled: serializer.fromJson<bool>(json['audioCuesEnabled']),
      hapticCuesEnabled: serializer.fromJson<bool>(json['hapticCuesEnabled']),
      onboardingCompleted: serializer.fromJson<bool>(
        json['onboardingCompleted'],
      ),
      dailyCalorieTarget: serializer.fromJson<int?>(json['dailyCalorieTarget']),
      dailyProteinG: serializer.fromJson<int?>(json['dailyProteinG']),
      dailyCarbsG: serializer.fromJson<int?>(json['dailyCarbsG']),
      dailyFatG: serializer.fromJson<int?>(json['dailyFatG']),
      themePreference: serializer.fromJson<String>(json['themePreference']),
      accentPresetKey: serializer.fromJson<String>(json['accentPresetKey']),
      accentColorHex: serializer.fromJson<String?>(json['accentColorHex']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'displayName': serializer.toJson<String?>(displayName),
      'avatarUrl': serializer.toJson<String?>(avatarUrl),
      'unitSystem': serializer.toJson<String>(unitSystem),
      'heightCm': serializer.toJson<double?>(heightCm),
      'weightKg': serializer.toJson<double?>(weightKg),
      'age': serializer.toJson<int>(age),
      'sex': serializer.toJson<String>(sex),
      'activityLevel': serializer.toJson<String>(activityLevel),
      'goalMode': serializer.toJson<String>(goalMode),
      'primaryGoal': serializer.toJson<String>(primaryGoal),
      'secondaryGoalsJson': serializer.toJson<String>(secondaryGoalsJson),
      'availableEquipmentJson': serializer.toJson<String>(
        availableEquipmentJson,
      ),
      'injuryFlagsJson': serializer.toJson<String>(injuryFlagsJson),
      'defaultRestSeconds': serializer.toJson<int>(defaultRestSeconds),
      'audioCuesEnabled': serializer.toJson<bool>(audioCuesEnabled),
      'hapticCuesEnabled': serializer.toJson<bool>(hapticCuesEnabled),
      'onboardingCompleted': serializer.toJson<bool>(onboardingCompleted),
      'dailyCalorieTarget': serializer.toJson<int?>(dailyCalorieTarget),
      'dailyProteinG': serializer.toJson<int?>(dailyProteinG),
      'dailyCarbsG': serializer.toJson<int?>(dailyCarbsG),
      'dailyFatG': serializer.toJson<int?>(dailyFatG),
      'themePreference': serializer.toJson<String>(themePreference),
      'accentPresetKey': serializer.toJson<String>(accentPresetKey),
      'accentColorHex': serializer.toJson<String?>(accentColorHex),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'syncStatus': serializer.toJson<String>(syncStatus),
    };
  }

  CachedProfile copyWith({
    String? id,
    Value<String?> displayName = const Value.absent(),
    Value<String?> avatarUrl = const Value.absent(),
    String? unitSystem,
    Value<double?> heightCm = const Value.absent(),
    Value<double?> weightKg = const Value.absent(),
    int? age,
    String? sex,
    String? activityLevel,
    String? goalMode,
    String? primaryGoal,
    String? secondaryGoalsJson,
    String? availableEquipmentJson,
    String? injuryFlagsJson,
    int? defaultRestSeconds,
    bool? audioCuesEnabled,
    bool? hapticCuesEnabled,
    bool? onboardingCompleted,
    Value<int?> dailyCalorieTarget = const Value.absent(),
    Value<int?> dailyProteinG = const Value.absent(),
    Value<int?> dailyCarbsG = const Value.absent(),
    Value<int?> dailyFatG = const Value.absent(),
    String? themePreference,
    String? accentPresetKey,
    Value<String?> accentColorHex = const Value.absent(),
    DateTime? updatedAt,
    String? syncStatus,
  }) => CachedProfile(
    id: id ?? this.id,
    displayName: displayName.present ? displayName.value : this.displayName,
    avatarUrl: avatarUrl.present ? avatarUrl.value : this.avatarUrl,
    unitSystem: unitSystem ?? this.unitSystem,
    heightCm: heightCm.present ? heightCm.value : this.heightCm,
    weightKg: weightKg.present ? weightKg.value : this.weightKg,
    age: age ?? this.age,
    sex: sex ?? this.sex,
    activityLevel: activityLevel ?? this.activityLevel,
    goalMode: goalMode ?? this.goalMode,
    primaryGoal: primaryGoal ?? this.primaryGoal,
    secondaryGoalsJson: secondaryGoalsJson ?? this.secondaryGoalsJson,
    availableEquipmentJson:
        availableEquipmentJson ?? this.availableEquipmentJson,
    injuryFlagsJson: injuryFlagsJson ?? this.injuryFlagsJson,
    defaultRestSeconds: defaultRestSeconds ?? this.defaultRestSeconds,
    audioCuesEnabled: audioCuesEnabled ?? this.audioCuesEnabled,
    hapticCuesEnabled: hapticCuesEnabled ?? this.hapticCuesEnabled,
    onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
    dailyCalorieTarget: dailyCalorieTarget.present
        ? dailyCalorieTarget.value
        : this.dailyCalorieTarget,
    dailyProteinG: dailyProteinG.present
        ? dailyProteinG.value
        : this.dailyProteinG,
    dailyCarbsG: dailyCarbsG.present ? dailyCarbsG.value : this.dailyCarbsG,
    dailyFatG: dailyFatG.present ? dailyFatG.value : this.dailyFatG,
    themePreference: themePreference ?? this.themePreference,
    accentPresetKey: accentPresetKey ?? this.accentPresetKey,
    accentColorHex: accentColorHex.present
        ? accentColorHex.value
        : this.accentColorHex,
    updatedAt: updatedAt ?? this.updatedAt,
    syncStatus: syncStatus ?? this.syncStatus,
  );
  CachedProfile copyWithCompanion(CachedProfilesCompanion data) {
    return CachedProfile(
      id: data.id.present ? data.id.value : this.id,
      displayName: data.displayName.present
          ? data.displayName.value
          : this.displayName,
      avatarUrl: data.avatarUrl.present ? data.avatarUrl.value : this.avatarUrl,
      unitSystem: data.unitSystem.present
          ? data.unitSystem.value
          : this.unitSystem,
      heightCm: data.heightCm.present ? data.heightCm.value : this.heightCm,
      weightKg: data.weightKg.present ? data.weightKg.value : this.weightKg,
      age: data.age.present ? data.age.value : this.age,
      sex: data.sex.present ? data.sex.value : this.sex,
      activityLevel: data.activityLevel.present
          ? data.activityLevel.value
          : this.activityLevel,
      goalMode: data.goalMode.present ? data.goalMode.value : this.goalMode,
      primaryGoal: data.primaryGoal.present
          ? data.primaryGoal.value
          : this.primaryGoal,
      secondaryGoalsJson: data.secondaryGoalsJson.present
          ? data.secondaryGoalsJson.value
          : this.secondaryGoalsJson,
      availableEquipmentJson: data.availableEquipmentJson.present
          ? data.availableEquipmentJson.value
          : this.availableEquipmentJson,
      injuryFlagsJson: data.injuryFlagsJson.present
          ? data.injuryFlagsJson.value
          : this.injuryFlagsJson,
      defaultRestSeconds: data.defaultRestSeconds.present
          ? data.defaultRestSeconds.value
          : this.defaultRestSeconds,
      audioCuesEnabled: data.audioCuesEnabled.present
          ? data.audioCuesEnabled.value
          : this.audioCuesEnabled,
      hapticCuesEnabled: data.hapticCuesEnabled.present
          ? data.hapticCuesEnabled.value
          : this.hapticCuesEnabled,
      onboardingCompleted: data.onboardingCompleted.present
          ? data.onboardingCompleted.value
          : this.onboardingCompleted,
      dailyCalorieTarget: data.dailyCalorieTarget.present
          ? data.dailyCalorieTarget.value
          : this.dailyCalorieTarget,
      dailyProteinG: data.dailyProteinG.present
          ? data.dailyProteinG.value
          : this.dailyProteinG,
      dailyCarbsG: data.dailyCarbsG.present
          ? data.dailyCarbsG.value
          : this.dailyCarbsG,
      dailyFatG: data.dailyFatG.present ? data.dailyFatG.value : this.dailyFatG,
      themePreference: data.themePreference.present
          ? data.themePreference.value
          : this.themePreference,
      accentPresetKey: data.accentPresetKey.present
          ? data.accentPresetKey.value
          : this.accentPresetKey,
      accentColorHex: data.accentColorHex.present
          ? data.accentColorHex.value
          : this.accentColorHex,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedProfile(')
          ..write('id: $id, ')
          ..write('displayName: $displayName, ')
          ..write('avatarUrl: $avatarUrl, ')
          ..write('unitSystem: $unitSystem, ')
          ..write('heightCm: $heightCm, ')
          ..write('weightKg: $weightKg, ')
          ..write('age: $age, ')
          ..write('sex: $sex, ')
          ..write('activityLevel: $activityLevel, ')
          ..write('goalMode: $goalMode, ')
          ..write('primaryGoal: $primaryGoal, ')
          ..write('secondaryGoalsJson: $secondaryGoalsJson, ')
          ..write('availableEquipmentJson: $availableEquipmentJson, ')
          ..write('injuryFlagsJson: $injuryFlagsJson, ')
          ..write('defaultRestSeconds: $defaultRestSeconds, ')
          ..write('audioCuesEnabled: $audioCuesEnabled, ')
          ..write('hapticCuesEnabled: $hapticCuesEnabled, ')
          ..write('onboardingCompleted: $onboardingCompleted, ')
          ..write('dailyCalorieTarget: $dailyCalorieTarget, ')
          ..write('dailyProteinG: $dailyProteinG, ')
          ..write('dailyCarbsG: $dailyCarbsG, ')
          ..write('dailyFatG: $dailyFatG, ')
          ..write('themePreference: $themePreference, ')
          ..write('accentPresetKey: $accentPresetKey, ')
          ..write('accentColorHex: $accentColorHex, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    displayName,
    avatarUrl,
    unitSystem,
    heightCm,
    weightKg,
    age,
    sex,
    activityLevel,
    goalMode,
    primaryGoal,
    secondaryGoalsJson,
    availableEquipmentJson,
    injuryFlagsJson,
    defaultRestSeconds,
    audioCuesEnabled,
    hapticCuesEnabled,
    onboardingCompleted,
    dailyCalorieTarget,
    dailyProteinG,
    dailyCarbsG,
    dailyFatG,
    themePreference,
    accentPresetKey,
    accentColorHex,
    updatedAt,
    syncStatus,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedProfile &&
          other.id == this.id &&
          other.displayName == this.displayName &&
          other.avatarUrl == this.avatarUrl &&
          other.unitSystem == this.unitSystem &&
          other.heightCm == this.heightCm &&
          other.weightKg == this.weightKg &&
          other.age == this.age &&
          other.sex == this.sex &&
          other.activityLevel == this.activityLevel &&
          other.goalMode == this.goalMode &&
          other.primaryGoal == this.primaryGoal &&
          other.secondaryGoalsJson == this.secondaryGoalsJson &&
          other.availableEquipmentJson == this.availableEquipmentJson &&
          other.injuryFlagsJson == this.injuryFlagsJson &&
          other.defaultRestSeconds == this.defaultRestSeconds &&
          other.audioCuesEnabled == this.audioCuesEnabled &&
          other.hapticCuesEnabled == this.hapticCuesEnabled &&
          other.onboardingCompleted == this.onboardingCompleted &&
          other.dailyCalorieTarget == this.dailyCalorieTarget &&
          other.dailyProteinG == this.dailyProteinG &&
          other.dailyCarbsG == this.dailyCarbsG &&
          other.dailyFatG == this.dailyFatG &&
          other.themePreference == this.themePreference &&
          other.accentPresetKey == this.accentPresetKey &&
          other.accentColorHex == this.accentColorHex &&
          other.updatedAt == this.updatedAt &&
          other.syncStatus == this.syncStatus);
}

class CachedProfilesCompanion extends UpdateCompanion<CachedProfile> {
  final Value<String> id;
  final Value<String?> displayName;
  final Value<String?> avatarUrl;
  final Value<String> unitSystem;
  final Value<double?> heightCm;
  final Value<double?> weightKg;
  final Value<int> age;
  final Value<String> sex;
  final Value<String> activityLevel;
  final Value<String> goalMode;
  final Value<String> primaryGoal;
  final Value<String> secondaryGoalsJson;
  final Value<String> availableEquipmentJson;
  final Value<String> injuryFlagsJson;
  final Value<int> defaultRestSeconds;
  final Value<bool> audioCuesEnabled;
  final Value<bool> hapticCuesEnabled;
  final Value<bool> onboardingCompleted;
  final Value<int?> dailyCalorieTarget;
  final Value<int?> dailyProteinG;
  final Value<int?> dailyCarbsG;
  final Value<int?> dailyFatG;
  final Value<String> themePreference;
  final Value<String> accentPresetKey;
  final Value<String?> accentColorHex;
  final Value<DateTime> updatedAt;
  final Value<String> syncStatus;
  final Value<int> rowid;
  const CachedProfilesCompanion({
    this.id = const Value.absent(),
    this.displayName = const Value.absent(),
    this.avatarUrl = const Value.absent(),
    this.unitSystem = const Value.absent(),
    this.heightCm = const Value.absent(),
    this.weightKg = const Value.absent(),
    this.age = const Value.absent(),
    this.sex = const Value.absent(),
    this.activityLevel = const Value.absent(),
    this.goalMode = const Value.absent(),
    this.primaryGoal = const Value.absent(),
    this.secondaryGoalsJson = const Value.absent(),
    this.availableEquipmentJson = const Value.absent(),
    this.injuryFlagsJson = const Value.absent(),
    this.defaultRestSeconds = const Value.absent(),
    this.audioCuesEnabled = const Value.absent(),
    this.hapticCuesEnabled = const Value.absent(),
    this.onboardingCompleted = const Value.absent(),
    this.dailyCalorieTarget = const Value.absent(),
    this.dailyProteinG = const Value.absent(),
    this.dailyCarbsG = const Value.absent(),
    this.dailyFatG = const Value.absent(),
    this.themePreference = const Value.absent(),
    this.accentPresetKey = const Value.absent(),
    this.accentColorHex = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedProfilesCompanion.insert({
    required String id,
    this.displayName = const Value.absent(),
    this.avatarUrl = const Value.absent(),
    this.unitSystem = const Value.absent(),
    this.heightCm = const Value.absent(),
    this.weightKg = const Value.absent(),
    this.age = const Value.absent(),
    this.sex = const Value.absent(),
    this.activityLevel = const Value.absent(),
    this.goalMode = const Value.absent(),
    this.primaryGoal = const Value.absent(),
    this.secondaryGoalsJson = const Value.absent(),
    this.availableEquipmentJson = const Value.absent(),
    this.injuryFlagsJson = const Value.absent(),
    this.defaultRestSeconds = const Value.absent(),
    this.audioCuesEnabled = const Value.absent(),
    this.hapticCuesEnabled = const Value.absent(),
    this.onboardingCompleted = const Value.absent(),
    this.dailyCalorieTarget = const Value.absent(),
    this.dailyProteinG = const Value.absent(),
    this.dailyCarbsG = const Value.absent(),
    this.dailyFatG = const Value.absent(),
    this.themePreference = const Value.absent(),
    this.accentPresetKey = const Value.absent(),
    this.accentColorHex = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id);
  static Insertable<CachedProfile> custom({
    Expression<String>? id,
    Expression<String>? displayName,
    Expression<String>? avatarUrl,
    Expression<String>? unitSystem,
    Expression<double>? heightCm,
    Expression<double>? weightKg,
    Expression<int>? age,
    Expression<String>? sex,
    Expression<String>? activityLevel,
    Expression<String>? goalMode,
    Expression<String>? primaryGoal,
    Expression<String>? secondaryGoalsJson,
    Expression<String>? availableEquipmentJson,
    Expression<String>? injuryFlagsJson,
    Expression<int>? defaultRestSeconds,
    Expression<bool>? audioCuesEnabled,
    Expression<bool>? hapticCuesEnabled,
    Expression<bool>? onboardingCompleted,
    Expression<int>? dailyCalorieTarget,
    Expression<int>? dailyProteinG,
    Expression<int>? dailyCarbsG,
    Expression<int>? dailyFatG,
    Expression<String>? themePreference,
    Expression<String>? accentPresetKey,
    Expression<String>? accentColorHex,
    Expression<DateTime>? updatedAt,
    Expression<String>? syncStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (displayName != null) 'display_name': displayName,
      if (avatarUrl != null) 'avatar_url': avatarUrl,
      if (unitSystem != null) 'unit_system': unitSystem,
      if (heightCm != null) 'height_cm': heightCm,
      if (weightKg != null) 'weight_kg': weightKg,
      if (age != null) 'age': age,
      if (sex != null) 'sex': sex,
      if (activityLevel != null) 'activity_level': activityLevel,
      if (goalMode != null) 'goal_mode': goalMode,
      if (primaryGoal != null) 'primary_goal': primaryGoal,
      if (secondaryGoalsJson != null)
        'secondary_goals_json': secondaryGoalsJson,
      if (availableEquipmentJson != null)
        'available_equipment_json': availableEquipmentJson,
      if (injuryFlagsJson != null) 'injury_flags_json': injuryFlagsJson,
      if (defaultRestSeconds != null)
        'default_rest_seconds': defaultRestSeconds,
      if (audioCuesEnabled != null) 'audio_cues_enabled': audioCuesEnabled,
      if (hapticCuesEnabled != null) 'haptic_cues_enabled': hapticCuesEnabled,
      if (onboardingCompleted != null)
        'onboarding_completed': onboardingCompleted,
      if (dailyCalorieTarget != null)
        'daily_calorie_target': dailyCalorieTarget,
      if (dailyProteinG != null) 'daily_protein_g': dailyProteinG,
      if (dailyCarbsG != null) 'daily_carbs_g': dailyCarbsG,
      if (dailyFatG != null) 'daily_fat_g': dailyFatG,
      if (themePreference != null) 'theme_preference': themePreference,
      if (accentPresetKey != null) 'accent_preset_key': accentPresetKey,
      if (accentColorHex != null) 'accent_color_hex': accentColorHex,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedProfilesCompanion copyWith({
    Value<String>? id,
    Value<String?>? displayName,
    Value<String?>? avatarUrl,
    Value<String>? unitSystem,
    Value<double?>? heightCm,
    Value<double?>? weightKg,
    Value<int>? age,
    Value<String>? sex,
    Value<String>? activityLevel,
    Value<String>? goalMode,
    Value<String>? primaryGoal,
    Value<String>? secondaryGoalsJson,
    Value<String>? availableEquipmentJson,
    Value<String>? injuryFlagsJson,
    Value<int>? defaultRestSeconds,
    Value<bool>? audioCuesEnabled,
    Value<bool>? hapticCuesEnabled,
    Value<bool>? onboardingCompleted,
    Value<int?>? dailyCalorieTarget,
    Value<int?>? dailyProteinG,
    Value<int?>? dailyCarbsG,
    Value<int?>? dailyFatG,
    Value<String>? themePreference,
    Value<String>? accentPresetKey,
    Value<String?>? accentColorHex,
    Value<DateTime>? updatedAt,
    Value<String>? syncStatus,
    Value<int>? rowid,
  }) {
    return CachedProfilesCompanion(
      id: id ?? this.id,
      displayName: displayName ?? this.displayName,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      unitSystem: unitSystem ?? this.unitSystem,
      heightCm: heightCm ?? this.heightCm,
      weightKg: weightKg ?? this.weightKg,
      age: age ?? this.age,
      sex: sex ?? this.sex,
      activityLevel: activityLevel ?? this.activityLevel,
      goalMode: goalMode ?? this.goalMode,
      primaryGoal: primaryGoal ?? this.primaryGoal,
      secondaryGoalsJson: secondaryGoalsJson ?? this.secondaryGoalsJson,
      availableEquipmentJson:
          availableEquipmentJson ?? this.availableEquipmentJson,
      injuryFlagsJson: injuryFlagsJson ?? this.injuryFlagsJson,
      defaultRestSeconds: defaultRestSeconds ?? this.defaultRestSeconds,
      audioCuesEnabled: audioCuesEnabled ?? this.audioCuesEnabled,
      hapticCuesEnabled: hapticCuesEnabled ?? this.hapticCuesEnabled,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      dailyCalorieTarget: dailyCalorieTarget ?? this.dailyCalorieTarget,
      dailyProteinG: dailyProteinG ?? this.dailyProteinG,
      dailyCarbsG: dailyCarbsG ?? this.dailyCarbsG,
      dailyFatG: dailyFatG ?? this.dailyFatG,
      themePreference: themePreference ?? this.themePreference,
      accentPresetKey: accentPresetKey ?? this.accentPresetKey,
      accentColorHex: accentColorHex ?? this.accentColorHex,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (displayName.present) {
      map['display_name'] = Variable<String>(displayName.value);
    }
    if (avatarUrl.present) {
      map['avatar_url'] = Variable<String>(avatarUrl.value);
    }
    if (unitSystem.present) {
      map['unit_system'] = Variable<String>(unitSystem.value);
    }
    if (heightCm.present) {
      map['height_cm'] = Variable<double>(heightCm.value);
    }
    if (weightKg.present) {
      map['weight_kg'] = Variable<double>(weightKg.value);
    }
    if (age.present) {
      map['age'] = Variable<int>(age.value);
    }
    if (sex.present) {
      map['sex'] = Variable<String>(sex.value);
    }
    if (activityLevel.present) {
      map['activity_level'] = Variable<String>(activityLevel.value);
    }
    if (goalMode.present) {
      map['goal_mode'] = Variable<String>(goalMode.value);
    }
    if (primaryGoal.present) {
      map['primary_goal'] = Variable<String>(primaryGoal.value);
    }
    if (secondaryGoalsJson.present) {
      map['secondary_goals_json'] = Variable<String>(secondaryGoalsJson.value);
    }
    if (availableEquipmentJson.present) {
      map['available_equipment_json'] = Variable<String>(
        availableEquipmentJson.value,
      );
    }
    if (injuryFlagsJson.present) {
      map['injury_flags_json'] = Variable<String>(injuryFlagsJson.value);
    }
    if (defaultRestSeconds.present) {
      map['default_rest_seconds'] = Variable<int>(defaultRestSeconds.value);
    }
    if (audioCuesEnabled.present) {
      map['audio_cues_enabled'] = Variable<bool>(audioCuesEnabled.value);
    }
    if (hapticCuesEnabled.present) {
      map['haptic_cues_enabled'] = Variable<bool>(hapticCuesEnabled.value);
    }
    if (onboardingCompleted.present) {
      map['onboarding_completed'] = Variable<bool>(onboardingCompleted.value);
    }
    if (dailyCalorieTarget.present) {
      map['daily_calorie_target'] = Variable<int>(dailyCalorieTarget.value);
    }
    if (dailyProteinG.present) {
      map['daily_protein_g'] = Variable<int>(dailyProteinG.value);
    }
    if (dailyCarbsG.present) {
      map['daily_carbs_g'] = Variable<int>(dailyCarbsG.value);
    }
    if (dailyFatG.present) {
      map['daily_fat_g'] = Variable<int>(dailyFatG.value);
    }
    if (themePreference.present) {
      map['theme_preference'] = Variable<String>(themePreference.value);
    }
    if (accentPresetKey.present) {
      map['accent_preset_key'] = Variable<String>(accentPresetKey.value);
    }
    if (accentColorHex.present) {
      map['accent_color_hex'] = Variable<String>(accentColorHex.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedProfilesCompanion(')
          ..write('id: $id, ')
          ..write('displayName: $displayName, ')
          ..write('avatarUrl: $avatarUrl, ')
          ..write('unitSystem: $unitSystem, ')
          ..write('heightCm: $heightCm, ')
          ..write('weightKg: $weightKg, ')
          ..write('age: $age, ')
          ..write('sex: $sex, ')
          ..write('activityLevel: $activityLevel, ')
          ..write('goalMode: $goalMode, ')
          ..write('primaryGoal: $primaryGoal, ')
          ..write('secondaryGoalsJson: $secondaryGoalsJson, ')
          ..write('availableEquipmentJson: $availableEquipmentJson, ')
          ..write('injuryFlagsJson: $injuryFlagsJson, ')
          ..write('defaultRestSeconds: $defaultRestSeconds, ')
          ..write('audioCuesEnabled: $audioCuesEnabled, ')
          ..write('hapticCuesEnabled: $hapticCuesEnabled, ')
          ..write('onboardingCompleted: $onboardingCompleted, ')
          ..write('dailyCalorieTarget: $dailyCalorieTarget, ')
          ..write('dailyProteinG: $dailyProteinG, ')
          ..write('dailyCarbsG: $dailyCarbsG, ')
          ..write('dailyFatG: $dailyFatG, ')
          ..write('themePreference: $themePreference, ')
          ..write('accentPresetKey: $accentPresetKey, ')
          ..write('accentColorHex: $accentColorHex, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedExercisesTable extends CachedExercises
    with TableInfo<$CachedExercisesTable, CachedExercise> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedExercisesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _wgerIdMeta = const VerificationMeta('wgerId');
  @override
  late final GeneratedColumn<int> wgerId = GeneratedColumn<int>(
    'wger_id',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _wgerUuidMeta = const VerificationMeta(
    'wgerUuid',
  );
  @override
  late final GeneratedColumn<String> wgerUuid = GeneratedColumn<String>(
    'wger_uuid',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _primaryMusclesJsonMeta =
      const VerificationMeta('primaryMusclesJson');
  @override
  late final GeneratedColumn<String> primaryMusclesJson =
      GeneratedColumn<String>(
        'primary_muscles_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      );
  static const VerificationMeta _secondaryMusclesJsonMeta =
      const VerificationMeta('secondaryMusclesJson');
  @override
  late final GeneratedColumn<String> secondaryMusclesJson =
      GeneratedColumn<String>(
        'secondary_muscles_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      );
  static const VerificationMeta _equipmentJsonMeta = const VerificationMeta(
    'equipmentJson',
  );
  @override
  late final GeneratedColumn<String> equipmentJson = GeneratedColumn<String>(
    'equipment_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _disciplinesJsonMeta = const VerificationMeta(
    'disciplinesJson',
  );
  @override
  late final GeneratedColumn<String> disciplinesJson = GeneratedColumn<String>(
    'disciplines_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('["Athletic"]'),
  );
  static const VerificationMeta _contraindicatedInjuriesJsonMeta =
      const VerificationMeta('contraindicatedInjuriesJson');
  @override
  late final GeneratedColumn<String> contraindicatedInjuriesJson =
      GeneratedColumn<String>(
        'contraindicated_injuries_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      );
  static const VerificationMeta _complexityTierMeta = const VerificationMeta(
    'complexityTier',
  );
  @override
  late final GeneratedColumn<String> complexityTier = GeneratedColumn<String>(
    'complexity_tier',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('foundation'),
  );
  static const VerificationMeta _trackingTypeMeta = const VerificationMeta(
    'trackingType',
  );
  @override
  late final GeneratedColumn<String> trackingType = GeneratedColumn<String>(
    'tracking_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('weighted_reps'),
  );
  static const VerificationMeta _defaultRoundSecondsMeta =
      const VerificationMeta('defaultRoundSeconds');
  @override
  late final GeneratedColumn<int> defaultRoundSeconds = GeneratedColumn<int>(
    'default_round_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(180),
  );
  static const VerificationMeta _demoFramesJsonMeta = const VerificationMeta(
    'demoFramesJson',
  );
  @override
  late final GeneratedColumn<String> demoFramesJson = GeneratedColumn<String>(
    'demo_frames_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _formCuesJsonMeta = const VerificationMeta(
    'formCuesJson',
  );
  @override
  late final GeneratedColumn<String> formCuesJson = GeneratedColumn<String>(
    'form_cues_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _imageUrlMeta = const VerificationMeta(
    'imageUrl',
  );
  @override
  late final GeneratedColumn<String> imageUrl = GeneratedColumn<String>(
    'image_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isCustomMeta = const VerificationMeta(
    'isCustom',
  );
  @override
  late final GeneratedColumn<bool> isCustom = GeneratedColumn<bool>(
    'is_custom',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_custom" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _createdByMeta = const VerificationMeta(
    'createdBy',
  );
  @override
  late final GeneratedColumn<String> createdBy = GeneratedColumn<String>(
    'created_by',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('synced'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    wgerId,
    wgerUuid,
    name,
    description,
    category,
    primaryMusclesJson,
    secondaryMusclesJson,
    equipmentJson,
    disciplinesJson,
    contraindicatedInjuriesJson,
    complexityTier,
    trackingType,
    defaultRoundSeconds,
    demoFramesJson,
    formCuesJson,
    imageUrl,
    isCustom,
    createdBy,
    updatedAt,
    syncStatus,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_exercises';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedExercise> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('wger_id')) {
      context.handle(
        _wgerIdMeta,
        wgerId.isAcceptableOrUnknown(data['wger_id']!, _wgerIdMeta),
      );
    }
    if (data.containsKey('wger_uuid')) {
      context.handle(
        _wgerUuidMeta,
        wgerUuid.isAcceptableOrUnknown(data['wger_uuid']!, _wgerUuidMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('primary_muscles_json')) {
      context.handle(
        _primaryMusclesJsonMeta,
        primaryMusclesJson.isAcceptableOrUnknown(
          data['primary_muscles_json']!,
          _primaryMusclesJsonMeta,
        ),
      );
    }
    if (data.containsKey('secondary_muscles_json')) {
      context.handle(
        _secondaryMusclesJsonMeta,
        secondaryMusclesJson.isAcceptableOrUnknown(
          data['secondary_muscles_json']!,
          _secondaryMusclesJsonMeta,
        ),
      );
    }
    if (data.containsKey('equipment_json')) {
      context.handle(
        _equipmentJsonMeta,
        equipmentJson.isAcceptableOrUnknown(
          data['equipment_json']!,
          _equipmentJsonMeta,
        ),
      );
    }
    if (data.containsKey('disciplines_json')) {
      context.handle(
        _disciplinesJsonMeta,
        disciplinesJson.isAcceptableOrUnknown(
          data['disciplines_json']!,
          _disciplinesJsonMeta,
        ),
      );
    }
    if (data.containsKey('contraindicated_injuries_json')) {
      context.handle(
        _contraindicatedInjuriesJsonMeta,
        contraindicatedInjuriesJson.isAcceptableOrUnknown(
          data['contraindicated_injuries_json']!,
          _contraindicatedInjuriesJsonMeta,
        ),
      );
    }
    if (data.containsKey('complexity_tier')) {
      context.handle(
        _complexityTierMeta,
        complexityTier.isAcceptableOrUnknown(
          data['complexity_tier']!,
          _complexityTierMeta,
        ),
      );
    }
    if (data.containsKey('tracking_type')) {
      context.handle(
        _trackingTypeMeta,
        trackingType.isAcceptableOrUnknown(
          data['tracking_type']!,
          _trackingTypeMeta,
        ),
      );
    }
    if (data.containsKey('default_round_seconds')) {
      context.handle(
        _defaultRoundSecondsMeta,
        defaultRoundSeconds.isAcceptableOrUnknown(
          data['default_round_seconds']!,
          _defaultRoundSecondsMeta,
        ),
      );
    }
    if (data.containsKey('demo_frames_json')) {
      context.handle(
        _demoFramesJsonMeta,
        demoFramesJson.isAcceptableOrUnknown(
          data['demo_frames_json']!,
          _demoFramesJsonMeta,
        ),
      );
    }
    if (data.containsKey('form_cues_json')) {
      context.handle(
        _formCuesJsonMeta,
        formCuesJson.isAcceptableOrUnknown(
          data['form_cues_json']!,
          _formCuesJsonMeta,
        ),
      );
    }
    if (data.containsKey('image_url')) {
      context.handle(
        _imageUrlMeta,
        imageUrl.isAcceptableOrUnknown(data['image_url']!, _imageUrlMeta),
      );
    }
    if (data.containsKey('is_custom')) {
      context.handle(
        _isCustomMeta,
        isCustom.isAcceptableOrUnknown(data['is_custom']!, _isCustomMeta),
      );
    }
    if (data.containsKey('created_by')) {
      context.handle(
        _createdByMeta,
        createdBy.isAcceptableOrUnknown(data['created_by']!, _createdByMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CachedExercise map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedExercise(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      wgerId: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}wger_id'],
      ),
      wgerUuid: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}wger_uuid'],
      ),
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      primaryMusclesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}primary_muscles_json'],
      )!,
      secondaryMusclesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}secondary_muscles_json'],
      )!,
      equipmentJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}equipment_json'],
      )!,
      disciplinesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}disciplines_json'],
      )!,
      contraindicatedInjuriesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}contraindicated_injuries_json'],
      )!,
      complexityTier: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}complexity_tier'],
      )!,
      trackingType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tracking_type'],
      )!,
      defaultRoundSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}default_round_seconds'],
      )!,
      demoFramesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}demo_frames_json'],
      )!,
      formCuesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}form_cues_json'],
      )!,
      imageUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_url'],
      ),
      isCustom: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_custom'],
      )!,
      createdBy: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}created_by'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
    );
  }

  @override
  $CachedExercisesTable createAlias(String alias) {
    return $CachedExercisesTable(attachedDatabase, alias);
  }
}

class CachedExercise extends DataClass implements Insertable<CachedExercise> {
  final String id;
  final int? wgerId;
  final String? wgerUuid;
  final String name;
  final String description;
  final String category;
  final String primaryMusclesJson;
  final String secondaryMusclesJson;
  final String equipmentJson;
  final String disciplinesJson;
  final String contraindicatedInjuriesJson;
  final String complexityTier;
  final String trackingType;
  final int defaultRoundSeconds;
  final String demoFramesJson;
  final String formCuesJson;
  final String? imageUrl;
  final bool isCustom;
  final String? createdBy;
  final DateTime updatedAt;
  final String syncStatus;
  const CachedExercise({
    required this.id,
    this.wgerId,
    this.wgerUuid,
    required this.name,
    required this.description,
    required this.category,
    required this.primaryMusclesJson,
    required this.secondaryMusclesJson,
    required this.equipmentJson,
    required this.disciplinesJson,
    required this.contraindicatedInjuriesJson,
    required this.complexityTier,
    required this.trackingType,
    required this.defaultRoundSeconds,
    required this.demoFramesJson,
    required this.formCuesJson,
    this.imageUrl,
    required this.isCustom,
    this.createdBy,
    required this.updatedAt,
    required this.syncStatus,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    if (!nullToAbsent || wgerId != null) {
      map['wger_id'] = Variable<int>(wgerId);
    }
    if (!nullToAbsent || wgerUuid != null) {
      map['wger_uuid'] = Variable<String>(wgerUuid);
    }
    map['name'] = Variable<String>(name);
    map['description'] = Variable<String>(description);
    map['category'] = Variable<String>(category);
    map['primary_muscles_json'] = Variable<String>(primaryMusclesJson);
    map['secondary_muscles_json'] = Variable<String>(secondaryMusclesJson);
    map['equipment_json'] = Variable<String>(equipmentJson);
    map['disciplines_json'] = Variable<String>(disciplinesJson);
    map['contraindicated_injuries_json'] = Variable<String>(
      contraindicatedInjuriesJson,
    );
    map['complexity_tier'] = Variable<String>(complexityTier);
    map['tracking_type'] = Variable<String>(trackingType);
    map['default_round_seconds'] = Variable<int>(defaultRoundSeconds);
    map['demo_frames_json'] = Variable<String>(demoFramesJson);
    map['form_cues_json'] = Variable<String>(formCuesJson);
    if (!nullToAbsent || imageUrl != null) {
      map['image_url'] = Variable<String>(imageUrl);
    }
    map['is_custom'] = Variable<bool>(isCustom);
    if (!nullToAbsent || createdBy != null) {
      map['created_by'] = Variable<String>(createdBy);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['sync_status'] = Variable<String>(syncStatus);
    return map;
  }

  CachedExercisesCompanion toCompanion(bool nullToAbsent) {
    return CachedExercisesCompanion(
      id: Value(id),
      wgerId: wgerId == null && nullToAbsent
          ? const Value.absent()
          : Value(wgerId),
      wgerUuid: wgerUuid == null && nullToAbsent
          ? const Value.absent()
          : Value(wgerUuid),
      name: Value(name),
      description: Value(description),
      category: Value(category),
      primaryMusclesJson: Value(primaryMusclesJson),
      secondaryMusclesJson: Value(secondaryMusclesJson),
      equipmentJson: Value(equipmentJson),
      disciplinesJson: Value(disciplinesJson),
      contraindicatedInjuriesJson: Value(contraindicatedInjuriesJson),
      complexityTier: Value(complexityTier),
      trackingType: Value(trackingType),
      defaultRoundSeconds: Value(defaultRoundSeconds),
      demoFramesJson: Value(demoFramesJson),
      formCuesJson: Value(formCuesJson),
      imageUrl: imageUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(imageUrl),
      isCustom: Value(isCustom),
      createdBy: createdBy == null && nullToAbsent
          ? const Value.absent()
          : Value(createdBy),
      updatedAt: Value(updatedAt),
      syncStatus: Value(syncStatus),
    );
  }

  factory CachedExercise.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedExercise(
      id: serializer.fromJson<String>(json['id']),
      wgerId: serializer.fromJson<int?>(json['wgerId']),
      wgerUuid: serializer.fromJson<String?>(json['wgerUuid']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String>(json['description']),
      category: serializer.fromJson<String>(json['category']),
      primaryMusclesJson: serializer.fromJson<String>(
        json['primaryMusclesJson'],
      ),
      secondaryMusclesJson: serializer.fromJson<String>(
        json['secondaryMusclesJson'],
      ),
      equipmentJson: serializer.fromJson<String>(json['equipmentJson']),
      disciplinesJson: serializer.fromJson<String>(json['disciplinesJson']),
      contraindicatedInjuriesJson: serializer.fromJson<String>(
        json['contraindicatedInjuriesJson'],
      ),
      complexityTier: serializer.fromJson<String>(json['complexityTier']),
      trackingType: serializer.fromJson<String>(json['trackingType']),
      defaultRoundSeconds: serializer.fromJson<int>(
        json['defaultRoundSeconds'],
      ),
      demoFramesJson: serializer.fromJson<String>(json['demoFramesJson']),
      formCuesJson: serializer.fromJson<String>(json['formCuesJson']),
      imageUrl: serializer.fromJson<String?>(json['imageUrl']),
      isCustom: serializer.fromJson<bool>(json['isCustom']),
      createdBy: serializer.fromJson<String?>(json['createdBy']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'wgerId': serializer.toJson<int?>(wgerId),
      'wgerUuid': serializer.toJson<String?>(wgerUuid),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String>(description),
      'category': serializer.toJson<String>(category),
      'primaryMusclesJson': serializer.toJson<String>(primaryMusclesJson),
      'secondaryMusclesJson': serializer.toJson<String>(secondaryMusclesJson),
      'equipmentJson': serializer.toJson<String>(equipmentJson),
      'disciplinesJson': serializer.toJson<String>(disciplinesJson),
      'contraindicatedInjuriesJson': serializer.toJson<String>(
        contraindicatedInjuriesJson,
      ),
      'complexityTier': serializer.toJson<String>(complexityTier),
      'trackingType': serializer.toJson<String>(trackingType),
      'defaultRoundSeconds': serializer.toJson<int>(defaultRoundSeconds),
      'demoFramesJson': serializer.toJson<String>(demoFramesJson),
      'formCuesJson': serializer.toJson<String>(formCuesJson),
      'imageUrl': serializer.toJson<String?>(imageUrl),
      'isCustom': serializer.toJson<bool>(isCustom),
      'createdBy': serializer.toJson<String?>(createdBy),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'syncStatus': serializer.toJson<String>(syncStatus),
    };
  }

  CachedExercise copyWith({
    String? id,
    Value<int?> wgerId = const Value.absent(),
    Value<String?> wgerUuid = const Value.absent(),
    String? name,
    String? description,
    String? category,
    String? primaryMusclesJson,
    String? secondaryMusclesJson,
    String? equipmentJson,
    String? disciplinesJson,
    String? contraindicatedInjuriesJson,
    String? complexityTier,
    String? trackingType,
    int? defaultRoundSeconds,
    String? demoFramesJson,
    String? formCuesJson,
    Value<String?> imageUrl = const Value.absent(),
    bool? isCustom,
    Value<String?> createdBy = const Value.absent(),
    DateTime? updatedAt,
    String? syncStatus,
  }) => CachedExercise(
    id: id ?? this.id,
    wgerId: wgerId.present ? wgerId.value : this.wgerId,
    wgerUuid: wgerUuid.present ? wgerUuid.value : this.wgerUuid,
    name: name ?? this.name,
    description: description ?? this.description,
    category: category ?? this.category,
    primaryMusclesJson: primaryMusclesJson ?? this.primaryMusclesJson,
    secondaryMusclesJson: secondaryMusclesJson ?? this.secondaryMusclesJson,
    equipmentJson: equipmentJson ?? this.equipmentJson,
    disciplinesJson: disciplinesJson ?? this.disciplinesJson,
    contraindicatedInjuriesJson:
        contraindicatedInjuriesJson ?? this.contraindicatedInjuriesJson,
    complexityTier: complexityTier ?? this.complexityTier,
    trackingType: trackingType ?? this.trackingType,
    defaultRoundSeconds: defaultRoundSeconds ?? this.defaultRoundSeconds,
    demoFramesJson: demoFramesJson ?? this.demoFramesJson,
    formCuesJson: formCuesJson ?? this.formCuesJson,
    imageUrl: imageUrl.present ? imageUrl.value : this.imageUrl,
    isCustom: isCustom ?? this.isCustom,
    createdBy: createdBy.present ? createdBy.value : this.createdBy,
    updatedAt: updatedAt ?? this.updatedAt,
    syncStatus: syncStatus ?? this.syncStatus,
  );
  CachedExercise copyWithCompanion(CachedExercisesCompanion data) {
    return CachedExercise(
      id: data.id.present ? data.id.value : this.id,
      wgerId: data.wgerId.present ? data.wgerId.value : this.wgerId,
      wgerUuid: data.wgerUuid.present ? data.wgerUuid.value : this.wgerUuid,
      name: data.name.present ? data.name.value : this.name,
      description: data.description.present
          ? data.description.value
          : this.description,
      category: data.category.present ? data.category.value : this.category,
      primaryMusclesJson: data.primaryMusclesJson.present
          ? data.primaryMusclesJson.value
          : this.primaryMusclesJson,
      secondaryMusclesJson: data.secondaryMusclesJson.present
          ? data.secondaryMusclesJson.value
          : this.secondaryMusclesJson,
      equipmentJson: data.equipmentJson.present
          ? data.equipmentJson.value
          : this.equipmentJson,
      disciplinesJson: data.disciplinesJson.present
          ? data.disciplinesJson.value
          : this.disciplinesJson,
      contraindicatedInjuriesJson: data.contraindicatedInjuriesJson.present
          ? data.contraindicatedInjuriesJson.value
          : this.contraindicatedInjuriesJson,
      complexityTier: data.complexityTier.present
          ? data.complexityTier.value
          : this.complexityTier,
      trackingType: data.trackingType.present
          ? data.trackingType.value
          : this.trackingType,
      defaultRoundSeconds: data.defaultRoundSeconds.present
          ? data.defaultRoundSeconds.value
          : this.defaultRoundSeconds,
      demoFramesJson: data.demoFramesJson.present
          ? data.demoFramesJson.value
          : this.demoFramesJson,
      formCuesJson: data.formCuesJson.present
          ? data.formCuesJson.value
          : this.formCuesJson,
      imageUrl: data.imageUrl.present ? data.imageUrl.value : this.imageUrl,
      isCustom: data.isCustom.present ? data.isCustom.value : this.isCustom,
      createdBy: data.createdBy.present ? data.createdBy.value : this.createdBy,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedExercise(')
          ..write('id: $id, ')
          ..write('wgerId: $wgerId, ')
          ..write('wgerUuid: $wgerUuid, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('category: $category, ')
          ..write('primaryMusclesJson: $primaryMusclesJson, ')
          ..write('secondaryMusclesJson: $secondaryMusclesJson, ')
          ..write('equipmentJson: $equipmentJson, ')
          ..write('disciplinesJson: $disciplinesJson, ')
          ..write('contraindicatedInjuriesJson: $contraindicatedInjuriesJson, ')
          ..write('complexityTier: $complexityTier, ')
          ..write('trackingType: $trackingType, ')
          ..write('defaultRoundSeconds: $defaultRoundSeconds, ')
          ..write('demoFramesJson: $demoFramesJson, ')
          ..write('formCuesJson: $formCuesJson, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('isCustom: $isCustom, ')
          ..write('createdBy: $createdBy, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hashAll([
    id,
    wgerId,
    wgerUuid,
    name,
    description,
    category,
    primaryMusclesJson,
    secondaryMusclesJson,
    equipmentJson,
    disciplinesJson,
    contraindicatedInjuriesJson,
    complexityTier,
    trackingType,
    defaultRoundSeconds,
    demoFramesJson,
    formCuesJson,
    imageUrl,
    isCustom,
    createdBy,
    updatedAt,
    syncStatus,
  ]);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedExercise &&
          other.id == this.id &&
          other.wgerId == this.wgerId &&
          other.wgerUuid == this.wgerUuid &&
          other.name == this.name &&
          other.description == this.description &&
          other.category == this.category &&
          other.primaryMusclesJson == this.primaryMusclesJson &&
          other.secondaryMusclesJson == this.secondaryMusclesJson &&
          other.equipmentJson == this.equipmentJson &&
          other.disciplinesJson == this.disciplinesJson &&
          other.contraindicatedInjuriesJson ==
              this.contraindicatedInjuriesJson &&
          other.complexityTier == this.complexityTier &&
          other.trackingType == this.trackingType &&
          other.defaultRoundSeconds == this.defaultRoundSeconds &&
          other.demoFramesJson == this.demoFramesJson &&
          other.formCuesJson == this.formCuesJson &&
          other.imageUrl == this.imageUrl &&
          other.isCustom == this.isCustom &&
          other.createdBy == this.createdBy &&
          other.updatedAt == this.updatedAt &&
          other.syncStatus == this.syncStatus);
}

class CachedExercisesCompanion extends UpdateCompanion<CachedExercise> {
  final Value<String> id;
  final Value<int?> wgerId;
  final Value<String?> wgerUuid;
  final Value<String> name;
  final Value<String> description;
  final Value<String> category;
  final Value<String> primaryMusclesJson;
  final Value<String> secondaryMusclesJson;
  final Value<String> equipmentJson;
  final Value<String> disciplinesJson;
  final Value<String> contraindicatedInjuriesJson;
  final Value<String> complexityTier;
  final Value<String> trackingType;
  final Value<int> defaultRoundSeconds;
  final Value<String> demoFramesJson;
  final Value<String> formCuesJson;
  final Value<String?> imageUrl;
  final Value<bool> isCustom;
  final Value<String?> createdBy;
  final Value<DateTime> updatedAt;
  final Value<String> syncStatus;
  final Value<int> rowid;
  const CachedExercisesCompanion({
    this.id = const Value.absent(),
    this.wgerId = const Value.absent(),
    this.wgerUuid = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.category = const Value.absent(),
    this.primaryMusclesJson = const Value.absent(),
    this.secondaryMusclesJson = const Value.absent(),
    this.equipmentJson = const Value.absent(),
    this.disciplinesJson = const Value.absent(),
    this.contraindicatedInjuriesJson = const Value.absent(),
    this.complexityTier = const Value.absent(),
    this.trackingType = const Value.absent(),
    this.defaultRoundSeconds = const Value.absent(),
    this.demoFramesJson = const Value.absent(),
    this.formCuesJson = const Value.absent(),
    this.imageUrl = const Value.absent(),
    this.isCustom = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedExercisesCompanion.insert({
    required String id,
    this.wgerId = const Value.absent(),
    this.wgerUuid = const Value.absent(),
    required String name,
    this.description = const Value.absent(),
    required String category,
    this.primaryMusclesJson = const Value.absent(),
    this.secondaryMusclesJson = const Value.absent(),
    this.equipmentJson = const Value.absent(),
    this.disciplinesJson = const Value.absent(),
    this.contraindicatedInjuriesJson = const Value.absent(),
    this.complexityTier = const Value.absent(),
    this.trackingType = const Value.absent(),
    this.defaultRoundSeconds = const Value.absent(),
    this.demoFramesJson = const Value.absent(),
    this.formCuesJson = const Value.absent(),
    this.imageUrl = const Value.absent(),
    this.isCustom = const Value.absent(),
    this.createdBy = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       name = Value(name),
       category = Value(category);
  static Insertable<CachedExercise> custom({
    Expression<String>? id,
    Expression<int>? wgerId,
    Expression<String>? wgerUuid,
    Expression<String>? name,
    Expression<String>? description,
    Expression<String>? category,
    Expression<String>? primaryMusclesJson,
    Expression<String>? secondaryMusclesJson,
    Expression<String>? equipmentJson,
    Expression<String>? disciplinesJson,
    Expression<String>? contraindicatedInjuriesJson,
    Expression<String>? complexityTier,
    Expression<String>? trackingType,
    Expression<int>? defaultRoundSeconds,
    Expression<String>? demoFramesJson,
    Expression<String>? formCuesJson,
    Expression<String>? imageUrl,
    Expression<bool>? isCustom,
    Expression<String>? createdBy,
    Expression<DateTime>? updatedAt,
    Expression<String>? syncStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (wgerId != null) 'wger_id': wgerId,
      if (wgerUuid != null) 'wger_uuid': wgerUuid,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (category != null) 'category': category,
      if (primaryMusclesJson != null)
        'primary_muscles_json': primaryMusclesJson,
      if (secondaryMusclesJson != null)
        'secondary_muscles_json': secondaryMusclesJson,
      if (equipmentJson != null) 'equipment_json': equipmentJson,
      if (disciplinesJson != null) 'disciplines_json': disciplinesJson,
      if (contraindicatedInjuriesJson != null)
        'contraindicated_injuries_json': contraindicatedInjuriesJson,
      if (complexityTier != null) 'complexity_tier': complexityTier,
      if (trackingType != null) 'tracking_type': trackingType,
      if (defaultRoundSeconds != null)
        'default_round_seconds': defaultRoundSeconds,
      if (demoFramesJson != null) 'demo_frames_json': demoFramesJson,
      if (formCuesJson != null) 'form_cues_json': formCuesJson,
      if (imageUrl != null) 'image_url': imageUrl,
      if (isCustom != null) 'is_custom': isCustom,
      if (createdBy != null) 'created_by': createdBy,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedExercisesCompanion copyWith({
    Value<String>? id,
    Value<int?>? wgerId,
    Value<String?>? wgerUuid,
    Value<String>? name,
    Value<String>? description,
    Value<String>? category,
    Value<String>? primaryMusclesJson,
    Value<String>? secondaryMusclesJson,
    Value<String>? equipmentJson,
    Value<String>? disciplinesJson,
    Value<String>? contraindicatedInjuriesJson,
    Value<String>? complexityTier,
    Value<String>? trackingType,
    Value<int>? defaultRoundSeconds,
    Value<String>? demoFramesJson,
    Value<String>? formCuesJson,
    Value<String?>? imageUrl,
    Value<bool>? isCustom,
    Value<String?>? createdBy,
    Value<DateTime>? updatedAt,
    Value<String>? syncStatus,
    Value<int>? rowid,
  }) {
    return CachedExercisesCompanion(
      id: id ?? this.id,
      wgerId: wgerId ?? this.wgerId,
      wgerUuid: wgerUuid ?? this.wgerUuid,
      name: name ?? this.name,
      description: description ?? this.description,
      category: category ?? this.category,
      primaryMusclesJson: primaryMusclesJson ?? this.primaryMusclesJson,
      secondaryMusclesJson: secondaryMusclesJson ?? this.secondaryMusclesJson,
      equipmentJson: equipmentJson ?? this.equipmentJson,
      disciplinesJson: disciplinesJson ?? this.disciplinesJson,
      contraindicatedInjuriesJson:
          contraindicatedInjuriesJson ?? this.contraindicatedInjuriesJson,
      complexityTier: complexityTier ?? this.complexityTier,
      trackingType: trackingType ?? this.trackingType,
      defaultRoundSeconds: defaultRoundSeconds ?? this.defaultRoundSeconds,
      demoFramesJson: demoFramesJson ?? this.demoFramesJson,
      formCuesJson: formCuesJson ?? this.formCuesJson,
      imageUrl: imageUrl ?? this.imageUrl,
      isCustom: isCustom ?? this.isCustom,
      createdBy: createdBy ?? this.createdBy,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (wgerId.present) {
      map['wger_id'] = Variable<int>(wgerId.value);
    }
    if (wgerUuid.present) {
      map['wger_uuid'] = Variable<String>(wgerUuid.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (primaryMusclesJson.present) {
      map['primary_muscles_json'] = Variable<String>(primaryMusclesJson.value);
    }
    if (secondaryMusclesJson.present) {
      map['secondary_muscles_json'] = Variable<String>(
        secondaryMusclesJson.value,
      );
    }
    if (equipmentJson.present) {
      map['equipment_json'] = Variable<String>(equipmentJson.value);
    }
    if (disciplinesJson.present) {
      map['disciplines_json'] = Variable<String>(disciplinesJson.value);
    }
    if (contraindicatedInjuriesJson.present) {
      map['contraindicated_injuries_json'] = Variable<String>(
        contraindicatedInjuriesJson.value,
      );
    }
    if (complexityTier.present) {
      map['complexity_tier'] = Variable<String>(complexityTier.value);
    }
    if (trackingType.present) {
      map['tracking_type'] = Variable<String>(trackingType.value);
    }
    if (defaultRoundSeconds.present) {
      map['default_round_seconds'] = Variable<int>(defaultRoundSeconds.value);
    }
    if (demoFramesJson.present) {
      map['demo_frames_json'] = Variable<String>(demoFramesJson.value);
    }
    if (formCuesJson.present) {
      map['form_cues_json'] = Variable<String>(formCuesJson.value);
    }
    if (imageUrl.present) {
      map['image_url'] = Variable<String>(imageUrl.value);
    }
    if (isCustom.present) {
      map['is_custom'] = Variable<bool>(isCustom.value);
    }
    if (createdBy.present) {
      map['created_by'] = Variable<String>(createdBy.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedExercisesCompanion(')
          ..write('id: $id, ')
          ..write('wgerId: $wgerId, ')
          ..write('wgerUuid: $wgerUuid, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('category: $category, ')
          ..write('primaryMusclesJson: $primaryMusclesJson, ')
          ..write('secondaryMusclesJson: $secondaryMusclesJson, ')
          ..write('equipmentJson: $equipmentJson, ')
          ..write('disciplinesJson: $disciplinesJson, ')
          ..write('contraindicatedInjuriesJson: $contraindicatedInjuriesJson, ')
          ..write('complexityTier: $complexityTier, ')
          ..write('trackingType: $trackingType, ')
          ..write('defaultRoundSeconds: $defaultRoundSeconds, ')
          ..write('demoFramesJson: $demoFramesJson, ')
          ..write('formCuesJson: $formCuesJson, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('isCustom: $isCustom, ')
          ..write('createdBy: $createdBy, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedAthleteProgramsTable extends CachedAthletePrograms
    with TableInfo<$CachedAthleteProgramsTable, CachedAthleteProgram> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedAthleteProgramsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _slugMeta = const VerificationMeta('slug');
  @override
  late final GeneratedColumn<String> slug = GeneratedColumn<String>(
    'slug',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _athleteNameMeta = const VerificationMeta(
    'athleteName',
  );
  @override
  late final GeneratedColumn<String> athleteName = GeneratedColumn<String>(
    'athlete_name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sportMeta = const VerificationMeta('sport');
  @override
  late final GeneratedColumn<String> sport = GeneratedColumn<String>(
    'sport',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _disciplineMeta = const VerificationMeta(
    'discipline',
  );
  @override
  late final GeneratedColumn<String> discipline = GeneratedColumn<String>(
    'discipline',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('Athletic'),
  );
  static const VerificationMeta _summaryMeta = const VerificationMeta(
    'summary',
  );
  @override
  late final GeneratedColumn<String> summary = GeneratedColumn<String>(
    'summary',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _imageUrlMeta = const VerificationMeta(
    'imageUrl',
  );
  @override
  late final GeneratedColumn<String> imageUrl = GeneratedColumn<String>(
    'image_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _heroImageUrlMeta = const VerificationMeta(
    'heroImageUrl',
  );
  @override
  late final GeneratedColumn<String> heroImageUrl = GeneratedColumn<String>(
    'hero_image_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _durationWeeksMeta = const VerificationMeta(
    'durationWeeks',
  );
  @override
  late final GeneratedColumn<int> durationWeeks = GeneratedColumn<int>(
    'duration_weeks',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _daysPerWeekMeta = const VerificationMeta(
    'daysPerWeek',
  );
  @override
  late final GeneratedColumn<int> daysPerWeek = GeneratedColumn<int>(
    'days_per_week',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _difficultyTierMeta = const VerificationMeta(
    'difficultyTier',
  );
  @override
  late final GeneratedColumn<String> difficultyTier = GeneratedColumn<String>(
    'difficulty_tier',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('amateur'),
  );
  static const VerificationMeta _difficultyMultiplierMeta =
      const VerificationMeta('difficultyMultiplier');
  @override
  late final GeneratedColumn<double> difficultyMultiplier =
      GeneratedColumn<double>(
        'difficulty_multiplier',
        aliasedName,
        false,
        type: DriftSqlType.double,
        requiredDuringInsert: false,
        defaultValue: const Constant(0.85),
      );
  static const VerificationMeta _tierMultipliersJsonMeta =
      const VerificationMeta('tierMultipliersJson');
  @override
  late final GeneratedColumn<String> tierMultipliersJson =
      GeneratedColumn<String>(
        'tier_multipliers_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant(
          '{"rookie":0.65,"amateur":0.85,"pro":1.00}',
        ),
      );
  static const VerificationMeta _restMultipliersJsonMeta =
      const VerificationMeta('restMultipliersJson');
  @override
  late final GeneratedColumn<String> restMultipliersJson =
      GeneratedColumn<String>(
        'rest_multipliers_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant(
          '{"rookie":1.25,"amateur":1.10,"pro":1.00}',
        ),
      );
  static const VerificationMeta _focusTagsJsonMeta = const VerificationMeta(
    'focusTagsJson',
  );
  @override
  late final GeneratedColumn<String> focusTagsJson = GeneratedColumn<String>(
    'focus_tags_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _requiredEquipmentJsonMeta =
      const VerificationMeta('requiredEquipmentJson');
  @override
  late final GeneratedColumn<String> requiredEquipmentJson =
      GeneratedColumn<String>(
        'required_equipment_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      );
  static const VerificationMeta _scheduleTemplateJsonMeta =
      const VerificationMeta('scheduleTemplateJson');
  @override
  late final GeneratedColumn<String> scheduleTemplateJson =
      GeneratedColumn<String>(
        'schedule_template_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      );
  static const VerificationMeta _fuelingSplitJsonMeta = const VerificationMeta(
    'fuelingSplitJson',
  );
  @override
  late final GeneratedColumn<String> fuelingSplitJson = GeneratedColumn<String>(
    'fueling_split_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('{}'),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    slug,
    athleteName,
    title,
    sport,
    discipline,
    summary,
    imageUrl,
    heroImageUrl,
    durationWeeks,
    daysPerWeek,
    difficultyTier,
    difficultyMultiplier,
    tierMultipliersJson,
    restMultipliersJson,
    focusTagsJson,
    requiredEquipmentJson,
    scheduleTemplateJson,
    fuelingSplitJson,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_athlete_programs';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedAthleteProgram> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('slug')) {
      context.handle(
        _slugMeta,
        slug.isAcceptableOrUnknown(data['slug']!, _slugMeta),
      );
    } else if (isInserting) {
      context.missing(_slugMeta);
    }
    if (data.containsKey('athlete_name')) {
      context.handle(
        _athleteNameMeta,
        athleteName.isAcceptableOrUnknown(
          data['athlete_name']!,
          _athleteNameMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_athleteNameMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('sport')) {
      context.handle(
        _sportMeta,
        sport.isAcceptableOrUnknown(data['sport']!, _sportMeta),
      );
    } else if (isInserting) {
      context.missing(_sportMeta);
    }
    if (data.containsKey('discipline')) {
      context.handle(
        _disciplineMeta,
        discipline.isAcceptableOrUnknown(data['discipline']!, _disciplineMeta),
      );
    }
    if (data.containsKey('summary')) {
      context.handle(
        _summaryMeta,
        summary.isAcceptableOrUnknown(data['summary']!, _summaryMeta),
      );
    } else if (isInserting) {
      context.missing(_summaryMeta);
    }
    if (data.containsKey('image_url')) {
      context.handle(
        _imageUrlMeta,
        imageUrl.isAcceptableOrUnknown(data['image_url']!, _imageUrlMeta),
      );
    }
    if (data.containsKey('hero_image_url')) {
      context.handle(
        _heroImageUrlMeta,
        heroImageUrl.isAcceptableOrUnknown(
          data['hero_image_url']!,
          _heroImageUrlMeta,
        ),
      );
    }
    if (data.containsKey('duration_weeks')) {
      context.handle(
        _durationWeeksMeta,
        durationWeeks.isAcceptableOrUnknown(
          data['duration_weeks']!,
          _durationWeeksMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_durationWeeksMeta);
    }
    if (data.containsKey('days_per_week')) {
      context.handle(
        _daysPerWeekMeta,
        daysPerWeek.isAcceptableOrUnknown(
          data['days_per_week']!,
          _daysPerWeekMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_daysPerWeekMeta);
    }
    if (data.containsKey('difficulty_tier')) {
      context.handle(
        _difficultyTierMeta,
        difficultyTier.isAcceptableOrUnknown(
          data['difficulty_tier']!,
          _difficultyTierMeta,
        ),
      );
    }
    if (data.containsKey('difficulty_multiplier')) {
      context.handle(
        _difficultyMultiplierMeta,
        difficultyMultiplier.isAcceptableOrUnknown(
          data['difficulty_multiplier']!,
          _difficultyMultiplierMeta,
        ),
      );
    }
    if (data.containsKey('tier_multipliers_json')) {
      context.handle(
        _tierMultipliersJsonMeta,
        tierMultipliersJson.isAcceptableOrUnknown(
          data['tier_multipliers_json']!,
          _tierMultipliersJsonMeta,
        ),
      );
    }
    if (data.containsKey('rest_multipliers_json')) {
      context.handle(
        _restMultipliersJsonMeta,
        restMultipliersJson.isAcceptableOrUnknown(
          data['rest_multipliers_json']!,
          _restMultipliersJsonMeta,
        ),
      );
    }
    if (data.containsKey('focus_tags_json')) {
      context.handle(
        _focusTagsJsonMeta,
        focusTagsJson.isAcceptableOrUnknown(
          data['focus_tags_json']!,
          _focusTagsJsonMeta,
        ),
      );
    }
    if (data.containsKey('required_equipment_json')) {
      context.handle(
        _requiredEquipmentJsonMeta,
        requiredEquipmentJson.isAcceptableOrUnknown(
          data['required_equipment_json']!,
          _requiredEquipmentJsonMeta,
        ),
      );
    }
    if (data.containsKey('schedule_template_json')) {
      context.handle(
        _scheduleTemplateJsonMeta,
        scheduleTemplateJson.isAcceptableOrUnknown(
          data['schedule_template_json']!,
          _scheduleTemplateJsonMeta,
        ),
      );
    }
    if (data.containsKey('fueling_split_json')) {
      context.handle(
        _fuelingSplitJsonMeta,
        fuelingSplitJson.isAcceptableOrUnknown(
          data['fueling_split_json']!,
          _fuelingSplitJsonMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CachedAthleteProgram map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedAthleteProgram(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      slug: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}slug'],
      )!,
      athleteName: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}athlete_name'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      sport: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sport'],
      )!,
      discipline: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}discipline'],
      )!,
      summary: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}summary'],
      )!,
      imageUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_url'],
      ),
      heroImageUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}hero_image_url'],
      ),
      durationWeeks: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_weeks'],
      )!,
      daysPerWeek: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}days_per_week'],
      )!,
      difficultyTier: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}difficulty_tier'],
      )!,
      difficultyMultiplier: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}difficulty_multiplier'],
      )!,
      tierMultipliersJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}tier_multipliers_json'],
      )!,
      restMultipliersJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}rest_multipliers_json'],
      )!,
      focusTagsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}focus_tags_json'],
      )!,
      requiredEquipmentJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}required_equipment_json'],
      )!,
      scheduleTemplateJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}schedule_template_json'],
      )!,
      fuelingSplitJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}fueling_split_json'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $CachedAthleteProgramsTable createAlias(String alias) {
    return $CachedAthleteProgramsTable(attachedDatabase, alias);
  }
}

class CachedAthleteProgram extends DataClass
    implements Insertable<CachedAthleteProgram> {
  final String id;
  final String slug;
  final String athleteName;
  final String title;
  final String sport;
  final String discipline;
  final String summary;
  final String? imageUrl;
  final String? heroImageUrl;
  final int durationWeeks;
  final int daysPerWeek;
  final String difficultyTier;
  final double difficultyMultiplier;
  final String tierMultipliersJson;
  final String restMultipliersJson;
  final String focusTagsJson;
  final String requiredEquipmentJson;
  final String scheduleTemplateJson;
  final String fuelingSplitJson;
  final DateTime updatedAt;
  const CachedAthleteProgram({
    required this.id,
    required this.slug,
    required this.athleteName,
    required this.title,
    required this.sport,
    required this.discipline,
    required this.summary,
    this.imageUrl,
    this.heroImageUrl,
    required this.durationWeeks,
    required this.daysPerWeek,
    required this.difficultyTier,
    required this.difficultyMultiplier,
    required this.tierMultipliersJson,
    required this.restMultipliersJson,
    required this.focusTagsJson,
    required this.requiredEquipmentJson,
    required this.scheduleTemplateJson,
    required this.fuelingSplitJson,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['slug'] = Variable<String>(slug);
    map['athlete_name'] = Variable<String>(athleteName);
    map['title'] = Variable<String>(title);
    map['sport'] = Variable<String>(sport);
    map['discipline'] = Variable<String>(discipline);
    map['summary'] = Variable<String>(summary);
    if (!nullToAbsent || imageUrl != null) {
      map['image_url'] = Variable<String>(imageUrl);
    }
    if (!nullToAbsent || heroImageUrl != null) {
      map['hero_image_url'] = Variable<String>(heroImageUrl);
    }
    map['duration_weeks'] = Variable<int>(durationWeeks);
    map['days_per_week'] = Variable<int>(daysPerWeek);
    map['difficulty_tier'] = Variable<String>(difficultyTier);
    map['difficulty_multiplier'] = Variable<double>(difficultyMultiplier);
    map['tier_multipliers_json'] = Variable<String>(tierMultipliersJson);
    map['rest_multipliers_json'] = Variable<String>(restMultipliersJson);
    map['focus_tags_json'] = Variable<String>(focusTagsJson);
    map['required_equipment_json'] = Variable<String>(requiredEquipmentJson);
    map['schedule_template_json'] = Variable<String>(scheduleTemplateJson);
    map['fueling_split_json'] = Variable<String>(fuelingSplitJson);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  CachedAthleteProgramsCompanion toCompanion(bool nullToAbsent) {
    return CachedAthleteProgramsCompanion(
      id: Value(id),
      slug: Value(slug),
      athleteName: Value(athleteName),
      title: Value(title),
      sport: Value(sport),
      discipline: Value(discipline),
      summary: Value(summary),
      imageUrl: imageUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(imageUrl),
      heroImageUrl: heroImageUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(heroImageUrl),
      durationWeeks: Value(durationWeeks),
      daysPerWeek: Value(daysPerWeek),
      difficultyTier: Value(difficultyTier),
      difficultyMultiplier: Value(difficultyMultiplier),
      tierMultipliersJson: Value(tierMultipliersJson),
      restMultipliersJson: Value(restMultipliersJson),
      focusTagsJson: Value(focusTagsJson),
      requiredEquipmentJson: Value(requiredEquipmentJson),
      scheduleTemplateJson: Value(scheduleTemplateJson),
      fuelingSplitJson: Value(fuelingSplitJson),
      updatedAt: Value(updatedAt),
    );
  }

  factory CachedAthleteProgram.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedAthleteProgram(
      id: serializer.fromJson<String>(json['id']),
      slug: serializer.fromJson<String>(json['slug']),
      athleteName: serializer.fromJson<String>(json['athleteName']),
      title: serializer.fromJson<String>(json['title']),
      sport: serializer.fromJson<String>(json['sport']),
      discipline: serializer.fromJson<String>(json['discipline']),
      summary: serializer.fromJson<String>(json['summary']),
      imageUrl: serializer.fromJson<String?>(json['imageUrl']),
      heroImageUrl: serializer.fromJson<String?>(json['heroImageUrl']),
      durationWeeks: serializer.fromJson<int>(json['durationWeeks']),
      daysPerWeek: serializer.fromJson<int>(json['daysPerWeek']),
      difficultyTier: serializer.fromJson<String>(json['difficultyTier']),
      difficultyMultiplier: serializer.fromJson<double>(
        json['difficultyMultiplier'],
      ),
      tierMultipliersJson: serializer.fromJson<String>(
        json['tierMultipliersJson'],
      ),
      restMultipliersJson: serializer.fromJson<String>(
        json['restMultipliersJson'],
      ),
      focusTagsJson: serializer.fromJson<String>(json['focusTagsJson']),
      requiredEquipmentJson: serializer.fromJson<String>(
        json['requiredEquipmentJson'],
      ),
      scheduleTemplateJson: serializer.fromJson<String>(
        json['scheduleTemplateJson'],
      ),
      fuelingSplitJson: serializer.fromJson<String>(json['fuelingSplitJson']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'slug': serializer.toJson<String>(slug),
      'athleteName': serializer.toJson<String>(athleteName),
      'title': serializer.toJson<String>(title),
      'sport': serializer.toJson<String>(sport),
      'discipline': serializer.toJson<String>(discipline),
      'summary': serializer.toJson<String>(summary),
      'imageUrl': serializer.toJson<String?>(imageUrl),
      'heroImageUrl': serializer.toJson<String?>(heroImageUrl),
      'durationWeeks': serializer.toJson<int>(durationWeeks),
      'daysPerWeek': serializer.toJson<int>(daysPerWeek),
      'difficultyTier': serializer.toJson<String>(difficultyTier),
      'difficultyMultiplier': serializer.toJson<double>(difficultyMultiplier),
      'tierMultipliersJson': serializer.toJson<String>(tierMultipliersJson),
      'restMultipliersJson': serializer.toJson<String>(restMultipliersJson),
      'focusTagsJson': serializer.toJson<String>(focusTagsJson),
      'requiredEquipmentJson': serializer.toJson<String>(requiredEquipmentJson),
      'scheduleTemplateJson': serializer.toJson<String>(scheduleTemplateJson),
      'fuelingSplitJson': serializer.toJson<String>(fuelingSplitJson),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  CachedAthleteProgram copyWith({
    String? id,
    String? slug,
    String? athleteName,
    String? title,
    String? sport,
    String? discipline,
    String? summary,
    Value<String?> imageUrl = const Value.absent(),
    Value<String?> heroImageUrl = const Value.absent(),
    int? durationWeeks,
    int? daysPerWeek,
    String? difficultyTier,
    double? difficultyMultiplier,
    String? tierMultipliersJson,
    String? restMultipliersJson,
    String? focusTagsJson,
    String? requiredEquipmentJson,
    String? scheduleTemplateJson,
    String? fuelingSplitJson,
    DateTime? updatedAt,
  }) => CachedAthleteProgram(
    id: id ?? this.id,
    slug: slug ?? this.slug,
    athleteName: athleteName ?? this.athleteName,
    title: title ?? this.title,
    sport: sport ?? this.sport,
    discipline: discipline ?? this.discipline,
    summary: summary ?? this.summary,
    imageUrl: imageUrl.present ? imageUrl.value : this.imageUrl,
    heroImageUrl: heroImageUrl.present ? heroImageUrl.value : this.heroImageUrl,
    durationWeeks: durationWeeks ?? this.durationWeeks,
    daysPerWeek: daysPerWeek ?? this.daysPerWeek,
    difficultyTier: difficultyTier ?? this.difficultyTier,
    difficultyMultiplier: difficultyMultiplier ?? this.difficultyMultiplier,
    tierMultipliersJson: tierMultipliersJson ?? this.tierMultipliersJson,
    restMultipliersJson: restMultipliersJson ?? this.restMultipliersJson,
    focusTagsJson: focusTagsJson ?? this.focusTagsJson,
    requiredEquipmentJson: requiredEquipmentJson ?? this.requiredEquipmentJson,
    scheduleTemplateJson: scheduleTemplateJson ?? this.scheduleTemplateJson,
    fuelingSplitJson: fuelingSplitJson ?? this.fuelingSplitJson,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  CachedAthleteProgram copyWithCompanion(CachedAthleteProgramsCompanion data) {
    return CachedAthleteProgram(
      id: data.id.present ? data.id.value : this.id,
      slug: data.slug.present ? data.slug.value : this.slug,
      athleteName: data.athleteName.present
          ? data.athleteName.value
          : this.athleteName,
      title: data.title.present ? data.title.value : this.title,
      sport: data.sport.present ? data.sport.value : this.sport,
      discipline: data.discipline.present
          ? data.discipline.value
          : this.discipline,
      summary: data.summary.present ? data.summary.value : this.summary,
      imageUrl: data.imageUrl.present ? data.imageUrl.value : this.imageUrl,
      heroImageUrl: data.heroImageUrl.present
          ? data.heroImageUrl.value
          : this.heroImageUrl,
      durationWeeks: data.durationWeeks.present
          ? data.durationWeeks.value
          : this.durationWeeks,
      daysPerWeek: data.daysPerWeek.present
          ? data.daysPerWeek.value
          : this.daysPerWeek,
      difficultyTier: data.difficultyTier.present
          ? data.difficultyTier.value
          : this.difficultyTier,
      difficultyMultiplier: data.difficultyMultiplier.present
          ? data.difficultyMultiplier.value
          : this.difficultyMultiplier,
      tierMultipliersJson: data.tierMultipliersJson.present
          ? data.tierMultipliersJson.value
          : this.tierMultipliersJson,
      restMultipliersJson: data.restMultipliersJson.present
          ? data.restMultipliersJson.value
          : this.restMultipliersJson,
      focusTagsJson: data.focusTagsJson.present
          ? data.focusTagsJson.value
          : this.focusTagsJson,
      requiredEquipmentJson: data.requiredEquipmentJson.present
          ? data.requiredEquipmentJson.value
          : this.requiredEquipmentJson,
      scheduleTemplateJson: data.scheduleTemplateJson.present
          ? data.scheduleTemplateJson.value
          : this.scheduleTemplateJson,
      fuelingSplitJson: data.fuelingSplitJson.present
          ? data.fuelingSplitJson.value
          : this.fuelingSplitJson,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedAthleteProgram(')
          ..write('id: $id, ')
          ..write('slug: $slug, ')
          ..write('athleteName: $athleteName, ')
          ..write('title: $title, ')
          ..write('sport: $sport, ')
          ..write('discipline: $discipline, ')
          ..write('summary: $summary, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('heroImageUrl: $heroImageUrl, ')
          ..write('durationWeeks: $durationWeeks, ')
          ..write('daysPerWeek: $daysPerWeek, ')
          ..write('difficultyTier: $difficultyTier, ')
          ..write('difficultyMultiplier: $difficultyMultiplier, ')
          ..write('tierMultipliersJson: $tierMultipliersJson, ')
          ..write('restMultipliersJson: $restMultipliersJson, ')
          ..write('focusTagsJson: $focusTagsJson, ')
          ..write('requiredEquipmentJson: $requiredEquipmentJson, ')
          ..write('scheduleTemplateJson: $scheduleTemplateJson, ')
          ..write('fuelingSplitJson: $fuelingSplitJson, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    slug,
    athleteName,
    title,
    sport,
    discipline,
    summary,
    imageUrl,
    heroImageUrl,
    durationWeeks,
    daysPerWeek,
    difficultyTier,
    difficultyMultiplier,
    tierMultipliersJson,
    restMultipliersJson,
    focusTagsJson,
    requiredEquipmentJson,
    scheduleTemplateJson,
    fuelingSplitJson,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedAthleteProgram &&
          other.id == this.id &&
          other.slug == this.slug &&
          other.athleteName == this.athleteName &&
          other.title == this.title &&
          other.sport == this.sport &&
          other.discipline == this.discipline &&
          other.summary == this.summary &&
          other.imageUrl == this.imageUrl &&
          other.heroImageUrl == this.heroImageUrl &&
          other.durationWeeks == this.durationWeeks &&
          other.daysPerWeek == this.daysPerWeek &&
          other.difficultyTier == this.difficultyTier &&
          other.difficultyMultiplier == this.difficultyMultiplier &&
          other.tierMultipliersJson == this.tierMultipliersJson &&
          other.restMultipliersJson == this.restMultipliersJson &&
          other.focusTagsJson == this.focusTagsJson &&
          other.requiredEquipmentJson == this.requiredEquipmentJson &&
          other.scheduleTemplateJson == this.scheduleTemplateJson &&
          other.fuelingSplitJson == this.fuelingSplitJson &&
          other.updatedAt == this.updatedAt);
}

class CachedAthleteProgramsCompanion
    extends UpdateCompanion<CachedAthleteProgram> {
  final Value<String> id;
  final Value<String> slug;
  final Value<String> athleteName;
  final Value<String> title;
  final Value<String> sport;
  final Value<String> discipline;
  final Value<String> summary;
  final Value<String?> imageUrl;
  final Value<String?> heroImageUrl;
  final Value<int> durationWeeks;
  final Value<int> daysPerWeek;
  final Value<String> difficultyTier;
  final Value<double> difficultyMultiplier;
  final Value<String> tierMultipliersJson;
  final Value<String> restMultipliersJson;
  final Value<String> focusTagsJson;
  final Value<String> requiredEquipmentJson;
  final Value<String> scheduleTemplateJson;
  final Value<String> fuelingSplitJson;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const CachedAthleteProgramsCompanion({
    this.id = const Value.absent(),
    this.slug = const Value.absent(),
    this.athleteName = const Value.absent(),
    this.title = const Value.absent(),
    this.sport = const Value.absent(),
    this.discipline = const Value.absent(),
    this.summary = const Value.absent(),
    this.imageUrl = const Value.absent(),
    this.heroImageUrl = const Value.absent(),
    this.durationWeeks = const Value.absent(),
    this.daysPerWeek = const Value.absent(),
    this.difficultyTier = const Value.absent(),
    this.difficultyMultiplier = const Value.absent(),
    this.tierMultipliersJson = const Value.absent(),
    this.restMultipliersJson = const Value.absent(),
    this.focusTagsJson = const Value.absent(),
    this.requiredEquipmentJson = const Value.absent(),
    this.scheduleTemplateJson = const Value.absent(),
    this.fuelingSplitJson = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedAthleteProgramsCompanion.insert({
    required String id,
    required String slug,
    required String athleteName,
    required String title,
    required String sport,
    this.discipline = const Value.absent(),
    required String summary,
    this.imageUrl = const Value.absent(),
    this.heroImageUrl = const Value.absent(),
    required int durationWeeks,
    required int daysPerWeek,
    this.difficultyTier = const Value.absent(),
    this.difficultyMultiplier = const Value.absent(),
    this.tierMultipliersJson = const Value.absent(),
    this.restMultipliersJson = const Value.absent(),
    this.focusTagsJson = const Value.absent(),
    this.requiredEquipmentJson = const Value.absent(),
    this.scheduleTemplateJson = const Value.absent(),
    this.fuelingSplitJson = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       slug = Value(slug),
       athleteName = Value(athleteName),
       title = Value(title),
       sport = Value(sport),
       summary = Value(summary),
       durationWeeks = Value(durationWeeks),
       daysPerWeek = Value(daysPerWeek);
  static Insertable<CachedAthleteProgram> custom({
    Expression<String>? id,
    Expression<String>? slug,
    Expression<String>? athleteName,
    Expression<String>? title,
    Expression<String>? sport,
    Expression<String>? discipline,
    Expression<String>? summary,
    Expression<String>? imageUrl,
    Expression<String>? heroImageUrl,
    Expression<int>? durationWeeks,
    Expression<int>? daysPerWeek,
    Expression<String>? difficultyTier,
    Expression<double>? difficultyMultiplier,
    Expression<String>? tierMultipliersJson,
    Expression<String>? restMultipliersJson,
    Expression<String>? focusTagsJson,
    Expression<String>? requiredEquipmentJson,
    Expression<String>? scheduleTemplateJson,
    Expression<String>? fuelingSplitJson,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (slug != null) 'slug': slug,
      if (athleteName != null) 'athlete_name': athleteName,
      if (title != null) 'title': title,
      if (sport != null) 'sport': sport,
      if (discipline != null) 'discipline': discipline,
      if (summary != null) 'summary': summary,
      if (imageUrl != null) 'image_url': imageUrl,
      if (heroImageUrl != null) 'hero_image_url': heroImageUrl,
      if (durationWeeks != null) 'duration_weeks': durationWeeks,
      if (daysPerWeek != null) 'days_per_week': daysPerWeek,
      if (difficultyTier != null) 'difficulty_tier': difficultyTier,
      if (difficultyMultiplier != null)
        'difficulty_multiplier': difficultyMultiplier,
      if (tierMultipliersJson != null)
        'tier_multipliers_json': tierMultipliersJson,
      if (restMultipliersJson != null)
        'rest_multipliers_json': restMultipliersJson,
      if (focusTagsJson != null) 'focus_tags_json': focusTagsJson,
      if (requiredEquipmentJson != null)
        'required_equipment_json': requiredEquipmentJson,
      if (scheduleTemplateJson != null)
        'schedule_template_json': scheduleTemplateJson,
      if (fuelingSplitJson != null) 'fueling_split_json': fuelingSplitJson,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedAthleteProgramsCompanion copyWith({
    Value<String>? id,
    Value<String>? slug,
    Value<String>? athleteName,
    Value<String>? title,
    Value<String>? sport,
    Value<String>? discipline,
    Value<String>? summary,
    Value<String?>? imageUrl,
    Value<String?>? heroImageUrl,
    Value<int>? durationWeeks,
    Value<int>? daysPerWeek,
    Value<String>? difficultyTier,
    Value<double>? difficultyMultiplier,
    Value<String>? tierMultipliersJson,
    Value<String>? restMultipliersJson,
    Value<String>? focusTagsJson,
    Value<String>? requiredEquipmentJson,
    Value<String>? scheduleTemplateJson,
    Value<String>? fuelingSplitJson,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return CachedAthleteProgramsCompanion(
      id: id ?? this.id,
      slug: slug ?? this.slug,
      athleteName: athleteName ?? this.athleteName,
      title: title ?? this.title,
      sport: sport ?? this.sport,
      discipline: discipline ?? this.discipline,
      summary: summary ?? this.summary,
      imageUrl: imageUrl ?? this.imageUrl,
      heroImageUrl: heroImageUrl ?? this.heroImageUrl,
      durationWeeks: durationWeeks ?? this.durationWeeks,
      daysPerWeek: daysPerWeek ?? this.daysPerWeek,
      difficultyTier: difficultyTier ?? this.difficultyTier,
      difficultyMultiplier: difficultyMultiplier ?? this.difficultyMultiplier,
      tierMultipliersJson: tierMultipliersJson ?? this.tierMultipliersJson,
      restMultipliersJson: restMultipliersJson ?? this.restMultipliersJson,
      focusTagsJson: focusTagsJson ?? this.focusTagsJson,
      requiredEquipmentJson:
          requiredEquipmentJson ?? this.requiredEquipmentJson,
      scheduleTemplateJson: scheduleTemplateJson ?? this.scheduleTemplateJson,
      fuelingSplitJson: fuelingSplitJson ?? this.fuelingSplitJson,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (slug.present) {
      map['slug'] = Variable<String>(slug.value);
    }
    if (athleteName.present) {
      map['athlete_name'] = Variable<String>(athleteName.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (sport.present) {
      map['sport'] = Variable<String>(sport.value);
    }
    if (discipline.present) {
      map['discipline'] = Variable<String>(discipline.value);
    }
    if (summary.present) {
      map['summary'] = Variable<String>(summary.value);
    }
    if (imageUrl.present) {
      map['image_url'] = Variable<String>(imageUrl.value);
    }
    if (heroImageUrl.present) {
      map['hero_image_url'] = Variable<String>(heroImageUrl.value);
    }
    if (durationWeeks.present) {
      map['duration_weeks'] = Variable<int>(durationWeeks.value);
    }
    if (daysPerWeek.present) {
      map['days_per_week'] = Variable<int>(daysPerWeek.value);
    }
    if (difficultyTier.present) {
      map['difficulty_tier'] = Variable<String>(difficultyTier.value);
    }
    if (difficultyMultiplier.present) {
      map['difficulty_multiplier'] = Variable<double>(
        difficultyMultiplier.value,
      );
    }
    if (tierMultipliersJson.present) {
      map['tier_multipliers_json'] = Variable<String>(
        tierMultipliersJson.value,
      );
    }
    if (restMultipliersJson.present) {
      map['rest_multipliers_json'] = Variable<String>(
        restMultipliersJson.value,
      );
    }
    if (focusTagsJson.present) {
      map['focus_tags_json'] = Variable<String>(focusTagsJson.value);
    }
    if (requiredEquipmentJson.present) {
      map['required_equipment_json'] = Variable<String>(
        requiredEquipmentJson.value,
      );
    }
    if (scheduleTemplateJson.present) {
      map['schedule_template_json'] = Variable<String>(
        scheduleTemplateJson.value,
      );
    }
    if (fuelingSplitJson.present) {
      map['fueling_split_json'] = Variable<String>(fuelingSplitJson.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedAthleteProgramsCompanion(')
          ..write('id: $id, ')
          ..write('slug: $slug, ')
          ..write('athleteName: $athleteName, ')
          ..write('title: $title, ')
          ..write('sport: $sport, ')
          ..write('discipline: $discipline, ')
          ..write('summary: $summary, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('heroImageUrl: $heroImageUrl, ')
          ..write('durationWeeks: $durationWeeks, ')
          ..write('daysPerWeek: $daysPerWeek, ')
          ..write('difficultyTier: $difficultyTier, ')
          ..write('difficultyMultiplier: $difficultyMultiplier, ')
          ..write('tierMultipliersJson: $tierMultipliersJson, ')
          ..write('restMultipliersJson: $restMultipliersJson, ')
          ..write('focusTagsJson: $focusTagsJson, ')
          ..write('requiredEquipmentJson: $requiredEquipmentJson, ')
          ..write('scheduleTemplateJson: $scheduleTemplateJson, ')
          ..write('fuelingSplitJson: $fuelingSplitJson, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedSkillNodesTable extends CachedSkillNodes
    with TableInfo<$CachedSkillNodesTable, CachedSkillNode> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedSkillNodesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _slugMeta = const VerificationMeta('slug');
  @override
  late final GeneratedColumn<String> slug = GeneratedColumn<String>(
    'slug',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _disciplineMeta = const VerificationMeta(
    'discipline',
  );
  @override
  late final GeneratedColumn<String> discipline = GeneratedColumn<String>(
    'discipline',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _branchMeta = const VerificationMeta('branch');
  @override
  late final GeneratedColumn<String> branch = GeneratedColumn<String>(
    'branch',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _tierOrderMeta = const VerificationMeta(
    'tierOrder',
  );
  @override
  late final GeneratedColumn<int> tierOrder = GeneratedColumn<int>(
    'tier_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _parentNodeIdMeta = const VerificationMeta(
    'parentNodeId',
  );
  @override
  late final GeneratedColumn<String> parentNodeId = GeneratedColumn<String>(
    'parent_node_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _exerciseIdMeta = const VerificationMeta(
    'exerciseId',
  );
  @override
  late final GeneratedColumn<String> exerciseId = GeneratedColumn<String>(
    'exercise_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _metricTypeMeta = const VerificationMeta(
    'metricType',
  );
  @override
  late final GeneratedColumn<String> metricType = GeneratedColumn<String>(
    'metric_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('reps'),
  );
  static const VerificationMeta _targetValueMeta = const VerificationMeta(
    'targetValue',
  );
  @override
  late final GeneratedColumn<int> targetValue = GeneratedColumn<int>(
    'target_value',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _matchKeywordsJsonMeta = const VerificationMeta(
    'matchKeywordsJson',
  );
  @override
  late final GeneratedColumn<String> matchKeywordsJson =
      GeneratedColumn<String>(
        'match_keywords_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    slug,
    discipline,
    branch,
    tierOrder,
    parentNodeId,
    exerciseId,
    title,
    description,
    metricType,
    targetValue,
    matchKeywordsJson,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_skill_nodes';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedSkillNode> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('slug')) {
      context.handle(
        _slugMeta,
        slug.isAcceptableOrUnknown(data['slug']!, _slugMeta),
      );
    } else if (isInserting) {
      context.missing(_slugMeta);
    }
    if (data.containsKey('discipline')) {
      context.handle(
        _disciplineMeta,
        discipline.isAcceptableOrUnknown(data['discipline']!, _disciplineMeta),
      );
    } else if (isInserting) {
      context.missing(_disciplineMeta);
    }
    if (data.containsKey('branch')) {
      context.handle(
        _branchMeta,
        branch.isAcceptableOrUnknown(data['branch']!, _branchMeta),
      );
    } else if (isInserting) {
      context.missing(_branchMeta);
    }
    if (data.containsKey('tier_order')) {
      context.handle(
        _tierOrderMeta,
        tierOrder.isAcceptableOrUnknown(data['tier_order']!, _tierOrderMeta),
      );
    } else if (isInserting) {
      context.missing(_tierOrderMeta);
    }
    if (data.containsKey('parent_node_id')) {
      context.handle(
        _parentNodeIdMeta,
        parentNodeId.isAcceptableOrUnknown(
          data['parent_node_id']!,
          _parentNodeIdMeta,
        ),
      );
    }
    if (data.containsKey('exercise_id')) {
      context.handle(
        _exerciseIdMeta,
        exerciseId.isAcceptableOrUnknown(data['exercise_id']!, _exerciseIdMeta),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('metric_type')) {
      context.handle(
        _metricTypeMeta,
        metricType.isAcceptableOrUnknown(data['metric_type']!, _metricTypeMeta),
      );
    }
    if (data.containsKey('target_value')) {
      context.handle(
        _targetValueMeta,
        targetValue.isAcceptableOrUnknown(
          data['target_value']!,
          _targetValueMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_targetValueMeta);
    }
    if (data.containsKey('match_keywords_json')) {
      context.handle(
        _matchKeywordsJsonMeta,
        matchKeywordsJson.isAcceptableOrUnknown(
          data['match_keywords_json']!,
          _matchKeywordsJsonMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CachedSkillNode map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedSkillNode(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      slug: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}slug'],
      )!,
      discipline: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}discipline'],
      )!,
      branch: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}branch'],
      )!,
      tierOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}tier_order'],
      )!,
      parentNodeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}parent_node_id'],
      ),
      exerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exercise_id'],
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      )!,
      metricType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}metric_type'],
      )!,
      targetValue: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_value'],
      )!,
      matchKeywordsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}match_keywords_json'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $CachedSkillNodesTable createAlias(String alias) {
    return $CachedSkillNodesTable(attachedDatabase, alias);
  }
}

class CachedSkillNode extends DataClass implements Insertable<CachedSkillNode> {
  final String id;
  final String slug;
  final String discipline;
  final String branch;
  final int tierOrder;
  final String? parentNodeId;
  final String? exerciseId;
  final String title;
  final String description;
  final String metricType;
  final int targetValue;
  final String matchKeywordsJson;
  final DateTime updatedAt;
  const CachedSkillNode({
    required this.id,
    required this.slug,
    required this.discipline,
    required this.branch,
    required this.tierOrder,
    this.parentNodeId,
    this.exerciseId,
    required this.title,
    required this.description,
    required this.metricType,
    required this.targetValue,
    required this.matchKeywordsJson,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['slug'] = Variable<String>(slug);
    map['discipline'] = Variable<String>(discipline);
    map['branch'] = Variable<String>(branch);
    map['tier_order'] = Variable<int>(tierOrder);
    if (!nullToAbsent || parentNodeId != null) {
      map['parent_node_id'] = Variable<String>(parentNodeId);
    }
    if (!nullToAbsent || exerciseId != null) {
      map['exercise_id'] = Variable<String>(exerciseId);
    }
    map['title'] = Variable<String>(title);
    map['description'] = Variable<String>(description);
    map['metric_type'] = Variable<String>(metricType);
    map['target_value'] = Variable<int>(targetValue);
    map['match_keywords_json'] = Variable<String>(matchKeywordsJson);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  CachedSkillNodesCompanion toCompanion(bool nullToAbsent) {
    return CachedSkillNodesCompanion(
      id: Value(id),
      slug: Value(slug),
      discipline: Value(discipline),
      branch: Value(branch),
      tierOrder: Value(tierOrder),
      parentNodeId: parentNodeId == null && nullToAbsent
          ? const Value.absent()
          : Value(parentNodeId),
      exerciseId: exerciseId == null && nullToAbsent
          ? const Value.absent()
          : Value(exerciseId),
      title: Value(title),
      description: Value(description),
      metricType: Value(metricType),
      targetValue: Value(targetValue),
      matchKeywordsJson: Value(matchKeywordsJson),
      updatedAt: Value(updatedAt),
    );
  }

  factory CachedSkillNode.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedSkillNode(
      id: serializer.fromJson<String>(json['id']),
      slug: serializer.fromJson<String>(json['slug']),
      discipline: serializer.fromJson<String>(json['discipline']),
      branch: serializer.fromJson<String>(json['branch']),
      tierOrder: serializer.fromJson<int>(json['tierOrder']),
      parentNodeId: serializer.fromJson<String?>(json['parentNodeId']),
      exerciseId: serializer.fromJson<String?>(json['exerciseId']),
      title: serializer.fromJson<String>(json['title']),
      description: serializer.fromJson<String>(json['description']),
      metricType: serializer.fromJson<String>(json['metricType']),
      targetValue: serializer.fromJson<int>(json['targetValue']),
      matchKeywordsJson: serializer.fromJson<String>(json['matchKeywordsJson']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'slug': serializer.toJson<String>(slug),
      'discipline': serializer.toJson<String>(discipline),
      'branch': serializer.toJson<String>(branch),
      'tierOrder': serializer.toJson<int>(tierOrder),
      'parentNodeId': serializer.toJson<String?>(parentNodeId),
      'exerciseId': serializer.toJson<String?>(exerciseId),
      'title': serializer.toJson<String>(title),
      'description': serializer.toJson<String>(description),
      'metricType': serializer.toJson<String>(metricType),
      'targetValue': serializer.toJson<int>(targetValue),
      'matchKeywordsJson': serializer.toJson<String>(matchKeywordsJson),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  CachedSkillNode copyWith({
    String? id,
    String? slug,
    String? discipline,
    String? branch,
    int? tierOrder,
    Value<String?> parentNodeId = const Value.absent(),
    Value<String?> exerciseId = const Value.absent(),
    String? title,
    String? description,
    String? metricType,
    int? targetValue,
    String? matchKeywordsJson,
    DateTime? updatedAt,
  }) => CachedSkillNode(
    id: id ?? this.id,
    slug: slug ?? this.slug,
    discipline: discipline ?? this.discipline,
    branch: branch ?? this.branch,
    tierOrder: tierOrder ?? this.tierOrder,
    parentNodeId: parentNodeId.present ? parentNodeId.value : this.parentNodeId,
    exerciseId: exerciseId.present ? exerciseId.value : this.exerciseId,
    title: title ?? this.title,
    description: description ?? this.description,
    metricType: metricType ?? this.metricType,
    targetValue: targetValue ?? this.targetValue,
    matchKeywordsJson: matchKeywordsJson ?? this.matchKeywordsJson,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  CachedSkillNode copyWithCompanion(CachedSkillNodesCompanion data) {
    return CachedSkillNode(
      id: data.id.present ? data.id.value : this.id,
      slug: data.slug.present ? data.slug.value : this.slug,
      discipline: data.discipline.present
          ? data.discipline.value
          : this.discipline,
      branch: data.branch.present ? data.branch.value : this.branch,
      tierOrder: data.tierOrder.present ? data.tierOrder.value : this.tierOrder,
      parentNodeId: data.parentNodeId.present
          ? data.parentNodeId.value
          : this.parentNodeId,
      exerciseId: data.exerciseId.present
          ? data.exerciseId.value
          : this.exerciseId,
      title: data.title.present ? data.title.value : this.title,
      description: data.description.present
          ? data.description.value
          : this.description,
      metricType: data.metricType.present
          ? data.metricType.value
          : this.metricType,
      targetValue: data.targetValue.present
          ? data.targetValue.value
          : this.targetValue,
      matchKeywordsJson: data.matchKeywordsJson.present
          ? data.matchKeywordsJson.value
          : this.matchKeywordsJson,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedSkillNode(')
          ..write('id: $id, ')
          ..write('slug: $slug, ')
          ..write('discipline: $discipline, ')
          ..write('branch: $branch, ')
          ..write('tierOrder: $tierOrder, ')
          ..write('parentNodeId: $parentNodeId, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('metricType: $metricType, ')
          ..write('targetValue: $targetValue, ')
          ..write('matchKeywordsJson: $matchKeywordsJson, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    slug,
    discipline,
    branch,
    tierOrder,
    parentNodeId,
    exerciseId,
    title,
    description,
    metricType,
    targetValue,
    matchKeywordsJson,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedSkillNode &&
          other.id == this.id &&
          other.slug == this.slug &&
          other.discipline == this.discipline &&
          other.branch == this.branch &&
          other.tierOrder == this.tierOrder &&
          other.parentNodeId == this.parentNodeId &&
          other.exerciseId == this.exerciseId &&
          other.title == this.title &&
          other.description == this.description &&
          other.metricType == this.metricType &&
          other.targetValue == this.targetValue &&
          other.matchKeywordsJson == this.matchKeywordsJson &&
          other.updatedAt == this.updatedAt);
}

class CachedSkillNodesCompanion extends UpdateCompanion<CachedSkillNode> {
  final Value<String> id;
  final Value<String> slug;
  final Value<String> discipline;
  final Value<String> branch;
  final Value<int> tierOrder;
  final Value<String?> parentNodeId;
  final Value<String?> exerciseId;
  final Value<String> title;
  final Value<String> description;
  final Value<String> metricType;
  final Value<int> targetValue;
  final Value<String> matchKeywordsJson;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const CachedSkillNodesCompanion({
    this.id = const Value.absent(),
    this.slug = const Value.absent(),
    this.discipline = const Value.absent(),
    this.branch = const Value.absent(),
    this.tierOrder = const Value.absent(),
    this.parentNodeId = const Value.absent(),
    this.exerciseId = const Value.absent(),
    this.title = const Value.absent(),
    this.description = const Value.absent(),
    this.metricType = const Value.absent(),
    this.targetValue = const Value.absent(),
    this.matchKeywordsJson = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedSkillNodesCompanion.insert({
    required String id,
    required String slug,
    required String discipline,
    required String branch,
    required int tierOrder,
    this.parentNodeId = const Value.absent(),
    this.exerciseId = const Value.absent(),
    required String title,
    this.description = const Value.absent(),
    this.metricType = const Value.absent(),
    required int targetValue,
    this.matchKeywordsJson = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       slug = Value(slug),
       discipline = Value(discipline),
       branch = Value(branch),
       tierOrder = Value(tierOrder),
       title = Value(title),
       targetValue = Value(targetValue);
  static Insertable<CachedSkillNode> custom({
    Expression<String>? id,
    Expression<String>? slug,
    Expression<String>? discipline,
    Expression<String>? branch,
    Expression<int>? tierOrder,
    Expression<String>? parentNodeId,
    Expression<String>? exerciseId,
    Expression<String>? title,
    Expression<String>? description,
    Expression<String>? metricType,
    Expression<int>? targetValue,
    Expression<String>? matchKeywordsJson,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (slug != null) 'slug': slug,
      if (discipline != null) 'discipline': discipline,
      if (branch != null) 'branch': branch,
      if (tierOrder != null) 'tier_order': tierOrder,
      if (parentNodeId != null) 'parent_node_id': parentNodeId,
      if (exerciseId != null) 'exercise_id': exerciseId,
      if (title != null) 'title': title,
      if (description != null) 'description': description,
      if (metricType != null) 'metric_type': metricType,
      if (targetValue != null) 'target_value': targetValue,
      if (matchKeywordsJson != null) 'match_keywords_json': matchKeywordsJson,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedSkillNodesCompanion copyWith({
    Value<String>? id,
    Value<String>? slug,
    Value<String>? discipline,
    Value<String>? branch,
    Value<int>? tierOrder,
    Value<String?>? parentNodeId,
    Value<String?>? exerciseId,
    Value<String>? title,
    Value<String>? description,
    Value<String>? metricType,
    Value<int>? targetValue,
    Value<String>? matchKeywordsJson,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return CachedSkillNodesCompanion(
      id: id ?? this.id,
      slug: slug ?? this.slug,
      discipline: discipline ?? this.discipline,
      branch: branch ?? this.branch,
      tierOrder: tierOrder ?? this.tierOrder,
      parentNodeId: parentNodeId ?? this.parentNodeId,
      exerciseId: exerciseId ?? this.exerciseId,
      title: title ?? this.title,
      description: description ?? this.description,
      metricType: metricType ?? this.metricType,
      targetValue: targetValue ?? this.targetValue,
      matchKeywordsJson: matchKeywordsJson ?? this.matchKeywordsJson,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (slug.present) {
      map['slug'] = Variable<String>(slug.value);
    }
    if (discipline.present) {
      map['discipline'] = Variable<String>(discipline.value);
    }
    if (branch.present) {
      map['branch'] = Variable<String>(branch.value);
    }
    if (tierOrder.present) {
      map['tier_order'] = Variable<int>(tierOrder.value);
    }
    if (parentNodeId.present) {
      map['parent_node_id'] = Variable<String>(parentNodeId.value);
    }
    if (exerciseId.present) {
      map['exercise_id'] = Variable<String>(exerciseId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (metricType.present) {
      map['metric_type'] = Variable<String>(metricType.value);
    }
    if (targetValue.present) {
      map['target_value'] = Variable<int>(targetValue.value);
    }
    if (matchKeywordsJson.present) {
      map['match_keywords_json'] = Variable<String>(matchKeywordsJson.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedSkillNodesCompanion(')
          ..write('id: $id, ')
          ..write('slug: $slug, ')
          ..write('discipline: $discipline, ')
          ..write('branch: $branch, ')
          ..write('tierOrder: $tierOrder, ')
          ..write('parentNodeId: $parentNodeId, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('title: $title, ')
          ..write('description: $description, ')
          ..write('metricType: $metricType, ')
          ..write('targetValue: $targetValue, ')
          ..write('matchKeywordsJson: $matchKeywordsJson, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $CachedMmaTutorialsTable extends CachedMmaTutorials
    with TableInfo<$CachedMmaTutorialsTable, CachedMmaTutorial> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $CachedMmaTutorialsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _categoryMeta = const VerificationMeta(
    'category',
  );
  @override
  late final GeneratedColumn<String> category = GeneratedColumn<String>(
    'category',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _difficultyMeta = const VerificationMeta(
    'difficulty',
  );
  @override
  late final GeneratedColumn<String> difficulty = GeneratedColumn<String>(
    'difficulty',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('Beginner'),
  );
  static const VerificationMeta _stanceNotesMeta = const VerificationMeta(
    'stanceNotes',
  );
  @override
  late final GeneratedColumn<String> stanceNotes = GeneratedColumn<String>(
    'stance_notes',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant(''),
  );
  static const VerificationMeta _demoFramesJsonMeta = const VerificationMeta(
    'demoFramesJson',
  );
  @override
  late final GeneratedColumn<String> demoFramesJson = GeneratedColumn<String>(
    'demo_frames_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _stepByStepJsonMeta = const VerificationMeta(
    'stepByStepJson',
  );
  @override
  late final GeneratedColumn<String> stepByStepJson = GeneratedColumn<String>(
    'step_by_step_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _commonMistakesJsonMeta =
      const VerificationMeta('commonMistakesJson');
  @override
  late final GeneratedColumn<String> commonMistakesJson =
      GeneratedColumn<String>(
        'common_mistakes_json',
        aliasedName,
        false,
        type: DriftSqlType.string,
        requiredDuringInsert: false,
        defaultValue: const Constant('[]'),
      );
  static const VerificationMeta _recommendedDrillMeta = const VerificationMeta(
    'recommendedDrill',
  );
  @override
  late final GeneratedColumn<String> recommendedDrill = GeneratedColumn<String>(
    'recommended_drill',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('3 × 3:00 Shadowboxing'),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    title,
    category,
    difficulty,
    stanceNotes,
    demoFramesJson,
    stepByStepJson,
    commonMistakesJson,
    recommendedDrill,
    updatedAt,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'cached_mma_tutorials';
  @override
  VerificationContext validateIntegrity(
    Insertable<CachedMmaTutorial> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('category')) {
      context.handle(
        _categoryMeta,
        category.isAcceptableOrUnknown(data['category']!, _categoryMeta),
      );
    } else if (isInserting) {
      context.missing(_categoryMeta);
    }
    if (data.containsKey('difficulty')) {
      context.handle(
        _difficultyMeta,
        difficulty.isAcceptableOrUnknown(data['difficulty']!, _difficultyMeta),
      );
    }
    if (data.containsKey('stance_notes')) {
      context.handle(
        _stanceNotesMeta,
        stanceNotes.isAcceptableOrUnknown(
          data['stance_notes']!,
          _stanceNotesMeta,
        ),
      );
    }
    if (data.containsKey('demo_frames_json')) {
      context.handle(
        _demoFramesJsonMeta,
        demoFramesJson.isAcceptableOrUnknown(
          data['demo_frames_json']!,
          _demoFramesJsonMeta,
        ),
      );
    }
    if (data.containsKey('step_by_step_json')) {
      context.handle(
        _stepByStepJsonMeta,
        stepByStepJson.isAcceptableOrUnknown(
          data['step_by_step_json']!,
          _stepByStepJsonMeta,
        ),
      );
    }
    if (data.containsKey('common_mistakes_json')) {
      context.handle(
        _commonMistakesJsonMeta,
        commonMistakesJson.isAcceptableOrUnknown(
          data['common_mistakes_json']!,
          _commonMistakesJsonMeta,
        ),
      );
    }
    if (data.containsKey('recommended_drill')) {
      context.handle(
        _recommendedDrillMeta,
        recommendedDrill.isAcceptableOrUnknown(
          data['recommended_drill']!,
          _recommendedDrillMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  CachedMmaTutorial map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return CachedMmaTutorial(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      category: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}category'],
      )!,
      difficulty: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}difficulty'],
      )!,
      stanceNotes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}stance_notes'],
      )!,
      demoFramesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}demo_frames_json'],
      )!,
      stepByStepJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}step_by_step_json'],
      )!,
      commonMistakesJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}common_mistakes_json'],
      )!,
      recommendedDrill: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}recommended_drill'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $CachedMmaTutorialsTable createAlias(String alias) {
    return $CachedMmaTutorialsTable(attachedDatabase, alias);
  }
}

class CachedMmaTutorial extends DataClass
    implements Insertable<CachedMmaTutorial> {
  final String id;
  final String title;
  final String category;
  final String difficulty;
  final String stanceNotes;
  final String demoFramesJson;
  final String stepByStepJson;
  final String commonMistakesJson;
  final String recommendedDrill;
  final DateTime updatedAt;
  const CachedMmaTutorial({
    required this.id,
    required this.title,
    required this.category,
    required this.difficulty,
    required this.stanceNotes,
    required this.demoFramesJson,
    required this.stepByStepJson,
    required this.commonMistakesJson,
    required this.recommendedDrill,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['title'] = Variable<String>(title);
    map['category'] = Variable<String>(category);
    map['difficulty'] = Variable<String>(difficulty);
    map['stance_notes'] = Variable<String>(stanceNotes);
    map['demo_frames_json'] = Variable<String>(demoFramesJson);
    map['step_by_step_json'] = Variable<String>(stepByStepJson);
    map['common_mistakes_json'] = Variable<String>(commonMistakesJson);
    map['recommended_drill'] = Variable<String>(recommendedDrill);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  CachedMmaTutorialsCompanion toCompanion(bool nullToAbsent) {
    return CachedMmaTutorialsCompanion(
      id: Value(id),
      title: Value(title),
      category: Value(category),
      difficulty: Value(difficulty),
      stanceNotes: Value(stanceNotes),
      demoFramesJson: Value(demoFramesJson),
      stepByStepJson: Value(stepByStepJson),
      commonMistakesJson: Value(commonMistakesJson),
      recommendedDrill: Value(recommendedDrill),
      updatedAt: Value(updatedAt),
    );
  }

  factory CachedMmaTutorial.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return CachedMmaTutorial(
      id: serializer.fromJson<String>(json['id']),
      title: serializer.fromJson<String>(json['title']),
      category: serializer.fromJson<String>(json['category']),
      difficulty: serializer.fromJson<String>(json['difficulty']),
      stanceNotes: serializer.fromJson<String>(json['stanceNotes']),
      demoFramesJson: serializer.fromJson<String>(json['demoFramesJson']),
      stepByStepJson: serializer.fromJson<String>(json['stepByStepJson']),
      commonMistakesJson: serializer.fromJson<String>(
        json['commonMistakesJson'],
      ),
      recommendedDrill: serializer.fromJson<String>(json['recommendedDrill']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'title': serializer.toJson<String>(title),
      'category': serializer.toJson<String>(category),
      'difficulty': serializer.toJson<String>(difficulty),
      'stanceNotes': serializer.toJson<String>(stanceNotes),
      'demoFramesJson': serializer.toJson<String>(demoFramesJson),
      'stepByStepJson': serializer.toJson<String>(stepByStepJson),
      'commonMistakesJson': serializer.toJson<String>(commonMistakesJson),
      'recommendedDrill': serializer.toJson<String>(recommendedDrill),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  CachedMmaTutorial copyWith({
    String? id,
    String? title,
    String? category,
    String? difficulty,
    String? stanceNotes,
    String? demoFramesJson,
    String? stepByStepJson,
    String? commonMistakesJson,
    String? recommendedDrill,
    DateTime? updatedAt,
  }) => CachedMmaTutorial(
    id: id ?? this.id,
    title: title ?? this.title,
    category: category ?? this.category,
    difficulty: difficulty ?? this.difficulty,
    stanceNotes: stanceNotes ?? this.stanceNotes,
    demoFramesJson: demoFramesJson ?? this.demoFramesJson,
    stepByStepJson: stepByStepJson ?? this.stepByStepJson,
    commonMistakesJson: commonMistakesJson ?? this.commonMistakesJson,
    recommendedDrill: recommendedDrill ?? this.recommendedDrill,
    updatedAt: updatedAt ?? this.updatedAt,
  );
  CachedMmaTutorial copyWithCompanion(CachedMmaTutorialsCompanion data) {
    return CachedMmaTutorial(
      id: data.id.present ? data.id.value : this.id,
      title: data.title.present ? data.title.value : this.title,
      category: data.category.present ? data.category.value : this.category,
      difficulty: data.difficulty.present
          ? data.difficulty.value
          : this.difficulty,
      stanceNotes: data.stanceNotes.present
          ? data.stanceNotes.value
          : this.stanceNotes,
      demoFramesJson: data.demoFramesJson.present
          ? data.demoFramesJson.value
          : this.demoFramesJson,
      stepByStepJson: data.stepByStepJson.present
          ? data.stepByStepJson.value
          : this.stepByStepJson,
      commonMistakesJson: data.commonMistakesJson.present
          ? data.commonMistakesJson.value
          : this.commonMistakesJson,
      recommendedDrill: data.recommendedDrill.present
          ? data.recommendedDrill.value
          : this.recommendedDrill,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('CachedMmaTutorial(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('category: $category, ')
          ..write('difficulty: $difficulty, ')
          ..write('stanceNotes: $stanceNotes, ')
          ..write('demoFramesJson: $demoFramesJson, ')
          ..write('stepByStepJson: $stepByStepJson, ')
          ..write('commonMistakesJson: $commonMistakesJson, ')
          ..write('recommendedDrill: $recommendedDrill, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    title,
    category,
    difficulty,
    stanceNotes,
    demoFramesJson,
    stepByStepJson,
    commonMistakesJson,
    recommendedDrill,
    updatedAt,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is CachedMmaTutorial &&
          other.id == this.id &&
          other.title == this.title &&
          other.category == this.category &&
          other.difficulty == this.difficulty &&
          other.stanceNotes == this.stanceNotes &&
          other.demoFramesJson == this.demoFramesJson &&
          other.stepByStepJson == this.stepByStepJson &&
          other.commonMistakesJson == this.commonMistakesJson &&
          other.recommendedDrill == this.recommendedDrill &&
          other.updatedAt == this.updatedAt);
}

class CachedMmaTutorialsCompanion extends UpdateCompanion<CachedMmaTutorial> {
  final Value<String> id;
  final Value<String> title;
  final Value<String> category;
  final Value<String> difficulty;
  final Value<String> stanceNotes;
  final Value<String> demoFramesJson;
  final Value<String> stepByStepJson;
  final Value<String> commonMistakesJson;
  final Value<String> recommendedDrill;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const CachedMmaTutorialsCompanion({
    this.id = const Value.absent(),
    this.title = const Value.absent(),
    this.category = const Value.absent(),
    this.difficulty = const Value.absent(),
    this.stanceNotes = const Value.absent(),
    this.demoFramesJson = const Value.absent(),
    this.stepByStepJson = const Value.absent(),
    this.commonMistakesJson = const Value.absent(),
    this.recommendedDrill = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  CachedMmaTutorialsCompanion.insert({
    required String id,
    required String title,
    required String category,
    this.difficulty = const Value.absent(),
    this.stanceNotes = const Value.absent(),
    this.demoFramesJson = const Value.absent(),
    this.stepByStepJson = const Value.absent(),
    this.commonMistakesJson = const Value.absent(),
    this.recommendedDrill = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       title = Value(title),
       category = Value(category);
  static Insertable<CachedMmaTutorial> custom({
    Expression<String>? id,
    Expression<String>? title,
    Expression<String>? category,
    Expression<String>? difficulty,
    Expression<String>? stanceNotes,
    Expression<String>? demoFramesJson,
    Expression<String>? stepByStepJson,
    Expression<String>? commonMistakesJson,
    Expression<String>? recommendedDrill,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (title != null) 'title': title,
      if (category != null) 'category': category,
      if (difficulty != null) 'difficulty': difficulty,
      if (stanceNotes != null) 'stance_notes': stanceNotes,
      if (demoFramesJson != null) 'demo_frames_json': demoFramesJson,
      if (stepByStepJson != null) 'step_by_step_json': stepByStepJson,
      if (commonMistakesJson != null)
        'common_mistakes_json': commonMistakesJson,
      if (recommendedDrill != null) 'recommended_drill': recommendedDrill,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  CachedMmaTutorialsCompanion copyWith({
    Value<String>? id,
    Value<String>? title,
    Value<String>? category,
    Value<String>? difficulty,
    Value<String>? stanceNotes,
    Value<String>? demoFramesJson,
    Value<String>? stepByStepJson,
    Value<String>? commonMistakesJson,
    Value<String>? recommendedDrill,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return CachedMmaTutorialsCompanion(
      id: id ?? this.id,
      title: title ?? this.title,
      category: category ?? this.category,
      difficulty: difficulty ?? this.difficulty,
      stanceNotes: stanceNotes ?? this.stanceNotes,
      demoFramesJson: demoFramesJson ?? this.demoFramesJson,
      stepByStepJson: stepByStepJson ?? this.stepByStepJson,
      commonMistakesJson: commonMistakesJson ?? this.commonMistakesJson,
      recommendedDrill: recommendedDrill ?? this.recommendedDrill,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (category.present) {
      map['category'] = Variable<String>(category.value);
    }
    if (difficulty.present) {
      map['difficulty'] = Variable<String>(difficulty.value);
    }
    if (stanceNotes.present) {
      map['stance_notes'] = Variable<String>(stanceNotes.value);
    }
    if (demoFramesJson.present) {
      map['demo_frames_json'] = Variable<String>(demoFramesJson.value);
    }
    if (stepByStepJson.present) {
      map['step_by_step_json'] = Variable<String>(stepByStepJson.value);
    }
    if (commonMistakesJson.present) {
      map['common_mistakes_json'] = Variable<String>(commonMistakesJson.value);
    }
    if (recommendedDrill.present) {
      map['recommended_drill'] = Variable<String>(recommendedDrill.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('CachedMmaTutorialsCompanion(')
          ..write('id: $id, ')
          ..write('title: $title, ')
          ..write('category: $category, ')
          ..write('difficulty: $difficulty, ')
          ..write('stanceNotes: $stanceNotes, ')
          ..write('demoFramesJson: $demoFramesJson, ')
          ..write('stepByStepJson: $stepByStepJson, ')
          ..write('commonMistakesJson: $commonMistakesJson, ')
          ..write('recommendedDrill: $recommendedDrill, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalUserSkillProgressTable extends LocalUserSkillProgress
    with TableInfo<$LocalUserSkillProgressTable, LocalUserSkillProgressData> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalUserSkillProgressTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _skillNodeIdMeta = const VerificationMeta(
    'skillNodeId',
  );
  @override
  late final GeneratedColumn<String> skillNodeId = GeneratedColumn<String>(
    'skill_node_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _statusMeta = const VerificationMeta('status');
  @override
  late final GeneratedColumn<String> status = GeneratedColumn<String>(
    'status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('unlocked'),
  );
  static const VerificationMeta _bestValueMeta = const VerificationMeta(
    'bestValue',
  );
  @override
  late final GeneratedColumn<int> bestValue = GeneratedColumn<int>(
    'best_value',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _unlockedAtMeta = const VerificationMeta(
    'unlockedAt',
  );
  @override
  late final GeneratedColumn<DateTime> unlockedAt = GeneratedColumn<DateTime>(
    'unlocked_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _masteredAtMeta = const VerificationMeta(
    'masteredAt',
  );
  @override
  late final GeneratedColumn<DateTime> masteredAt = GeneratedColumn<DateTime>(
    'mastered_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceWorkoutIdMeta = const VerificationMeta(
    'sourceWorkoutId',
  );
  @override
  late final GeneratedColumn<String> sourceWorkoutId = GeneratedColumn<String>(
    'source_workout_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    userId,
    skillNodeId,
    status,
    bestValue,
    unlockedAt,
    masteredAt,
    sourceWorkoutId,
    updatedAt,
    syncStatus,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_user_skill_progress';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalUserSkillProgressData> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('skill_node_id')) {
      context.handle(
        _skillNodeIdMeta,
        skillNodeId.isAcceptableOrUnknown(
          data['skill_node_id']!,
          _skillNodeIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_skillNodeIdMeta);
    }
    if (data.containsKey('status')) {
      context.handle(
        _statusMeta,
        status.isAcceptableOrUnknown(data['status']!, _statusMeta),
      );
    }
    if (data.containsKey('best_value')) {
      context.handle(
        _bestValueMeta,
        bestValue.isAcceptableOrUnknown(data['best_value']!, _bestValueMeta),
      );
    }
    if (data.containsKey('unlocked_at')) {
      context.handle(
        _unlockedAtMeta,
        unlockedAt.isAcceptableOrUnknown(data['unlocked_at']!, _unlockedAtMeta),
      );
    }
    if (data.containsKey('mastered_at')) {
      context.handle(
        _masteredAtMeta,
        masteredAt.isAcceptableOrUnknown(data['mastered_at']!, _masteredAtMeta),
      );
    }
    if (data.containsKey('source_workout_id')) {
      context.handle(
        _sourceWorkoutIdMeta,
        sourceWorkoutId.isAcceptableOrUnknown(
          data['source_workout_id']!,
          _sourceWorkoutIdMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalUserSkillProgressData map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalUserSkillProgressData(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      skillNodeId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}skill_node_id'],
      )!,
      status: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}status'],
      )!,
      bestValue: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}best_value'],
      )!,
      unlockedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}unlocked_at'],
      ),
      masteredAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}mastered_at'],
      ),
      sourceWorkoutId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source_workout_id'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
    );
  }

  @override
  $LocalUserSkillProgressTable createAlias(String alias) {
    return $LocalUserSkillProgressTable(attachedDatabase, alias);
  }
}

class LocalUserSkillProgressData extends DataClass
    implements Insertable<LocalUserSkillProgressData> {
  final String id;
  final String userId;
  final String skillNodeId;
  final String status;
  final int bestValue;
  final DateTime? unlockedAt;
  final DateTime? masteredAt;
  final String? sourceWorkoutId;
  final DateTime updatedAt;
  final String syncStatus;
  const LocalUserSkillProgressData({
    required this.id,
    required this.userId,
    required this.skillNodeId,
    required this.status,
    required this.bestValue,
    this.unlockedAt,
    this.masteredAt,
    this.sourceWorkoutId,
    required this.updatedAt,
    required this.syncStatus,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['user_id'] = Variable<String>(userId);
    map['skill_node_id'] = Variable<String>(skillNodeId);
    map['status'] = Variable<String>(status);
    map['best_value'] = Variable<int>(bestValue);
    if (!nullToAbsent || unlockedAt != null) {
      map['unlocked_at'] = Variable<DateTime>(unlockedAt);
    }
    if (!nullToAbsent || masteredAt != null) {
      map['mastered_at'] = Variable<DateTime>(masteredAt);
    }
    if (!nullToAbsent || sourceWorkoutId != null) {
      map['source_workout_id'] = Variable<String>(sourceWorkoutId);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['sync_status'] = Variable<String>(syncStatus);
    return map;
  }

  LocalUserSkillProgressCompanion toCompanion(bool nullToAbsent) {
    return LocalUserSkillProgressCompanion(
      id: Value(id),
      userId: Value(userId),
      skillNodeId: Value(skillNodeId),
      status: Value(status),
      bestValue: Value(bestValue),
      unlockedAt: unlockedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(unlockedAt),
      masteredAt: masteredAt == null && nullToAbsent
          ? const Value.absent()
          : Value(masteredAt),
      sourceWorkoutId: sourceWorkoutId == null && nullToAbsent
          ? const Value.absent()
          : Value(sourceWorkoutId),
      updatedAt: Value(updatedAt),
      syncStatus: Value(syncStatus),
    );
  }

  factory LocalUserSkillProgressData.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalUserSkillProgressData(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      skillNodeId: serializer.fromJson<String>(json['skillNodeId']),
      status: serializer.fromJson<String>(json['status']),
      bestValue: serializer.fromJson<int>(json['bestValue']),
      unlockedAt: serializer.fromJson<DateTime?>(json['unlockedAt']),
      masteredAt: serializer.fromJson<DateTime?>(json['masteredAt']),
      sourceWorkoutId: serializer.fromJson<String?>(json['sourceWorkoutId']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String>(userId),
      'skillNodeId': serializer.toJson<String>(skillNodeId),
      'status': serializer.toJson<String>(status),
      'bestValue': serializer.toJson<int>(bestValue),
      'unlockedAt': serializer.toJson<DateTime?>(unlockedAt),
      'masteredAt': serializer.toJson<DateTime?>(masteredAt),
      'sourceWorkoutId': serializer.toJson<String?>(sourceWorkoutId),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'syncStatus': serializer.toJson<String>(syncStatus),
    };
  }

  LocalUserSkillProgressData copyWith({
    String? id,
    String? userId,
    String? skillNodeId,
    String? status,
    int? bestValue,
    Value<DateTime?> unlockedAt = const Value.absent(),
    Value<DateTime?> masteredAt = const Value.absent(),
    Value<String?> sourceWorkoutId = const Value.absent(),
    DateTime? updatedAt,
    String? syncStatus,
  }) => LocalUserSkillProgressData(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    skillNodeId: skillNodeId ?? this.skillNodeId,
    status: status ?? this.status,
    bestValue: bestValue ?? this.bestValue,
    unlockedAt: unlockedAt.present ? unlockedAt.value : this.unlockedAt,
    masteredAt: masteredAt.present ? masteredAt.value : this.masteredAt,
    sourceWorkoutId: sourceWorkoutId.present
        ? sourceWorkoutId.value
        : this.sourceWorkoutId,
    updatedAt: updatedAt ?? this.updatedAt,
    syncStatus: syncStatus ?? this.syncStatus,
  );
  LocalUserSkillProgressData copyWithCompanion(
    LocalUserSkillProgressCompanion data,
  ) {
    return LocalUserSkillProgressData(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      skillNodeId: data.skillNodeId.present
          ? data.skillNodeId.value
          : this.skillNodeId,
      status: data.status.present ? data.status.value : this.status,
      bestValue: data.bestValue.present ? data.bestValue.value : this.bestValue,
      unlockedAt: data.unlockedAt.present
          ? data.unlockedAt.value
          : this.unlockedAt,
      masteredAt: data.masteredAt.present
          ? data.masteredAt.value
          : this.masteredAt,
      sourceWorkoutId: data.sourceWorkoutId.present
          ? data.sourceWorkoutId.value
          : this.sourceWorkoutId,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalUserSkillProgressData(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('skillNodeId: $skillNodeId, ')
          ..write('status: $status, ')
          ..write('bestValue: $bestValue, ')
          ..write('unlockedAt: $unlockedAt, ')
          ..write('masteredAt: $masteredAt, ')
          ..write('sourceWorkoutId: $sourceWorkoutId, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    userId,
    skillNodeId,
    status,
    bestValue,
    unlockedAt,
    masteredAt,
    sourceWorkoutId,
    updatedAt,
    syncStatus,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalUserSkillProgressData &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.skillNodeId == this.skillNodeId &&
          other.status == this.status &&
          other.bestValue == this.bestValue &&
          other.unlockedAt == this.unlockedAt &&
          other.masteredAt == this.masteredAt &&
          other.sourceWorkoutId == this.sourceWorkoutId &&
          other.updatedAt == this.updatedAt &&
          other.syncStatus == this.syncStatus);
}

class LocalUserSkillProgressCompanion
    extends UpdateCompanion<LocalUserSkillProgressData> {
  final Value<String> id;
  final Value<String> userId;
  final Value<String> skillNodeId;
  final Value<String> status;
  final Value<int> bestValue;
  final Value<DateTime?> unlockedAt;
  final Value<DateTime?> masteredAt;
  final Value<String?> sourceWorkoutId;
  final Value<DateTime> updatedAt;
  final Value<String> syncStatus;
  final Value<int> rowid;
  const LocalUserSkillProgressCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.skillNodeId = const Value.absent(),
    this.status = const Value.absent(),
    this.bestValue = const Value.absent(),
    this.unlockedAt = const Value.absent(),
    this.masteredAt = const Value.absent(),
    this.sourceWorkoutId = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalUserSkillProgressCompanion.insert({
    required String id,
    required String userId,
    required String skillNodeId,
    this.status = const Value.absent(),
    this.bestValue = const Value.absent(),
    this.unlockedAt = const Value.absent(),
    this.masteredAt = const Value.absent(),
    this.sourceWorkoutId = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       userId = Value(userId),
       skillNodeId = Value(skillNodeId);
  static Insertable<LocalUserSkillProgressData> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? skillNodeId,
    Expression<String>? status,
    Expression<int>? bestValue,
    Expression<DateTime>? unlockedAt,
    Expression<DateTime>? masteredAt,
    Expression<String>? sourceWorkoutId,
    Expression<DateTime>? updatedAt,
    Expression<String>? syncStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (skillNodeId != null) 'skill_node_id': skillNodeId,
      if (status != null) 'status': status,
      if (bestValue != null) 'best_value': bestValue,
      if (unlockedAt != null) 'unlocked_at': unlockedAt,
      if (masteredAt != null) 'mastered_at': masteredAt,
      if (sourceWorkoutId != null) 'source_workout_id': sourceWorkoutId,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalUserSkillProgressCompanion copyWith({
    Value<String>? id,
    Value<String>? userId,
    Value<String>? skillNodeId,
    Value<String>? status,
    Value<int>? bestValue,
    Value<DateTime?>? unlockedAt,
    Value<DateTime?>? masteredAt,
    Value<String?>? sourceWorkoutId,
    Value<DateTime>? updatedAt,
    Value<String>? syncStatus,
    Value<int>? rowid,
  }) {
    return LocalUserSkillProgressCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      skillNodeId: skillNodeId ?? this.skillNodeId,
      status: status ?? this.status,
      bestValue: bestValue ?? this.bestValue,
      unlockedAt: unlockedAt ?? this.unlockedAt,
      masteredAt: masteredAt ?? this.masteredAt,
      sourceWorkoutId: sourceWorkoutId ?? this.sourceWorkoutId,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (skillNodeId.present) {
      map['skill_node_id'] = Variable<String>(skillNodeId.value);
    }
    if (status.present) {
      map['status'] = Variable<String>(status.value);
    }
    if (bestValue.present) {
      map['best_value'] = Variable<int>(bestValue.value);
    }
    if (unlockedAt.present) {
      map['unlocked_at'] = Variable<DateTime>(unlockedAt.value);
    }
    if (masteredAt.present) {
      map['mastered_at'] = Variable<DateTime>(masteredAt.value);
    }
    if (sourceWorkoutId.present) {
      map['source_workout_id'] = Variable<String>(sourceWorkoutId.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalUserSkillProgressCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('skillNodeId: $skillNodeId, ')
          ..write('status: $status, ')
          ..write('bestValue: $bestValue, ')
          ..write('unlockedAt: $unlockedAt, ')
          ..write('masteredAt: $masteredAt, ')
          ..write('sourceWorkoutId: $sourceWorkoutId, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalWorkoutsTable extends LocalWorkouts
    with TableInfo<$LocalWorkoutsTable, LocalWorkout> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalWorkoutsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _programIdMeta = const VerificationMeta(
    'programId',
  );
  @override
  late final GeneratedColumn<String> programId = GeneratedColumn<String>(
    'program_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _disciplineMeta = const VerificationMeta(
    'discipline',
  );
  @override
  late final GeneratedColumn<String> discipline = GeneratedColumn<String>(
    'discipline',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('Athletic'),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _difficultyTierMeta = const VerificationMeta(
    'difficultyTier',
  );
  @override
  late final GeneratedColumn<String> difficultyTier = GeneratedColumn<String>(
    'difficulty_tier',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _readinessSleepMeta = const VerificationMeta(
    'readinessSleep',
  );
  @override
  late final GeneratedColumn<int> readinessSleep = GeneratedColumn<int>(
    'readiness_sleep',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _readinessSorenessMeta = const VerificationMeta(
    'readinessSoreness',
  );
  @override
  late final GeneratedColumn<int> readinessSoreness = GeneratedColumn<int>(
    'readiness_soreness',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _recoveryModeMeta = const VerificationMeta(
    'recoveryMode',
  );
  @override
  late final GeneratedColumn<bool> recoveryMode = GeneratedColumn<bool>(
    'recovery_mode',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("recovery_mode" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _startedAtMeta = const VerificationMeta(
    'startedAt',
  );
  @override
  late final GeneratedColumn<DateTime> startedAt = GeneratedColumn<DateTime>(
    'started_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    true,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _durationSecondsMeta = const VerificationMeta(
    'durationSeconds',
  );
  @override
  late final GeneratedColumn<int> durationSeconds = GeneratedColumn<int>(
    'duration_seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _totalVolumeKgMeta = const VerificationMeta(
    'totalVolumeKg',
  );
  @override
  late final GeneratedColumn<double> totalVolumeKg = GeneratedColumn<double>(
    'total_volume_kg',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    userId,
    programId,
    title,
    discipline,
    notes,
    difficultyTier,
    readinessSleep,
    readinessSoreness,
    recoveryMode,
    startedAt,
    completedAt,
    durationSeconds,
    totalVolumeKg,
    updatedAt,
    syncStatus,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_workouts';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalWorkout> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('program_id')) {
      context.handle(
        _programIdMeta,
        programId.isAcceptableOrUnknown(data['program_id']!, _programIdMeta),
      );
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('discipline')) {
      context.handle(
        _disciplineMeta,
        discipline.isAcceptableOrUnknown(data['discipline']!, _disciplineMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('difficulty_tier')) {
      context.handle(
        _difficultyTierMeta,
        difficultyTier.isAcceptableOrUnknown(
          data['difficulty_tier']!,
          _difficultyTierMeta,
        ),
      );
    }
    if (data.containsKey('readiness_sleep')) {
      context.handle(
        _readinessSleepMeta,
        readinessSleep.isAcceptableOrUnknown(
          data['readiness_sleep']!,
          _readinessSleepMeta,
        ),
      );
    }
    if (data.containsKey('readiness_soreness')) {
      context.handle(
        _readinessSorenessMeta,
        readinessSoreness.isAcceptableOrUnknown(
          data['readiness_soreness']!,
          _readinessSorenessMeta,
        ),
      );
    }
    if (data.containsKey('recovery_mode')) {
      context.handle(
        _recoveryModeMeta,
        recoveryMode.isAcceptableOrUnknown(
          data['recovery_mode']!,
          _recoveryModeMeta,
        ),
      );
    }
    if (data.containsKey('started_at')) {
      context.handle(
        _startedAtMeta,
        startedAt.isAcceptableOrUnknown(data['started_at']!, _startedAtMeta),
      );
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    if (data.containsKey('duration_seconds')) {
      context.handle(
        _durationSecondsMeta,
        durationSeconds.isAcceptableOrUnknown(
          data['duration_seconds']!,
          _durationSecondsMeta,
        ),
      );
    }
    if (data.containsKey('total_volume_kg')) {
      context.handle(
        _totalVolumeKgMeta,
        totalVolumeKg.isAcceptableOrUnknown(
          data['total_volume_kg']!,
          _totalVolumeKgMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalWorkout map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalWorkout(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      programId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}program_id'],
      ),
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      discipline: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}discipline'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      difficultyTier: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}difficulty_tier'],
      ),
      readinessSleep: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}readiness_sleep'],
      ),
      readinessSoreness: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}readiness_soreness'],
      ),
      recoveryMode: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}recovery_mode'],
      )!,
      startedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}started_at'],
      )!,
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      ),
      durationSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}duration_seconds'],
      ),
      totalVolumeKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}total_volume_kg'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
    );
  }

  @override
  $LocalWorkoutsTable createAlias(String alias) {
    return $LocalWorkoutsTable(attachedDatabase, alias);
  }
}

class LocalWorkout extends DataClass implements Insertable<LocalWorkout> {
  final String id;
  final String userId;
  final String? programId;
  final String title;
  final String discipline;
  final String? notes;
  final String? difficultyTier;
  final int? readinessSleep;
  final int? readinessSoreness;
  final bool recoveryMode;
  final DateTime startedAt;
  final DateTime? completedAt;
  final int? durationSeconds;
  final double totalVolumeKg;
  final DateTime updatedAt;
  final String syncStatus;
  const LocalWorkout({
    required this.id,
    required this.userId,
    this.programId,
    required this.title,
    required this.discipline,
    this.notes,
    this.difficultyTier,
    this.readinessSleep,
    this.readinessSoreness,
    required this.recoveryMode,
    required this.startedAt,
    this.completedAt,
    this.durationSeconds,
    required this.totalVolumeKg,
    required this.updatedAt,
    required this.syncStatus,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['user_id'] = Variable<String>(userId);
    if (!nullToAbsent || programId != null) {
      map['program_id'] = Variable<String>(programId);
    }
    map['title'] = Variable<String>(title);
    map['discipline'] = Variable<String>(discipline);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    if (!nullToAbsent || difficultyTier != null) {
      map['difficulty_tier'] = Variable<String>(difficultyTier);
    }
    if (!nullToAbsent || readinessSleep != null) {
      map['readiness_sleep'] = Variable<int>(readinessSleep);
    }
    if (!nullToAbsent || readinessSoreness != null) {
      map['readiness_soreness'] = Variable<int>(readinessSoreness);
    }
    map['recovery_mode'] = Variable<bool>(recoveryMode);
    map['started_at'] = Variable<DateTime>(startedAt);
    if (!nullToAbsent || completedAt != null) {
      map['completed_at'] = Variable<DateTime>(completedAt);
    }
    if (!nullToAbsent || durationSeconds != null) {
      map['duration_seconds'] = Variable<int>(durationSeconds);
    }
    map['total_volume_kg'] = Variable<double>(totalVolumeKg);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['sync_status'] = Variable<String>(syncStatus);
    return map;
  }

  LocalWorkoutsCompanion toCompanion(bool nullToAbsent) {
    return LocalWorkoutsCompanion(
      id: Value(id),
      userId: Value(userId),
      programId: programId == null && nullToAbsent
          ? const Value.absent()
          : Value(programId),
      title: Value(title),
      discipline: Value(discipline),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      difficultyTier: difficultyTier == null && nullToAbsent
          ? const Value.absent()
          : Value(difficultyTier),
      readinessSleep: readinessSleep == null && nullToAbsent
          ? const Value.absent()
          : Value(readinessSleep),
      readinessSoreness: readinessSoreness == null && nullToAbsent
          ? const Value.absent()
          : Value(readinessSoreness),
      recoveryMode: Value(recoveryMode),
      startedAt: Value(startedAt),
      completedAt: completedAt == null && nullToAbsent
          ? const Value.absent()
          : Value(completedAt),
      durationSeconds: durationSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(durationSeconds),
      totalVolumeKg: Value(totalVolumeKg),
      updatedAt: Value(updatedAt),
      syncStatus: Value(syncStatus),
    );
  }

  factory LocalWorkout.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalWorkout(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      programId: serializer.fromJson<String?>(json['programId']),
      title: serializer.fromJson<String>(json['title']),
      discipline: serializer.fromJson<String>(json['discipline']),
      notes: serializer.fromJson<String?>(json['notes']),
      difficultyTier: serializer.fromJson<String?>(json['difficultyTier']),
      readinessSleep: serializer.fromJson<int?>(json['readinessSleep']),
      readinessSoreness: serializer.fromJson<int?>(json['readinessSoreness']),
      recoveryMode: serializer.fromJson<bool>(json['recoveryMode']),
      startedAt: serializer.fromJson<DateTime>(json['startedAt']),
      completedAt: serializer.fromJson<DateTime?>(json['completedAt']),
      durationSeconds: serializer.fromJson<int?>(json['durationSeconds']),
      totalVolumeKg: serializer.fromJson<double>(json['totalVolumeKg']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String>(userId),
      'programId': serializer.toJson<String?>(programId),
      'title': serializer.toJson<String>(title),
      'discipline': serializer.toJson<String>(discipline),
      'notes': serializer.toJson<String?>(notes),
      'difficultyTier': serializer.toJson<String?>(difficultyTier),
      'readinessSleep': serializer.toJson<int?>(readinessSleep),
      'readinessSoreness': serializer.toJson<int?>(readinessSoreness),
      'recoveryMode': serializer.toJson<bool>(recoveryMode),
      'startedAt': serializer.toJson<DateTime>(startedAt),
      'completedAt': serializer.toJson<DateTime?>(completedAt),
      'durationSeconds': serializer.toJson<int?>(durationSeconds),
      'totalVolumeKg': serializer.toJson<double>(totalVolumeKg),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'syncStatus': serializer.toJson<String>(syncStatus),
    };
  }

  LocalWorkout copyWith({
    String? id,
    String? userId,
    Value<String?> programId = const Value.absent(),
    String? title,
    String? discipline,
    Value<String?> notes = const Value.absent(),
    Value<String?> difficultyTier = const Value.absent(),
    Value<int?> readinessSleep = const Value.absent(),
    Value<int?> readinessSoreness = const Value.absent(),
    bool? recoveryMode,
    DateTime? startedAt,
    Value<DateTime?> completedAt = const Value.absent(),
    Value<int?> durationSeconds = const Value.absent(),
    double? totalVolumeKg,
    DateTime? updatedAt,
    String? syncStatus,
  }) => LocalWorkout(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    programId: programId.present ? programId.value : this.programId,
    title: title ?? this.title,
    discipline: discipline ?? this.discipline,
    notes: notes.present ? notes.value : this.notes,
    difficultyTier: difficultyTier.present
        ? difficultyTier.value
        : this.difficultyTier,
    readinessSleep: readinessSleep.present
        ? readinessSleep.value
        : this.readinessSleep,
    readinessSoreness: readinessSoreness.present
        ? readinessSoreness.value
        : this.readinessSoreness,
    recoveryMode: recoveryMode ?? this.recoveryMode,
    startedAt: startedAt ?? this.startedAt,
    completedAt: completedAt.present ? completedAt.value : this.completedAt,
    durationSeconds: durationSeconds.present
        ? durationSeconds.value
        : this.durationSeconds,
    totalVolumeKg: totalVolumeKg ?? this.totalVolumeKg,
    updatedAt: updatedAt ?? this.updatedAt,
    syncStatus: syncStatus ?? this.syncStatus,
  );
  LocalWorkout copyWithCompanion(LocalWorkoutsCompanion data) {
    return LocalWorkout(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      programId: data.programId.present ? data.programId.value : this.programId,
      title: data.title.present ? data.title.value : this.title,
      discipline: data.discipline.present
          ? data.discipline.value
          : this.discipline,
      notes: data.notes.present ? data.notes.value : this.notes,
      difficultyTier: data.difficultyTier.present
          ? data.difficultyTier.value
          : this.difficultyTier,
      readinessSleep: data.readinessSleep.present
          ? data.readinessSleep.value
          : this.readinessSleep,
      readinessSoreness: data.readinessSoreness.present
          ? data.readinessSoreness.value
          : this.readinessSoreness,
      recoveryMode: data.recoveryMode.present
          ? data.recoveryMode.value
          : this.recoveryMode,
      startedAt: data.startedAt.present ? data.startedAt.value : this.startedAt,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
      durationSeconds: data.durationSeconds.present
          ? data.durationSeconds.value
          : this.durationSeconds,
      totalVolumeKg: data.totalVolumeKg.present
          ? data.totalVolumeKg.value
          : this.totalVolumeKg,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalWorkout(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('programId: $programId, ')
          ..write('title: $title, ')
          ..write('discipline: $discipline, ')
          ..write('notes: $notes, ')
          ..write('difficultyTier: $difficultyTier, ')
          ..write('readinessSleep: $readinessSleep, ')
          ..write('readinessSoreness: $readinessSoreness, ')
          ..write('recoveryMode: $recoveryMode, ')
          ..write('startedAt: $startedAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('totalVolumeKg: $totalVolumeKg, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    userId,
    programId,
    title,
    discipline,
    notes,
    difficultyTier,
    readinessSleep,
    readinessSoreness,
    recoveryMode,
    startedAt,
    completedAt,
    durationSeconds,
    totalVolumeKg,
    updatedAt,
    syncStatus,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalWorkout &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.programId == this.programId &&
          other.title == this.title &&
          other.discipline == this.discipline &&
          other.notes == this.notes &&
          other.difficultyTier == this.difficultyTier &&
          other.readinessSleep == this.readinessSleep &&
          other.readinessSoreness == this.readinessSoreness &&
          other.recoveryMode == this.recoveryMode &&
          other.startedAt == this.startedAt &&
          other.completedAt == this.completedAt &&
          other.durationSeconds == this.durationSeconds &&
          other.totalVolumeKg == this.totalVolumeKg &&
          other.updatedAt == this.updatedAt &&
          other.syncStatus == this.syncStatus);
}

class LocalWorkoutsCompanion extends UpdateCompanion<LocalWorkout> {
  final Value<String> id;
  final Value<String> userId;
  final Value<String?> programId;
  final Value<String> title;
  final Value<String> discipline;
  final Value<String?> notes;
  final Value<String?> difficultyTier;
  final Value<int?> readinessSleep;
  final Value<int?> readinessSoreness;
  final Value<bool> recoveryMode;
  final Value<DateTime> startedAt;
  final Value<DateTime?> completedAt;
  final Value<int?> durationSeconds;
  final Value<double> totalVolumeKg;
  final Value<DateTime> updatedAt;
  final Value<String> syncStatus;
  final Value<int> rowid;
  const LocalWorkoutsCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.programId = const Value.absent(),
    this.title = const Value.absent(),
    this.discipline = const Value.absent(),
    this.notes = const Value.absent(),
    this.difficultyTier = const Value.absent(),
    this.readinessSleep = const Value.absent(),
    this.readinessSoreness = const Value.absent(),
    this.recoveryMode = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.durationSeconds = const Value.absent(),
    this.totalVolumeKg = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalWorkoutsCompanion.insert({
    required String id,
    required String userId,
    this.programId = const Value.absent(),
    required String title,
    this.discipline = const Value.absent(),
    this.notes = const Value.absent(),
    this.difficultyTier = const Value.absent(),
    this.readinessSleep = const Value.absent(),
    this.readinessSoreness = const Value.absent(),
    this.recoveryMode = const Value.absent(),
    this.startedAt = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.durationSeconds = const Value.absent(),
    this.totalVolumeKg = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       userId = Value(userId),
       title = Value(title);
  static Insertable<LocalWorkout> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? programId,
    Expression<String>? title,
    Expression<String>? discipline,
    Expression<String>? notes,
    Expression<String>? difficultyTier,
    Expression<int>? readinessSleep,
    Expression<int>? readinessSoreness,
    Expression<bool>? recoveryMode,
    Expression<DateTime>? startedAt,
    Expression<DateTime>? completedAt,
    Expression<int>? durationSeconds,
    Expression<double>? totalVolumeKg,
    Expression<DateTime>? updatedAt,
    Expression<String>? syncStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (programId != null) 'program_id': programId,
      if (title != null) 'title': title,
      if (discipline != null) 'discipline': discipline,
      if (notes != null) 'notes': notes,
      if (difficultyTier != null) 'difficulty_tier': difficultyTier,
      if (readinessSleep != null) 'readiness_sleep': readinessSleep,
      if (readinessSoreness != null) 'readiness_soreness': readinessSoreness,
      if (recoveryMode != null) 'recovery_mode': recoveryMode,
      if (startedAt != null) 'started_at': startedAt,
      if (completedAt != null) 'completed_at': completedAt,
      if (durationSeconds != null) 'duration_seconds': durationSeconds,
      if (totalVolumeKg != null) 'total_volume_kg': totalVolumeKg,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalWorkoutsCompanion copyWith({
    Value<String>? id,
    Value<String>? userId,
    Value<String?>? programId,
    Value<String>? title,
    Value<String>? discipline,
    Value<String?>? notes,
    Value<String?>? difficultyTier,
    Value<int?>? readinessSleep,
    Value<int?>? readinessSoreness,
    Value<bool>? recoveryMode,
    Value<DateTime>? startedAt,
    Value<DateTime?>? completedAt,
    Value<int?>? durationSeconds,
    Value<double>? totalVolumeKg,
    Value<DateTime>? updatedAt,
    Value<String>? syncStatus,
    Value<int>? rowid,
  }) {
    return LocalWorkoutsCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      programId: programId ?? this.programId,
      title: title ?? this.title,
      discipline: discipline ?? this.discipline,
      notes: notes ?? this.notes,
      difficultyTier: difficultyTier ?? this.difficultyTier,
      readinessSleep: readinessSleep ?? this.readinessSleep,
      readinessSoreness: readinessSoreness ?? this.readinessSoreness,
      recoveryMode: recoveryMode ?? this.recoveryMode,
      startedAt: startedAt ?? this.startedAt,
      completedAt: completedAt ?? this.completedAt,
      durationSeconds: durationSeconds ?? this.durationSeconds,
      totalVolumeKg: totalVolumeKg ?? this.totalVolumeKg,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (programId.present) {
      map['program_id'] = Variable<String>(programId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (discipline.present) {
      map['discipline'] = Variable<String>(discipline.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (difficultyTier.present) {
      map['difficulty_tier'] = Variable<String>(difficultyTier.value);
    }
    if (readinessSleep.present) {
      map['readiness_sleep'] = Variable<int>(readinessSleep.value);
    }
    if (readinessSoreness.present) {
      map['readiness_soreness'] = Variable<int>(readinessSoreness.value);
    }
    if (recoveryMode.present) {
      map['recovery_mode'] = Variable<bool>(recoveryMode.value);
    }
    if (startedAt.present) {
      map['started_at'] = Variable<DateTime>(startedAt.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (durationSeconds.present) {
      map['duration_seconds'] = Variable<int>(durationSeconds.value);
    }
    if (totalVolumeKg.present) {
      map['total_volume_kg'] = Variable<double>(totalVolumeKg.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalWorkoutsCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('programId: $programId, ')
          ..write('title: $title, ')
          ..write('discipline: $discipline, ')
          ..write('notes: $notes, ')
          ..write('difficultyTier: $difficultyTier, ')
          ..write('readinessSleep: $readinessSleep, ')
          ..write('readinessSoreness: $readinessSoreness, ')
          ..write('recoveryMode: $recoveryMode, ')
          ..write('startedAt: $startedAt, ')
          ..write('completedAt: $completedAt, ')
          ..write('durationSeconds: $durationSeconds, ')
          ..write('totalVolumeKg: $totalVolumeKg, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalWorkoutSetsTable extends LocalWorkoutSets
    with TableInfo<$LocalWorkoutSetsTable, LocalWorkoutSet> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalWorkoutSetsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _workoutIdMeta = const VerificationMeta(
    'workoutId',
  );
  @override
  late final GeneratedColumn<String> workoutId = GeneratedColumn<String>(
    'workout_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _exerciseIdMeta = const VerificationMeta(
    'exerciseId',
  );
  @override
  late final GeneratedColumn<String> exerciseId = GeneratedColumn<String>(
    'exercise_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _setNumberMeta = const VerificationMeta(
    'setNumber',
  );
  @override
  late final GeneratedColumn<int> setNumber = GeneratedColumn<int>(
    'set_number',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _setTypeMeta = const VerificationMeta(
    'setType',
  );
  @override
  late final GeneratedColumn<String> setType = GeneratedColumn<String>(
    'set_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('working'),
  );
  static const VerificationMeta _repsMeta = const VerificationMeta('reps');
  @override
  late final GeneratedColumn<int> reps = GeneratedColumn<int>(
    'reps',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _weightKgMeta = const VerificationMeta(
    'weightKg',
  );
  @override
  late final GeneratedColumn<double> weightKg = GeneratedColumn<double>(
    'weight_kg',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _rpeMeta = const VerificationMeta('rpe');
  @override
  late final GeneratedColumn<double> rpe = GeneratedColumn<double>(
    'rpe',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _restSecondsMeta = const VerificationMeta(
    'restSeconds',
  );
  @override
  late final GeneratedColumn<int> restSeconds = GeneratedColumn<int>(
    'rest_seconds',
    aliasedName,
    true,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _e1rmKgMeta = const VerificationMeta('e1rmKg');
  @override
  late final GeneratedColumn<double> e1rmKg = GeneratedColumn<double>(
    'e1rm_kg',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _isPrMeta = const VerificationMeta('isPr');
  @override
  late final GeneratedColumn<bool> isPr = GeneratedColumn<bool>(
    'is_pr',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_pr" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _prTypeMeta = const VerificationMeta('prType');
  @override
  late final GeneratedColumn<String> prType = GeneratedColumn<String>(
    'pr_type',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _completedAtMeta = const VerificationMeta(
    'completedAt',
  );
  @override
  late final GeneratedColumn<DateTime> completedAt = GeneratedColumn<DateTime>(
    'completed_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    workoutId,
    userId,
    exerciseId,
    setNumber,
    setType,
    reps,
    weightKg,
    rpe,
    restSeconds,
    e1rmKg,
    isPr,
    prType,
    completedAt,
    updatedAt,
    syncStatus,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_workout_sets';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalWorkoutSet> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('workout_id')) {
      context.handle(
        _workoutIdMeta,
        workoutId.isAcceptableOrUnknown(data['workout_id']!, _workoutIdMeta),
      );
    } else if (isInserting) {
      context.missing(_workoutIdMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('exercise_id')) {
      context.handle(
        _exerciseIdMeta,
        exerciseId.isAcceptableOrUnknown(data['exercise_id']!, _exerciseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_exerciseIdMeta);
    }
    if (data.containsKey('set_number')) {
      context.handle(
        _setNumberMeta,
        setNumber.isAcceptableOrUnknown(data['set_number']!, _setNumberMeta),
      );
    } else if (isInserting) {
      context.missing(_setNumberMeta);
    }
    if (data.containsKey('set_type')) {
      context.handle(
        _setTypeMeta,
        setType.isAcceptableOrUnknown(data['set_type']!, _setTypeMeta),
      );
    }
    if (data.containsKey('reps')) {
      context.handle(
        _repsMeta,
        reps.isAcceptableOrUnknown(data['reps']!, _repsMeta),
      );
    } else if (isInserting) {
      context.missing(_repsMeta);
    }
    if (data.containsKey('weight_kg')) {
      context.handle(
        _weightKgMeta,
        weightKg.isAcceptableOrUnknown(data['weight_kg']!, _weightKgMeta),
      );
    }
    if (data.containsKey('rpe')) {
      context.handle(
        _rpeMeta,
        rpe.isAcceptableOrUnknown(data['rpe']!, _rpeMeta),
      );
    }
    if (data.containsKey('rest_seconds')) {
      context.handle(
        _restSecondsMeta,
        restSeconds.isAcceptableOrUnknown(
          data['rest_seconds']!,
          _restSecondsMeta,
        ),
      );
    }
    if (data.containsKey('e1rm_kg')) {
      context.handle(
        _e1rmKgMeta,
        e1rmKg.isAcceptableOrUnknown(data['e1rm_kg']!, _e1rmKgMeta),
      );
    }
    if (data.containsKey('is_pr')) {
      context.handle(
        _isPrMeta,
        isPr.isAcceptableOrUnknown(data['is_pr']!, _isPrMeta),
      );
    }
    if (data.containsKey('pr_type')) {
      context.handle(
        _prTypeMeta,
        prType.isAcceptableOrUnknown(data['pr_type']!, _prTypeMeta),
      );
    }
    if (data.containsKey('completed_at')) {
      context.handle(
        _completedAtMeta,
        completedAt.isAcceptableOrUnknown(
          data['completed_at']!,
          _completedAtMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalWorkoutSet map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalWorkoutSet(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      workoutId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}workout_id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      exerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exercise_id'],
      )!,
      setNumber: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}set_number'],
      )!,
      setType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}set_type'],
      )!,
      reps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}reps'],
      )!,
      weightKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}weight_kg'],
      )!,
      rpe: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}rpe'],
      ),
      restSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rest_seconds'],
      ),
      e1rmKg: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}e1rm_kg'],
      )!,
      isPr: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_pr'],
      )!,
      prType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}pr_type'],
      ),
      completedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}completed_at'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
    );
  }

  @override
  $LocalWorkoutSetsTable createAlias(String alias) {
    return $LocalWorkoutSetsTable(attachedDatabase, alias);
  }
}

class LocalWorkoutSet extends DataClass implements Insertable<LocalWorkoutSet> {
  final String id;
  final String workoutId;
  final String userId;
  final String exerciseId;
  final int setNumber;
  final String setType;
  final int reps;
  final double weightKg;
  final double? rpe;
  final int? restSeconds;
  final double e1rmKg;
  final bool isPr;
  final String? prType;
  final DateTime completedAt;
  final DateTime updatedAt;
  final String syncStatus;
  const LocalWorkoutSet({
    required this.id,
    required this.workoutId,
    required this.userId,
    required this.exerciseId,
    required this.setNumber,
    required this.setType,
    required this.reps,
    required this.weightKg,
    this.rpe,
    this.restSeconds,
    required this.e1rmKg,
    required this.isPr,
    this.prType,
    required this.completedAt,
    required this.updatedAt,
    required this.syncStatus,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['workout_id'] = Variable<String>(workoutId);
    map['user_id'] = Variable<String>(userId);
    map['exercise_id'] = Variable<String>(exerciseId);
    map['set_number'] = Variable<int>(setNumber);
    map['set_type'] = Variable<String>(setType);
    map['reps'] = Variable<int>(reps);
    map['weight_kg'] = Variable<double>(weightKg);
    if (!nullToAbsent || rpe != null) {
      map['rpe'] = Variable<double>(rpe);
    }
    if (!nullToAbsent || restSeconds != null) {
      map['rest_seconds'] = Variable<int>(restSeconds);
    }
    map['e1rm_kg'] = Variable<double>(e1rmKg);
    map['is_pr'] = Variable<bool>(isPr);
    if (!nullToAbsent || prType != null) {
      map['pr_type'] = Variable<String>(prType);
    }
    map['completed_at'] = Variable<DateTime>(completedAt);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['sync_status'] = Variable<String>(syncStatus);
    return map;
  }

  LocalWorkoutSetsCompanion toCompanion(bool nullToAbsent) {
    return LocalWorkoutSetsCompanion(
      id: Value(id),
      workoutId: Value(workoutId),
      userId: Value(userId),
      exerciseId: Value(exerciseId),
      setNumber: Value(setNumber),
      setType: Value(setType),
      reps: Value(reps),
      weightKg: Value(weightKg),
      rpe: rpe == null && nullToAbsent ? const Value.absent() : Value(rpe),
      restSeconds: restSeconds == null && nullToAbsent
          ? const Value.absent()
          : Value(restSeconds),
      e1rmKg: Value(e1rmKg),
      isPr: Value(isPr),
      prType: prType == null && nullToAbsent
          ? const Value.absent()
          : Value(prType),
      completedAt: Value(completedAt),
      updatedAt: Value(updatedAt),
      syncStatus: Value(syncStatus),
    );
  }

  factory LocalWorkoutSet.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalWorkoutSet(
      id: serializer.fromJson<String>(json['id']),
      workoutId: serializer.fromJson<String>(json['workoutId']),
      userId: serializer.fromJson<String>(json['userId']),
      exerciseId: serializer.fromJson<String>(json['exerciseId']),
      setNumber: serializer.fromJson<int>(json['setNumber']),
      setType: serializer.fromJson<String>(json['setType']),
      reps: serializer.fromJson<int>(json['reps']),
      weightKg: serializer.fromJson<double>(json['weightKg']),
      rpe: serializer.fromJson<double?>(json['rpe']),
      restSeconds: serializer.fromJson<int?>(json['restSeconds']),
      e1rmKg: serializer.fromJson<double>(json['e1rmKg']),
      isPr: serializer.fromJson<bool>(json['isPr']),
      prType: serializer.fromJson<String?>(json['prType']),
      completedAt: serializer.fromJson<DateTime>(json['completedAt']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'workoutId': serializer.toJson<String>(workoutId),
      'userId': serializer.toJson<String>(userId),
      'exerciseId': serializer.toJson<String>(exerciseId),
      'setNumber': serializer.toJson<int>(setNumber),
      'setType': serializer.toJson<String>(setType),
      'reps': serializer.toJson<int>(reps),
      'weightKg': serializer.toJson<double>(weightKg),
      'rpe': serializer.toJson<double?>(rpe),
      'restSeconds': serializer.toJson<int?>(restSeconds),
      'e1rmKg': serializer.toJson<double>(e1rmKg),
      'isPr': serializer.toJson<bool>(isPr),
      'prType': serializer.toJson<String?>(prType),
      'completedAt': serializer.toJson<DateTime>(completedAt),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'syncStatus': serializer.toJson<String>(syncStatus),
    };
  }

  LocalWorkoutSet copyWith({
    String? id,
    String? workoutId,
    String? userId,
    String? exerciseId,
    int? setNumber,
    String? setType,
    int? reps,
    double? weightKg,
    Value<double?> rpe = const Value.absent(),
    Value<int?> restSeconds = const Value.absent(),
    double? e1rmKg,
    bool? isPr,
    Value<String?> prType = const Value.absent(),
    DateTime? completedAt,
    DateTime? updatedAt,
    String? syncStatus,
  }) => LocalWorkoutSet(
    id: id ?? this.id,
    workoutId: workoutId ?? this.workoutId,
    userId: userId ?? this.userId,
    exerciseId: exerciseId ?? this.exerciseId,
    setNumber: setNumber ?? this.setNumber,
    setType: setType ?? this.setType,
    reps: reps ?? this.reps,
    weightKg: weightKg ?? this.weightKg,
    rpe: rpe.present ? rpe.value : this.rpe,
    restSeconds: restSeconds.present ? restSeconds.value : this.restSeconds,
    e1rmKg: e1rmKg ?? this.e1rmKg,
    isPr: isPr ?? this.isPr,
    prType: prType.present ? prType.value : this.prType,
    completedAt: completedAt ?? this.completedAt,
    updatedAt: updatedAt ?? this.updatedAt,
    syncStatus: syncStatus ?? this.syncStatus,
  );
  LocalWorkoutSet copyWithCompanion(LocalWorkoutSetsCompanion data) {
    return LocalWorkoutSet(
      id: data.id.present ? data.id.value : this.id,
      workoutId: data.workoutId.present ? data.workoutId.value : this.workoutId,
      userId: data.userId.present ? data.userId.value : this.userId,
      exerciseId: data.exerciseId.present
          ? data.exerciseId.value
          : this.exerciseId,
      setNumber: data.setNumber.present ? data.setNumber.value : this.setNumber,
      setType: data.setType.present ? data.setType.value : this.setType,
      reps: data.reps.present ? data.reps.value : this.reps,
      weightKg: data.weightKg.present ? data.weightKg.value : this.weightKg,
      rpe: data.rpe.present ? data.rpe.value : this.rpe,
      restSeconds: data.restSeconds.present
          ? data.restSeconds.value
          : this.restSeconds,
      e1rmKg: data.e1rmKg.present ? data.e1rmKg.value : this.e1rmKg,
      isPr: data.isPr.present ? data.isPr.value : this.isPr,
      prType: data.prType.present ? data.prType.value : this.prType,
      completedAt: data.completedAt.present
          ? data.completedAt.value
          : this.completedAt,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalWorkoutSet(')
          ..write('id: $id, ')
          ..write('workoutId: $workoutId, ')
          ..write('userId: $userId, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('setNumber: $setNumber, ')
          ..write('setType: $setType, ')
          ..write('reps: $reps, ')
          ..write('weightKg: $weightKg, ')
          ..write('rpe: $rpe, ')
          ..write('restSeconds: $restSeconds, ')
          ..write('e1rmKg: $e1rmKg, ')
          ..write('isPr: $isPr, ')
          ..write('prType: $prType, ')
          ..write('completedAt: $completedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    workoutId,
    userId,
    exerciseId,
    setNumber,
    setType,
    reps,
    weightKg,
    rpe,
    restSeconds,
    e1rmKg,
    isPr,
    prType,
    completedAt,
    updatedAt,
    syncStatus,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalWorkoutSet &&
          other.id == this.id &&
          other.workoutId == this.workoutId &&
          other.userId == this.userId &&
          other.exerciseId == this.exerciseId &&
          other.setNumber == this.setNumber &&
          other.setType == this.setType &&
          other.reps == this.reps &&
          other.weightKg == this.weightKg &&
          other.rpe == this.rpe &&
          other.restSeconds == this.restSeconds &&
          other.e1rmKg == this.e1rmKg &&
          other.isPr == this.isPr &&
          other.prType == this.prType &&
          other.completedAt == this.completedAt &&
          other.updatedAt == this.updatedAt &&
          other.syncStatus == this.syncStatus);
}

class LocalWorkoutSetsCompanion extends UpdateCompanion<LocalWorkoutSet> {
  final Value<String> id;
  final Value<String> workoutId;
  final Value<String> userId;
  final Value<String> exerciseId;
  final Value<int> setNumber;
  final Value<String> setType;
  final Value<int> reps;
  final Value<double> weightKg;
  final Value<double?> rpe;
  final Value<int?> restSeconds;
  final Value<double> e1rmKg;
  final Value<bool> isPr;
  final Value<String?> prType;
  final Value<DateTime> completedAt;
  final Value<DateTime> updatedAt;
  final Value<String> syncStatus;
  final Value<int> rowid;
  const LocalWorkoutSetsCompanion({
    this.id = const Value.absent(),
    this.workoutId = const Value.absent(),
    this.userId = const Value.absent(),
    this.exerciseId = const Value.absent(),
    this.setNumber = const Value.absent(),
    this.setType = const Value.absent(),
    this.reps = const Value.absent(),
    this.weightKg = const Value.absent(),
    this.rpe = const Value.absent(),
    this.restSeconds = const Value.absent(),
    this.e1rmKg = const Value.absent(),
    this.isPr = const Value.absent(),
    this.prType = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalWorkoutSetsCompanion.insert({
    required String id,
    required String workoutId,
    required String userId,
    required String exerciseId,
    required int setNumber,
    this.setType = const Value.absent(),
    required int reps,
    this.weightKg = const Value.absent(),
    this.rpe = const Value.absent(),
    this.restSeconds = const Value.absent(),
    this.e1rmKg = const Value.absent(),
    this.isPr = const Value.absent(),
    this.prType = const Value.absent(),
    this.completedAt = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       workoutId = Value(workoutId),
       userId = Value(userId),
       exerciseId = Value(exerciseId),
       setNumber = Value(setNumber),
       reps = Value(reps);
  static Insertable<LocalWorkoutSet> custom({
    Expression<String>? id,
    Expression<String>? workoutId,
    Expression<String>? userId,
    Expression<String>? exerciseId,
    Expression<int>? setNumber,
    Expression<String>? setType,
    Expression<int>? reps,
    Expression<double>? weightKg,
    Expression<double>? rpe,
    Expression<int>? restSeconds,
    Expression<double>? e1rmKg,
    Expression<bool>? isPr,
    Expression<String>? prType,
    Expression<DateTime>? completedAt,
    Expression<DateTime>? updatedAt,
    Expression<String>? syncStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (workoutId != null) 'workout_id': workoutId,
      if (userId != null) 'user_id': userId,
      if (exerciseId != null) 'exercise_id': exerciseId,
      if (setNumber != null) 'set_number': setNumber,
      if (setType != null) 'set_type': setType,
      if (reps != null) 'reps': reps,
      if (weightKg != null) 'weight_kg': weightKg,
      if (rpe != null) 'rpe': rpe,
      if (restSeconds != null) 'rest_seconds': restSeconds,
      if (e1rmKg != null) 'e1rm_kg': e1rmKg,
      if (isPr != null) 'is_pr': isPr,
      if (prType != null) 'pr_type': prType,
      if (completedAt != null) 'completed_at': completedAt,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalWorkoutSetsCompanion copyWith({
    Value<String>? id,
    Value<String>? workoutId,
    Value<String>? userId,
    Value<String>? exerciseId,
    Value<int>? setNumber,
    Value<String>? setType,
    Value<int>? reps,
    Value<double>? weightKg,
    Value<double?>? rpe,
    Value<int?>? restSeconds,
    Value<double>? e1rmKg,
    Value<bool>? isPr,
    Value<String?>? prType,
    Value<DateTime>? completedAt,
    Value<DateTime>? updatedAt,
    Value<String>? syncStatus,
    Value<int>? rowid,
  }) {
    return LocalWorkoutSetsCompanion(
      id: id ?? this.id,
      workoutId: workoutId ?? this.workoutId,
      userId: userId ?? this.userId,
      exerciseId: exerciseId ?? this.exerciseId,
      setNumber: setNumber ?? this.setNumber,
      setType: setType ?? this.setType,
      reps: reps ?? this.reps,
      weightKg: weightKg ?? this.weightKg,
      rpe: rpe ?? this.rpe,
      restSeconds: restSeconds ?? this.restSeconds,
      e1rmKg: e1rmKg ?? this.e1rmKg,
      isPr: isPr ?? this.isPr,
      prType: prType ?? this.prType,
      completedAt: completedAt ?? this.completedAt,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (workoutId.present) {
      map['workout_id'] = Variable<String>(workoutId.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (exerciseId.present) {
      map['exercise_id'] = Variable<String>(exerciseId.value);
    }
    if (setNumber.present) {
      map['set_number'] = Variable<int>(setNumber.value);
    }
    if (setType.present) {
      map['set_type'] = Variable<String>(setType.value);
    }
    if (reps.present) {
      map['reps'] = Variable<int>(reps.value);
    }
    if (weightKg.present) {
      map['weight_kg'] = Variable<double>(weightKg.value);
    }
    if (rpe.present) {
      map['rpe'] = Variable<double>(rpe.value);
    }
    if (restSeconds.present) {
      map['rest_seconds'] = Variable<int>(restSeconds.value);
    }
    if (e1rmKg.present) {
      map['e1rm_kg'] = Variable<double>(e1rmKg.value);
    }
    if (isPr.present) {
      map['is_pr'] = Variable<bool>(isPr.value);
    }
    if (prType.present) {
      map['pr_type'] = Variable<String>(prType.value);
    }
    if (completedAt.present) {
      map['completed_at'] = Variable<DateTime>(completedAt.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalWorkoutSetsCompanion(')
          ..write('id: $id, ')
          ..write('workoutId: $workoutId, ')
          ..write('userId: $userId, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('setNumber: $setNumber, ')
          ..write('setType: $setType, ')
          ..write('reps: $reps, ')
          ..write('weightKg: $weightKg, ')
          ..write('rpe: $rpe, ')
          ..write('restSeconds: $restSeconds, ')
          ..write('e1rmKg: $e1rmKg, ')
          ..write('isPr: $isPr, ')
          ..write('prType: $prType, ')
          ..write('completedAt: $completedAt, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalCustomWorkoutsTable extends LocalCustomWorkouts
    with TableInfo<$LocalCustomWorkoutsTable, LocalCustomWorkout> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalCustomWorkoutsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _titleMeta = const VerificationMeta('title');
  @override
  late final GeneratedColumn<String> title = GeneratedColumn<String>(
    'title',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _disciplineMeta = const VerificationMeta(
    'discipline',
  );
  @override
  late final GeneratedColumn<String> discipline = GeneratedColumn<String>(
    'discipline',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('Athletic'),
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    userId,
    title,
    discipline,
    notes,
    updatedAt,
    syncStatus,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_custom_workouts';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalCustomWorkout> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('title')) {
      context.handle(
        _titleMeta,
        title.isAcceptableOrUnknown(data['title']!, _titleMeta),
      );
    } else if (isInserting) {
      context.missing(_titleMeta);
    }
    if (data.containsKey('discipline')) {
      context.handle(
        _disciplineMeta,
        discipline.isAcceptableOrUnknown(data['discipline']!, _disciplineMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalCustomWorkout map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalCustomWorkout(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      title: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}title'],
      )!,
      discipline: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}discipline'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
    );
  }

  @override
  $LocalCustomWorkoutsTable createAlias(String alias) {
    return $LocalCustomWorkoutsTable(attachedDatabase, alias);
  }
}

class LocalCustomWorkout extends DataClass
    implements Insertable<LocalCustomWorkout> {
  final String id;
  final String userId;
  final String title;
  final String discipline;
  final String? notes;
  final DateTime updatedAt;
  final String syncStatus;
  const LocalCustomWorkout({
    required this.id,
    required this.userId,
    required this.title,
    required this.discipline,
    this.notes,
    required this.updatedAt,
    required this.syncStatus,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['user_id'] = Variable<String>(userId);
    map['title'] = Variable<String>(title);
    map['discipline'] = Variable<String>(discipline);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['sync_status'] = Variable<String>(syncStatus);
    return map;
  }

  LocalCustomWorkoutsCompanion toCompanion(bool nullToAbsent) {
    return LocalCustomWorkoutsCompanion(
      id: Value(id),
      userId: Value(userId),
      title: Value(title),
      discipline: Value(discipline),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      updatedAt: Value(updatedAt),
      syncStatus: Value(syncStatus),
    );
  }

  factory LocalCustomWorkout.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalCustomWorkout(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      title: serializer.fromJson<String>(json['title']),
      discipline: serializer.fromJson<String>(json['discipline']),
      notes: serializer.fromJson<String?>(json['notes']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String>(userId),
      'title': serializer.toJson<String>(title),
      'discipline': serializer.toJson<String>(discipline),
      'notes': serializer.toJson<String?>(notes),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'syncStatus': serializer.toJson<String>(syncStatus),
    };
  }

  LocalCustomWorkout copyWith({
    String? id,
    String? userId,
    String? title,
    String? discipline,
    Value<String?> notes = const Value.absent(),
    DateTime? updatedAt,
    String? syncStatus,
  }) => LocalCustomWorkout(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    title: title ?? this.title,
    discipline: discipline ?? this.discipline,
    notes: notes.present ? notes.value : this.notes,
    updatedAt: updatedAt ?? this.updatedAt,
    syncStatus: syncStatus ?? this.syncStatus,
  );
  LocalCustomWorkout copyWithCompanion(LocalCustomWorkoutsCompanion data) {
    return LocalCustomWorkout(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      title: data.title.present ? data.title.value : this.title,
      discipline: data.discipline.present
          ? data.discipline.value
          : this.discipline,
      notes: data.notes.present ? data.notes.value : this.notes,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalCustomWorkout(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('title: $title, ')
          ..write('discipline: $discipline, ')
          ..write('notes: $notes, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode =>
      Object.hash(id, userId, title, discipline, notes, updatedAt, syncStatus);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalCustomWorkout &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.title == this.title &&
          other.discipline == this.discipline &&
          other.notes == this.notes &&
          other.updatedAt == this.updatedAt &&
          other.syncStatus == this.syncStatus);
}

class LocalCustomWorkoutsCompanion extends UpdateCompanion<LocalCustomWorkout> {
  final Value<String> id;
  final Value<String> userId;
  final Value<String> title;
  final Value<String> discipline;
  final Value<String?> notes;
  final Value<DateTime> updatedAt;
  final Value<String> syncStatus;
  final Value<int> rowid;
  const LocalCustomWorkoutsCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.title = const Value.absent(),
    this.discipline = const Value.absent(),
    this.notes = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalCustomWorkoutsCompanion.insert({
    required String id,
    required String userId,
    required String title,
    this.discipline = const Value.absent(),
    this.notes = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       userId = Value(userId),
       title = Value(title);
  static Insertable<LocalCustomWorkout> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? title,
    Expression<String>? discipline,
    Expression<String>? notes,
    Expression<DateTime>? updatedAt,
    Expression<String>? syncStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (title != null) 'title': title,
      if (discipline != null) 'discipline': discipline,
      if (notes != null) 'notes': notes,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalCustomWorkoutsCompanion copyWith({
    Value<String>? id,
    Value<String>? userId,
    Value<String>? title,
    Value<String>? discipline,
    Value<String?>? notes,
    Value<DateTime>? updatedAt,
    Value<String>? syncStatus,
    Value<int>? rowid,
  }) {
    return LocalCustomWorkoutsCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      title: title ?? this.title,
      discipline: discipline ?? this.discipline,
      notes: notes ?? this.notes,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (title.present) {
      map['title'] = Variable<String>(title.value);
    }
    if (discipline.present) {
      map['discipline'] = Variable<String>(discipline.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalCustomWorkoutsCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('title: $title, ')
          ..write('discipline: $discipline, ')
          ..write('notes: $notes, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalCustomWorkoutExercisesTable extends LocalCustomWorkoutExercises
    with
        TableInfo<
          $LocalCustomWorkoutExercisesTable,
          LocalCustomWorkoutExercise
        > {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalCustomWorkoutExercisesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _customWorkoutIdMeta = const VerificationMeta(
    'customWorkoutId',
  );
  @override
  late final GeneratedColumn<String> customWorkoutId = GeneratedColumn<String>(
    'custom_workout_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _exerciseIdMeta = const VerificationMeta(
    'exerciseId',
  );
  @override
  late final GeneratedColumn<String> exerciseId = GeneratedColumn<String>(
    'exercise_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sortOrderMeta = const VerificationMeta(
    'sortOrder',
  );
  @override
  late final GeneratedColumn<int> sortOrder = GeneratedColumn<int>(
    'sort_order',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(0),
  );
  static const VerificationMeta _targetSetsMeta = const VerificationMeta(
    'targetSets',
  );
  @override
  late final GeneratedColumn<int> targetSets = GeneratedColumn<int>(
    'target_sets',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(3),
  );
  static const VerificationMeta _targetRepsMeta = const VerificationMeta(
    'targetReps',
  );
  @override
  late final GeneratedColumn<int> targetReps = GeneratedColumn<int>(
    'target_reps',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(10),
  );
  static const VerificationMeta _roundSecondsMeta = const VerificationMeta(
    'roundSeconds',
  );
  @override
  late final GeneratedColumn<int> roundSeconds = GeneratedColumn<int>(
    'round_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(180),
  );
  static const VerificationMeta _restSecondsMeta = const VerificationMeta(
    'restSeconds',
  );
  @override
  late final GeneratedColumn<int> restSeconds = GeneratedColumn<int>(
    'rest_seconds',
    aliasedName,
    false,
    type: DriftSqlType.int,
    requiredDuringInsert: false,
    defaultValue: const Constant(90),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    customWorkoutId,
    userId,
    exerciseId,
    sortOrder,
    targetSets,
    targetReps,
    roundSeconds,
    restSeconds,
    updatedAt,
    syncStatus,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_custom_workout_exercises';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalCustomWorkoutExercise> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('custom_workout_id')) {
      context.handle(
        _customWorkoutIdMeta,
        customWorkoutId.isAcceptableOrUnknown(
          data['custom_workout_id']!,
          _customWorkoutIdMeta,
        ),
      );
    } else if (isInserting) {
      context.missing(_customWorkoutIdMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('exercise_id')) {
      context.handle(
        _exerciseIdMeta,
        exerciseId.isAcceptableOrUnknown(data['exercise_id']!, _exerciseIdMeta),
      );
    } else if (isInserting) {
      context.missing(_exerciseIdMeta);
    }
    if (data.containsKey('sort_order')) {
      context.handle(
        _sortOrderMeta,
        sortOrder.isAcceptableOrUnknown(data['sort_order']!, _sortOrderMeta),
      );
    }
    if (data.containsKey('target_sets')) {
      context.handle(
        _targetSetsMeta,
        targetSets.isAcceptableOrUnknown(data['target_sets']!, _targetSetsMeta),
      );
    }
    if (data.containsKey('target_reps')) {
      context.handle(
        _targetRepsMeta,
        targetReps.isAcceptableOrUnknown(data['target_reps']!, _targetRepsMeta),
      );
    }
    if (data.containsKey('round_seconds')) {
      context.handle(
        _roundSecondsMeta,
        roundSeconds.isAcceptableOrUnknown(
          data['round_seconds']!,
          _roundSecondsMeta,
        ),
      );
    }
    if (data.containsKey('rest_seconds')) {
      context.handle(
        _restSecondsMeta,
        restSeconds.isAcceptableOrUnknown(
          data['rest_seconds']!,
          _restSecondsMeta,
        ),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalCustomWorkoutExercise map(
    Map<String, dynamic> data, {
    String? tablePrefix,
  }) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalCustomWorkoutExercise(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      customWorkoutId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}custom_workout_id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      exerciseId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}exercise_id'],
      )!,
      sortOrder: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}sort_order'],
      )!,
      targetSets: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_sets'],
      )!,
      targetReps: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}target_reps'],
      )!,
      roundSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}round_seconds'],
      )!,
      restSeconds: attachedDatabase.typeMapping.read(
        DriftSqlType.int,
        data['${effectivePrefix}rest_seconds'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
    );
  }

  @override
  $LocalCustomWorkoutExercisesTable createAlias(String alias) {
    return $LocalCustomWorkoutExercisesTable(attachedDatabase, alias);
  }
}

class LocalCustomWorkoutExercise extends DataClass
    implements Insertable<LocalCustomWorkoutExercise> {
  final String id;
  final String customWorkoutId;
  final String userId;
  final String exerciseId;
  final int sortOrder;
  final int targetSets;
  final int targetReps;
  final int roundSeconds;
  final int restSeconds;
  final DateTime updatedAt;
  final String syncStatus;
  const LocalCustomWorkoutExercise({
    required this.id,
    required this.customWorkoutId,
    required this.userId,
    required this.exerciseId,
    required this.sortOrder,
    required this.targetSets,
    required this.targetReps,
    required this.roundSeconds,
    required this.restSeconds,
    required this.updatedAt,
    required this.syncStatus,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['custom_workout_id'] = Variable<String>(customWorkoutId);
    map['user_id'] = Variable<String>(userId);
    map['exercise_id'] = Variable<String>(exerciseId);
    map['sort_order'] = Variable<int>(sortOrder);
    map['target_sets'] = Variable<int>(targetSets);
    map['target_reps'] = Variable<int>(targetReps);
    map['round_seconds'] = Variable<int>(roundSeconds);
    map['rest_seconds'] = Variable<int>(restSeconds);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['sync_status'] = Variable<String>(syncStatus);
    return map;
  }

  LocalCustomWorkoutExercisesCompanion toCompanion(bool nullToAbsent) {
    return LocalCustomWorkoutExercisesCompanion(
      id: Value(id),
      customWorkoutId: Value(customWorkoutId),
      userId: Value(userId),
      exerciseId: Value(exerciseId),
      sortOrder: Value(sortOrder),
      targetSets: Value(targetSets),
      targetReps: Value(targetReps),
      roundSeconds: Value(roundSeconds),
      restSeconds: Value(restSeconds),
      updatedAt: Value(updatedAt),
      syncStatus: Value(syncStatus),
    );
  }

  factory LocalCustomWorkoutExercise.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalCustomWorkoutExercise(
      id: serializer.fromJson<String>(json['id']),
      customWorkoutId: serializer.fromJson<String>(json['customWorkoutId']),
      userId: serializer.fromJson<String>(json['userId']),
      exerciseId: serializer.fromJson<String>(json['exerciseId']),
      sortOrder: serializer.fromJson<int>(json['sortOrder']),
      targetSets: serializer.fromJson<int>(json['targetSets']),
      targetReps: serializer.fromJson<int>(json['targetReps']),
      roundSeconds: serializer.fromJson<int>(json['roundSeconds']),
      restSeconds: serializer.fromJson<int>(json['restSeconds']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'customWorkoutId': serializer.toJson<String>(customWorkoutId),
      'userId': serializer.toJson<String>(userId),
      'exerciseId': serializer.toJson<String>(exerciseId),
      'sortOrder': serializer.toJson<int>(sortOrder),
      'targetSets': serializer.toJson<int>(targetSets),
      'targetReps': serializer.toJson<int>(targetReps),
      'roundSeconds': serializer.toJson<int>(roundSeconds),
      'restSeconds': serializer.toJson<int>(restSeconds),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'syncStatus': serializer.toJson<String>(syncStatus),
    };
  }

  LocalCustomWorkoutExercise copyWith({
    String? id,
    String? customWorkoutId,
    String? userId,
    String? exerciseId,
    int? sortOrder,
    int? targetSets,
    int? targetReps,
    int? roundSeconds,
    int? restSeconds,
    DateTime? updatedAt,
    String? syncStatus,
  }) => LocalCustomWorkoutExercise(
    id: id ?? this.id,
    customWorkoutId: customWorkoutId ?? this.customWorkoutId,
    userId: userId ?? this.userId,
    exerciseId: exerciseId ?? this.exerciseId,
    sortOrder: sortOrder ?? this.sortOrder,
    targetSets: targetSets ?? this.targetSets,
    targetReps: targetReps ?? this.targetReps,
    roundSeconds: roundSeconds ?? this.roundSeconds,
    restSeconds: restSeconds ?? this.restSeconds,
    updatedAt: updatedAt ?? this.updatedAt,
    syncStatus: syncStatus ?? this.syncStatus,
  );
  LocalCustomWorkoutExercise copyWithCompanion(
    LocalCustomWorkoutExercisesCompanion data,
  ) {
    return LocalCustomWorkoutExercise(
      id: data.id.present ? data.id.value : this.id,
      customWorkoutId: data.customWorkoutId.present
          ? data.customWorkoutId.value
          : this.customWorkoutId,
      userId: data.userId.present ? data.userId.value : this.userId,
      exerciseId: data.exerciseId.present
          ? data.exerciseId.value
          : this.exerciseId,
      sortOrder: data.sortOrder.present ? data.sortOrder.value : this.sortOrder,
      targetSets: data.targetSets.present
          ? data.targetSets.value
          : this.targetSets,
      targetReps: data.targetReps.present
          ? data.targetReps.value
          : this.targetReps,
      roundSeconds: data.roundSeconds.present
          ? data.roundSeconds.value
          : this.roundSeconds,
      restSeconds: data.restSeconds.present
          ? data.restSeconds.value
          : this.restSeconds,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalCustomWorkoutExercise(')
          ..write('id: $id, ')
          ..write('customWorkoutId: $customWorkoutId, ')
          ..write('userId: $userId, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('targetSets: $targetSets, ')
          ..write('targetReps: $targetReps, ')
          ..write('roundSeconds: $roundSeconds, ')
          ..write('restSeconds: $restSeconds, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    customWorkoutId,
    userId,
    exerciseId,
    sortOrder,
    targetSets,
    targetReps,
    roundSeconds,
    restSeconds,
    updatedAt,
    syncStatus,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalCustomWorkoutExercise &&
          other.id == this.id &&
          other.customWorkoutId == this.customWorkoutId &&
          other.userId == this.userId &&
          other.exerciseId == this.exerciseId &&
          other.sortOrder == this.sortOrder &&
          other.targetSets == this.targetSets &&
          other.targetReps == this.targetReps &&
          other.roundSeconds == this.roundSeconds &&
          other.restSeconds == this.restSeconds &&
          other.updatedAt == this.updatedAt &&
          other.syncStatus == this.syncStatus);
}

class LocalCustomWorkoutExercisesCompanion
    extends UpdateCompanion<LocalCustomWorkoutExercise> {
  final Value<String> id;
  final Value<String> customWorkoutId;
  final Value<String> userId;
  final Value<String> exerciseId;
  final Value<int> sortOrder;
  final Value<int> targetSets;
  final Value<int> targetReps;
  final Value<int> roundSeconds;
  final Value<int> restSeconds;
  final Value<DateTime> updatedAt;
  final Value<String> syncStatus;
  final Value<int> rowid;
  const LocalCustomWorkoutExercisesCompanion({
    this.id = const Value.absent(),
    this.customWorkoutId = const Value.absent(),
    this.userId = const Value.absent(),
    this.exerciseId = const Value.absent(),
    this.sortOrder = const Value.absent(),
    this.targetSets = const Value.absent(),
    this.targetReps = const Value.absent(),
    this.roundSeconds = const Value.absent(),
    this.restSeconds = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalCustomWorkoutExercisesCompanion.insert({
    required String id,
    required String customWorkoutId,
    required String userId,
    required String exerciseId,
    this.sortOrder = const Value.absent(),
    this.targetSets = const Value.absent(),
    this.targetReps = const Value.absent(),
    this.roundSeconds = const Value.absent(),
    this.restSeconds = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       customWorkoutId = Value(customWorkoutId),
       userId = Value(userId),
       exerciseId = Value(exerciseId);
  static Insertable<LocalCustomWorkoutExercise> custom({
    Expression<String>? id,
    Expression<String>? customWorkoutId,
    Expression<String>? userId,
    Expression<String>? exerciseId,
    Expression<int>? sortOrder,
    Expression<int>? targetSets,
    Expression<int>? targetReps,
    Expression<int>? roundSeconds,
    Expression<int>? restSeconds,
    Expression<DateTime>? updatedAt,
    Expression<String>? syncStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (customWorkoutId != null) 'custom_workout_id': customWorkoutId,
      if (userId != null) 'user_id': userId,
      if (exerciseId != null) 'exercise_id': exerciseId,
      if (sortOrder != null) 'sort_order': sortOrder,
      if (targetSets != null) 'target_sets': targetSets,
      if (targetReps != null) 'target_reps': targetReps,
      if (roundSeconds != null) 'round_seconds': roundSeconds,
      if (restSeconds != null) 'rest_seconds': restSeconds,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalCustomWorkoutExercisesCompanion copyWith({
    Value<String>? id,
    Value<String>? customWorkoutId,
    Value<String>? userId,
    Value<String>? exerciseId,
    Value<int>? sortOrder,
    Value<int>? targetSets,
    Value<int>? targetReps,
    Value<int>? roundSeconds,
    Value<int>? restSeconds,
    Value<DateTime>? updatedAt,
    Value<String>? syncStatus,
    Value<int>? rowid,
  }) {
    return LocalCustomWorkoutExercisesCompanion(
      id: id ?? this.id,
      customWorkoutId: customWorkoutId ?? this.customWorkoutId,
      userId: userId ?? this.userId,
      exerciseId: exerciseId ?? this.exerciseId,
      sortOrder: sortOrder ?? this.sortOrder,
      targetSets: targetSets ?? this.targetSets,
      targetReps: targetReps ?? this.targetReps,
      roundSeconds: roundSeconds ?? this.roundSeconds,
      restSeconds: restSeconds ?? this.restSeconds,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (customWorkoutId.present) {
      map['custom_workout_id'] = Variable<String>(customWorkoutId.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (exerciseId.present) {
      map['exercise_id'] = Variable<String>(exerciseId.value);
    }
    if (sortOrder.present) {
      map['sort_order'] = Variable<int>(sortOrder.value);
    }
    if (targetSets.present) {
      map['target_sets'] = Variable<int>(targetSets.value);
    }
    if (targetReps.present) {
      map['target_reps'] = Variable<int>(targetReps.value);
    }
    if (roundSeconds.present) {
      map['round_seconds'] = Variable<int>(roundSeconds.value);
    }
    if (restSeconds.present) {
      map['rest_seconds'] = Variable<int>(restSeconds.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalCustomWorkoutExercisesCompanion(')
          ..write('id: $id, ')
          ..write('customWorkoutId: $customWorkoutId, ')
          ..write('userId: $userId, ')
          ..write('exerciseId: $exerciseId, ')
          ..write('sortOrder: $sortOrder, ')
          ..write('targetSets: $targetSets, ')
          ..write('targetReps: $targetReps, ')
          ..write('roundSeconds: $roundSeconds, ')
          ..write('restSeconds: $restSeconds, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalSavedMealsTable extends LocalSavedMeals
    with TableInfo<$LocalSavedMealsTable, LocalSavedMeal> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalSavedMealsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _descriptionMeta = const VerificationMeta(
    'description',
  );
  @override
  late final GeneratedColumn<String> description = GeneratedColumn<String>(
    'description',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _barcodeMeta = const VerificationMeta(
    'barcode',
  );
  @override
  late final GeneratedColumn<String> barcode = GeneratedColumn<String>(
    'barcode',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('custom'),
  );
  static const VerificationMeta _externalFoodIdMeta = const VerificationMeta(
    'externalFoodId',
  );
  @override
  late final GeneratedColumn<String> externalFoodId = GeneratedColumn<String>(
    'external_food_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _servingSizeGMeta = const VerificationMeta(
    'servingSizeG',
  );
  @override
  late final GeneratedColumn<double> servingSizeG = GeneratedColumn<double>(
    'serving_size_g',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _servingLabelMeta = const VerificationMeta(
    'servingLabel',
  );
  @override
  late final GeneratedColumn<String> servingLabel = GeneratedColumn<String>(
    'serving_label',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _caloriesMeta = const VerificationMeta(
    'calories',
  );
  @override
  late final GeneratedColumn<double> calories = GeneratedColumn<double>(
    'calories',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _proteinGMeta = const VerificationMeta(
    'proteinG',
  );
  @override
  late final GeneratedColumn<double> proteinG = GeneratedColumn<double>(
    'protein_g',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _carbsGMeta = const VerificationMeta('carbsG');
  @override
  late final GeneratedColumn<double> carbsG = GeneratedColumn<double>(
    'carbs_g',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _fatGMeta = const VerificationMeta('fatG');
  @override
  late final GeneratedColumn<double> fatG = GeneratedColumn<double>(
    'fat_g',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _fiberGMeta = const VerificationMeta('fiberG');
  @override
  late final GeneratedColumn<double> fiberG = GeneratedColumn<double>(
    'fiber_g',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _ingredientsJsonMeta = const VerificationMeta(
    'ingredientsJson',
  );
  @override
  late final GeneratedColumn<String> ingredientsJson = GeneratedColumn<String>(
    'ingredients_json',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('[]'),
  );
  static const VerificationMeta _imageUrlMeta = const VerificationMeta(
    'imageUrl',
  );
  @override
  late final GeneratedColumn<String> imageUrl = GeneratedColumn<String>(
    'image_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _isFavoriteMeta = const VerificationMeta(
    'isFavorite',
  );
  @override
  late final GeneratedColumn<bool> isFavorite = GeneratedColumn<bool>(
    'is_favorite',
    aliasedName,
    false,
    type: DriftSqlType.bool,
    requiredDuringInsert: false,
    defaultConstraints: GeneratedColumn.constraintIsAlways(
      'CHECK ("is_favorite" IN (0, 1))',
    ),
    defaultValue: const Constant(false),
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    userId,
    name,
    description,
    barcode,
    source,
    externalFoodId,
    servingSizeG,
    servingLabel,
    calories,
    proteinG,
    carbsG,
    fatG,
    fiberG,
    ingredientsJson,
    imageUrl,
    isFavorite,
    updatedAt,
    syncStatus,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_saved_meals';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalSavedMeal> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('description')) {
      context.handle(
        _descriptionMeta,
        description.isAcceptableOrUnknown(
          data['description']!,
          _descriptionMeta,
        ),
      );
    }
    if (data.containsKey('barcode')) {
      context.handle(
        _barcodeMeta,
        barcode.isAcceptableOrUnknown(data['barcode']!, _barcodeMeta),
      );
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    if (data.containsKey('external_food_id')) {
      context.handle(
        _externalFoodIdMeta,
        externalFoodId.isAcceptableOrUnknown(
          data['external_food_id']!,
          _externalFoodIdMeta,
        ),
      );
    }
    if (data.containsKey('serving_size_g')) {
      context.handle(
        _servingSizeGMeta,
        servingSizeG.isAcceptableOrUnknown(
          data['serving_size_g']!,
          _servingSizeGMeta,
        ),
      );
    }
    if (data.containsKey('serving_label')) {
      context.handle(
        _servingLabelMeta,
        servingLabel.isAcceptableOrUnknown(
          data['serving_label']!,
          _servingLabelMeta,
        ),
      );
    }
    if (data.containsKey('calories')) {
      context.handle(
        _caloriesMeta,
        calories.isAcceptableOrUnknown(data['calories']!, _caloriesMeta),
      );
    }
    if (data.containsKey('protein_g')) {
      context.handle(
        _proteinGMeta,
        proteinG.isAcceptableOrUnknown(data['protein_g']!, _proteinGMeta),
      );
    }
    if (data.containsKey('carbs_g')) {
      context.handle(
        _carbsGMeta,
        carbsG.isAcceptableOrUnknown(data['carbs_g']!, _carbsGMeta),
      );
    }
    if (data.containsKey('fat_g')) {
      context.handle(
        _fatGMeta,
        fatG.isAcceptableOrUnknown(data['fat_g']!, _fatGMeta),
      );
    }
    if (data.containsKey('fiber_g')) {
      context.handle(
        _fiberGMeta,
        fiberG.isAcceptableOrUnknown(data['fiber_g']!, _fiberGMeta),
      );
    }
    if (data.containsKey('ingredients_json')) {
      context.handle(
        _ingredientsJsonMeta,
        ingredientsJson.isAcceptableOrUnknown(
          data['ingredients_json']!,
          _ingredientsJsonMeta,
        ),
      );
    }
    if (data.containsKey('image_url')) {
      context.handle(
        _imageUrlMeta,
        imageUrl.isAcceptableOrUnknown(data['image_url']!, _imageUrlMeta),
      );
    }
    if (data.containsKey('is_favorite')) {
      context.handle(
        _isFavoriteMeta,
        isFavorite.isAcceptableOrUnknown(data['is_favorite']!, _isFavoriteMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalSavedMeal map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalSavedMeal(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      description: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}description'],
      ),
      barcode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}barcode'],
      ),
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      externalFoodId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}external_food_id'],
      ),
      servingSizeG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}serving_size_g'],
      ),
      servingLabel: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}serving_label'],
      ),
      calories: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}calories'],
      )!,
      proteinG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}protein_g'],
      )!,
      carbsG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}carbs_g'],
      )!,
      fatG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}fat_g'],
      )!,
      fiberG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}fiber_g'],
      )!,
      ingredientsJson: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}ingredients_json'],
      )!,
      imageUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}image_url'],
      ),
      isFavorite: attachedDatabase.typeMapping.read(
        DriftSqlType.bool,
        data['${effectivePrefix}is_favorite'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
    );
  }

  @override
  $LocalSavedMealsTable createAlias(String alias) {
    return $LocalSavedMealsTable(attachedDatabase, alias);
  }
}

class LocalSavedMeal extends DataClass implements Insertable<LocalSavedMeal> {
  final String id;
  final String userId;
  final String name;
  final String? description;
  final String? barcode;
  final String source;
  final String? externalFoodId;
  final double? servingSizeG;
  final String? servingLabel;
  final double calories;
  final double proteinG;
  final double carbsG;
  final double fatG;
  final double fiberG;
  final String ingredientsJson;
  final String? imageUrl;
  final bool isFavorite;
  final DateTime updatedAt;
  final String syncStatus;
  const LocalSavedMeal({
    required this.id,
    required this.userId,
    required this.name,
    this.description,
    this.barcode,
    required this.source,
    this.externalFoodId,
    this.servingSizeG,
    this.servingLabel,
    required this.calories,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
    required this.fiberG,
    required this.ingredientsJson,
    this.imageUrl,
    required this.isFavorite,
    required this.updatedAt,
    required this.syncStatus,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['user_id'] = Variable<String>(userId);
    map['name'] = Variable<String>(name);
    if (!nullToAbsent || description != null) {
      map['description'] = Variable<String>(description);
    }
    if (!nullToAbsent || barcode != null) {
      map['barcode'] = Variable<String>(barcode);
    }
    map['source'] = Variable<String>(source);
    if (!nullToAbsent || externalFoodId != null) {
      map['external_food_id'] = Variable<String>(externalFoodId);
    }
    if (!nullToAbsent || servingSizeG != null) {
      map['serving_size_g'] = Variable<double>(servingSizeG);
    }
    if (!nullToAbsent || servingLabel != null) {
      map['serving_label'] = Variable<String>(servingLabel);
    }
    map['calories'] = Variable<double>(calories);
    map['protein_g'] = Variable<double>(proteinG);
    map['carbs_g'] = Variable<double>(carbsG);
    map['fat_g'] = Variable<double>(fatG);
    map['fiber_g'] = Variable<double>(fiberG);
    map['ingredients_json'] = Variable<String>(ingredientsJson);
    if (!nullToAbsent || imageUrl != null) {
      map['image_url'] = Variable<String>(imageUrl);
    }
    map['is_favorite'] = Variable<bool>(isFavorite);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['sync_status'] = Variable<String>(syncStatus);
    return map;
  }

  LocalSavedMealsCompanion toCompanion(bool nullToAbsent) {
    return LocalSavedMealsCompanion(
      id: Value(id),
      userId: Value(userId),
      name: Value(name),
      description: description == null && nullToAbsent
          ? const Value.absent()
          : Value(description),
      barcode: barcode == null && nullToAbsent
          ? const Value.absent()
          : Value(barcode),
      source: Value(source),
      externalFoodId: externalFoodId == null && nullToAbsent
          ? const Value.absent()
          : Value(externalFoodId),
      servingSizeG: servingSizeG == null && nullToAbsent
          ? const Value.absent()
          : Value(servingSizeG),
      servingLabel: servingLabel == null && nullToAbsent
          ? const Value.absent()
          : Value(servingLabel),
      calories: Value(calories),
      proteinG: Value(proteinG),
      carbsG: Value(carbsG),
      fatG: Value(fatG),
      fiberG: Value(fiberG),
      ingredientsJson: Value(ingredientsJson),
      imageUrl: imageUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(imageUrl),
      isFavorite: Value(isFavorite),
      updatedAt: Value(updatedAt),
      syncStatus: Value(syncStatus),
    );
  }

  factory LocalSavedMeal.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalSavedMeal(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      name: serializer.fromJson<String>(json['name']),
      description: serializer.fromJson<String?>(json['description']),
      barcode: serializer.fromJson<String?>(json['barcode']),
      source: serializer.fromJson<String>(json['source']),
      externalFoodId: serializer.fromJson<String?>(json['externalFoodId']),
      servingSizeG: serializer.fromJson<double?>(json['servingSizeG']),
      servingLabel: serializer.fromJson<String?>(json['servingLabel']),
      calories: serializer.fromJson<double>(json['calories']),
      proteinG: serializer.fromJson<double>(json['proteinG']),
      carbsG: serializer.fromJson<double>(json['carbsG']),
      fatG: serializer.fromJson<double>(json['fatG']),
      fiberG: serializer.fromJson<double>(json['fiberG']),
      ingredientsJson: serializer.fromJson<String>(json['ingredientsJson']),
      imageUrl: serializer.fromJson<String?>(json['imageUrl']),
      isFavorite: serializer.fromJson<bool>(json['isFavorite']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String>(userId),
      'name': serializer.toJson<String>(name),
      'description': serializer.toJson<String?>(description),
      'barcode': serializer.toJson<String?>(barcode),
      'source': serializer.toJson<String>(source),
      'externalFoodId': serializer.toJson<String?>(externalFoodId),
      'servingSizeG': serializer.toJson<double?>(servingSizeG),
      'servingLabel': serializer.toJson<String?>(servingLabel),
      'calories': serializer.toJson<double>(calories),
      'proteinG': serializer.toJson<double>(proteinG),
      'carbsG': serializer.toJson<double>(carbsG),
      'fatG': serializer.toJson<double>(fatG),
      'fiberG': serializer.toJson<double>(fiberG),
      'ingredientsJson': serializer.toJson<String>(ingredientsJson),
      'imageUrl': serializer.toJson<String?>(imageUrl),
      'isFavorite': serializer.toJson<bool>(isFavorite),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'syncStatus': serializer.toJson<String>(syncStatus),
    };
  }

  LocalSavedMeal copyWith({
    String? id,
    String? userId,
    String? name,
    Value<String?> description = const Value.absent(),
    Value<String?> barcode = const Value.absent(),
    String? source,
    Value<String?> externalFoodId = const Value.absent(),
    Value<double?> servingSizeG = const Value.absent(),
    Value<String?> servingLabel = const Value.absent(),
    double? calories,
    double? proteinG,
    double? carbsG,
    double? fatG,
    double? fiberG,
    String? ingredientsJson,
    Value<String?> imageUrl = const Value.absent(),
    bool? isFavorite,
    DateTime? updatedAt,
    String? syncStatus,
  }) => LocalSavedMeal(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    name: name ?? this.name,
    description: description.present ? description.value : this.description,
    barcode: barcode.present ? barcode.value : this.barcode,
    source: source ?? this.source,
    externalFoodId: externalFoodId.present
        ? externalFoodId.value
        : this.externalFoodId,
    servingSizeG: servingSizeG.present ? servingSizeG.value : this.servingSizeG,
    servingLabel: servingLabel.present ? servingLabel.value : this.servingLabel,
    calories: calories ?? this.calories,
    proteinG: proteinG ?? this.proteinG,
    carbsG: carbsG ?? this.carbsG,
    fatG: fatG ?? this.fatG,
    fiberG: fiberG ?? this.fiberG,
    ingredientsJson: ingredientsJson ?? this.ingredientsJson,
    imageUrl: imageUrl.present ? imageUrl.value : this.imageUrl,
    isFavorite: isFavorite ?? this.isFavorite,
    updatedAt: updatedAt ?? this.updatedAt,
    syncStatus: syncStatus ?? this.syncStatus,
  );
  LocalSavedMeal copyWithCompanion(LocalSavedMealsCompanion data) {
    return LocalSavedMeal(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      name: data.name.present ? data.name.value : this.name,
      description: data.description.present
          ? data.description.value
          : this.description,
      barcode: data.barcode.present ? data.barcode.value : this.barcode,
      source: data.source.present ? data.source.value : this.source,
      externalFoodId: data.externalFoodId.present
          ? data.externalFoodId.value
          : this.externalFoodId,
      servingSizeG: data.servingSizeG.present
          ? data.servingSizeG.value
          : this.servingSizeG,
      servingLabel: data.servingLabel.present
          ? data.servingLabel.value
          : this.servingLabel,
      calories: data.calories.present ? data.calories.value : this.calories,
      proteinG: data.proteinG.present ? data.proteinG.value : this.proteinG,
      carbsG: data.carbsG.present ? data.carbsG.value : this.carbsG,
      fatG: data.fatG.present ? data.fatG.value : this.fatG,
      fiberG: data.fiberG.present ? data.fiberG.value : this.fiberG,
      ingredientsJson: data.ingredientsJson.present
          ? data.ingredientsJson.value
          : this.ingredientsJson,
      imageUrl: data.imageUrl.present ? data.imageUrl.value : this.imageUrl,
      isFavorite: data.isFavorite.present
          ? data.isFavorite.value
          : this.isFavorite,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalSavedMeal(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('barcode: $barcode, ')
          ..write('source: $source, ')
          ..write('externalFoodId: $externalFoodId, ')
          ..write('servingSizeG: $servingSizeG, ')
          ..write('servingLabel: $servingLabel, ')
          ..write('calories: $calories, ')
          ..write('proteinG: $proteinG, ')
          ..write('carbsG: $carbsG, ')
          ..write('fatG: $fatG, ')
          ..write('fiberG: $fiberG, ')
          ..write('ingredientsJson: $ingredientsJson, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    userId,
    name,
    description,
    barcode,
    source,
    externalFoodId,
    servingSizeG,
    servingLabel,
    calories,
    proteinG,
    carbsG,
    fatG,
    fiberG,
    ingredientsJson,
    imageUrl,
    isFavorite,
    updatedAt,
    syncStatus,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalSavedMeal &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.name == this.name &&
          other.description == this.description &&
          other.barcode == this.barcode &&
          other.source == this.source &&
          other.externalFoodId == this.externalFoodId &&
          other.servingSizeG == this.servingSizeG &&
          other.servingLabel == this.servingLabel &&
          other.calories == this.calories &&
          other.proteinG == this.proteinG &&
          other.carbsG == this.carbsG &&
          other.fatG == this.fatG &&
          other.fiberG == this.fiberG &&
          other.ingredientsJson == this.ingredientsJson &&
          other.imageUrl == this.imageUrl &&
          other.isFavorite == this.isFavorite &&
          other.updatedAt == this.updatedAt &&
          other.syncStatus == this.syncStatus);
}

class LocalSavedMealsCompanion extends UpdateCompanion<LocalSavedMeal> {
  final Value<String> id;
  final Value<String> userId;
  final Value<String> name;
  final Value<String?> description;
  final Value<String?> barcode;
  final Value<String> source;
  final Value<String?> externalFoodId;
  final Value<double?> servingSizeG;
  final Value<String?> servingLabel;
  final Value<double> calories;
  final Value<double> proteinG;
  final Value<double> carbsG;
  final Value<double> fatG;
  final Value<double> fiberG;
  final Value<String> ingredientsJson;
  final Value<String?> imageUrl;
  final Value<bool> isFavorite;
  final Value<DateTime> updatedAt;
  final Value<String> syncStatus;
  final Value<int> rowid;
  const LocalSavedMealsCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.name = const Value.absent(),
    this.description = const Value.absent(),
    this.barcode = const Value.absent(),
    this.source = const Value.absent(),
    this.externalFoodId = const Value.absent(),
    this.servingSizeG = const Value.absent(),
    this.servingLabel = const Value.absent(),
    this.calories = const Value.absent(),
    this.proteinG = const Value.absent(),
    this.carbsG = const Value.absent(),
    this.fatG = const Value.absent(),
    this.fiberG = const Value.absent(),
    this.ingredientsJson = const Value.absent(),
    this.imageUrl = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalSavedMealsCompanion.insert({
    required String id,
    required String userId,
    required String name,
    this.description = const Value.absent(),
    this.barcode = const Value.absent(),
    this.source = const Value.absent(),
    this.externalFoodId = const Value.absent(),
    this.servingSizeG = const Value.absent(),
    this.servingLabel = const Value.absent(),
    this.calories = const Value.absent(),
    this.proteinG = const Value.absent(),
    this.carbsG = const Value.absent(),
    this.fatG = const Value.absent(),
    this.fiberG = const Value.absent(),
    this.ingredientsJson = const Value.absent(),
    this.imageUrl = const Value.absent(),
    this.isFavorite = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       userId = Value(userId),
       name = Value(name);
  static Insertable<LocalSavedMeal> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? name,
    Expression<String>? description,
    Expression<String>? barcode,
    Expression<String>? source,
    Expression<String>? externalFoodId,
    Expression<double>? servingSizeG,
    Expression<String>? servingLabel,
    Expression<double>? calories,
    Expression<double>? proteinG,
    Expression<double>? carbsG,
    Expression<double>? fatG,
    Expression<double>? fiberG,
    Expression<String>? ingredientsJson,
    Expression<String>? imageUrl,
    Expression<bool>? isFavorite,
    Expression<DateTime>? updatedAt,
    Expression<String>? syncStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (barcode != null) 'barcode': barcode,
      if (source != null) 'source': source,
      if (externalFoodId != null) 'external_food_id': externalFoodId,
      if (servingSizeG != null) 'serving_size_g': servingSizeG,
      if (servingLabel != null) 'serving_label': servingLabel,
      if (calories != null) 'calories': calories,
      if (proteinG != null) 'protein_g': proteinG,
      if (carbsG != null) 'carbs_g': carbsG,
      if (fatG != null) 'fat_g': fatG,
      if (fiberG != null) 'fiber_g': fiberG,
      if (ingredientsJson != null) 'ingredients_json': ingredientsJson,
      if (imageUrl != null) 'image_url': imageUrl,
      if (isFavorite != null) 'is_favorite': isFavorite,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalSavedMealsCompanion copyWith({
    Value<String>? id,
    Value<String>? userId,
    Value<String>? name,
    Value<String?>? description,
    Value<String?>? barcode,
    Value<String>? source,
    Value<String?>? externalFoodId,
    Value<double?>? servingSizeG,
    Value<String?>? servingLabel,
    Value<double>? calories,
    Value<double>? proteinG,
    Value<double>? carbsG,
    Value<double>? fatG,
    Value<double>? fiberG,
    Value<String>? ingredientsJson,
    Value<String?>? imageUrl,
    Value<bool>? isFavorite,
    Value<DateTime>? updatedAt,
    Value<String>? syncStatus,
    Value<int>? rowid,
  }) {
    return LocalSavedMealsCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      name: name ?? this.name,
      description: description ?? this.description,
      barcode: barcode ?? this.barcode,
      source: source ?? this.source,
      externalFoodId: externalFoodId ?? this.externalFoodId,
      servingSizeG: servingSizeG ?? this.servingSizeG,
      servingLabel: servingLabel ?? this.servingLabel,
      calories: calories ?? this.calories,
      proteinG: proteinG ?? this.proteinG,
      carbsG: carbsG ?? this.carbsG,
      fatG: fatG ?? this.fatG,
      fiberG: fiberG ?? this.fiberG,
      ingredientsJson: ingredientsJson ?? this.ingredientsJson,
      imageUrl: imageUrl ?? this.imageUrl,
      isFavorite: isFavorite ?? this.isFavorite,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (description.present) {
      map['description'] = Variable<String>(description.value);
    }
    if (barcode.present) {
      map['barcode'] = Variable<String>(barcode.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (externalFoodId.present) {
      map['external_food_id'] = Variable<String>(externalFoodId.value);
    }
    if (servingSizeG.present) {
      map['serving_size_g'] = Variable<double>(servingSizeG.value);
    }
    if (servingLabel.present) {
      map['serving_label'] = Variable<String>(servingLabel.value);
    }
    if (calories.present) {
      map['calories'] = Variable<double>(calories.value);
    }
    if (proteinG.present) {
      map['protein_g'] = Variable<double>(proteinG.value);
    }
    if (carbsG.present) {
      map['carbs_g'] = Variable<double>(carbsG.value);
    }
    if (fatG.present) {
      map['fat_g'] = Variable<double>(fatG.value);
    }
    if (fiberG.present) {
      map['fiber_g'] = Variable<double>(fiberG.value);
    }
    if (ingredientsJson.present) {
      map['ingredients_json'] = Variable<String>(ingredientsJson.value);
    }
    if (imageUrl.present) {
      map['image_url'] = Variable<String>(imageUrl.value);
    }
    if (isFavorite.present) {
      map['is_favorite'] = Variable<bool>(isFavorite.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalSavedMealsCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('name: $name, ')
          ..write('description: $description, ')
          ..write('barcode: $barcode, ')
          ..write('source: $source, ')
          ..write('externalFoodId: $externalFoodId, ')
          ..write('servingSizeG: $servingSizeG, ')
          ..write('servingLabel: $servingLabel, ')
          ..write('calories: $calories, ')
          ..write('proteinG: $proteinG, ')
          ..write('carbsG: $carbsG, ')
          ..write('fatG: $fatG, ')
          ..write('fiberG: $fiberG, ')
          ..write('ingredientsJson: $ingredientsJson, ')
          ..write('imageUrl: $imageUrl, ')
          ..write('isFavorite: $isFavorite, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalMealLogsTable extends LocalMealLogs
    with TableInfo<$LocalMealLogsTable, LocalMealLog> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalMealLogsTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _idMeta = const VerificationMeta('id');
  @override
  late final GeneratedColumn<String> id = GeneratedColumn<String>(
    'id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _userIdMeta = const VerificationMeta('userId');
  @override
  late final GeneratedColumn<String> userId = GeneratedColumn<String>(
    'user_id',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _savedMealIdMeta = const VerificationMeta(
    'savedMealId',
  );
  @override
  late final GeneratedColumn<String> savedMealId = GeneratedColumn<String>(
    'saved_meal_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _mealTypeMeta = const VerificationMeta(
    'mealType',
  );
  @override
  late final GeneratedColumn<String> mealType = GeneratedColumn<String>(
    'meal_type',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('snack'),
  );
  static const VerificationMeta _nameMeta = const VerificationMeta('name');
  @override
  late final GeneratedColumn<String> name = GeneratedColumn<String>(
    'name',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _sourceMeta = const VerificationMeta('source');
  @override
  late final GeneratedColumn<String> source = GeneratedColumn<String>(
    'source',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('custom'),
  );
  static const VerificationMeta _externalFoodIdMeta = const VerificationMeta(
    'externalFoodId',
  );
  @override
  late final GeneratedColumn<String> externalFoodId = GeneratedColumn<String>(
    'external_food_id',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _barcodeMeta = const VerificationMeta(
    'barcode',
  );
  @override
  late final GeneratedColumn<String> barcode = GeneratedColumn<String>(
    'barcode',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _servingsMeta = const VerificationMeta(
    'servings',
  );
  @override
  late final GeneratedColumn<double> servings = GeneratedColumn<double>(
    'servings',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(1.0),
  );
  static const VerificationMeta _caloriesMeta = const VerificationMeta(
    'calories',
  );
  @override
  late final GeneratedColumn<double> calories = GeneratedColumn<double>(
    'calories',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _proteinGMeta = const VerificationMeta(
    'proteinG',
  );
  @override
  late final GeneratedColumn<double> proteinG = GeneratedColumn<double>(
    'protein_g',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _carbsGMeta = const VerificationMeta('carbsG');
  @override
  late final GeneratedColumn<double> carbsG = GeneratedColumn<double>(
    'carbs_g',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _fatGMeta = const VerificationMeta('fatG');
  @override
  late final GeneratedColumn<double> fatG = GeneratedColumn<double>(
    'fat_g',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _fiberGMeta = const VerificationMeta('fiberG');
  @override
  late final GeneratedColumn<double> fiberG = GeneratedColumn<double>(
    'fiber_g',
    aliasedName,
    false,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
    defaultValue: const Constant(0.0),
  );
  static const VerificationMeta _photoUrlMeta = const VerificationMeta(
    'photoUrl',
  );
  @override
  late final GeneratedColumn<String> photoUrl = GeneratedColumn<String>(
    'photo_url',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _aiConfidenceMeta = const VerificationMeta(
    'aiConfidence',
  );
  @override
  late final GeneratedColumn<double> aiConfidence = GeneratedColumn<double>(
    'ai_confidence',
    aliasedName,
    true,
    type: DriftSqlType.double,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _loggedAtMeta = const VerificationMeta(
    'loggedAt',
  );
  @override
  late final GeneratedColumn<DateTime> loggedAt = GeneratedColumn<DateTime>(
    'logged_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _notesMeta = const VerificationMeta('notes');
  @override
  late final GeneratedColumn<String> notes = GeneratedColumn<String>(
    'notes',
    aliasedName,
    true,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  static const VerificationMeta _syncStatusMeta = const VerificationMeta(
    'syncStatus',
  );
  @override
  late final GeneratedColumn<String> syncStatus = GeneratedColumn<String>(
    'sync_status',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: false,
    defaultValue: const Constant('pending'),
  );
  @override
  List<GeneratedColumn> get $columns => [
    id,
    userId,
    savedMealId,
    mealType,
    name,
    source,
    externalFoodId,
    barcode,
    servings,
    calories,
    proteinG,
    carbsG,
    fatG,
    fiberG,
    photoUrl,
    aiConfidence,
    loggedAt,
    notes,
    updatedAt,
    syncStatus,
  ];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_meal_logs';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalMealLog> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('id')) {
      context.handle(_idMeta, id.isAcceptableOrUnknown(data['id']!, _idMeta));
    } else if (isInserting) {
      context.missing(_idMeta);
    }
    if (data.containsKey('user_id')) {
      context.handle(
        _userIdMeta,
        userId.isAcceptableOrUnknown(data['user_id']!, _userIdMeta),
      );
    } else if (isInserting) {
      context.missing(_userIdMeta);
    }
    if (data.containsKey('saved_meal_id')) {
      context.handle(
        _savedMealIdMeta,
        savedMealId.isAcceptableOrUnknown(
          data['saved_meal_id']!,
          _savedMealIdMeta,
        ),
      );
    }
    if (data.containsKey('meal_type')) {
      context.handle(
        _mealTypeMeta,
        mealType.isAcceptableOrUnknown(data['meal_type']!, _mealTypeMeta),
      );
    }
    if (data.containsKey('name')) {
      context.handle(
        _nameMeta,
        name.isAcceptableOrUnknown(data['name']!, _nameMeta),
      );
    } else if (isInserting) {
      context.missing(_nameMeta);
    }
    if (data.containsKey('source')) {
      context.handle(
        _sourceMeta,
        source.isAcceptableOrUnknown(data['source']!, _sourceMeta),
      );
    }
    if (data.containsKey('external_food_id')) {
      context.handle(
        _externalFoodIdMeta,
        externalFoodId.isAcceptableOrUnknown(
          data['external_food_id']!,
          _externalFoodIdMeta,
        ),
      );
    }
    if (data.containsKey('barcode')) {
      context.handle(
        _barcodeMeta,
        barcode.isAcceptableOrUnknown(data['barcode']!, _barcodeMeta),
      );
    }
    if (data.containsKey('servings')) {
      context.handle(
        _servingsMeta,
        servings.isAcceptableOrUnknown(data['servings']!, _servingsMeta),
      );
    }
    if (data.containsKey('calories')) {
      context.handle(
        _caloriesMeta,
        calories.isAcceptableOrUnknown(data['calories']!, _caloriesMeta),
      );
    }
    if (data.containsKey('protein_g')) {
      context.handle(
        _proteinGMeta,
        proteinG.isAcceptableOrUnknown(data['protein_g']!, _proteinGMeta),
      );
    }
    if (data.containsKey('carbs_g')) {
      context.handle(
        _carbsGMeta,
        carbsG.isAcceptableOrUnknown(data['carbs_g']!, _carbsGMeta),
      );
    }
    if (data.containsKey('fat_g')) {
      context.handle(
        _fatGMeta,
        fatG.isAcceptableOrUnknown(data['fat_g']!, _fatGMeta),
      );
    }
    if (data.containsKey('fiber_g')) {
      context.handle(
        _fiberGMeta,
        fiberG.isAcceptableOrUnknown(data['fiber_g']!, _fiberGMeta),
      );
    }
    if (data.containsKey('photo_url')) {
      context.handle(
        _photoUrlMeta,
        photoUrl.isAcceptableOrUnknown(data['photo_url']!, _photoUrlMeta),
      );
    }
    if (data.containsKey('ai_confidence')) {
      context.handle(
        _aiConfidenceMeta,
        aiConfidence.isAcceptableOrUnknown(
          data['ai_confidence']!,
          _aiConfidenceMeta,
        ),
      );
    }
    if (data.containsKey('logged_at')) {
      context.handle(
        _loggedAtMeta,
        loggedAt.isAcceptableOrUnknown(data['logged_at']!, _loggedAtMeta),
      );
    }
    if (data.containsKey('notes')) {
      context.handle(
        _notesMeta,
        notes.isAcceptableOrUnknown(data['notes']!, _notesMeta),
      );
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    if (data.containsKey('sync_status')) {
      context.handle(
        _syncStatusMeta,
        syncStatus.isAcceptableOrUnknown(data['sync_status']!, _syncStatusMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {id};
  @override
  LocalMealLog map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalMealLog(
      id: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}id'],
      )!,
      userId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}user_id'],
      )!,
      savedMealId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}saved_meal_id'],
      ),
      mealType: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}meal_type'],
      )!,
      name: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}name'],
      )!,
      source: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}source'],
      )!,
      externalFoodId: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}external_food_id'],
      ),
      barcode: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}barcode'],
      ),
      servings: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}servings'],
      )!,
      calories: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}calories'],
      )!,
      proteinG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}protein_g'],
      )!,
      carbsG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}carbs_g'],
      )!,
      fatG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}fat_g'],
      )!,
      fiberG: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}fiber_g'],
      )!,
      photoUrl: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}photo_url'],
      ),
      aiConfidence: attachedDatabase.typeMapping.read(
        DriftSqlType.double,
        data['${effectivePrefix}ai_confidence'],
      ),
      loggedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}logged_at'],
      )!,
      notes: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}notes'],
      ),
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
      syncStatus: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}sync_status'],
      )!,
    );
  }

  @override
  $LocalMealLogsTable createAlias(String alias) {
    return $LocalMealLogsTable(attachedDatabase, alias);
  }
}

class LocalMealLog extends DataClass implements Insertable<LocalMealLog> {
  final String id;
  final String userId;
  final String? savedMealId;
  final String mealType;
  final String name;
  final String source;
  final String? externalFoodId;
  final String? barcode;
  final double servings;
  final double calories;
  final double proteinG;
  final double carbsG;
  final double fatG;
  final double fiberG;
  final String? photoUrl;
  final double? aiConfidence;
  final DateTime loggedAt;
  final String? notes;
  final DateTime updatedAt;
  final String syncStatus;
  const LocalMealLog({
    required this.id,
    required this.userId,
    this.savedMealId,
    required this.mealType,
    required this.name,
    required this.source,
    this.externalFoodId,
    this.barcode,
    required this.servings,
    required this.calories,
    required this.proteinG,
    required this.carbsG,
    required this.fatG,
    required this.fiberG,
    this.photoUrl,
    this.aiConfidence,
    required this.loggedAt,
    this.notes,
    required this.updatedAt,
    required this.syncStatus,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['id'] = Variable<String>(id);
    map['user_id'] = Variable<String>(userId);
    if (!nullToAbsent || savedMealId != null) {
      map['saved_meal_id'] = Variable<String>(savedMealId);
    }
    map['meal_type'] = Variable<String>(mealType);
    map['name'] = Variable<String>(name);
    map['source'] = Variable<String>(source);
    if (!nullToAbsent || externalFoodId != null) {
      map['external_food_id'] = Variable<String>(externalFoodId);
    }
    if (!nullToAbsent || barcode != null) {
      map['barcode'] = Variable<String>(barcode);
    }
    map['servings'] = Variable<double>(servings);
    map['calories'] = Variable<double>(calories);
    map['protein_g'] = Variable<double>(proteinG);
    map['carbs_g'] = Variable<double>(carbsG);
    map['fat_g'] = Variable<double>(fatG);
    map['fiber_g'] = Variable<double>(fiberG);
    if (!nullToAbsent || photoUrl != null) {
      map['photo_url'] = Variable<String>(photoUrl);
    }
    if (!nullToAbsent || aiConfidence != null) {
      map['ai_confidence'] = Variable<double>(aiConfidence);
    }
    map['logged_at'] = Variable<DateTime>(loggedAt);
    if (!nullToAbsent || notes != null) {
      map['notes'] = Variable<String>(notes);
    }
    map['updated_at'] = Variable<DateTime>(updatedAt);
    map['sync_status'] = Variable<String>(syncStatus);
    return map;
  }

  LocalMealLogsCompanion toCompanion(bool nullToAbsent) {
    return LocalMealLogsCompanion(
      id: Value(id),
      userId: Value(userId),
      savedMealId: savedMealId == null && nullToAbsent
          ? const Value.absent()
          : Value(savedMealId),
      mealType: Value(mealType),
      name: Value(name),
      source: Value(source),
      externalFoodId: externalFoodId == null && nullToAbsent
          ? const Value.absent()
          : Value(externalFoodId),
      barcode: barcode == null && nullToAbsent
          ? const Value.absent()
          : Value(barcode),
      servings: Value(servings),
      calories: Value(calories),
      proteinG: Value(proteinG),
      carbsG: Value(carbsG),
      fatG: Value(fatG),
      fiberG: Value(fiberG),
      photoUrl: photoUrl == null && nullToAbsent
          ? const Value.absent()
          : Value(photoUrl),
      aiConfidence: aiConfidence == null && nullToAbsent
          ? const Value.absent()
          : Value(aiConfidence),
      loggedAt: Value(loggedAt),
      notes: notes == null && nullToAbsent
          ? const Value.absent()
          : Value(notes),
      updatedAt: Value(updatedAt),
      syncStatus: Value(syncStatus),
    );
  }

  factory LocalMealLog.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalMealLog(
      id: serializer.fromJson<String>(json['id']),
      userId: serializer.fromJson<String>(json['userId']),
      savedMealId: serializer.fromJson<String?>(json['savedMealId']),
      mealType: serializer.fromJson<String>(json['mealType']),
      name: serializer.fromJson<String>(json['name']),
      source: serializer.fromJson<String>(json['source']),
      externalFoodId: serializer.fromJson<String?>(json['externalFoodId']),
      barcode: serializer.fromJson<String?>(json['barcode']),
      servings: serializer.fromJson<double>(json['servings']),
      calories: serializer.fromJson<double>(json['calories']),
      proteinG: serializer.fromJson<double>(json['proteinG']),
      carbsG: serializer.fromJson<double>(json['carbsG']),
      fatG: serializer.fromJson<double>(json['fatG']),
      fiberG: serializer.fromJson<double>(json['fiberG']),
      photoUrl: serializer.fromJson<String?>(json['photoUrl']),
      aiConfidence: serializer.fromJson<double?>(json['aiConfidence']),
      loggedAt: serializer.fromJson<DateTime>(json['loggedAt']),
      notes: serializer.fromJson<String?>(json['notes']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
      syncStatus: serializer.fromJson<String>(json['syncStatus']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'id': serializer.toJson<String>(id),
      'userId': serializer.toJson<String>(userId),
      'savedMealId': serializer.toJson<String?>(savedMealId),
      'mealType': serializer.toJson<String>(mealType),
      'name': serializer.toJson<String>(name),
      'source': serializer.toJson<String>(source),
      'externalFoodId': serializer.toJson<String?>(externalFoodId),
      'barcode': serializer.toJson<String?>(barcode),
      'servings': serializer.toJson<double>(servings),
      'calories': serializer.toJson<double>(calories),
      'proteinG': serializer.toJson<double>(proteinG),
      'carbsG': serializer.toJson<double>(carbsG),
      'fatG': serializer.toJson<double>(fatG),
      'fiberG': serializer.toJson<double>(fiberG),
      'photoUrl': serializer.toJson<String?>(photoUrl),
      'aiConfidence': serializer.toJson<double?>(aiConfidence),
      'loggedAt': serializer.toJson<DateTime>(loggedAt),
      'notes': serializer.toJson<String?>(notes),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
      'syncStatus': serializer.toJson<String>(syncStatus),
    };
  }

  LocalMealLog copyWith({
    String? id,
    String? userId,
    Value<String?> savedMealId = const Value.absent(),
    String? mealType,
    String? name,
    String? source,
    Value<String?> externalFoodId = const Value.absent(),
    Value<String?> barcode = const Value.absent(),
    double? servings,
    double? calories,
    double? proteinG,
    double? carbsG,
    double? fatG,
    double? fiberG,
    Value<String?> photoUrl = const Value.absent(),
    Value<double?> aiConfidence = const Value.absent(),
    DateTime? loggedAt,
    Value<String?> notes = const Value.absent(),
    DateTime? updatedAt,
    String? syncStatus,
  }) => LocalMealLog(
    id: id ?? this.id,
    userId: userId ?? this.userId,
    savedMealId: savedMealId.present ? savedMealId.value : this.savedMealId,
    mealType: mealType ?? this.mealType,
    name: name ?? this.name,
    source: source ?? this.source,
    externalFoodId: externalFoodId.present
        ? externalFoodId.value
        : this.externalFoodId,
    barcode: barcode.present ? barcode.value : this.barcode,
    servings: servings ?? this.servings,
    calories: calories ?? this.calories,
    proteinG: proteinG ?? this.proteinG,
    carbsG: carbsG ?? this.carbsG,
    fatG: fatG ?? this.fatG,
    fiberG: fiberG ?? this.fiberG,
    photoUrl: photoUrl.present ? photoUrl.value : this.photoUrl,
    aiConfidence: aiConfidence.present ? aiConfidence.value : this.aiConfidence,
    loggedAt: loggedAt ?? this.loggedAt,
    notes: notes.present ? notes.value : this.notes,
    updatedAt: updatedAt ?? this.updatedAt,
    syncStatus: syncStatus ?? this.syncStatus,
  );
  LocalMealLog copyWithCompanion(LocalMealLogsCompanion data) {
    return LocalMealLog(
      id: data.id.present ? data.id.value : this.id,
      userId: data.userId.present ? data.userId.value : this.userId,
      savedMealId: data.savedMealId.present
          ? data.savedMealId.value
          : this.savedMealId,
      mealType: data.mealType.present ? data.mealType.value : this.mealType,
      name: data.name.present ? data.name.value : this.name,
      source: data.source.present ? data.source.value : this.source,
      externalFoodId: data.externalFoodId.present
          ? data.externalFoodId.value
          : this.externalFoodId,
      barcode: data.barcode.present ? data.barcode.value : this.barcode,
      servings: data.servings.present ? data.servings.value : this.servings,
      calories: data.calories.present ? data.calories.value : this.calories,
      proteinG: data.proteinG.present ? data.proteinG.value : this.proteinG,
      carbsG: data.carbsG.present ? data.carbsG.value : this.carbsG,
      fatG: data.fatG.present ? data.fatG.value : this.fatG,
      fiberG: data.fiberG.present ? data.fiberG.value : this.fiberG,
      photoUrl: data.photoUrl.present ? data.photoUrl.value : this.photoUrl,
      aiConfidence: data.aiConfidence.present
          ? data.aiConfidence.value
          : this.aiConfidence,
      loggedAt: data.loggedAt.present ? data.loggedAt.value : this.loggedAt,
      notes: data.notes.present ? data.notes.value : this.notes,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
      syncStatus: data.syncStatus.present
          ? data.syncStatus.value
          : this.syncStatus,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalMealLog(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('savedMealId: $savedMealId, ')
          ..write('mealType: $mealType, ')
          ..write('name: $name, ')
          ..write('source: $source, ')
          ..write('externalFoodId: $externalFoodId, ')
          ..write('barcode: $barcode, ')
          ..write('servings: $servings, ')
          ..write('calories: $calories, ')
          ..write('proteinG: $proteinG, ')
          ..write('carbsG: $carbsG, ')
          ..write('fatG: $fatG, ')
          ..write('fiberG: $fiberG, ')
          ..write('photoUrl: $photoUrl, ')
          ..write('aiConfidence: $aiConfidence, ')
          ..write('loggedAt: $loggedAt, ')
          ..write('notes: $notes, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(
    id,
    userId,
    savedMealId,
    mealType,
    name,
    source,
    externalFoodId,
    barcode,
    servings,
    calories,
    proteinG,
    carbsG,
    fatG,
    fiberG,
    photoUrl,
    aiConfidence,
    loggedAt,
    notes,
    updatedAt,
    syncStatus,
  );
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalMealLog &&
          other.id == this.id &&
          other.userId == this.userId &&
          other.savedMealId == this.savedMealId &&
          other.mealType == this.mealType &&
          other.name == this.name &&
          other.source == this.source &&
          other.externalFoodId == this.externalFoodId &&
          other.barcode == this.barcode &&
          other.servings == this.servings &&
          other.calories == this.calories &&
          other.proteinG == this.proteinG &&
          other.carbsG == this.carbsG &&
          other.fatG == this.fatG &&
          other.fiberG == this.fiberG &&
          other.photoUrl == this.photoUrl &&
          other.aiConfidence == this.aiConfidence &&
          other.loggedAt == this.loggedAt &&
          other.notes == this.notes &&
          other.updatedAt == this.updatedAt &&
          other.syncStatus == this.syncStatus);
}

class LocalMealLogsCompanion extends UpdateCompanion<LocalMealLog> {
  final Value<String> id;
  final Value<String> userId;
  final Value<String?> savedMealId;
  final Value<String> mealType;
  final Value<String> name;
  final Value<String> source;
  final Value<String?> externalFoodId;
  final Value<String?> barcode;
  final Value<double> servings;
  final Value<double> calories;
  final Value<double> proteinG;
  final Value<double> carbsG;
  final Value<double> fatG;
  final Value<double> fiberG;
  final Value<String?> photoUrl;
  final Value<double?> aiConfidence;
  final Value<DateTime> loggedAt;
  final Value<String?> notes;
  final Value<DateTime> updatedAt;
  final Value<String> syncStatus;
  final Value<int> rowid;
  const LocalMealLogsCompanion({
    this.id = const Value.absent(),
    this.userId = const Value.absent(),
    this.savedMealId = const Value.absent(),
    this.mealType = const Value.absent(),
    this.name = const Value.absent(),
    this.source = const Value.absent(),
    this.externalFoodId = const Value.absent(),
    this.barcode = const Value.absent(),
    this.servings = const Value.absent(),
    this.calories = const Value.absent(),
    this.proteinG = const Value.absent(),
    this.carbsG = const Value.absent(),
    this.fatG = const Value.absent(),
    this.fiberG = const Value.absent(),
    this.photoUrl = const Value.absent(),
    this.aiConfidence = const Value.absent(),
    this.loggedAt = const Value.absent(),
    this.notes = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalMealLogsCompanion.insert({
    required String id,
    required String userId,
    this.savedMealId = const Value.absent(),
    this.mealType = const Value.absent(),
    required String name,
    this.source = const Value.absent(),
    this.externalFoodId = const Value.absent(),
    this.barcode = const Value.absent(),
    this.servings = const Value.absent(),
    this.calories = const Value.absent(),
    this.proteinG = const Value.absent(),
    this.carbsG = const Value.absent(),
    this.fatG = const Value.absent(),
    this.fiberG = const Value.absent(),
    this.photoUrl = const Value.absent(),
    this.aiConfidence = const Value.absent(),
    this.loggedAt = const Value.absent(),
    this.notes = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.syncStatus = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : id = Value(id),
       userId = Value(userId),
       name = Value(name);
  static Insertable<LocalMealLog> custom({
    Expression<String>? id,
    Expression<String>? userId,
    Expression<String>? savedMealId,
    Expression<String>? mealType,
    Expression<String>? name,
    Expression<String>? source,
    Expression<String>? externalFoodId,
    Expression<String>? barcode,
    Expression<double>? servings,
    Expression<double>? calories,
    Expression<double>? proteinG,
    Expression<double>? carbsG,
    Expression<double>? fatG,
    Expression<double>? fiberG,
    Expression<String>? photoUrl,
    Expression<double>? aiConfidence,
    Expression<DateTime>? loggedAt,
    Expression<String>? notes,
    Expression<DateTime>? updatedAt,
    Expression<String>? syncStatus,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (id != null) 'id': id,
      if (userId != null) 'user_id': userId,
      if (savedMealId != null) 'saved_meal_id': savedMealId,
      if (mealType != null) 'meal_type': mealType,
      if (name != null) 'name': name,
      if (source != null) 'source': source,
      if (externalFoodId != null) 'external_food_id': externalFoodId,
      if (barcode != null) 'barcode': barcode,
      if (servings != null) 'servings': servings,
      if (calories != null) 'calories': calories,
      if (proteinG != null) 'protein_g': proteinG,
      if (carbsG != null) 'carbs_g': carbsG,
      if (fatG != null) 'fat_g': fatG,
      if (fiberG != null) 'fiber_g': fiberG,
      if (photoUrl != null) 'photo_url': photoUrl,
      if (aiConfidence != null) 'ai_confidence': aiConfidence,
      if (loggedAt != null) 'logged_at': loggedAt,
      if (notes != null) 'notes': notes,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (syncStatus != null) 'sync_status': syncStatus,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalMealLogsCompanion copyWith({
    Value<String>? id,
    Value<String>? userId,
    Value<String?>? savedMealId,
    Value<String>? mealType,
    Value<String>? name,
    Value<String>? source,
    Value<String?>? externalFoodId,
    Value<String?>? barcode,
    Value<double>? servings,
    Value<double>? calories,
    Value<double>? proteinG,
    Value<double>? carbsG,
    Value<double>? fatG,
    Value<double>? fiberG,
    Value<String?>? photoUrl,
    Value<double?>? aiConfidence,
    Value<DateTime>? loggedAt,
    Value<String?>? notes,
    Value<DateTime>? updatedAt,
    Value<String>? syncStatus,
    Value<int>? rowid,
  }) {
    return LocalMealLogsCompanion(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      savedMealId: savedMealId ?? this.savedMealId,
      mealType: mealType ?? this.mealType,
      name: name ?? this.name,
      source: source ?? this.source,
      externalFoodId: externalFoodId ?? this.externalFoodId,
      barcode: barcode ?? this.barcode,
      servings: servings ?? this.servings,
      calories: calories ?? this.calories,
      proteinG: proteinG ?? this.proteinG,
      carbsG: carbsG ?? this.carbsG,
      fatG: fatG ?? this.fatG,
      fiberG: fiberG ?? this.fiberG,
      photoUrl: photoUrl ?? this.photoUrl,
      aiConfidence: aiConfidence ?? this.aiConfidence,
      loggedAt: loggedAt ?? this.loggedAt,
      notes: notes ?? this.notes,
      updatedAt: updatedAt ?? this.updatedAt,
      syncStatus: syncStatus ?? this.syncStatus,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (id.present) {
      map['id'] = Variable<String>(id.value);
    }
    if (userId.present) {
      map['user_id'] = Variable<String>(userId.value);
    }
    if (savedMealId.present) {
      map['saved_meal_id'] = Variable<String>(savedMealId.value);
    }
    if (mealType.present) {
      map['meal_type'] = Variable<String>(mealType.value);
    }
    if (name.present) {
      map['name'] = Variable<String>(name.value);
    }
    if (source.present) {
      map['source'] = Variable<String>(source.value);
    }
    if (externalFoodId.present) {
      map['external_food_id'] = Variable<String>(externalFoodId.value);
    }
    if (barcode.present) {
      map['barcode'] = Variable<String>(barcode.value);
    }
    if (servings.present) {
      map['servings'] = Variable<double>(servings.value);
    }
    if (calories.present) {
      map['calories'] = Variable<double>(calories.value);
    }
    if (proteinG.present) {
      map['protein_g'] = Variable<double>(proteinG.value);
    }
    if (carbsG.present) {
      map['carbs_g'] = Variable<double>(carbsG.value);
    }
    if (fatG.present) {
      map['fat_g'] = Variable<double>(fatG.value);
    }
    if (fiberG.present) {
      map['fiber_g'] = Variable<double>(fiberG.value);
    }
    if (photoUrl.present) {
      map['photo_url'] = Variable<String>(photoUrl.value);
    }
    if (aiConfidence.present) {
      map['ai_confidence'] = Variable<double>(aiConfidence.value);
    }
    if (loggedAt.present) {
      map['logged_at'] = Variable<DateTime>(loggedAt.value);
    }
    if (notes.present) {
      map['notes'] = Variable<String>(notes.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (syncStatus.present) {
      map['sync_status'] = Variable<String>(syncStatus.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalMealLogsCompanion(')
          ..write('id: $id, ')
          ..write('userId: $userId, ')
          ..write('savedMealId: $savedMealId, ')
          ..write('mealType: $mealType, ')
          ..write('name: $name, ')
          ..write('source: $source, ')
          ..write('externalFoodId: $externalFoodId, ')
          ..write('barcode: $barcode, ')
          ..write('servings: $servings, ')
          ..write('calories: $calories, ')
          ..write('proteinG: $proteinG, ')
          ..write('carbsG: $carbsG, ')
          ..write('fatG: $fatG, ')
          ..write('fiberG: $fiberG, ')
          ..write('photoUrl: $photoUrl, ')
          ..write('aiConfidence: $aiConfidence, ')
          ..write('loggedAt: $loggedAt, ')
          ..write('notes: $notes, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('syncStatus: $syncStatus, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

class $LocalPreferencesTable extends LocalPreferences
    with TableInfo<$LocalPreferencesTable, LocalPreference> {
  @override
  final GeneratedDatabase attachedDatabase;
  final String? _alias;
  $LocalPreferencesTable(this.attachedDatabase, [this._alias]);
  static const VerificationMeta _keyMeta = const VerificationMeta('key');
  @override
  late final GeneratedColumn<String> key = GeneratedColumn<String>(
    'key',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _valueMeta = const VerificationMeta('value');
  @override
  late final GeneratedColumn<String> value = GeneratedColumn<String>(
    'value',
    aliasedName,
    false,
    type: DriftSqlType.string,
    requiredDuringInsert: true,
  );
  static const VerificationMeta _updatedAtMeta = const VerificationMeta(
    'updatedAt',
  );
  @override
  late final GeneratedColumn<DateTime> updatedAt = GeneratedColumn<DateTime>(
    'updated_at',
    aliasedName,
    false,
    type: DriftSqlType.dateTime,
    requiredDuringInsert: false,
    defaultValue: currentDateAndTime,
  );
  @override
  List<GeneratedColumn> get $columns => [key, value, updatedAt];
  @override
  String get aliasedName => _alias ?? actualTableName;
  @override
  String get actualTableName => $name;
  static const String $name = 'local_preferences';
  @override
  VerificationContext validateIntegrity(
    Insertable<LocalPreference> instance, {
    bool isInserting = false,
  }) {
    final context = VerificationContext();
    final data = instance.toColumns(true);
    if (data.containsKey('key')) {
      context.handle(
        _keyMeta,
        key.isAcceptableOrUnknown(data['key']!, _keyMeta),
      );
    } else if (isInserting) {
      context.missing(_keyMeta);
    }
    if (data.containsKey('value')) {
      context.handle(
        _valueMeta,
        value.isAcceptableOrUnknown(data['value']!, _valueMeta),
      );
    } else if (isInserting) {
      context.missing(_valueMeta);
    }
    if (data.containsKey('updated_at')) {
      context.handle(
        _updatedAtMeta,
        updatedAt.isAcceptableOrUnknown(data['updated_at']!, _updatedAtMeta),
      );
    }
    return context;
  }

  @override
  Set<GeneratedColumn> get $primaryKey => {key};
  @override
  LocalPreference map(Map<String, dynamic> data, {String? tablePrefix}) {
    final effectivePrefix = tablePrefix != null ? '$tablePrefix.' : '';
    return LocalPreference(
      key: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}key'],
      )!,
      value: attachedDatabase.typeMapping.read(
        DriftSqlType.string,
        data['${effectivePrefix}value'],
      )!,
      updatedAt: attachedDatabase.typeMapping.read(
        DriftSqlType.dateTime,
        data['${effectivePrefix}updated_at'],
      )!,
    );
  }

  @override
  $LocalPreferencesTable createAlias(String alias) {
    return $LocalPreferencesTable(attachedDatabase, alias);
  }
}

class LocalPreference extends DataClass implements Insertable<LocalPreference> {
  final String key;
  final String value;
  final DateTime updatedAt;
  const LocalPreference({
    required this.key,
    required this.value,
    required this.updatedAt,
  });
  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    map['key'] = Variable<String>(key);
    map['value'] = Variable<String>(value);
    map['updated_at'] = Variable<DateTime>(updatedAt);
    return map;
  }

  LocalPreferencesCompanion toCompanion(bool nullToAbsent) {
    return LocalPreferencesCompanion(
      key: Value(key),
      value: Value(value),
      updatedAt: Value(updatedAt),
    );
  }

  factory LocalPreference.fromJson(
    Map<String, dynamic> json, {
    ValueSerializer? serializer,
  }) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return LocalPreference(
      key: serializer.fromJson<String>(json['key']),
      value: serializer.fromJson<String>(json['value']),
      updatedAt: serializer.fromJson<DateTime>(json['updatedAt']),
    );
  }
  @override
  Map<String, dynamic> toJson({ValueSerializer? serializer}) {
    serializer ??= driftRuntimeOptions.defaultSerializer;
    return <String, dynamic>{
      'key': serializer.toJson<String>(key),
      'value': serializer.toJson<String>(value),
      'updatedAt': serializer.toJson<DateTime>(updatedAt),
    };
  }

  LocalPreference copyWith({String? key, String? value, DateTime? updatedAt}) =>
      LocalPreference(
        key: key ?? this.key,
        value: value ?? this.value,
        updatedAt: updatedAt ?? this.updatedAt,
      );
  LocalPreference copyWithCompanion(LocalPreferencesCompanion data) {
    return LocalPreference(
      key: data.key.present ? data.key.value : this.key,
      value: data.value.present ? data.value.value : this.value,
      updatedAt: data.updatedAt.present ? data.updatedAt.value : this.updatedAt,
    );
  }

  @override
  String toString() {
    return (StringBuffer('LocalPreference(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('updatedAt: $updatedAt')
          ..write(')'))
        .toString();
  }

  @override
  int get hashCode => Object.hash(key, value, updatedAt);
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is LocalPreference &&
          other.key == this.key &&
          other.value == this.value &&
          other.updatedAt == this.updatedAt);
}

class LocalPreferencesCompanion extends UpdateCompanion<LocalPreference> {
  final Value<String> key;
  final Value<String> value;
  final Value<DateTime> updatedAt;
  final Value<int> rowid;
  const LocalPreferencesCompanion({
    this.key = const Value.absent(),
    this.value = const Value.absent(),
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  });
  LocalPreferencesCompanion.insert({
    required String key,
    required String value,
    this.updatedAt = const Value.absent(),
    this.rowid = const Value.absent(),
  }) : key = Value(key),
       value = Value(value);
  static Insertable<LocalPreference> custom({
    Expression<String>? key,
    Expression<String>? value,
    Expression<DateTime>? updatedAt,
    Expression<int>? rowid,
  }) {
    return RawValuesInsertable({
      if (key != null) 'key': key,
      if (value != null) 'value': value,
      if (updatedAt != null) 'updated_at': updatedAt,
      if (rowid != null) 'rowid': rowid,
    });
  }

  LocalPreferencesCompanion copyWith({
    Value<String>? key,
    Value<String>? value,
    Value<DateTime>? updatedAt,
    Value<int>? rowid,
  }) {
    return LocalPreferencesCompanion(
      key: key ?? this.key,
      value: value ?? this.value,
      updatedAt: updatedAt ?? this.updatedAt,
      rowid: rowid ?? this.rowid,
    );
  }

  @override
  Map<String, Expression> toColumns(bool nullToAbsent) {
    final map = <String, Expression>{};
    if (key.present) {
      map['key'] = Variable<String>(key.value);
    }
    if (value.present) {
      map['value'] = Variable<String>(value.value);
    }
    if (updatedAt.present) {
      map['updated_at'] = Variable<DateTime>(updatedAt.value);
    }
    if (rowid.present) {
      map['rowid'] = Variable<int>(rowid.value);
    }
    return map;
  }

  @override
  String toString() {
    return (StringBuffer('LocalPreferencesCompanion(')
          ..write('key: $key, ')
          ..write('value: $value, ')
          ..write('updatedAt: $updatedAt, ')
          ..write('rowid: $rowid')
          ..write(')'))
        .toString();
  }
}

abstract class _$AppDatabase extends GeneratedDatabase {
  _$AppDatabase(QueryExecutor e) : super(e);
  $AppDatabaseManager get managers => $AppDatabaseManager(this);
  late final $CachedProfilesTable cachedProfiles = $CachedProfilesTable(this);
  late final $CachedExercisesTable cachedExercises = $CachedExercisesTable(
    this,
  );
  late final $CachedAthleteProgramsTable cachedAthletePrograms =
      $CachedAthleteProgramsTable(this);
  late final $CachedSkillNodesTable cachedSkillNodes = $CachedSkillNodesTable(
    this,
  );
  late final $CachedMmaTutorialsTable cachedMmaTutorials =
      $CachedMmaTutorialsTable(this);
  late final $LocalUserSkillProgressTable localUserSkillProgress =
      $LocalUserSkillProgressTable(this);
  late final $LocalWorkoutsTable localWorkouts = $LocalWorkoutsTable(this);
  late final $LocalWorkoutSetsTable localWorkoutSets = $LocalWorkoutSetsTable(
    this,
  );
  late final $LocalCustomWorkoutsTable localCustomWorkouts =
      $LocalCustomWorkoutsTable(this);
  late final $LocalCustomWorkoutExercisesTable localCustomWorkoutExercises =
      $LocalCustomWorkoutExercisesTable(this);
  late final $LocalSavedMealsTable localSavedMeals = $LocalSavedMealsTable(
    this,
  );
  late final $LocalMealLogsTable localMealLogs = $LocalMealLogsTable(this);
  late final $LocalPreferencesTable localPreferences = $LocalPreferencesTable(
    this,
  );
  @override
  Iterable<TableInfo<Table, Object?>> get allTables =>
      allSchemaEntities.whereType<TableInfo<Table, Object?>>();
  @override
  List<DatabaseSchemaEntity> get allSchemaEntities => [
    cachedProfiles,
    cachedExercises,
    cachedAthletePrograms,
    cachedSkillNodes,
    cachedMmaTutorials,
    localUserSkillProgress,
    localWorkouts,
    localWorkoutSets,
    localCustomWorkouts,
    localCustomWorkoutExercises,
    localSavedMeals,
    localMealLogs,
    localPreferences,
  ];
}

typedef $$CachedProfilesTableCreateCompanionBuilder =
    CachedProfilesCompanion Function({
      required String id,
      Value<String?> displayName,
      Value<String?> avatarUrl,
      Value<String> unitSystem,
      Value<double?> heightCm,
      Value<double?> weightKg,
      Value<int> age,
      Value<String> sex,
      Value<String> activityLevel,
      Value<String> goalMode,
      Value<String> primaryGoal,
      Value<String> secondaryGoalsJson,
      Value<String> availableEquipmentJson,
      Value<String> injuryFlagsJson,
      Value<int> defaultRestSeconds,
      Value<bool> audioCuesEnabled,
      Value<bool> hapticCuesEnabled,
      Value<bool> onboardingCompleted,
      Value<int?> dailyCalorieTarget,
      Value<int?> dailyProteinG,
      Value<int?> dailyCarbsG,
      Value<int?> dailyFatG,
      Value<String> themePreference,
      Value<String> accentPresetKey,
      Value<String?> accentColorHex,
      Value<DateTime> updatedAt,
      Value<String> syncStatus,
      Value<int> rowid,
    });
typedef $$CachedProfilesTableUpdateCompanionBuilder =
    CachedProfilesCompanion Function({
      Value<String> id,
      Value<String?> displayName,
      Value<String?> avatarUrl,
      Value<String> unitSystem,
      Value<double?> heightCm,
      Value<double?> weightKg,
      Value<int> age,
      Value<String> sex,
      Value<String> activityLevel,
      Value<String> goalMode,
      Value<String> primaryGoal,
      Value<String> secondaryGoalsJson,
      Value<String> availableEquipmentJson,
      Value<String> injuryFlagsJson,
      Value<int> defaultRestSeconds,
      Value<bool> audioCuesEnabled,
      Value<bool> hapticCuesEnabled,
      Value<bool> onboardingCompleted,
      Value<int?> dailyCalorieTarget,
      Value<int?> dailyProteinG,
      Value<int?> dailyCarbsG,
      Value<int?> dailyFatG,
      Value<String> themePreference,
      Value<String> accentPresetKey,
      Value<String?> accentColorHex,
      Value<DateTime> updatedAt,
      Value<String> syncStatus,
      Value<int> rowid,
    });

class $$CachedProfilesTableFilterComposer
    extends Composer<_$AppDatabase, $CachedProfilesTable> {
  $$CachedProfilesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get avatarUrl => $composableBuilder(
    column: $table.avatarUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get unitSystem => $composableBuilder(
    column: $table.unitSystem,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get heightCm => $composableBuilder(
    column: $table.heightCm,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get age => $composableBuilder(
    column: $table.age,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sex => $composableBuilder(
    column: $table.sex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get activityLevel => $composableBuilder(
    column: $table.activityLevel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get goalMode => $composableBuilder(
    column: $table.goalMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get primaryGoal => $composableBuilder(
    column: $table.primaryGoal,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get secondaryGoalsJson => $composableBuilder(
    column: $table.secondaryGoalsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get availableEquipmentJson => $composableBuilder(
    column: $table.availableEquipmentJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get injuryFlagsJson => $composableBuilder(
    column: $table.injuryFlagsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get defaultRestSeconds => $composableBuilder(
    column: $table.defaultRestSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get audioCuesEnabled => $composableBuilder(
    column: $table.audioCuesEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get hapticCuesEnabled => $composableBuilder(
    column: $table.hapticCuesEnabled,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get onboardingCompleted => $composableBuilder(
    column: $table.onboardingCompleted,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dailyCalorieTarget => $composableBuilder(
    column: $table.dailyCalorieTarget,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dailyProteinG => $composableBuilder(
    column: $table.dailyProteinG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dailyCarbsG => $composableBuilder(
    column: $table.dailyCarbsG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get dailyFatG => $composableBuilder(
    column: $table.dailyFatG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get themePreference => $composableBuilder(
    column: $table.themePreference,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accentPresetKey => $composableBuilder(
    column: $table.accentPresetKey,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get accentColorHex => $composableBuilder(
    column: $table.accentColorHex,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedProfilesTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedProfilesTable> {
  $$CachedProfilesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get avatarUrl => $composableBuilder(
    column: $table.avatarUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get unitSystem => $composableBuilder(
    column: $table.unitSystem,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get heightCm => $composableBuilder(
    column: $table.heightCm,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get age => $composableBuilder(
    column: $table.age,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sex => $composableBuilder(
    column: $table.sex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get activityLevel => $composableBuilder(
    column: $table.activityLevel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get goalMode => $composableBuilder(
    column: $table.goalMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get primaryGoal => $composableBuilder(
    column: $table.primaryGoal,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get secondaryGoalsJson => $composableBuilder(
    column: $table.secondaryGoalsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get availableEquipmentJson => $composableBuilder(
    column: $table.availableEquipmentJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get injuryFlagsJson => $composableBuilder(
    column: $table.injuryFlagsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get defaultRestSeconds => $composableBuilder(
    column: $table.defaultRestSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get audioCuesEnabled => $composableBuilder(
    column: $table.audioCuesEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get hapticCuesEnabled => $composableBuilder(
    column: $table.hapticCuesEnabled,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get onboardingCompleted => $composableBuilder(
    column: $table.onboardingCompleted,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dailyCalorieTarget => $composableBuilder(
    column: $table.dailyCalorieTarget,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dailyProteinG => $composableBuilder(
    column: $table.dailyProteinG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dailyCarbsG => $composableBuilder(
    column: $table.dailyCarbsG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get dailyFatG => $composableBuilder(
    column: $table.dailyFatG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get themePreference => $composableBuilder(
    column: $table.themePreference,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accentPresetKey => $composableBuilder(
    column: $table.accentPresetKey,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get accentColorHex => $composableBuilder(
    column: $table.accentColorHex,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedProfilesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedProfilesTable> {
  $$CachedProfilesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get displayName => $composableBuilder(
    column: $table.displayName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get avatarUrl =>
      $composableBuilder(column: $table.avatarUrl, builder: (column) => column);

  GeneratedColumn<String> get unitSystem => $composableBuilder(
    column: $table.unitSystem,
    builder: (column) => column,
  );

  GeneratedColumn<double> get heightCm =>
      $composableBuilder(column: $table.heightCm, builder: (column) => column);

  GeneratedColumn<double> get weightKg =>
      $composableBuilder(column: $table.weightKg, builder: (column) => column);

  GeneratedColumn<int> get age =>
      $composableBuilder(column: $table.age, builder: (column) => column);

  GeneratedColumn<String> get sex =>
      $composableBuilder(column: $table.sex, builder: (column) => column);

  GeneratedColumn<String> get activityLevel => $composableBuilder(
    column: $table.activityLevel,
    builder: (column) => column,
  );

  GeneratedColumn<String> get goalMode =>
      $composableBuilder(column: $table.goalMode, builder: (column) => column);

  GeneratedColumn<String> get primaryGoal => $composableBuilder(
    column: $table.primaryGoal,
    builder: (column) => column,
  );

  GeneratedColumn<String> get secondaryGoalsJson => $composableBuilder(
    column: $table.secondaryGoalsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get availableEquipmentJson => $composableBuilder(
    column: $table.availableEquipmentJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get injuryFlagsJson => $composableBuilder(
    column: $table.injuryFlagsJson,
    builder: (column) => column,
  );

  GeneratedColumn<int> get defaultRestSeconds => $composableBuilder(
    column: $table.defaultRestSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get audioCuesEnabled => $composableBuilder(
    column: $table.audioCuesEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get hapticCuesEnabled => $composableBuilder(
    column: $table.hapticCuesEnabled,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get onboardingCompleted => $composableBuilder(
    column: $table.onboardingCompleted,
    builder: (column) => column,
  );

  GeneratedColumn<int> get dailyCalorieTarget => $composableBuilder(
    column: $table.dailyCalorieTarget,
    builder: (column) => column,
  );

  GeneratedColumn<int> get dailyProteinG => $composableBuilder(
    column: $table.dailyProteinG,
    builder: (column) => column,
  );

  GeneratedColumn<int> get dailyCarbsG => $composableBuilder(
    column: $table.dailyCarbsG,
    builder: (column) => column,
  );

  GeneratedColumn<int> get dailyFatG =>
      $composableBuilder(column: $table.dailyFatG, builder: (column) => column);

  GeneratedColumn<String> get themePreference => $composableBuilder(
    column: $table.themePreference,
    builder: (column) => column,
  );

  GeneratedColumn<String> get accentPresetKey => $composableBuilder(
    column: $table.accentPresetKey,
    builder: (column) => column,
  );

  GeneratedColumn<String> get accentColorHex => $composableBuilder(
    column: $table.accentColorHex,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );
}

class $$CachedProfilesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedProfilesTable,
          CachedProfile,
          $$CachedProfilesTableFilterComposer,
          $$CachedProfilesTableOrderingComposer,
          $$CachedProfilesTableAnnotationComposer,
          $$CachedProfilesTableCreateCompanionBuilder,
          $$CachedProfilesTableUpdateCompanionBuilder,
          (
            CachedProfile,
            BaseReferences<_$AppDatabase, $CachedProfilesTable, CachedProfile>,
          ),
          CachedProfile,
          PrefetchHooks Function()
        > {
  $$CachedProfilesTableTableManager(
    _$AppDatabase db,
    $CachedProfilesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedProfilesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedProfilesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedProfilesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String?> displayName = const Value.absent(),
                Value<String?> avatarUrl = const Value.absent(),
                Value<String> unitSystem = const Value.absent(),
                Value<double?> heightCm = const Value.absent(),
                Value<double?> weightKg = const Value.absent(),
                Value<int> age = const Value.absent(),
                Value<String> sex = const Value.absent(),
                Value<String> activityLevel = const Value.absent(),
                Value<String> goalMode = const Value.absent(),
                Value<String> primaryGoal = const Value.absent(),
                Value<String> secondaryGoalsJson = const Value.absent(),
                Value<String> availableEquipmentJson = const Value.absent(),
                Value<String> injuryFlagsJson = const Value.absent(),
                Value<int> defaultRestSeconds = const Value.absent(),
                Value<bool> audioCuesEnabled = const Value.absent(),
                Value<bool> hapticCuesEnabled = const Value.absent(),
                Value<bool> onboardingCompleted = const Value.absent(),
                Value<int?> dailyCalorieTarget = const Value.absent(),
                Value<int?> dailyProteinG = const Value.absent(),
                Value<int?> dailyCarbsG = const Value.absent(),
                Value<int?> dailyFatG = const Value.absent(),
                Value<String> themePreference = const Value.absent(),
                Value<String> accentPresetKey = const Value.absent(),
                Value<String?> accentColorHex = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedProfilesCompanion(
                id: id,
                displayName: displayName,
                avatarUrl: avatarUrl,
                unitSystem: unitSystem,
                heightCm: heightCm,
                weightKg: weightKg,
                age: age,
                sex: sex,
                activityLevel: activityLevel,
                goalMode: goalMode,
                primaryGoal: primaryGoal,
                secondaryGoalsJson: secondaryGoalsJson,
                availableEquipmentJson: availableEquipmentJson,
                injuryFlagsJson: injuryFlagsJson,
                defaultRestSeconds: defaultRestSeconds,
                audioCuesEnabled: audioCuesEnabled,
                hapticCuesEnabled: hapticCuesEnabled,
                onboardingCompleted: onboardingCompleted,
                dailyCalorieTarget: dailyCalorieTarget,
                dailyProteinG: dailyProteinG,
                dailyCarbsG: dailyCarbsG,
                dailyFatG: dailyFatG,
                themePreference: themePreference,
                accentPresetKey: accentPresetKey,
                accentColorHex: accentColorHex,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<String?> displayName = const Value.absent(),
                Value<String?> avatarUrl = const Value.absent(),
                Value<String> unitSystem = const Value.absent(),
                Value<double?> heightCm = const Value.absent(),
                Value<double?> weightKg = const Value.absent(),
                Value<int> age = const Value.absent(),
                Value<String> sex = const Value.absent(),
                Value<String> activityLevel = const Value.absent(),
                Value<String> goalMode = const Value.absent(),
                Value<String> primaryGoal = const Value.absent(),
                Value<String> secondaryGoalsJson = const Value.absent(),
                Value<String> availableEquipmentJson = const Value.absent(),
                Value<String> injuryFlagsJson = const Value.absent(),
                Value<int> defaultRestSeconds = const Value.absent(),
                Value<bool> audioCuesEnabled = const Value.absent(),
                Value<bool> hapticCuesEnabled = const Value.absent(),
                Value<bool> onboardingCompleted = const Value.absent(),
                Value<int?> dailyCalorieTarget = const Value.absent(),
                Value<int?> dailyProteinG = const Value.absent(),
                Value<int?> dailyCarbsG = const Value.absent(),
                Value<int?> dailyFatG = const Value.absent(),
                Value<String> themePreference = const Value.absent(),
                Value<String> accentPresetKey = const Value.absent(),
                Value<String?> accentColorHex = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedProfilesCompanion.insert(
                id: id,
                displayName: displayName,
                avatarUrl: avatarUrl,
                unitSystem: unitSystem,
                heightCm: heightCm,
                weightKg: weightKg,
                age: age,
                sex: sex,
                activityLevel: activityLevel,
                goalMode: goalMode,
                primaryGoal: primaryGoal,
                secondaryGoalsJson: secondaryGoalsJson,
                availableEquipmentJson: availableEquipmentJson,
                injuryFlagsJson: injuryFlagsJson,
                defaultRestSeconds: defaultRestSeconds,
                audioCuesEnabled: audioCuesEnabled,
                hapticCuesEnabled: hapticCuesEnabled,
                onboardingCompleted: onboardingCompleted,
                dailyCalorieTarget: dailyCalorieTarget,
                dailyProteinG: dailyProteinG,
                dailyCarbsG: dailyCarbsG,
                dailyFatG: dailyFatG,
                themePreference: themePreference,
                accentPresetKey: accentPresetKey,
                accentColorHex: accentColorHex,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CachedProfilesTable, CachedProfile>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CachedProfilesTable,
                    CachedProfile
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedProfilesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedProfilesTable,
      CachedProfile,
      $$CachedProfilesTableFilterComposer,
      $$CachedProfilesTableOrderingComposer,
      $$CachedProfilesTableAnnotationComposer,
      $$CachedProfilesTableCreateCompanionBuilder,
      $$CachedProfilesTableUpdateCompanionBuilder,
      (
        CachedProfile,
        BaseReferences<_$AppDatabase, $CachedProfilesTable, CachedProfile>,
      ),
      CachedProfile,
      PrefetchHooks Function()
    >;
typedef $$CachedExercisesTableCreateCompanionBuilder =
    CachedExercisesCompanion Function({
      required String id,
      Value<int?> wgerId,
      Value<String?> wgerUuid,
      required String name,
      Value<String> description,
      required String category,
      Value<String> primaryMusclesJson,
      Value<String> secondaryMusclesJson,
      Value<String> equipmentJson,
      Value<String> disciplinesJson,
      Value<String> contraindicatedInjuriesJson,
      Value<String> complexityTier,
      Value<String> trackingType,
      Value<int> defaultRoundSeconds,
      Value<String> demoFramesJson,
      Value<String> formCuesJson,
      Value<String?> imageUrl,
      Value<bool> isCustom,
      Value<String?> createdBy,
      Value<DateTime> updatedAt,
      Value<String> syncStatus,
      Value<int> rowid,
    });
typedef $$CachedExercisesTableUpdateCompanionBuilder =
    CachedExercisesCompanion Function({
      Value<String> id,
      Value<int?> wgerId,
      Value<String?> wgerUuid,
      Value<String> name,
      Value<String> description,
      Value<String> category,
      Value<String> primaryMusclesJson,
      Value<String> secondaryMusclesJson,
      Value<String> equipmentJson,
      Value<String> disciplinesJson,
      Value<String> contraindicatedInjuriesJson,
      Value<String> complexityTier,
      Value<String> trackingType,
      Value<int> defaultRoundSeconds,
      Value<String> demoFramesJson,
      Value<String> formCuesJson,
      Value<String?> imageUrl,
      Value<bool> isCustom,
      Value<String?> createdBy,
      Value<DateTime> updatedAt,
      Value<String> syncStatus,
      Value<int> rowid,
    });

class $$CachedExercisesTableFilterComposer
    extends Composer<_$AppDatabase, $CachedExercisesTable> {
  $$CachedExercisesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get wgerId => $composableBuilder(
    column: $table.wgerId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get wgerUuid => $composableBuilder(
    column: $table.wgerUuid,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get primaryMusclesJson => $composableBuilder(
    column: $table.primaryMusclesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get secondaryMusclesJson => $composableBuilder(
    column: $table.secondaryMusclesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get equipmentJson => $composableBuilder(
    column: $table.equipmentJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get disciplinesJson => $composableBuilder(
    column: $table.disciplinesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get contraindicatedInjuriesJson => $composableBuilder(
    column: $table.contraindicatedInjuriesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get complexityTier => $composableBuilder(
    column: $table.complexityTier,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get trackingType => $composableBuilder(
    column: $table.trackingType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get defaultRoundSeconds => $composableBuilder(
    column: $table.defaultRoundSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get demoFramesJson => $composableBuilder(
    column: $table.demoFramesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get formCuesJson => $composableBuilder(
    column: $table.formCuesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imageUrl => $composableBuilder(
    column: $table.imageUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isCustom => $composableBuilder(
    column: $table.isCustom,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedExercisesTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedExercisesTable> {
  $$CachedExercisesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get wgerId => $composableBuilder(
    column: $table.wgerId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get wgerUuid => $composableBuilder(
    column: $table.wgerUuid,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get primaryMusclesJson => $composableBuilder(
    column: $table.primaryMusclesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get secondaryMusclesJson => $composableBuilder(
    column: $table.secondaryMusclesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get equipmentJson => $composableBuilder(
    column: $table.equipmentJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get disciplinesJson => $composableBuilder(
    column: $table.disciplinesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get contraindicatedInjuriesJson => $composableBuilder(
    column: $table.contraindicatedInjuriesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get complexityTier => $composableBuilder(
    column: $table.complexityTier,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get trackingType => $composableBuilder(
    column: $table.trackingType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get defaultRoundSeconds => $composableBuilder(
    column: $table.defaultRoundSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get demoFramesJson => $composableBuilder(
    column: $table.demoFramesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get formCuesJson => $composableBuilder(
    column: $table.formCuesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imageUrl => $composableBuilder(
    column: $table.imageUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isCustom => $composableBuilder(
    column: $table.isCustom,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get createdBy => $composableBuilder(
    column: $table.createdBy,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedExercisesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedExercisesTable> {
  $$CachedExercisesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<int> get wgerId =>
      $composableBuilder(column: $table.wgerId, builder: (column) => column);

  GeneratedColumn<String> get wgerUuid =>
      $composableBuilder(column: $table.wgerUuid, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get primaryMusclesJson => $composableBuilder(
    column: $table.primaryMusclesJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get secondaryMusclesJson => $composableBuilder(
    column: $table.secondaryMusclesJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get equipmentJson => $composableBuilder(
    column: $table.equipmentJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get disciplinesJson => $composableBuilder(
    column: $table.disciplinesJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get contraindicatedInjuriesJson => $composableBuilder(
    column: $table.contraindicatedInjuriesJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get complexityTier => $composableBuilder(
    column: $table.complexityTier,
    builder: (column) => column,
  );

  GeneratedColumn<String> get trackingType => $composableBuilder(
    column: $table.trackingType,
    builder: (column) => column,
  );

  GeneratedColumn<int> get defaultRoundSeconds => $composableBuilder(
    column: $table.defaultRoundSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<String> get demoFramesJson => $composableBuilder(
    column: $table.demoFramesJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get formCuesJson => $composableBuilder(
    column: $table.formCuesJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get imageUrl =>
      $composableBuilder(column: $table.imageUrl, builder: (column) => column);

  GeneratedColumn<bool> get isCustom =>
      $composableBuilder(column: $table.isCustom, builder: (column) => column);

  GeneratedColumn<String> get createdBy =>
      $composableBuilder(column: $table.createdBy, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );
}

class $$CachedExercisesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedExercisesTable,
          CachedExercise,
          $$CachedExercisesTableFilterComposer,
          $$CachedExercisesTableOrderingComposer,
          $$CachedExercisesTableAnnotationComposer,
          $$CachedExercisesTableCreateCompanionBuilder,
          $$CachedExercisesTableUpdateCompanionBuilder,
          (
            CachedExercise,
            BaseReferences<
              _$AppDatabase,
              $CachedExercisesTable,
              CachedExercise
            >,
          ),
          CachedExercise,
          PrefetchHooks Function()
        > {
  $$CachedExercisesTableTableManager(
    _$AppDatabase db,
    $CachedExercisesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedExercisesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedExercisesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedExercisesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<int?> wgerId = const Value.absent(),
                Value<String?> wgerUuid = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> primaryMusclesJson = const Value.absent(),
                Value<String> secondaryMusclesJson = const Value.absent(),
                Value<String> equipmentJson = const Value.absent(),
                Value<String> disciplinesJson = const Value.absent(),
                Value<String> contraindicatedInjuriesJson =
                    const Value.absent(),
                Value<String> complexityTier = const Value.absent(),
                Value<String> trackingType = const Value.absent(),
                Value<int> defaultRoundSeconds = const Value.absent(),
                Value<String> demoFramesJson = const Value.absent(),
                Value<String> formCuesJson = const Value.absent(),
                Value<String?> imageUrl = const Value.absent(),
                Value<bool> isCustom = const Value.absent(),
                Value<String?> createdBy = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedExercisesCompanion(
                id: id,
                wgerId: wgerId,
                wgerUuid: wgerUuid,
                name: name,
                description: description,
                category: category,
                primaryMusclesJson: primaryMusclesJson,
                secondaryMusclesJson: secondaryMusclesJson,
                equipmentJson: equipmentJson,
                disciplinesJson: disciplinesJson,
                contraindicatedInjuriesJson: contraindicatedInjuriesJson,
                complexityTier: complexityTier,
                trackingType: trackingType,
                defaultRoundSeconds: defaultRoundSeconds,
                demoFramesJson: demoFramesJson,
                formCuesJson: formCuesJson,
                imageUrl: imageUrl,
                isCustom: isCustom,
                createdBy: createdBy,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                Value<int?> wgerId = const Value.absent(),
                Value<String?> wgerUuid = const Value.absent(),
                required String name,
                Value<String> description = const Value.absent(),
                required String category,
                Value<String> primaryMusclesJson = const Value.absent(),
                Value<String> secondaryMusclesJson = const Value.absent(),
                Value<String> equipmentJson = const Value.absent(),
                Value<String> disciplinesJson = const Value.absent(),
                Value<String> contraindicatedInjuriesJson =
                    const Value.absent(),
                Value<String> complexityTier = const Value.absent(),
                Value<String> trackingType = const Value.absent(),
                Value<int> defaultRoundSeconds = const Value.absent(),
                Value<String> demoFramesJson = const Value.absent(),
                Value<String> formCuesJson = const Value.absent(),
                Value<String?> imageUrl = const Value.absent(),
                Value<bool> isCustom = const Value.absent(),
                Value<String?> createdBy = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedExercisesCompanion.insert(
                id: id,
                wgerId: wgerId,
                wgerUuid: wgerUuid,
                name: name,
                description: description,
                category: category,
                primaryMusclesJson: primaryMusclesJson,
                secondaryMusclesJson: secondaryMusclesJson,
                equipmentJson: equipmentJson,
                disciplinesJson: disciplinesJson,
                contraindicatedInjuriesJson: contraindicatedInjuriesJson,
                complexityTier: complexityTier,
                trackingType: trackingType,
                defaultRoundSeconds: defaultRoundSeconds,
                demoFramesJson: demoFramesJson,
                formCuesJson: formCuesJson,
                imageUrl: imageUrl,
                isCustom: isCustom,
                createdBy: createdBy,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CachedExercisesTable, CachedExercise>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CachedExercisesTable,
                    CachedExercise
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedExercisesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedExercisesTable,
      CachedExercise,
      $$CachedExercisesTableFilterComposer,
      $$CachedExercisesTableOrderingComposer,
      $$CachedExercisesTableAnnotationComposer,
      $$CachedExercisesTableCreateCompanionBuilder,
      $$CachedExercisesTableUpdateCompanionBuilder,
      (
        CachedExercise,
        BaseReferences<_$AppDatabase, $CachedExercisesTable, CachedExercise>,
      ),
      CachedExercise,
      PrefetchHooks Function()
    >;
typedef $$CachedAthleteProgramsTableCreateCompanionBuilder =
    CachedAthleteProgramsCompanion Function({
      required String id,
      required String slug,
      required String athleteName,
      required String title,
      required String sport,
      Value<String> discipline,
      required String summary,
      Value<String?> imageUrl,
      Value<String?> heroImageUrl,
      required int durationWeeks,
      required int daysPerWeek,
      Value<String> difficultyTier,
      Value<double> difficultyMultiplier,
      Value<String> tierMultipliersJson,
      Value<String> restMultipliersJson,
      Value<String> focusTagsJson,
      Value<String> requiredEquipmentJson,
      Value<String> scheduleTemplateJson,
      Value<String> fuelingSplitJson,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });
typedef $$CachedAthleteProgramsTableUpdateCompanionBuilder =
    CachedAthleteProgramsCompanion Function({
      Value<String> id,
      Value<String> slug,
      Value<String> athleteName,
      Value<String> title,
      Value<String> sport,
      Value<String> discipline,
      Value<String> summary,
      Value<String?> imageUrl,
      Value<String?> heroImageUrl,
      Value<int> durationWeeks,
      Value<int> daysPerWeek,
      Value<String> difficultyTier,
      Value<double> difficultyMultiplier,
      Value<String> tierMultipliersJson,
      Value<String> restMultipliersJson,
      Value<String> focusTagsJson,
      Value<String> requiredEquipmentJson,
      Value<String> scheduleTemplateJson,
      Value<String> fuelingSplitJson,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$CachedAthleteProgramsTableFilterComposer
    extends Composer<_$AppDatabase, $CachedAthleteProgramsTable> {
  $$CachedAthleteProgramsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get slug => $composableBuilder(
    column: $table.slug,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get athleteName => $composableBuilder(
    column: $table.athleteName,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sport => $composableBuilder(
    column: $table.sport,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get discipline => $composableBuilder(
    column: $table.discipline,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imageUrl => $composableBuilder(
    column: $table.imageUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get heroImageUrl => $composableBuilder(
    column: $table.heroImageUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationWeeks => $composableBuilder(
    column: $table.durationWeeks,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get daysPerWeek => $composableBuilder(
    column: $table.daysPerWeek,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get difficultyTier => $composableBuilder(
    column: $table.difficultyTier,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get difficultyMultiplier => $composableBuilder(
    column: $table.difficultyMultiplier,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get tierMultipliersJson => $composableBuilder(
    column: $table.tierMultipliersJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get restMultipliersJson => $composableBuilder(
    column: $table.restMultipliersJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get focusTagsJson => $composableBuilder(
    column: $table.focusTagsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get requiredEquipmentJson => $composableBuilder(
    column: $table.requiredEquipmentJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get scheduleTemplateJson => $composableBuilder(
    column: $table.scheduleTemplateJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get fuelingSplitJson => $composableBuilder(
    column: $table.fuelingSplitJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedAthleteProgramsTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedAthleteProgramsTable> {
  $$CachedAthleteProgramsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get slug => $composableBuilder(
    column: $table.slug,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get athleteName => $composableBuilder(
    column: $table.athleteName,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sport => $composableBuilder(
    column: $table.sport,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get discipline => $composableBuilder(
    column: $table.discipline,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get summary => $composableBuilder(
    column: $table.summary,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imageUrl => $composableBuilder(
    column: $table.imageUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get heroImageUrl => $composableBuilder(
    column: $table.heroImageUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationWeeks => $composableBuilder(
    column: $table.durationWeeks,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get daysPerWeek => $composableBuilder(
    column: $table.daysPerWeek,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get difficultyTier => $composableBuilder(
    column: $table.difficultyTier,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get difficultyMultiplier => $composableBuilder(
    column: $table.difficultyMultiplier,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get tierMultipliersJson => $composableBuilder(
    column: $table.tierMultipliersJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get restMultipliersJson => $composableBuilder(
    column: $table.restMultipliersJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get focusTagsJson => $composableBuilder(
    column: $table.focusTagsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get requiredEquipmentJson => $composableBuilder(
    column: $table.requiredEquipmentJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get scheduleTemplateJson => $composableBuilder(
    column: $table.scheduleTemplateJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get fuelingSplitJson => $composableBuilder(
    column: $table.fuelingSplitJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedAthleteProgramsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedAthleteProgramsTable> {
  $$CachedAthleteProgramsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get slug =>
      $composableBuilder(column: $table.slug, builder: (column) => column);

  GeneratedColumn<String> get athleteName => $composableBuilder(
    column: $table.athleteName,
    builder: (column) => column,
  );

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get sport =>
      $composableBuilder(column: $table.sport, builder: (column) => column);

  GeneratedColumn<String> get discipline => $composableBuilder(
    column: $table.discipline,
    builder: (column) => column,
  );

  GeneratedColumn<String> get summary =>
      $composableBuilder(column: $table.summary, builder: (column) => column);

  GeneratedColumn<String> get imageUrl =>
      $composableBuilder(column: $table.imageUrl, builder: (column) => column);

  GeneratedColumn<String> get heroImageUrl => $composableBuilder(
    column: $table.heroImageUrl,
    builder: (column) => column,
  );

  GeneratedColumn<int> get durationWeeks => $composableBuilder(
    column: $table.durationWeeks,
    builder: (column) => column,
  );

  GeneratedColumn<int> get daysPerWeek => $composableBuilder(
    column: $table.daysPerWeek,
    builder: (column) => column,
  );

  GeneratedColumn<String> get difficultyTier => $composableBuilder(
    column: $table.difficultyTier,
    builder: (column) => column,
  );

  GeneratedColumn<double> get difficultyMultiplier => $composableBuilder(
    column: $table.difficultyMultiplier,
    builder: (column) => column,
  );

  GeneratedColumn<String> get tierMultipliersJson => $composableBuilder(
    column: $table.tierMultipliersJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get restMultipliersJson => $composableBuilder(
    column: $table.restMultipliersJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get focusTagsJson => $composableBuilder(
    column: $table.focusTagsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get requiredEquipmentJson => $composableBuilder(
    column: $table.requiredEquipmentJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get scheduleTemplateJson => $composableBuilder(
    column: $table.scheduleTemplateJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get fuelingSplitJson => $composableBuilder(
    column: $table.fuelingSplitJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$CachedAthleteProgramsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedAthleteProgramsTable,
          CachedAthleteProgram,
          $$CachedAthleteProgramsTableFilterComposer,
          $$CachedAthleteProgramsTableOrderingComposer,
          $$CachedAthleteProgramsTableAnnotationComposer,
          $$CachedAthleteProgramsTableCreateCompanionBuilder,
          $$CachedAthleteProgramsTableUpdateCompanionBuilder,
          (
            CachedAthleteProgram,
            BaseReferences<
              _$AppDatabase,
              $CachedAthleteProgramsTable,
              CachedAthleteProgram
            >,
          ),
          CachedAthleteProgram,
          PrefetchHooks Function()
        > {
  $$CachedAthleteProgramsTableTableManager(
    _$AppDatabase db,
    $CachedAthleteProgramsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedAthleteProgramsTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$CachedAthleteProgramsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$CachedAthleteProgramsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> slug = const Value.absent(),
                Value<String> athleteName = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> sport = const Value.absent(),
                Value<String> discipline = const Value.absent(),
                Value<String> summary = const Value.absent(),
                Value<String?> imageUrl = const Value.absent(),
                Value<String?> heroImageUrl = const Value.absent(),
                Value<int> durationWeeks = const Value.absent(),
                Value<int> daysPerWeek = const Value.absent(),
                Value<String> difficultyTier = const Value.absent(),
                Value<double> difficultyMultiplier = const Value.absent(),
                Value<String> tierMultipliersJson = const Value.absent(),
                Value<String> restMultipliersJson = const Value.absent(),
                Value<String> focusTagsJson = const Value.absent(),
                Value<String> requiredEquipmentJson = const Value.absent(),
                Value<String> scheduleTemplateJson = const Value.absent(),
                Value<String> fuelingSplitJson = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedAthleteProgramsCompanion(
                id: id,
                slug: slug,
                athleteName: athleteName,
                title: title,
                sport: sport,
                discipline: discipline,
                summary: summary,
                imageUrl: imageUrl,
                heroImageUrl: heroImageUrl,
                durationWeeks: durationWeeks,
                daysPerWeek: daysPerWeek,
                difficultyTier: difficultyTier,
                difficultyMultiplier: difficultyMultiplier,
                tierMultipliersJson: tierMultipliersJson,
                restMultipliersJson: restMultipliersJson,
                focusTagsJson: focusTagsJson,
                requiredEquipmentJson: requiredEquipmentJson,
                scheduleTemplateJson: scheduleTemplateJson,
                fuelingSplitJson: fuelingSplitJson,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String slug,
                required String athleteName,
                required String title,
                required String sport,
                Value<String> discipline = const Value.absent(),
                required String summary,
                Value<String?> imageUrl = const Value.absent(),
                Value<String?> heroImageUrl = const Value.absent(),
                required int durationWeeks,
                required int daysPerWeek,
                Value<String> difficultyTier = const Value.absent(),
                Value<double> difficultyMultiplier = const Value.absent(),
                Value<String> tierMultipliersJson = const Value.absent(),
                Value<String> restMultipliersJson = const Value.absent(),
                Value<String> focusTagsJson = const Value.absent(),
                Value<String> requiredEquipmentJson = const Value.absent(),
                Value<String> scheduleTemplateJson = const Value.absent(),
                Value<String> fuelingSplitJson = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedAthleteProgramsCompanion.insert(
                id: id,
                slug: slug,
                athleteName: athleteName,
                title: title,
                sport: sport,
                discipline: discipline,
                summary: summary,
                imageUrl: imageUrl,
                heroImageUrl: heroImageUrl,
                durationWeeks: durationWeeks,
                daysPerWeek: daysPerWeek,
                difficultyTier: difficultyTier,
                difficultyMultiplier: difficultyMultiplier,
                tierMultipliersJson: tierMultipliersJson,
                restMultipliersJson: restMultipliersJson,
                focusTagsJson: focusTagsJson,
                requiredEquipmentJson: requiredEquipmentJson,
                scheduleTemplateJson: scheduleTemplateJson,
                fuelingSplitJson: fuelingSplitJson,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $CachedAthleteProgramsTable,
                    CachedAthleteProgram
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CachedAthleteProgramsTable,
                    CachedAthleteProgram
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedAthleteProgramsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedAthleteProgramsTable,
      CachedAthleteProgram,
      $$CachedAthleteProgramsTableFilterComposer,
      $$CachedAthleteProgramsTableOrderingComposer,
      $$CachedAthleteProgramsTableAnnotationComposer,
      $$CachedAthleteProgramsTableCreateCompanionBuilder,
      $$CachedAthleteProgramsTableUpdateCompanionBuilder,
      (
        CachedAthleteProgram,
        BaseReferences<
          _$AppDatabase,
          $CachedAthleteProgramsTable,
          CachedAthleteProgram
        >,
      ),
      CachedAthleteProgram,
      PrefetchHooks Function()
    >;
typedef $$CachedSkillNodesTableCreateCompanionBuilder =
    CachedSkillNodesCompanion Function({
      required String id,
      required String slug,
      required String discipline,
      required String branch,
      required int tierOrder,
      Value<String?> parentNodeId,
      Value<String?> exerciseId,
      required String title,
      Value<String> description,
      Value<String> metricType,
      required int targetValue,
      Value<String> matchKeywordsJson,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });
typedef $$CachedSkillNodesTableUpdateCompanionBuilder =
    CachedSkillNodesCompanion Function({
      Value<String> id,
      Value<String> slug,
      Value<String> discipline,
      Value<String> branch,
      Value<int> tierOrder,
      Value<String?> parentNodeId,
      Value<String?> exerciseId,
      Value<String> title,
      Value<String> description,
      Value<String> metricType,
      Value<int> targetValue,
      Value<String> matchKeywordsJson,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$CachedSkillNodesTableFilterComposer
    extends Composer<_$AppDatabase, $CachedSkillNodesTable> {
  $$CachedSkillNodesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get slug => $composableBuilder(
    column: $table.slug,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get discipline => $composableBuilder(
    column: $table.discipline,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get branch => $composableBuilder(
    column: $table.branch,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get tierOrder => $composableBuilder(
    column: $table.tierOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get parentNodeId => $composableBuilder(
    column: $table.parentNodeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get metricType => $composableBuilder(
    column: $table.metricType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetValue => $composableBuilder(
    column: $table.targetValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get matchKeywordsJson => $composableBuilder(
    column: $table.matchKeywordsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedSkillNodesTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedSkillNodesTable> {
  $$CachedSkillNodesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get slug => $composableBuilder(
    column: $table.slug,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get discipline => $composableBuilder(
    column: $table.discipline,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get branch => $composableBuilder(
    column: $table.branch,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get tierOrder => $composableBuilder(
    column: $table.tierOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get parentNodeId => $composableBuilder(
    column: $table.parentNodeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get metricType => $composableBuilder(
    column: $table.metricType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetValue => $composableBuilder(
    column: $table.targetValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get matchKeywordsJson => $composableBuilder(
    column: $table.matchKeywordsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedSkillNodesTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedSkillNodesTable> {
  $$CachedSkillNodesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get slug =>
      $composableBuilder(column: $table.slug, builder: (column) => column);

  GeneratedColumn<String> get discipline => $composableBuilder(
    column: $table.discipline,
    builder: (column) => column,
  );

  GeneratedColumn<String> get branch =>
      $composableBuilder(column: $table.branch, builder: (column) => column);

  GeneratedColumn<int> get tierOrder =>
      $composableBuilder(column: $table.tierOrder, builder: (column) => column);

  GeneratedColumn<String> get parentNodeId => $composableBuilder(
    column: $table.parentNodeId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get metricType => $composableBuilder(
    column: $table.metricType,
    builder: (column) => column,
  );

  GeneratedColumn<int> get targetValue => $composableBuilder(
    column: $table.targetValue,
    builder: (column) => column,
  );

  GeneratedColumn<String> get matchKeywordsJson => $composableBuilder(
    column: $table.matchKeywordsJson,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$CachedSkillNodesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedSkillNodesTable,
          CachedSkillNode,
          $$CachedSkillNodesTableFilterComposer,
          $$CachedSkillNodesTableOrderingComposer,
          $$CachedSkillNodesTableAnnotationComposer,
          $$CachedSkillNodesTableCreateCompanionBuilder,
          $$CachedSkillNodesTableUpdateCompanionBuilder,
          (
            CachedSkillNode,
            BaseReferences<
              _$AppDatabase,
              $CachedSkillNodesTable,
              CachedSkillNode
            >,
          ),
          CachedSkillNode,
          PrefetchHooks Function()
        > {
  $$CachedSkillNodesTableTableManager(
    _$AppDatabase db,
    $CachedSkillNodesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedSkillNodesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedSkillNodesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedSkillNodesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> slug = const Value.absent(),
                Value<String> discipline = const Value.absent(),
                Value<String> branch = const Value.absent(),
                Value<int> tierOrder = const Value.absent(),
                Value<String?> parentNodeId = const Value.absent(),
                Value<String?> exerciseId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> description = const Value.absent(),
                Value<String> metricType = const Value.absent(),
                Value<int> targetValue = const Value.absent(),
                Value<String> matchKeywordsJson = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedSkillNodesCompanion(
                id: id,
                slug: slug,
                discipline: discipline,
                branch: branch,
                tierOrder: tierOrder,
                parentNodeId: parentNodeId,
                exerciseId: exerciseId,
                title: title,
                description: description,
                metricType: metricType,
                targetValue: targetValue,
                matchKeywordsJson: matchKeywordsJson,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String slug,
                required String discipline,
                required String branch,
                required int tierOrder,
                Value<String?> parentNodeId = const Value.absent(),
                Value<String?> exerciseId = const Value.absent(),
                required String title,
                Value<String> description = const Value.absent(),
                Value<String> metricType = const Value.absent(),
                required int targetValue,
                Value<String> matchKeywordsJson = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedSkillNodesCompanion.insert(
                id: id,
                slug: slug,
                discipline: discipline,
                branch: branch,
                tierOrder: tierOrder,
                parentNodeId: parentNodeId,
                exerciseId: exerciseId,
                title: title,
                description: description,
                metricType: metricType,
                targetValue: targetValue,
                matchKeywordsJson: matchKeywordsJson,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CachedSkillNodesTable, CachedSkillNode>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $CachedSkillNodesTable,
                    CachedSkillNode
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedSkillNodesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedSkillNodesTable,
      CachedSkillNode,
      $$CachedSkillNodesTableFilterComposer,
      $$CachedSkillNodesTableOrderingComposer,
      $$CachedSkillNodesTableAnnotationComposer,
      $$CachedSkillNodesTableCreateCompanionBuilder,
      $$CachedSkillNodesTableUpdateCompanionBuilder,
      (
        CachedSkillNode,
        BaseReferences<_$AppDatabase, $CachedSkillNodesTable, CachedSkillNode>,
      ),
      CachedSkillNode,
      PrefetchHooks Function()
    >;
typedef $$CachedMmaTutorialsTableCreateCompanionBuilder =
    CachedMmaTutorialsCompanion Function({
      required String id,
      required String title,
      required String category,
      Value<String> difficulty,
      Value<String> stanceNotes,
      Value<String> demoFramesJson,
      Value<String> stepByStepJson,
      Value<String> commonMistakesJson,
      Value<String> recommendedDrill,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });
typedef $$CachedMmaTutorialsTableUpdateCompanionBuilder =
    CachedMmaTutorialsCompanion Function({
      Value<String> id,
      Value<String> title,
      Value<String> category,
      Value<String> difficulty,
      Value<String> stanceNotes,
      Value<String> demoFramesJson,
      Value<String> stepByStepJson,
      Value<String> commonMistakesJson,
      Value<String> recommendedDrill,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$CachedMmaTutorialsTableFilterComposer
    extends Composer<_$AppDatabase, $CachedMmaTutorialsTable> {
  $$CachedMmaTutorialsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stanceNotes => $composableBuilder(
    column: $table.stanceNotes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get demoFramesJson => $composableBuilder(
    column: $table.demoFramesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get stepByStepJson => $composableBuilder(
    column: $table.stepByStepJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get commonMistakesJson => $composableBuilder(
    column: $table.commonMistakesJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get recommendedDrill => $composableBuilder(
    column: $table.recommendedDrill,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$CachedMmaTutorialsTableOrderingComposer
    extends Composer<_$AppDatabase, $CachedMmaTutorialsTable> {
  $$CachedMmaTutorialsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get category => $composableBuilder(
    column: $table.category,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stanceNotes => $composableBuilder(
    column: $table.stanceNotes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get demoFramesJson => $composableBuilder(
    column: $table.demoFramesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get stepByStepJson => $composableBuilder(
    column: $table.stepByStepJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get commonMistakesJson => $composableBuilder(
    column: $table.commonMistakesJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get recommendedDrill => $composableBuilder(
    column: $table.recommendedDrill,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$CachedMmaTutorialsTableAnnotationComposer
    extends Composer<_$AppDatabase, $CachedMmaTutorialsTable> {
  $$CachedMmaTutorialsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get category =>
      $composableBuilder(column: $table.category, builder: (column) => column);

  GeneratedColumn<String> get difficulty => $composableBuilder(
    column: $table.difficulty,
    builder: (column) => column,
  );

  GeneratedColumn<String> get stanceNotes => $composableBuilder(
    column: $table.stanceNotes,
    builder: (column) => column,
  );

  GeneratedColumn<String> get demoFramesJson => $composableBuilder(
    column: $table.demoFramesJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get stepByStepJson => $composableBuilder(
    column: $table.stepByStepJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get commonMistakesJson => $composableBuilder(
    column: $table.commonMistakesJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get recommendedDrill => $composableBuilder(
    column: $table.recommendedDrill,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$CachedMmaTutorialsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $CachedMmaTutorialsTable,
          CachedMmaTutorial,
          $$CachedMmaTutorialsTableFilterComposer,
          $$CachedMmaTutorialsTableOrderingComposer,
          $$CachedMmaTutorialsTableAnnotationComposer,
          $$CachedMmaTutorialsTableCreateCompanionBuilder,
          $$CachedMmaTutorialsTableUpdateCompanionBuilder,
          (
            CachedMmaTutorial,
            BaseReferences<
              _$AppDatabase,
              $CachedMmaTutorialsTable,
              CachedMmaTutorial
            >,
          ),
          CachedMmaTutorial,
          PrefetchHooks Function()
        > {
  $$CachedMmaTutorialsTableTableManager(
    _$AppDatabase db,
    $CachedMmaTutorialsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$CachedMmaTutorialsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$CachedMmaTutorialsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$CachedMmaTutorialsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> category = const Value.absent(),
                Value<String> difficulty = const Value.absent(),
                Value<String> stanceNotes = const Value.absent(),
                Value<String> demoFramesJson = const Value.absent(),
                Value<String> stepByStepJson = const Value.absent(),
                Value<String> commonMistakesJson = const Value.absent(),
                Value<String> recommendedDrill = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedMmaTutorialsCompanion(
                id: id,
                title: title,
                category: category,
                difficulty: difficulty,
                stanceNotes: stanceNotes,
                demoFramesJson: demoFramesJson,
                stepByStepJson: stepByStepJson,
                commonMistakesJson: commonMistakesJson,
                recommendedDrill: recommendedDrill,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String title,
                required String category,
                Value<String> difficulty = const Value.absent(),
                Value<String> stanceNotes = const Value.absent(),
                Value<String> demoFramesJson = const Value.absent(),
                Value<String> stepByStepJson = const Value.absent(),
                Value<String> commonMistakesJson = const Value.absent(),
                Value<String> recommendedDrill = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => CachedMmaTutorialsCompanion.insert(
                id: id,
                title: title,
                category: category,
                difficulty: difficulty,
                stanceNotes: stanceNotes,
                demoFramesJson: demoFramesJson,
                stepByStepJson: stepByStepJson,
                commonMistakesJson: commonMistakesJson,
                recommendedDrill: recommendedDrill,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$CachedMmaTutorialsTable, CachedMmaTutorial>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $CachedMmaTutorialsTable,
                    CachedMmaTutorial
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$CachedMmaTutorialsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $CachedMmaTutorialsTable,
      CachedMmaTutorial,
      $$CachedMmaTutorialsTableFilterComposer,
      $$CachedMmaTutorialsTableOrderingComposer,
      $$CachedMmaTutorialsTableAnnotationComposer,
      $$CachedMmaTutorialsTableCreateCompanionBuilder,
      $$CachedMmaTutorialsTableUpdateCompanionBuilder,
      (
        CachedMmaTutorial,
        BaseReferences<
          _$AppDatabase,
          $CachedMmaTutorialsTable,
          CachedMmaTutorial
        >,
      ),
      CachedMmaTutorial,
      PrefetchHooks Function()
    >;
typedef $$LocalUserSkillProgressTableCreateCompanionBuilder =
    LocalUserSkillProgressCompanion Function({
      required String id,
      required String userId,
      required String skillNodeId,
      Value<String> status,
      Value<int> bestValue,
      Value<DateTime?> unlockedAt,
      Value<DateTime?> masteredAt,
      Value<String?> sourceWorkoutId,
      Value<DateTime> updatedAt,
      Value<String> syncStatus,
      Value<int> rowid,
    });
typedef $$LocalUserSkillProgressTableUpdateCompanionBuilder =
    LocalUserSkillProgressCompanion Function({
      Value<String> id,
      Value<String> userId,
      Value<String> skillNodeId,
      Value<String> status,
      Value<int> bestValue,
      Value<DateTime?> unlockedAt,
      Value<DateTime?> masteredAt,
      Value<String?> sourceWorkoutId,
      Value<DateTime> updatedAt,
      Value<String> syncStatus,
      Value<int> rowid,
    });

class $$LocalUserSkillProgressTableFilterComposer
    extends Composer<_$AppDatabase, $LocalUserSkillProgressTable> {
  $$LocalUserSkillProgressTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get skillNodeId => $composableBuilder(
    column: $table.skillNodeId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get bestValue => $composableBuilder(
    column: $table.bestValue,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get unlockedAt => $composableBuilder(
    column: $table.unlockedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get masteredAt => $composableBuilder(
    column: $table.masteredAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get sourceWorkoutId => $composableBuilder(
    column: $table.sourceWorkoutId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalUserSkillProgressTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalUserSkillProgressTable> {
  $$LocalUserSkillProgressTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get skillNodeId => $composableBuilder(
    column: $table.skillNodeId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get status => $composableBuilder(
    column: $table.status,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get bestValue => $composableBuilder(
    column: $table.bestValue,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get unlockedAt => $composableBuilder(
    column: $table.unlockedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get masteredAt => $composableBuilder(
    column: $table.masteredAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get sourceWorkoutId => $composableBuilder(
    column: $table.sourceWorkoutId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalUserSkillProgressTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalUserSkillProgressTable> {
  $$LocalUserSkillProgressTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get skillNodeId => $composableBuilder(
    column: $table.skillNodeId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get status =>
      $composableBuilder(column: $table.status, builder: (column) => column);

  GeneratedColumn<int> get bestValue =>
      $composableBuilder(column: $table.bestValue, builder: (column) => column);

  GeneratedColumn<DateTime> get unlockedAt => $composableBuilder(
    column: $table.unlockedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get masteredAt => $composableBuilder(
    column: $table.masteredAt,
    builder: (column) => column,
  );

  GeneratedColumn<String> get sourceWorkoutId => $composableBuilder(
    column: $table.sourceWorkoutId,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );
}

class $$LocalUserSkillProgressTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalUserSkillProgressTable,
          LocalUserSkillProgressData,
          $$LocalUserSkillProgressTableFilterComposer,
          $$LocalUserSkillProgressTableOrderingComposer,
          $$LocalUserSkillProgressTableAnnotationComposer,
          $$LocalUserSkillProgressTableCreateCompanionBuilder,
          $$LocalUserSkillProgressTableUpdateCompanionBuilder,
          (
            LocalUserSkillProgressData,
            BaseReferences<
              _$AppDatabase,
              $LocalUserSkillProgressTable,
              LocalUserSkillProgressData
            >,
          ),
          LocalUserSkillProgressData,
          PrefetchHooks Function()
        > {
  $$LocalUserSkillProgressTableTableManager(
    _$AppDatabase db,
    $LocalUserSkillProgressTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalUserSkillProgressTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$LocalUserSkillProgressTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$LocalUserSkillProgressTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String> skillNodeId = const Value.absent(),
                Value<String> status = const Value.absent(),
                Value<int> bestValue = const Value.absent(),
                Value<DateTime?> unlockedAt = const Value.absent(),
                Value<DateTime?> masteredAt = const Value.absent(),
                Value<String?> sourceWorkoutId = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalUserSkillProgressCompanion(
                id: id,
                userId: userId,
                skillNodeId: skillNodeId,
                status: status,
                bestValue: bestValue,
                unlockedAt: unlockedAt,
                masteredAt: masteredAt,
                sourceWorkoutId: sourceWorkoutId,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String userId,
                required String skillNodeId,
                Value<String> status = const Value.absent(),
                Value<int> bestValue = const Value.absent(),
                Value<DateTime?> unlockedAt = const Value.absent(),
                Value<DateTime?> masteredAt = const Value.absent(),
                Value<String?> sourceWorkoutId = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalUserSkillProgressCompanion.insert(
                id: id,
                userId: userId,
                skillNodeId: skillNodeId,
                status: status,
                bestValue: bestValue,
                unlockedAt: unlockedAt,
                masteredAt: masteredAt,
                sourceWorkoutId: sourceWorkoutId,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $LocalUserSkillProgressTable,
                    LocalUserSkillProgressData
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $LocalUserSkillProgressTable,
                    LocalUserSkillProgressData
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalUserSkillProgressTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalUserSkillProgressTable,
      LocalUserSkillProgressData,
      $$LocalUserSkillProgressTableFilterComposer,
      $$LocalUserSkillProgressTableOrderingComposer,
      $$LocalUserSkillProgressTableAnnotationComposer,
      $$LocalUserSkillProgressTableCreateCompanionBuilder,
      $$LocalUserSkillProgressTableUpdateCompanionBuilder,
      (
        LocalUserSkillProgressData,
        BaseReferences<
          _$AppDatabase,
          $LocalUserSkillProgressTable,
          LocalUserSkillProgressData
        >,
      ),
      LocalUserSkillProgressData,
      PrefetchHooks Function()
    >;
typedef $$LocalWorkoutsTableCreateCompanionBuilder =
    LocalWorkoutsCompanion Function({
      required String id,
      required String userId,
      Value<String?> programId,
      required String title,
      Value<String> discipline,
      Value<String?> notes,
      Value<String?> difficultyTier,
      Value<int?> readinessSleep,
      Value<int?> readinessSoreness,
      Value<bool> recoveryMode,
      Value<DateTime> startedAt,
      Value<DateTime?> completedAt,
      Value<int?> durationSeconds,
      Value<double> totalVolumeKg,
      Value<DateTime> updatedAt,
      Value<String> syncStatus,
      Value<int> rowid,
    });
typedef $$LocalWorkoutsTableUpdateCompanionBuilder =
    LocalWorkoutsCompanion Function({
      Value<String> id,
      Value<String> userId,
      Value<String?> programId,
      Value<String> title,
      Value<String> discipline,
      Value<String?> notes,
      Value<String?> difficultyTier,
      Value<int?> readinessSleep,
      Value<int?> readinessSoreness,
      Value<bool> recoveryMode,
      Value<DateTime> startedAt,
      Value<DateTime?> completedAt,
      Value<int?> durationSeconds,
      Value<double> totalVolumeKg,
      Value<DateTime> updatedAt,
      Value<String> syncStatus,
      Value<int> rowid,
    });

class $$LocalWorkoutsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalWorkoutsTable> {
  $$LocalWorkoutsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get programId => $composableBuilder(
    column: $table.programId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get discipline => $composableBuilder(
    column: $table.discipline,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get difficultyTier => $composableBuilder(
    column: $table.difficultyTier,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get readinessSleep => $composableBuilder(
    column: $table.readinessSleep,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get readinessSoreness => $composableBuilder(
    column: $table.readinessSoreness,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get recoveryMode => $composableBuilder(
    column: $table.recoveryMode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get totalVolumeKg => $composableBuilder(
    column: $table.totalVolumeKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalWorkoutsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalWorkoutsTable> {
  $$LocalWorkoutsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get programId => $composableBuilder(
    column: $table.programId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get discipline => $composableBuilder(
    column: $table.discipline,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get difficultyTier => $composableBuilder(
    column: $table.difficultyTier,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get readinessSleep => $composableBuilder(
    column: $table.readinessSleep,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get readinessSoreness => $composableBuilder(
    column: $table.readinessSoreness,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get recoveryMode => $composableBuilder(
    column: $table.recoveryMode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get startedAt => $composableBuilder(
    column: $table.startedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get totalVolumeKg => $composableBuilder(
    column: $table.totalVolumeKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalWorkoutsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalWorkoutsTable> {
  $$LocalWorkoutsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get programId =>
      $composableBuilder(column: $table.programId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get discipline => $composableBuilder(
    column: $table.discipline,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<String> get difficultyTier => $composableBuilder(
    column: $table.difficultyTier,
    builder: (column) => column,
  );

  GeneratedColumn<int> get readinessSleep => $composableBuilder(
    column: $table.readinessSleep,
    builder: (column) => column,
  );

  GeneratedColumn<int> get readinessSoreness => $composableBuilder(
    column: $table.readinessSoreness,
    builder: (column) => column,
  );

  GeneratedColumn<bool> get recoveryMode => $composableBuilder(
    column: $table.recoveryMode,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get startedAt =>
      $composableBuilder(column: $table.startedAt, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  GeneratedColumn<int> get durationSeconds => $composableBuilder(
    column: $table.durationSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<double> get totalVolumeKg => $composableBuilder(
    column: $table.totalVolumeKg,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );
}

class $$LocalWorkoutsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalWorkoutsTable,
          LocalWorkout,
          $$LocalWorkoutsTableFilterComposer,
          $$LocalWorkoutsTableOrderingComposer,
          $$LocalWorkoutsTableAnnotationComposer,
          $$LocalWorkoutsTableCreateCompanionBuilder,
          $$LocalWorkoutsTableUpdateCompanionBuilder,
          (
            LocalWorkout,
            BaseReferences<_$AppDatabase, $LocalWorkoutsTable, LocalWorkout>,
          ),
          LocalWorkout,
          PrefetchHooks Function()
        > {
  $$LocalWorkoutsTableTableManager(_$AppDatabase db, $LocalWorkoutsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalWorkoutsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalWorkoutsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalWorkoutsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String?> programId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> discipline = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> difficultyTier = const Value.absent(),
                Value<int?> readinessSleep = const Value.absent(),
                Value<int?> readinessSoreness = const Value.absent(),
                Value<bool> recoveryMode = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<int?> durationSeconds = const Value.absent(),
                Value<double> totalVolumeKg = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalWorkoutsCompanion(
                id: id,
                userId: userId,
                programId: programId,
                title: title,
                discipline: discipline,
                notes: notes,
                difficultyTier: difficultyTier,
                readinessSleep: readinessSleep,
                readinessSoreness: readinessSoreness,
                recoveryMode: recoveryMode,
                startedAt: startedAt,
                completedAt: completedAt,
                durationSeconds: durationSeconds,
                totalVolumeKg: totalVolumeKg,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String userId,
                Value<String?> programId = const Value.absent(),
                required String title,
                Value<String> discipline = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<String?> difficultyTier = const Value.absent(),
                Value<int?> readinessSleep = const Value.absent(),
                Value<int?> readinessSoreness = const Value.absent(),
                Value<bool> recoveryMode = const Value.absent(),
                Value<DateTime> startedAt = const Value.absent(),
                Value<DateTime?> completedAt = const Value.absent(),
                Value<int?> durationSeconds = const Value.absent(),
                Value<double> totalVolumeKg = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalWorkoutsCompanion.insert(
                id: id,
                userId: userId,
                programId: programId,
                title: title,
                discipline: discipline,
                notes: notes,
                difficultyTier: difficultyTier,
                readinessSleep: readinessSleep,
                readinessSoreness: readinessSoreness,
                recoveryMode: recoveryMode,
                startedAt: startedAt,
                completedAt: completedAt,
                durationSeconds: durationSeconds,
                totalVolumeKg: totalVolumeKg,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LocalWorkoutsTable, LocalWorkout>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $LocalWorkoutsTable,
                    LocalWorkout
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalWorkoutsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalWorkoutsTable,
      LocalWorkout,
      $$LocalWorkoutsTableFilterComposer,
      $$LocalWorkoutsTableOrderingComposer,
      $$LocalWorkoutsTableAnnotationComposer,
      $$LocalWorkoutsTableCreateCompanionBuilder,
      $$LocalWorkoutsTableUpdateCompanionBuilder,
      (
        LocalWorkout,
        BaseReferences<_$AppDatabase, $LocalWorkoutsTable, LocalWorkout>,
      ),
      LocalWorkout,
      PrefetchHooks Function()
    >;
typedef $$LocalWorkoutSetsTableCreateCompanionBuilder =
    LocalWorkoutSetsCompanion Function({
      required String id,
      required String workoutId,
      required String userId,
      required String exerciseId,
      required int setNumber,
      Value<String> setType,
      required int reps,
      Value<double> weightKg,
      Value<double?> rpe,
      Value<int?> restSeconds,
      Value<double> e1rmKg,
      Value<bool> isPr,
      Value<String?> prType,
      Value<DateTime> completedAt,
      Value<DateTime> updatedAt,
      Value<String> syncStatus,
      Value<int> rowid,
    });
typedef $$LocalWorkoutSetsTableUpdateCompanionBuilder =
    LocalWorkoutSetsCompanion Function({
      Value<String> id,
      Value<String> workoutId,
      Value<String> userId,
      Value<String> exerciseId,
      Value<int> setNumber,
      Value<String> setType,
      Value<int> reps,
      Value<double> weightKg,
      Value<double?> rpe,
      Value<int?> restSeconds,
      Value<double> e1rmKg,
      Value<bool> isPr,
      Value<String?> prType,
      Value<DateTime> completedAt,
      Value<DateTime> updatedAt,
      Value<String> syncStatus,
      Value<int> rowid,
    });

class $$LocalWorkoutSetsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalWorkoutSetsTable> {
  $$LocalWorkoutSetsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get workoutId => $composableBuilder(
    column: $table.workoutId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get setNumber => $composableBuilder(
    column: $table.setNumber,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get setType => $composableBuilder(
    column: $table.setType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get rpe => $composableBuilder(
    column: $table.rpe,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get restSeconds => $composableBuilder(
    column: $table.restSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get e1rmKg => $composableBuilder(
    column: $table.e1rmKg,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isPr => $composableBuilder(
    column: $table.isPr,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get prType => $composableBuilder(
    column: $table.prType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalWorkoutSetsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalWorkoutSetsTable> {
  $$LocalWorkoutSetsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get workoutId => $composableBuilder(
    column: $table.workoutId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get setNumber => $composableBuilder(
    column: $table.setNumber,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get setType => $composableBuilder(
    column: $table.setType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get reps => $composableBuilder(
    column: $table.reps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get weightKg => $composableBuilder(
    column: $table.weightKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get rpe => $composableBuilder(
    column: $table.rpe,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get restSeconds => $composableBuilder(
    column: $table.restSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get e1rmKg => $composableBuilder(
    column: $table.e1rmKg,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isPr => $composableBuilder(
    column: $table.isPr,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get prType => $composableBuilder(
    column: $table.prType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalWorkoutSetsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalWorkoutSetsTable> {
  $$LocalWorkoutSetsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get workoutId =>
      $composableBuilder(column: $table.workoutId, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get setNumber =>
      $composableBuilder(column: $table.setNumber, builder: (column) => column);

  GeneratedColumn<String> get setType =>
      $composableBuilder(column: $table.setType, builder: (column) => column);

  GeneratedColumn<int> get reps =>
      $composableBuilder(column: $table.reps, builder: (column) => column);

  GeneratedColumn<double> get weightKg =>
      $composableBuilder(column: $table.weightKg, builder: (column) => column);

  GeneratedColumn<double> get rpe =>
      $composableBuilder(column: $table.rpe, builder: (column) => column);

  GeneratedColumn<int> get restSeconds => $composableBuilder(
    column: $table.restSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<double> get e1rmKg =>
      $composableBuilder(column: $table.e1rmKg, builder: (column) => column);

  GeneratedColumn<bool> get isPr =>
      $composableBuilder(column: $table.isPr, builder: (column) => column);

  GeneratedColumn<String> get prType =>
      $composableBuilder(column: $table.prType, builder: (column) => column);

  GeneratedColumn<DateTime> get completedAt => $composableBuilder(
    column: $table.completedAt,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );
}

class $$LocalWorkoutSetsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalWorkoutSetsTable,
          LocalWorkoutSet,
          $$LocalWorkoutSetsTableFilterComposer,
          $$LocalWorkoutSetsTableOrderingComposer,
          $$LocalWorkoutSetsTableAnnotationComposer,
          $$LocalWorkoutSetsTableCreateCompanionBuilder,
          $$LocalWorkoutSetsTableUpdateCompanionBuilder,
          (
            LocalWorkoutSet,
            BaseReferences<
              _$AppDatabase,
              $LocalWorkoutSetsTable,
              LocalWorkoutSet
            >,
          ),
          LocalWorkoutSet,
          PrefetchHooks Function()
        > {
  $$LocalWorkoutSetsTableTableManager(
    _$AppDatabase db,
    $LocalWorkoutSetsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalWorkoutSetsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalWorkoutSetsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalWorkoutSetsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> workoutId = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String> exerciseId = const Value.absent(),
                Value<int> setNumber = const Value.absent(),
                Value<String> setType = const Value.absent(),
                Value<int> reps = const Value.absent(),
                Value<double> weightKg = const Value.absent(),
                Value<double?> rpe = const Value.absent(),
                Value<int?> restSeconds = const Value.absent(),
                Value<double> e1rmKg = const Value.absent(),
                Value<bool> isPr = const Value.absent(),
                Value<String?> prType = const Value.absent(),
                Value<DateTime> completedAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalWorkoutSetsCompanion(
                id: id,
                workoutId: workoutId,
                userId: userId,
                exerciseId: exerciseId,
                setNumber: setNumber,
                setType: setType,
                reps: reps,
                weightKg: weightKg,
                rpe: rpe,
                restSeconds: restSeconds,
                e1rmKg: e1rmKg,
                isPr: isPr,
                prType: prType,
                completedAt: completedAt,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String workoutId,
                required String userId,
                required String exerciseId,
                required int setNumber,
                Value<String> setType = const Value.absent(),
                required int reps,
                Value<double> weightKg = const Value.absent(),
                Value<double?> rpe = const Value.absent(),
                Value<int?> restSeconds = const Value.absent(),
                Value<double> e1rmKg = const Value.absent(),
                Value<bool> isPr = const Value.absent(),
                Value<String?> prType = const Value.absent(),
                Value<DateTime> completedAt = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalWorkoutSetsCompanion.insert(
                id: id,
                workoutId: workoutId,
                userId: userId,
                exerciseId: exerciseId,
                setNumber: setNumber,
                setType: setType,
                reps: reps,
                weightKg: weightKg,
                rpe: rpe,
                restSeconds: restSeconds,
                e1rmKg: e1rmKg,
                isPr: isPr,
                prType: prType,
                completedAt: completedAt,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LocalWorkoutSetsTable, LocalWorkoutSet>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $LocalWorkoutSetsTable,
                    LocalWorkoutSet
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalWorkoutSetsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalWorkoutSetsTable,
      LocalWorkoutSet,
      $$LocalWorkoutSetsTableFilterComposer,
      $$LocalWorkoutSetsTableOrderingComposer,
      $$LocalWorkoutSetsTableAnnotationComposer,
      $$LocalWorkoutSetsTableCreateCompanionBuilder,
      $$LocalWorkoutSetsTableUpdateCompanionBuilder,
      (
        LocalWorkoutSet,
        BaseReferences<_$AppDatabase, $LocalWorkoutSetsTable, LocalWorkoutSet>,
      ),
      LocalWorkoutSet,
      PrefetchHooks Function()
    >;
typedef $$LocalCustomWorkoutsTableCreateCompanionBuilder =
    LocalCustomWorkoutsCompanion Function({
      required String id,
      required String userId,
      required String title,
      Value<String> discipline,
      Value<String?> notes,
      Value<DateTime> updatedAt,
      Value<String> syncStatus,
      Value<int> rowid,
    });
typedef $$LocalCustomWorkoutsTableUpdateCompanionBuilder =
    LocalCustomWorkoutsCompanion Function({
      Value<String> id,
      Value<String> userId,
      Value<String> title,
      Value<String> discipline,
      Value<String?> notes,
      Value<DateTime> updatedAt,
      Value<String> syncStatus,
      Value<int> rowid,
    });

class $$LocalCustomWorkoutsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalCustomWorkoutsTable> {
  $$LocalCustomWorkoutsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get discipline => $composableBuilder(
    column: $table.discipline,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalCustomWorkoutsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalCustomWorkoutsTable> {
  $$LocalCustomWorkoutsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get title => $composableBuilder(
    column: $table.title,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get discipline => $composableBuilder(
    column: $table.discipline,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalCustomWorkoutsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalCustomWorkoutsTable> {
  $$LocalCustomWorkoutsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get title =>
      $composableBuilder(column: $table.title, builder: (column) => column);

  GeneratedColumn<String> get discipline => $composableBuilder(
    column: $table.discipline,
    builder: (column) => column,
  );

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );
}

class $$LocalCustomWorkoutsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalCustomWorkoutsTable,
          LocalCustomWorkout,
          $$LocalCustomWorkoutsTableFilterComposer,
          $$LocalCustomWorkoutsTableOrderingComposer,
          $$LocalCustomWorkoutsTableAnnotationComposer,
          $$LocalCustomWorkoutsTableCreateCompanionBuilder,
          $$LocalCustomWorkoutsTableUpdateCompanionBuilder,
          (
            LocalCustomWorkout,
            BaseReferences<
              _$AppDatabase,
              $LocalCustomWorkoutsTable,
              LocalCustomWorkout
            >,
          ),
          LocalCustomWorkout,
          PrefetchHooks Function()
        > {
  $$LocalCustomWorkoutsTableTableManager(
    _$AppDatabase db,
    $LocalCustomWorkoutsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalCustomWorkoutsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalCustomWorkoutsTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$LocalCustomWorkoutsTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String> title = const Value.absent(),
                Value<String> discipline = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalCustomWorkoutsCompanion(
                id: id,
                userId: userId,
                title: title,
                discipline: discipline,
                notes: notes,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String userId,
                required String title,
                Value<String> discipline = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalCustomWorkoutsCompanion.insert(
                id: id,
                userId: userId,
                title: title,
                discipline: discipline,
                notes: notes,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LocalCustomWorkoutsTable, LocalCustomWorkout>(
                    table,
                  ),
                  BaseReferences<
                    _$AppDatabase,
                    $LocalCustomWorkoutsTable,
                    LocalCustomWorkout
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalCustomWorkoutsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalCustomWorkoutsTable,
      LocalCustomWorkout,
      $$LocalCustomWorkoutsTableFilterComposer,
      $$LocalCustomWorkoutsTableOrderingComposer,
      $$LocalCustomWorkoutsTableAnnotationComposer,
      $$LocalCustomWorkoutsTableCreateCompanionBuilder,
      $$LocalCustomWorkoutsTableUpdateCompanionBuilder,
      (
        LocalCustomWorkout,
        BaseReferences<
          _$AppDatabase,
          $LocalCustomWorkoutsTable,
          LocalCustomWorkout
        >,
      ),
      LocalCustomWorkout,
      PrefetchHooks Function()
    >;
typedef $$LocalCustomWorkoutExercisesTableCreateCompanionBuilder =
    LocalCustomWorkoutExercisesCompanion Function({
      required String id,
      required String customWorkoutId,
      required String userId,
      required String exerciseId,
      Value<int> sortOrder,
      Value<int> targetSets,
      Value<int> targetReps,
      Value<int> roundSeconds,
      Value<int> restSeconds,
      Value<DateTime> updatedAt,
      Value<String> syncStatus,
      Value<int> rowid,
    });
typedef $$LocalCustomWorkoutExercisesTableUpdateCompanionBuilder =
    LocalCustomWorkoutExercisesCompanion Function({
      Value<String> id,
      Value<String> customWorkoutId,
      Value<String> userId,
      Value<String> exerciseId,
      Value<int> sortOrder,
      Value<int> targetSets,
      Value<int> targetReps,
      Value<int> roundSeconds,
      Value<int> restSeconds,
      Value<DateTime> updatedAt,
      Value<String> syncStatus,
      Value<int> rowid,
    });

class $$LocalCustomWorkoutExercisesTableFilterComposer
    extends Composer<_$AppDatabase, $LocalCustomWorkoutExercisesTable> {
  $$LocalCustomWorkoutExercisesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get customWorkoutId => $composableBuilder(
    column: $table.customWorkoutId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetSets => $composableBuilder(
    column: $table.targetSets,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get targetReps => $composableBuilder(
    column: $table.targetReps,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get roundSeconds => $composableBuilder(
    column: $table.roundSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<int> get restSeconds => $composableBuilder(
    column: $table.restSeconds,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalCustomWorkoutExercisesTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalCustomWorkoutExercisesTable> {
  $$LocalCustomWorkoutExercisesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get customWorkoutId => $composableBuilder(
    column: $table.customWorkoutId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get sortOrder => $composableBuilder(
    column: $table.sortOrder,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetSets => $composableBuilder(
    column: $table.targetSets,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get targetReps => $composableBuilder(
    column: $table.targetReps,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get roundSeconds => $composableBuilder(
    column: $table.roundSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<int> get restSeconds => $composableBuilder(
    column: $table.restSeconds,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalCustomWorkoutExercisesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalCustomWorkoutExercisesTable> {
  $$LocalCustomWorkoutExercisesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get customWorkoutId => $composableBuilder(
    column: $table.customWorkoutId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get exerciseId => $composableBuilder(
    column: $table.exerciseId,
    builder: (column) => column,
  );

  GeneratedColumn<int> get sortOrder =>
      $composableBuilder(column: $table.sortOrder, builder: (column) => column);

  GeneratedColumn<int> get targetSets => $composableBuilder(
    column: $table.targetSets,
    builder: (column) => column,
  );

  GeneratedColumn<int> get targetReps => $composableBuilder(
    column: $table.targetReps,
    builder: (column) => column,
  );

  GeneratedColumn<int> get roundSeconds => $composableBuilder(
    column: $table.roundSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<int> get restSeconds => $composableBuilder(
    column: $table.restSeconds,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );
}

class $$LocalCustomWorkoutExercisesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalCustomWorkoutExercisesTable,
          LocalCustomWorkoutExercise,
          $$LocalCustomWorkoutExercisesTableFilterComposer,
          $$LocalCustomWorkoutExercisesTableOrderingComposer,
          $$LocalCustomWorkoutExercisesTableAnnotationComposer,
          $$LocalCustomWorkoutExercisesTableCreateCompanionBuilder,
          $$LocalCustomWorkoutExercisesTableUpdateCompanionBuilder,
          (
            LocalCustomWorkoutExercise,
            BaseReferences<
              _$AppDatabase,
              $LocalCustomWorkoutExercisesTable,
              LocalCustomWorkoutExercise
            >,
          ),
          LocalCustomWorkoutExercise,
          PrefetchHooks Function()
        > {
  $$LocalCustomWorkoutExercisesTableTableManager(
    _$AppDatabase db,
    $LocalCustomWorkoutExercisesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalCustomWorkoutExercisesTableFilterComposer(
                $db: db,
                $table: table,
              ),
          createOrderingComposer: () =>
              $$LocalCustomWorkoutExercisesTableOrderingComposer(
                $db: db,
                $table: table,
              ),
          createComputedFieldComposer: () =>
              $$LocalCustomWorkoutExercisesTableAnnotationComposer(
                $db: db,
                $table: table,
              ),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> customWorkoutId = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String> exerciseId = const Value.absent(),
                Value<int> sortOrder = const Value.absent(),
                Value<int> targetSets = const Value.absent(),
                Value<int> targetReps = const Value.absent(),
                Value<int> roundSeconds = const Value.absent(),
                Value<int> restSeconds = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalCustomWorkoutExercisesCompanion(
                id: id,
                customWorkoutId: customWorkoutId,
                userId: userId,
                exerciseId: exerciseId,
                sortOrder: sortOrder,
                targetSets: targetSets,
                targetReps: targetReps,
                roundSeconds: roundSeconds,
                restSeconds: restSeconds,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String customWorkoutId,
                required String userId,
                required String exerciseId,
                Value<int> sortOrder = const Value.absent(),
                Value<int> targetSets = const Value.absent(),
                Value<int> targetReps = const Value.absent(),
                Value<int> roundSeconds = const Value.absent(),
                Value<int> restSeconds = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalCustomWorkoutExercisesCompanion.insert(
                id: id,
                customWorkoutId: customWorkoutId,
                userId: userId,
                exerciseId: exerciseId,
                sortOrder: sortOrder,
                targetSets: targetSets,
                targetReps: targetReps,
                roundSeconds: roundSeconds,
                restSeconds: restSeconds,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<
                    $LocalCustomWorkoutExercisesTable,
                    LocalCustomWorkoutExercise
                  >(table),
                  BaseReferences<
                    _$AppDatabase,
                    $LocalCustomWorkoutExercisesTable,
                    LocalCustomWorkoutExercise
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalCustomWorkoutExercisesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalCustomWorkoutExercisesTable,
      LocalCustomWorkoutExercise,
      $$LocalCustomWorkoutExercisesTableFilterComposer,
      $$LocalCustomWorkoutExercisesTableOrderingComposer,
      $$LocalCustomWorkoutExercisesTableAnnotationComposer,
      $$LocalCustomWorkoutExercisesTableCreateCompanionBuilder,
      $$LocalCustomWorkoutExercisesTableUpdateCompanionBuilder,
      (
        LocalCustomWorkoutExercise,
        BaseReferences<
          _$AppDatabase,
          $LocalCustomWorkoutExercisesTable,
          LocalCustomWorkoutExercise
        >,
      ),
      LocalCustomWorkoutExercise,
      PrefetchHooks Function()
    >;
typedef $$LocalSavedMealsTableCreateCompanionBuilder =
    LocalSavedMealsCompanion Function({
      required String id,
      required String userId,
      required String name,
      Value<String?> description,
      Value<String?> barcode,
      Value<String> source,
      Value<String?> externalFoodId,
      Value<double?> servingSizeG,
      Value<String?> servingLabel,
      Value<double> calories,
      Value<double> proteinG,
      Value<double> carbsG,
      Value<double> fatG,
      Value<double> fiberG,
      Value<String> ingredientsJson,
      Value<String?> imageUrl,
      Value<bool> isFavorite,
      Value<DateTime> updatedAt,
      Value<String> syncStatus,
      Value<int> rowid,
    });
typedef $$LocalSavedMealsTableUpdateCompanionBuilder =
    LocalSavedMealsCompanion Function({
      Value<String> id,
      Value<String> userId,
      Value<String> name,
      Value<String?> description,
      Value<String?> barcode,
      Value<String> source,
      Value<String?> externalFoodId,
      Value<double?> servingSizeG,
      Value<String?> servingLabel,
      Value<double> calories,
      Value<double> proteinG,
      Value<double> carbsG,
      Value<double> fatG,
      Value<double> fiberG,
      Value<String> ingredientsJson,
      Value<String?> imageUrl,
      Value<bool> isFavorite,
      Value<DateTime> updatedAt,
      Value<String> syncStatus,
      Value<int> rowid,
    });

class $$LocalSavedMealsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalSavedMealsTable> {
  $$LocalSavedMealsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get barcode => $composableBuilder(
    column: $table.barcode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get externalFoodId => $composableBuilder(
    column: $table.externalFoodId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get servingSizeG => $composableBuilder(
    column: $table.servingSizeG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get servingLabel => $composableBuilder(
    column: $table.servingLabel,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get calories => $composableBuilder(
    column: $table.calories,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get proteinG => $composableBuilder(
    column: $table.proteinG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get carbsG => $composableBuilder(
    column: $table.carbsG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fatG => $composableBuilder(
    column: $table.fatG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fiberG => $composableBuilder(
    column: $table.fiberG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get ingredientsJson => $composableBuilder(
    column: $table.ingredientsJson,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get imageUrl => $composableBuilder(
    column: $table.imageUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalSavedMealsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalSavedMealsTable> {
  $$LocalSavedMealsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get barcode => $composableBuilder(
    column: $table.barcode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get externalFoodId => $composableBuilder(
    column: $table.externalFoodId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get servingSizeG => $composableBuilder(
    column: $table.servingSizeG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get servingLabel => $composableBuilder(
    column: $table.servingLabel,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get calories => $composableBuilder(
    column: $table.calories,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get proteinG => $composableBuilder(
    column: $table.proteinG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get carbsG => $composableBuilder(
    column: $table.carbsG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fatG => $composableBuilder(
    column: $table.fatG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fiberG => $composableBuilder(
    column: $table.fiberG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get ingredientsJson => $composableBuilder(
    column: $table.ingredientsJson,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get imageUrl => $composableBuilder(
    column: $table.imageUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalSavedMealsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalSavedMealsTable> {
  $$LocalSavedMealsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get description => $composableBuilder(
    column: $table.description,
    builder: (column) => column,
  );

  GeneratedColumn<String> get barcode =>
      $composableBuilder(column: $table.barcode, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get externalFoodId => $composableBuilder(
    column: $table.externalFoodId,
    builder: (column) => column,
  );

  GeneratedColumn<double> get servingSizeG => $composableBuilder(
    column: $table.servingSizeG,
    builder: (column) => column,
  );

  GeneratedColumn<String> get servingLabel => $composableBuilder(
    column: $table.servingLabel,
    builder: (column) => column,
  );

  GeneratedColumn<double> get calories =>
      $composableBuilder(column: $table.calories, builder: (column) => column);

  GeneratedColumn<double> get proteinG =>
      $composableBuilder(column: $table.proteinG, builder: (column) => column);

  GeneratedColumn<double> get carbsG =>
      $composableBuilder(column: $table.carbsG, builder: (column) => column);

  GeneratedColumn<double> get fatG =>
      $composableBuilder(column: $table.fatG, builder: (column) => column);

  GeneratedColumn<double> get fiberG =>
      $composableBuilder(column: $table.fiberG, builder: (column) => column);

  GeneratedColumn<String> get ingredientsJson => $composableBuilder(
    column: $table.ingredientsJson,
    builder: (column) => column,
  );

  GeneratedColumn<String> get imageUrl =>
      $composableBuilder(column: $table.imageUrl, builder: (column) => column);

  GeneratedColumn<bool> get isFavorite => $composableBuilder(
    column: $table.isFavorite,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );
}

class $$LocalSavedMealsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalSavedMealsTable,
          LocalSavedMeal,
          $$LocalSavedMealsTableFilterComposer,
          $$LocalSavedMealsTableOrderingComposer,
          $$LocalSavedMealsTableAnnotationComposer,
          $$LocalSavedMealsTableCreateCompanionBuilder,
          $$LocalSavedMealsTableUpdateCompanionBuilder,
          (
            LocalSavedMeal,
            BaseReferences<
              _$AppDatabase,
              $LocalSavedMealsTable,
              LocalSavedMeal
            >,
          ),
          LocalSavedMeal,
          PrefetchHooks Function()
        > {
  $$LocalSavedMealsTableTableManager(
    _$AppDatabase db,
    $LocalSavedMealsTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalSavedMealsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalSavedMealsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalSavedMealsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String?> description = const Value.absent(),
                Value<String?> barcode = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String?> externalFoodId = const Value.absent(),
                Value<double?> servingSizeG = const Value.absent(),
                Value<String?> servingLabel = const Value.absent(),
                Value<double> calories = const Value.absent(),
                Value<double> proteinG = const Value.absent(),
                Value<double> carbsG = const Value.absent(),
                Value<double> fatG = const Value.absent(),
                Value<double> fiberG = const Value.absent(),
                Value<String> ingredientsJson = const Value.absent(),
                Value<String?> imageUrl = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalSavedMealsCompanion(
                id: id,
                userId: userId,
                name: name,
                description: description,
                barcode: barcode,
                source: source,
                externalFoodId: externalFoodId,
                servingSizeG: servingSizeG,
                servingLabel: servingLabel,
                calories: calories,
                proteinG: proteinG,
                carbsG: carbsG,
                fatG: fatG,
                fiberG: fiberG,
                ingredientsJson: ingredientsJson,
                imageUrl: imageUrl,
                isFavorite: isFavorite,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String userId,
                required String name,
                Value<String?> description = const Value.absent(),
                Value<String?> barcode = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String?> externalFoodId = const Value.absent(),
                Value<double?> servingSizeG = const Value.absent(),
                Value<String?> servingLabel = const Value.absent(),
                Value<double> calories = const Value.absent(),
                Value<double> proteinG = const Value.absent(),
                Value<double> carbsG = const Value.absent(),
                Value<double> fatG = const Value.absent(),
                Value<double> fiberG = const Value.absent(),
                Value<String> ingredientsJson = const Value.absent(),
                Value<String?> imageUrl = const Value.absent(),
                Value<bool> isFavorite = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalSavedMealsCompanion.insert(
                id: id,
                userId: userId,
                name: name,
                description: description,
                barcode: barcode,
                source: source,
                externalFoodId: externalFoodId,
                servingSizeG: servingSizeG,
                servingLabel: servingLabel,
                calories: calories,
                proteinG: proteinG,
                carbsG: carbsG,
                fatG: fatG,
                fiberG: fiberG,
                ingredientsJson: ingredientsJson,
                imageUrl: imageUrl,
                isFavorite: isFavorite,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LocalSavedMealsTable, LocalSavedMeal>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $LocalSavedMealsTable,
                    LocalSavedMeal
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalSavedMealsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalSavedMealsTable,
      LocalSavedMeal,
      $$LocalSavedMealsTableFilterComposer,
      $$LocalSavedMealsTableOrderingComposer,
      $$LocalSavedMealsTableAnnotationComposer,
      $$LocalSavedMealsTableCreateCompanionBuilder,
      $$LocalSavedMealsTableUpdateCompanionBuilder,
      (
        LocalSavedMeal,
        BaseReferences<_$AppDatabase, $LocalSavedMealsTable, LocalSavedMeal>,
      ),
      LocalSavedMeal,
      PrefetchHooks Function()
    >;
typedef $$LocalMealLogsTableCreateCompanionBuilder =
    LocalMealLogsCompanion Function({
      required String id,
      required String userId,
      Value<String?> savedMealId,
      Value<String> mealType,
      required String name,
      Value<String> source,
      Value<String?> externalFoodId,
      Value<String?> barcode,
      Value<double> servings,
      Value<double> calories,
      Value<double> proteinG,
      Value<double> carbsG,
      Value<double> fatG,
      Value<double> fiberG,
      Value<String?> photoUrl,
      Value<double?> aiConfidence,
      Value<DateTime> loggedAt,
      Value<String?> notes,
      Value<DateTime> updatedAt,
      Value<String> syncStatus,
      Value<int> rowid,
    });
typedef $$LocalMealLogsTableUpdateCompanionBuilder =
    LocalMealLogsCompanion Function({
      Value<String> id,
      Value<String> userId,
      Value<String?> savedMealId,
      Value<String> mealType,
      Value<String> name,
      Value<String> source,
      Value<String?> externalFoodId,
      Value<String?> barcode,
      Value<double> servings,
      Value<double> calories,
      Value<double> proteinG,
      Value<double> carbsG,
      Value<double> fatG,
      Value<double> fiberG,
      Value<String?> photoUrl,
      Value<double?> aiConfidence,
      Value<DateTime> loggedAt,
      Value<String?> notes,
      Value<DateTime> updatedAt,
      Value<String> syncStatus,
      Value<int> rowid,
    });

class $$LocalMealLogsTableFilterComposer
    extends Composer<_$AppDatabase, $LocalMealLogsTable> {
  $$LocalMealLogsTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get savedMealId => $composableBuilder(
    column: $table.savedMealId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get mealType => $composableBuilder(
    column: $table.mealType,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get externalFoodId => $composableBuilder(
    column: $table.externalFoodId,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get barcode => $composableBuilder(
    column: $table.barcode,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get servings => $composableBuilder(
    column: $table.servings,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get calories => $composableBuilder(
    column: $table.calories,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get proteinG => $composableBuilder(
    column: $table.proteinG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get carbsG => $composableBuilder(
    column: $table.carbsG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fatG => $composableBuilder(
    column: $table.fatG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get fiberG => $composableBuilder(
    column: $table.fiberG,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get photoUrl => $composableBuilder(
    column: $table.photoUrl,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<double> get aiConfidence => $composableBuilder(
    column: $table.aiConfidence,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get loggedAt => $composableBuilder(
    column: $table.loggedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalMealLogsTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalMealLogsTable> {
  $$LocalMealLogsTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get id => $composableBuilder(
    column: $table.id,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get userId => $composableBuilder(
    column: $table.userId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get savedMealId => $composableBuilder(
    column: $table.savedMealId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get mealType => $composableBuilder(
    column: $table.mealType,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get name => $composableBuilder(
    column: $table.name,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get source => $composableBuilder(
    column: $table.source,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get externalFoodId => $composableBuilder(
    column: $table.externalFoodId,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get barcode => $composableBuilder(
    column: $table.barcode,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get servings => $composableBuilder(
    column: $table.servings,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get calories => $composableBuilder(
    column: $table.calories,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get proteinG => $composableBuilder(
    column: $table.proteinG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get carbsG => $composableBuilder(
    column: $table.carbsG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fatG => $composableBuilder(
    column: $table.fatG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get fiberG => $composableBuilder(
    column: $table.fiberG,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get photoUrl => $composableBuilder(
    column: $table.photoUrl,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<double> get aiConfidence => $composableBuilder(
    column: $table.aiConfidence,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get loggedAt => $composableBuilder(
    column: $table.loggedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get notes => $composableBuilder(
    column: $table.notes,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalMealLogsTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalMealLogsTable> {
  $$LocalMealLogsTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get id =>
      $composableBuilder(column: $table.id, builder: (column) => column);

  GeneratedColumn<String> get userId =>
      $composableBuilder(column: $table.userId, builder: (column) => column);

  GeneratedColumn<String> get savedMealId => $composableBuilder(
    column: $table.savedMealId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get mealType =>
      $composableBuilder(column: $table.mealType, builder: (column) => column);

  GeneratedColumn<String> get name =>
      $composableBuilder(column: $table.name, builder: (column) => column);

  GeneratedColumn<String> get source =>
      $composableBuilder(column: $table.source, builder: (column) => column);

  GeneratedColumn<String> get externalFoodId => $composableBuilder(
    column: $table.externalFoodId,
    builder: (column) => column,
  );

  GeneratedColumn<String> get barcode =>
      $composableBuilder(column: $table.barcode, builder: (column) => column);

  GeneratedColumn<double> get servings =>
      $composableBuilder(column: $table.servings, builder: (column) => column);

  GeneratedColumn<double> get calories =>
      $composableBuilder(column: $table.calories, builder: (column) => column);

  GeneratedColumn<double> get proteinG =>
      $composableBuilder(column: $table.proteinG, builder: (column) => column);

  GeneratedColumn<double> get carbsG =>
      $composableBuilder(column: $table.carbsG, builder: (column) => column);

  GeneratedColumn<double> get fatG =>
      $composableBuilder(column: $table.fatG, builder: (column) => column);

  GeneratedColumn<double> get fiberG =>
      $composableBuilder(column: $table.fiberG, builder: (column) => column);

  GeneratedColumn<String> get photoUrl =>
      $composableBuilder(column: $table.photoUrl, builder: (column) => column);

  GeneratedColumn<double> get aiConfidence => $composableBuilder(
    column: $table.aiConfidence,
    builder: (column) => column,
  );

  GeneratedColumn<DateTime> get loggedAt =>
      $composableBuilder(column: $table.loggedAt, builder: (column) => column);

  GeneratedColumn<String> get notes =>
      $composableBuilder(column: $table.notes, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);

  GeneratedColumn<String> get syncStatus => $composableBuilder(
    column: $table.syncStatus,
    builder: (column) => column,
  );
}

class $$LocalMealLogsTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalMealLogsTable,
          LocalMealLog,
          $$LocalMealLogsTableFilterComposer,
          $$LocalMealLogsTableOrderingComposer,
          $$LocalMealLogsTableAnnotationComposer,
          $$LocalMealLogsTableCreateCompanionBuilder,
          $$LocalMealLogsTableUpdateCompanionBuilder,
          (
            LocalMealLog,
            BaseReferences<_$AppDatabase, $LocalMealLogsTable, LocalMealLog>,
          ),
          LocalMealLog,
          PrefetchHooks Function()
        > {
  $$LocalMealLogsTableTableManager(_$AppDatabase db, $LocalMealLogsTable table)
    : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalMealLogsTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalMealLogsTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalMealLogsTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> id = const Value.absent(),
                Value<String> userId = const Value.absent(),
                Value<String?> savedMealId = const Value.absent(),
                Value<String> mealType = const Value.absent(),
                Value<String> name = const Value.absent(),
                Value<String> source = const Value.absent(),
                Value<String?> externalFoodId = const Value.absent(),
                Value<String?> barcode = const Value.absent(),
                Value<double> servings = const Value.absent(),
                Value<double> calories = const Value.absent(),
                Value<double> proteinG = const Value.absent(),
                Value<double> carbsG = const Value.absent(),
                Value<double> fatG = const Value.absent(),
                Value<double> fiberG = const Value.absent(),
                Value<String?> photoUrl = const Value.absent(),
                Value<double?> aiConfidence = const Value.absent(),
                Value<DateTime> loggedAt = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalMealLogsCompanion(
                id: id,
                userId: userId,
                savedMealId: savedMealId,
                mealType: mealType,
                name: name,
                source: source,
                externalFoodId: externalFoodId,
                barcode: barcode,
                servings: servings,
                calories: calories,
                proteinG: proteinG,
                carbsG: carbsG,
                fatG: fatG,
                fiberG: fiberG,
                photoUrl: photoUrl,
                aiConfidence: aiConfidence,
                loggedAt: loggedAt,
                notes: notes,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String id,
                required String userId,
                Value<String?> savedMealId = const Value.absent(),
                Value<String> mealType = const Value.absent(),
                required String name,
                Value<String> source = const Value.absent(),
                Value<String?> externalFoodId = const Value.absent(),
                Value<String?> barcode = const Value.absent(),
                Value<double> servings = const Value.absent(),
                Value<double> calories = const Value.absent(),
                Value<double> proteinG = const Value.absent(),
                Value<double> carbsG = const Value.absent(),
                Value<double> fatG = const Value.absent(),
                Value<double> fiberG = const Value.absent(),
                Value<String?> photoUrl = const Value.absent(),
                Value<double?> aiConfidence = const Value.absent(),
                Value<DateTime> loggedAt = const Value.absent(),
                Value<String?> notes = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<String> syncStatus = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalMealLogsCompanion.insert(
                id: id,
                userId: userId,
                savedMealId: savedMealId,
                mealType: mealType,
                name: name,
                source: source,
                externalFoodId: externalFoodId,
                barcode: barcode,
                servings: servings,
                calories: calories,
                proteinG: proteinG,
                carbsG: carbsG,
                fatG: fatG,
                fiberG: fiberG,
                photoUrl: photoUrl,
                aiConfidence: aiConfidence,
                loggedAt: loggedAt,
                notes: notes,
                updatedAt: updatedAt,
                syncStatus: syncStatus,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LocalMealLogsTable, LocalMealLog>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $LocalMealLogsTable,
                    LocalMealLog
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalMealLogsTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalMealLogsTable,
      LocalMealLog,
      $$LocalMealLogsTableFilterComposer,
      $$LocalMealLogsTableOrderingComposer,
      $$LocalMealLogsTableAnnotationComposer,
      $$LocalMealLogsTableCreateCompanionBuilder,
      $$LocalMealLogsTableUpdateCompanionBuilder,
      (
        LocalMealLog,
        BaseReferences<_$AppDatabase, $LocalMealLogsTable, LocalMealLog>,
      ),
      LocalMealLog,
      PrefetchHooks Function()
    >;
typedef $$LocalPreferencesTableCreateCompanionBuilder =
    LocalPreferencesCompanion Function({
      required String key,
      required String value,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });
typedef $$LocalPreferencesTableUpdateCompanionBuilder =
    LocalPreferencesCompanion Function({
      Value<String> key,
      Value<String> value,
      Value<DateTime> updatedAt,
      Value<int> rowid,
    });

class $$LocalPreferencesTableFilterComposer
    extends Composer<_$AppDatabase, $LocalPreferencesTable> {
  $$LocalPreferencesTableFilterComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnFilters<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnFilters(column),
  );

  ColumnFilters<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnFilters(column),
  );
}

class $$LocalPreferencesTableOrderingComposer
    extends Composer<_$AppDatabase, $LocalPreferencesTable> {
  $$LocalPreferencesTableOrderingComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  ColumnOrderings<String> get key => $composableBuilder(
    column: $table.key,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<String> get value => $composableBuilder(
    column: $table.value,
    builder: (column) => ColumnOrderings(column),
  );

  ColumnOrderings<DateTime> get updatedAt => $composableBuilder(
    column: $table.updatedAt,
    builder: (column) => ColumnOrderings(column),
  );
}

class $$LocalPreferencesTableAnnotationComposer
    extends Composer<_$AppDatabase, $LocalPreferencesTable> {
  $$LocalPreferencesTableAnnotationComposer({
    required super.$db,
    required super.$table,
    super.joinBuilder,
    super.$addJoinBuilderToRootComposer,
    super.$removeJoinBuilderFromRootComposer,
  });
  GeneratedColumn<String> get key =>
      $composableBuilder(column: $table.key, builder: (column) => column);

  GeneratedColumn<String> get value =>
      $composableBuilder(column: $table.value, builder: (column) => column);

  GeneratedColumn<DateTime> get updatedAt =>
      $composableBuilder(column: $table.updatedAt, builder: (column) => column);
}

class $$LocalPreferencesTableTableManager
    extends
        RootTableManager<
          _$AppDatabase,
          $LocalPreferencesTable,
          LocalPreference,
          $$LocalPreferencesTableFilterComposer,
          $$LocalPreferencesTableOrderingComposer,
          $$LocalPreferencesTableAnnotationComposer,
          $$LocalPreferencesTableCreateCompanionBuilder,
          $$LocalPreferencesTableUpdateCompanionBuilder,
          (
            LocalPreference,
            BaseReferences<
              _$AppDatabase,
              $LocalPreferencesTable,
              LocalPreference
            >,
          ),
          LocalPreference,
          PrefetchHooks Function()
        > {
  $$LocalPreferencesTableTableManager(
    _$AppDatabase db,
    $LocalPreferencesTable table,
  ) : super(
        TableManagerState(
          db: db,
          table: table,
          createFilteringComposer: () =>
              $$LocalPreferencesTableFilterComposer($db: db, $table: table),
          createOrderingComposer: () =>
              $$LocalPreferencesTableOrderingComposer($db: db, $table: table),
          createComputedFieldComposer: () =>
              $$LocalPreferencesTableAnnotationComposer($db: db, $table: table),
          updateCompanionCallback:
              ({
                Value<String> key = const Value.absent(),
                Value<String> value = const Value.absent(),
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalPreferencesCompanion(
                key: key,
                value: value,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          createCompanionCallback:
              ({
                required String key,
                required String value,
                Value<DateTime> updatedAt = const Value.absent(),
                Value<int> rowid = const Value.absent(),
              }) => LocalPreferencesCompanion.insert(
                key: key,
                value: value,
                updatedAt: updatedAt,
                rowid: rowid,
              ),
          withReferenceMapper: (p0) => p0
              .map(
                (e) => (
                  e.readTable<$LocalPreferencesTable, LocalPreference>(table),
                  BaseReferences<
                    _$AppDatabase,
                    $LocalPreferencesTable,
                    LocalPreference
                  >(db, table, e),
                ),
              )
              .toList(),
          prefetchHooksCallback: null,
        ),
      );
}

typedef $$LocalPreferencesTableProcessedTableManager =
    ProcessedTableManager<
      _$AppDatabase,
      $LocalPreferencesTable,
      LocalPreference,
      $$LocalPreferencesTableFilterComposer,
      $$LocalPreferencesTableOrderingComposer,
      $$LocalPreferencesTableAnnotationComposer,
      $$LocalPreferencesTableCreateCompanionBuilder,
      $$LocalPreferencesTableUpdateCompanionBuilder,
      (
        LocalPreference,
        BaseReferences<_$AppDatabase, $LocalPreferencesTable, LocalPreference>,
      ),
      LocalPreference,
      PrefetchHooks Function()
    >;

class $AppDatabaseManager {
  final _$AppDatabase _db;
  $AppDatabaseManager(this._db);
  $$CachedProfilesTableTableManager get cachedProfiles =>
      $$CachedProfilesTableTableManager(_db, _db.cachedProfiles);
  $$CachedExercisesTableTableManager get cachedExercises =>
      $$CachedExercisesTableTableManager(_db, _db.cachedExercises);
  $$CachedAthleteProgramsTableTableManager get cachedAthletePrograms =>
      $$CachedAthleteProgramsTableTableManager(_db, _db.cachedAthletePrograms);
  $$CachedSkillNodesTableTableManager get cachedSkillNodes =>
      $$CachedSkillNodesTableTableManager(_db, _db.cachedSkillNodes);
  $$CachedMmaTutorialsTableTableManager get cachedMmaTutorials =>
      $$CachedMmaTutorialsTableTableManager(_db, _db.cachedMmaTutorials);
  $$LocalUserSkillProgressTableTableManager get localUserSkillProgress =>
      $$LocalUserSkillProgressTableTableManager(
        _db,
        _db.localUserSkillProgress,
      );
  $$LocalWorkoutsTableTableManager get localWorkouts =>
      $$LocalWorkoutsTableTableManager(_db, _db.localWorkouts);
  $$LocalWorkoutSetsTableTableManager get localWorkoutSets =>
      $$LocalWorkoutSetsTableTableManager(_db, _db.localWorkoutSets);
  $$LocalCustomWorkoutsTableTableManager get localCustomWorkouts =>
      $$LocalCustomWorkoutsTableTableManager(_db, _db.localCustomWorkouts);
  $$LocalCustomWorkoutExercisesTableTableManager
  get localCustomWorkoutExercises =>
      $$LocalCustomWorkoutExercisesTableTableManager(
        _db,
        _db.localCustomWorkoutExercises,
      );
  $$LocalSavedMealsTableTableManager get localSavedMeals =>
      $$LocalSavedMealsTableTableManager(_db, _db.localSavedMeals);
  $$LocalMealLogsTableTableManager get localMealLogs =>
      $$LocalMealLogsTableTableManager(_db, _db.localMealLogs);
  $$LocalPreferencesTableTableManager get localPreferences =>
      $$LocalPreferencesTableTableManager(_db, _db.localPreferences);
}
