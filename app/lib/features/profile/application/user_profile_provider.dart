import 'dart:async';
import 'dart:convert';

import 'package:drift/drift.dart' as drift;
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../../../core/utils/unit_converter.dart';
import '../../auth/auth_repository.dart';
import '../../workouts/domain/workout_models.dart';

const String _profileNameKey = 'profile_display_name';
const String _profileGoalKey = 'profile_primary_discipline';
const String _profileHeightKey = 'profile_height_cm';
const String _profileWeightKey = 'profile_weight_kg';
const String _profileUnitKey = 'profile_unit_system';
const String _profileEquipKey = 'profile_default_equipment';
const String _profileInjuriesKey = 'profile_default_injuries';
const String _profileRestKey = 'profile_default_rest_seconds';
const String _profileAudioKey = 'profile_audio_cues_enabled';
const String _profileHapticsKey = 'profile_haptic_cues_enabled';
const String _profileOnboardingKey = 'profile_onboarding_completed';
const String _profileLastSyncKey = 'profile_last_synced_iso';

/// Override to `true` in unit/widget tests that jump straight to [HomeShell].
final skipOnboardingGateProvider = Provider<bool>((ref) => false);

@immutable
class UserProfileState {
  const UserProfileState({
    this.displayName = 'Athlete',
    this.primaryDiscipline = TrainingDiscipline.athletic,
    this.heightCm = 178,
    this.weightKg = 76,
    this.weightUnit = WeightUnit.kg,
    this.defaultEquipment = const {
      'Bodyweight',
      'Barbell',
      'Dumbbells',
      'Kettlebell',
      'Pull-Up Bar',
      'Bench',
      'Cable / Band',
      'Plyo Box',
    },
    this.defaultInjuryFlags = const {},
    this.defaultRestSeconds = 90,
    this.audioCuesEnabled = true,
    this.hapticCuesEnabled = true,
    this.onboardingCompleted = false,
    this.isHydrated = false,
    this.lastSyncedAt,
  });

  final String displayName;
  final TrainingDiscipline primaryDiscipline;
  final double heightCm;
  final double weightKg;
  final WeightUnit weightUnit;
  final Set<String> defaultEquipment;
  final Set<InjuryFlag> defaultInjuryFlags;
  final int defaultRestSeconds;
  final bool audioCuesEnabled;
  final bool hapticCuesEnabled;
  final bool onboardingCompleted;
  final bool isHydrated;
  final DateTime? lastSyncedAt;

  String get initials {
    final trimmed = displayName.trim();
    if (trimmed.isEmpty) return 'AT';
    final parts = trimmed.split(RegExp(r'\s+'));
    if (parts.length == 1) {
      return parts.first
          .substring(0, parts.first.length >= 2 ? 2 : 1)
          .toUpperCase();
    }
    return '${parts.first[0]}${parts.last[0]}'.toUpperCase();
  }

  UserProfileState copyWith({
    String? displayName,
    TrainingDiscipline? primaryDiscipline,
    double? heightCm,
    double? weightKg,
    WeightUnit? weightUnit,
    Set<String>? defaultEquipment,
    Set<InjuryFlag>? defaultInjuryFlags,
    int? defaultRestSeconds,
    bool? audioCuesEnabled,
    bool? hapticCuesEnabled,
    bool? onboardingCompleted,
    bool? isHydrated,
    DateTime? lastSyncedAt,
  }) {
    return UserProfileState(
      displayName: displayName ?? this.displayName,
      primaryDiscipline: primaryDiscipline ?? this.primaryDiscipline,
      heightCm: heightCm ?? this.heightCm,
      weightKg: weightKg ?? this.weightKg,
      weightUnit: weightUnit ?? this.weightUnit,
      defaultEquipment: defaultEquipment ?? this.defaultEquipment,
      defaultInjuryFlags: defaultInjuryFlags ?? this.defaultInjuryFlags,
      defaultRestSeconds: defaultRestSeconds ?? this.defaultRestSeconds,
      audioCuesEnabled: audioCuesEnabled ?? this.audioCuesEnabled,
      hapticCuesEnabled: hapticCuesEnabled ?? this.hapticCuesEnabled,
      onboardingCompleted: onboardingCompleted ?? this.onboardingCompleted,
      isHydrated: isHydrated ?? this.isHydrated,
      lastSyncedAt: lastSyncedAt ?? this.lastSyncedAt,
    );
  }
}

/// Unified profile & training preferences controller persisted offline in Drift
/// and synced cleanly to Supabase `public.profiles` when authenticated.
class UserProfileNotifier extends Notifier<UserProfileState> {
  bool _hasLocalEdit = false;

  @override
  UserProfileState build() {
    final skipGate = ref.watch(skipOnboardingGateProvider);
    unawaited(_hydrate(skipGate: skipGate));
    return UserProfileState(
      onboardingCompleted: skipGate,
      isHydrated: skipGate,
    );
  }

