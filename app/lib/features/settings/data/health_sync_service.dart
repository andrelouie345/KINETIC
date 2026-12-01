import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:health/health.dart';

import '../../../core/database/database_provider.dart';

const String _healthWorkoutsKey = 'health_opt_in_workouts';
const String _healthSleepKey = 'health_opt_in_sleep';
const String _healthNutritionKey = 'health_opt_in_nutrition';

@immutable
class HealthSettingsState {
  const HealthSettingsState({
    this.syncWorkouts = false,
    this.syncSleepReadiness = false,
    this.syncNutritionWeight = false,
    this.isAuthorized = false,
    this.lastStatusMessage,
  });

  final bool syncWorkouts;
  final bool syncSleepReadiness;
  final bool syncNutritionWeight;
  final bool isAuthorized;
  final String? lastStatusMessage;

  bool get anyEnabled =>
      syncWorkouts || syncSleepReadiness || syncNutritionWeight;

  HealthSettingsState copyWith({
    bool? syncWorkouts,
    bool? syncSleepReadiness,
    bool? syncNutritionWeight,
    bool? isAuthorized,
    String? lastStatusMessage,
  }) {
    return HealthSettingsState(
      syncWorkouts: syncWorkouts ?? this.syncWorkouts,
      syncSleepReadiness: syncSleepReadiness ?? this.syncSleepReadiness,
      syncNutritionWeight: syncNutritionWeight ?? this.syncNutritionWeight,
      isAuthorized: isAuthorized ?? this.isAuthorized,
      lastStatusMessage: lastStatusMessage ?? this.lastStatusMessage,
    );
  }
}

/// Platform bridge wrapping the `health` package (Apple HealthKit on iOS and
/// Android Health Connect on Android), injectable for deterministic tests.
abstract class HealthPlatformGateway {
  Future<bool> requestPermissions({
    required List<HealthDataType> types,
    required List<HealthDataAccess> permissions,
  });

  Future<double?> readRecentSleepHours();
}

class DeviceHealthPlatformGateway implements HealthPlatformGateway {
  DeviceHealthPlatformGateway([Health? health]) : _health = health ?? Health();

  final Health _health;

  @override
  Future<bool> requestPermissions({
    required List<HealthDataType> types,
    required List<HealthDataAccess> permissions,
  }) async {
    if (types.isEmpty) return false;
    await _health.configure();
    return _health.requestAuthorization(types, permissions: permissions);
  }

  @override
  Future<double?> readRecentSleepHours() async {
    final now = DateTime.now();
    final yesterday = now.subtract(const Duration(hours: 24));
    final points = await _health.getHealthDataFromTypes(
      types: const [HealthDataType.SLEEP_ASLEEP],
      startTime: yesterday,
      endTime: now,
    );
    if (points.isEmpty) return null;
    var totalMinutes = 0.0;
    for (final p in points) {
      totalMinutes += p.dateTo.difference(p.dateFrom).inMinutes;
    }
    return double.parse((totalMinutes / 60.0).toStringAsFixed(1));
  }
}

final healthPlatformGatewayProvider = Provider<HealthPlatformGateway>((ref) {
  return DeviceHealthPlatformGateway();
});

class HealthSettingsNotifier extends AsyncNotifier<HealthSettingsState> {
  @override
  Future<HealthSettingsState> build() async {
    final db = ref.watch(appDatabaseProvider);
    final workouts = (await db.getPreference(_healthWorkoutsKey)) == 'true';
    final sleep = (await db.getPreference(_healthSleepKey)) == 'true';
    final nutrition = (await db.getPreference(_healthNutritionKey)) == 'true';
    return HealthSettingsState(
      syncWorkouts: workouts,
      syncSleepReadiness: sleep,
      syncNutritionWeight: nutrition,
    );
  }

  Future<void> setSyncWorkouts(bool value) async {
    await ref
        .read(appDatabaseProvider)
        .setPreference(_healthWorkoutsKey, value.toString());
    final current = state.asData?.value ?? const HealthSettingsState();
    state = AsyncData(current.copyWith(syncWorkouts: value));
  }

  Future<void> setSyncSleepReadiness(bool value) async {
    await ref
        .read(appDatabaseProvider)
        .setPreference(_healthSleepKey, value.toString());
    final current = state.asData?.value ?? const HealthSettingsState();
    state = AsyncData(current.copyWith(syncSleepReadiness: value));
  }

  Future<void> setSyncNutritionWeight(bool value) async {
    await ref
        .read(appDatabaseProvider)
        .setPreference(_healthNutritionKey, value.toString());
    final current = state.asData?.value ?? const HealthSettingsState();
    state = AsyncData(current.copyWith(syncNutritionWeight: value));
  }

  Future<String> requestHealthAuthorization() async {
    final current = state.asData?.value ?? const HealthSettingsState();
    final types = <HealthDataType>[];
    final permissions = <HealthDataAccess>[];

    if (current.syncWorkouts) {
      types.addAll(const [
        HealthDataType.WORKOUT,
        HealthDataType.ACTIVE_ENERGY_BURNED,
      ]);
      permissions.addAll(const [
        HealthDataAccess.READ_WRITE,
        HealthDataAccess.READ_WRITE,
      ]);
    }
    if (current.syncSleepReadiness) {
      types.add(HealthDataType.SLEEP_ASLEEP);
      permissions.add(HealthDataAccess.READ);
    }
    if (current.syncNutritionWeight) {
      types.addAll(const [HealthDataType.WEIGHT, HealthDataType.NUTRITION]);
      permissions.addAll(const [
        HealthDataAccess.READ,
        HealthDataAccess.READ_WRITE,
      ]);
    }

    if (types.isEmpty) {
      const msg = 'Enable at least one Health toggle before authorizing.';
      state = AsyncData(
        current.copyWith(isAuthorized: false, lastStatusMessage: msg),
      );
      return msg;
    }

    try {
      final gateway = ref.read(healthPlatformGatewayProvider);
      final granted = await gateway.requestPermissions(
        types: types,
        permissions: permissions,
      );
      String message;
      if (granted) {
        double? sleepHrs;
        if (current.syncSleepReadiness) {
          sleepHrs = await gateway.readRecentSleepHours();
        }
        message = sleepHrs != null
            ? 'Health connected · ${sleepHrs}h sleep synced.'
            : 'Apple Health / Health Connect authorized (${types.length} streams).';
      } else {
        message = 'Health permissions were declined on this device.';
      }
      state = AsyncData(
        current.copyWith(isAuthorized: granted, lastStatusMessage: message),
      );
      return message;
    } catch (_) {
      const msg =
          'HealthKit / Health Connect is unavailable on this simulator or OS.';
      state = AsyncData(
        current.copyWith(isAuthorized: false, lastStatusMessage: msg),
      );
      return msg;
    }
  }
}

final healthSettingsProvider =
    AsyncNotifierProvider<HealthSettingsNotifier, HealthSettingsState>(
      HealthSettingsNotifier.new,
    );