  Future<void> _hydrate({required bool skipGate}) async {
    final db = ref.read(appDatabaseProvider);
    final name = await db.getPreference(_profileNameKey);
    final goal = await db.getPreference(_profileGoalKey);
    final heightRaw = await db.getPreference(_profileHeightKey);
    final weightRaw = await db.getPreference(_profileWeightKey);
    final unitRaw = await db.getPreference(_profileUnitKey);
    final equipRaw = await db.getPreference(_profileEquipKey);
    final injuriesRaw = await db.getPreference(_profileInjuriesKey);
    final restRaw = await db.getPreference(_profileRestKey);
    final audioRaw = await db.getPreference(_profileAudioKey);
    final hapticsRaw = await db.getPreference(_profileHapticsKey);
    final onboardRaw = await db.getPreference(_profileOnboardingKey);
    final lastSyncRaw = await db.getPreference(_profileLastSyncKey);

    if (_hasLocalEdit) return;

    state = state.copyWith(
      displayName: (name != null && name.trim().isNotEmpty) ? name : null,
      primaryDiscipline: goal != null
          ? TrainingDiscipline.fromLabel(goal)
          : null,
      heightCm: double.tryParse(heightRaw ?? ''),
      weightKg: double.tryParse(weightRaw ?? ''),
      weightUnit: unitRaw != null ? WeightUnit.fromDb(unitRaw) : null,
      defaultEquipment: _decodeStringSet(equipRaw),
      defaultInjuryFlags: _decodeInjurySet(injuriesRaw),
      defaultRestSeconds: int.tryParse(restRaw ?? ''),
      audioCuesEnabled: audioRaw != null ? audioRaw == 'true' : null,
      hapticCuesEnabled: hapticsRaw != null ? hapticsRaw == 'true' : null,
      onboardingCompleted: skipGate || onboardRaw == 'true',
      lastSyncedAt: lastSyncRaw != null ? DateTime.tryParse(lastSyncRaw) : null,
      isHydrated: true,
    );
  }

  Future<void> completeOnboarding({
    required TrainingDiscipline primaryGoal,
    required Set<String> availableEquipment,
    required WeightUnit preferredUnit,
    String? displayName,
  }) async {
    _hasLocalEdit = true;
    final cleanName = (displayName != null && displayName.trim().isNotEmpty)
        ? displayName.trim()
        : state.displayName;
    final equip = availableEquipment.isEmpty
        ? const {'Bodyweight'}
        : availableEquipment;

    state = state.copyWith(
      displayName: cleanName,
      primaryDiscipline: primaryGoal,
      defaultEquipment: equip,
      weightUnit: preferredUnit,
      onboardingCompleted: true,
      isHydrated: true,
    );

    await _persistAll();
    unawaited(_syncProfileToSupabase());
  }

  Future<void> updateAthleteProfile({
    String? displayName,
    TrainingDiscipline? primaryDiscipline,
    double? heightCm,
    double? weightKg,
    WeightUnit? weightUnit,
  }) async {
    _hasLocalEdit = true;
    state = state.copyWith(
      displayName: displayName,
      primaryDiscipline: primaryDiscipline,
      heightCm: heightCm,
      weightKg: weightKg,
      weightUnit: weightUnit,
    );
    await _persistAll();
    unawaited(_syncProfileToSupabase());
  }

  Future<void> setWeightUnit(WeightUnit unit) =>
      updateAthleteProfile(weightUnit: unit);

  Future<void> toggleDefaultEquipment(String equip) async {
    _hasLocalEdit = true;
    final next = Set<String>.from(state.defaultEquipment);
    if (next.contains(equip)) {
      if (equip == 'Bodyweight' && next.length == 1) return;
      next.remove(equip);
    } else {
      next.add(equip);
    }
    if (next.isEmpty) next.add('Bodyweight');
    state = state.copyWith(defaultEquipment: next);
    await _persistAll();
    unawaited(_syncProfileToSupabase());
  }

  Future<void> toggleDefaultInjury(InjuryFlag flag) async {
    _hasLocalEdit = true;
    final next = Set<InjuryFlag>.from(state.defaultInjuryFlags);
    if (next.contains(flag)) {
      next.remove(flag);
    } else {
      next.add(flag);
    }
    state = state.copyWith(defaultInjuryFlags: next);
    await _persistAll();
    unawaited(_syncProfileToSupabase());
  }

  Future<void> setTrainingCues({
    int? defaultRestSeconds,
    bool? audioCuesEnabled,
    bool? hapticCuesEnabled,
  }) async {
    _hasLocalEdit = true;
    state = state.copyWith(
      defaultRestSeconds: defaultRestSeconds,
      audioCuesEnabled: audioCuesEnabled,
      hapticCuesEnabled: hapticCuesEnabled,
    );
    await _persistAll();
    unawaited(_syncProfileToSupabase());
  }

  Future<void> recordSyncTimestamp(DateTime utcTime) async {
    state = state.copyWith(lastSyncedAt: utcTime);
    await ref
        .read(appDatabaseProvider)
        .setPreference(_profileLastSyncKey, utcTime.toIso8601String());
  }

  Future<void> resetToOnboarding() async {
    _hasLocalEdit = true;
    state = const UserProfileState(isHydrated: true);
    await ref
        .read(appDatabaseProvider)
        .setPreference(_profileOnboardingKey, 'false');
  }

  Future<void> _persistAll() async {
    final db = ref.read(appDatabaseProvider);
    await db.setPreference(_profileNameKey, state.displayName);
    await db.setPreference(_profileGoalKey, state.primaryDiscipline.label);
    await db.setPreference(_profileHeightKey, state.heightCm.toString());
    await db.setPreference(_profileWeightKey, state.weightKg.toString());
    await db.setPreference(_profileUnitKey, state.weightUnit.dbValue);
    await db.setPreference(
      _profileEquipKey,
      jsonEncode(state.defaultEquipment.toList()),
    );
    await db.setPreference(
      _profileInjuriesKey,
      jsonEncode(state.defaultInjuryFlags.map((e) => e.label).toList()),
    );
    await db.setPreference(
      _profileRestKey,
      state.defaultRestSeconds.toString(),
    );
    await db.setPreference(_profileAudioKey, state.audioCuesEnabled.toString());
    await db.setPreference(
      _profileHapticsKey,
      state.hapticCuesEnabled.toString(),
    );
    await db.setPreference(
      _profileOnboardingKey,
      state.onboardingCompleted.toString(),
    );

    // Mirror into Drift `CachedProfiles` with `syncStatus: 'pending'` so offline
    // profile updates participate in the LWW sync queue & Guest migration flow.
    final auth = ref.read(authRepositoryProvider).currentSnapshot;
    final profileId = auth.user?.id ?? 'local-athlete';
    final now = DateTime.now().toUtc();
    await db.upsertCachedProfile(
      CachedProfilesCompanion.insert(
        id: profileId,
        displayName: drift.Value(state.displayName),
        unitSystem: drift.Value(state.weightUnit.dbValue),
        heightCm: drift.Value(state.heightCm),
        weightKg: drift.Value(state.weightKg),
        primaryGoal: drift.Value(
          _mapDisciplineToProfileGoal(state.primaryDiscipline),
        ),
        availableEquipmentJson: drift.Value(
          jsonEncode(state.defaultEquipment.toList()),
        ),
        injuryFlagsJson: drift.Value(
          jsonEncode(state.defaultInjuryFlags.map((e) => e.label).toList()),
        ),
        defaultRestSeconds: drift.Value(state.defaultRestSeconds),
        audioCuesEnabled: drift.Value(state.audioCuesEnabled),
        hapticCuesEnabled: drift.Value(state.hapticCuesEnabled),
        onboardingCompleted: drift.Value(state.onboardingCompleted),
        updatedAt: drift.Value(now),
        syncStatus: const drift.Value('pending'),
      ),
    );
    ref.invalidate(localCacheSummaryProvider);
  }

  Future<void> _syncProfileToSupabase() async {
    final client = ref.read(supabaseClientProvider);
    final user = client?.auth.currentUser;
    if (client == null || user == null) return;

    try {
      await client.from('profiles').upsert(<String, dynamic>{
        'id': user.id,
        'display_name': state.displayName,
        'unit_system': state.weightUnit.dbValue,
        'height_cm': state.heightCm,
        'weight_kg': state.weightKg,
        'primary_goal': _mapDisciplineToProfileGoal(state.primaryDiscipline),
        'available_equipment': state.defaultEquipment.toList(),
        'injury_flags': state.defaultInjuryFlags.map((e) => e.label).toList(),
        'default_rest_seconds': state.defaultRestSeconds,
        'audio_cues_enabled': state.audioCuesEnabled,
        'haptic_cues_enabled': state.hapticCuesEnabled,
        'onboarding_completed': state.onboardingCompleted,
      });
    } catch (_) {
      // Offline failures are tolerated; Drift remains authoritative locally.
    }
  }

  static String _mapDisciplineToProfileGoal(TrainingDiscipline d) {
    return switch (d) {
      TrainingDiscipline.athletic => 'athletic_performance',
      TrainingDiscipline.lean => 'recomposition',
      TrainingDiscipline.calisthenics => 'strength',
      TrainingDiscipline.mma => 'endurance',
    };
  }

  static Set<String>? _decodeStringSet(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List && decoded.isNotEmpty) {
        return decoded.map((e) => e.toString()).toSet();
      }
    } catch (_) {}
    return null;
  }

  static Set<InjuryFlag>? _decodeInjurySet(String? raw) {
    if (raw == null || raw.isEmpty) return null;
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        final labels = decoded.map((e) => e.toString().toLowerCase()).toSet();
        return InjuryFlag.values
            .where((f) => labels.contains(f.label.toLowerCase()))
            .toSet();
      }
    } catch (_) {}
    return null;
  }
}

final userProfileProvider =
    NotifierProvider<UserProfileNotifier, UserProfileState>(
      UserProfileNotifier.new,
    );

/// Convenience provider for the active global weight unit (`kg` / `lb`).
final weightUnitProvider = Provider<WeightUnit>((ref) {
  return ref.watch(userProfileProvider.select((p) => p.weightUnit));
});
