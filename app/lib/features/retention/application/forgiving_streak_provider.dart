import 'dart:convert';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_provider.dart';
import '../../nutrition/application/nutrition_providers.dart';
import '../../nutrition/domain/fuel_train_bridge.dart';
import '../domain/forgiving_streaks.dart';

const String _weeklyTargetPrefKey = 'forgiving_weekly_target';
const String _forgivenDatesPrefKey = 'forgiving_missed_dates';
const String _rescheduledDatesPrefKey = 'forgiving_rescheduled_dates';

class ForgivingStreakNotifier extends AsyncNotifier<ForgivingStreakSnapshot> {
  @override
  Future<ForgivingStreakSnapshot> build() async {
    return _loadSnapshot();
  }

  Future<ForgivingStreakSnapshot> _loadSnapshot() async {
    final db = ref.watch(appDatabaseProvider);
    final now = DateTime.now();
    final sinceUtc = now.subtract(const Duration(days: 90)).toUtc();

    final workouts = await db.getCompletedWorkoutsSince(sinceUtc);
    final completedDates = workouts
        .map((w) => w.completedAt ?? w.startedAt)
        .toList();

    final targetRaw = await db.getPreference(_weeklyTargetPrefKey);
    final target = int.tryParse(targetRaw ?? '') ?? 4;
    final forgiven = _decodeSet(await db.getPreference(_forgivenDatesPrefKey));
    final rescheduled = _decodeSet(
      await db.getPreference(_rescheduledDatesPrefKey),
    );

    return ForgivingStreakEngine.evaluate(
      now: now,
      completedWorkoutDates: completedDates,
      weeklyTarget: target,
      forgivenDateKeys: forgiven,
      rescheduledDateKeys: rescheduled,
    );
  }

  /// 1-tap "Missed Today" rescheduler: marks today as an intentional flex day,
  /// moves the session to the next open day without breaking the streak, and
  /// shifts the Fuel-to-Train Bridge into Rest Day mode.
  Future<String> markMissedToday() async {
    final db = ref.read(appDatabaseProvider);
    final now = DateTime.now();
    final todayKey = ForgivingStreakEngine.dateKey(now);

    final forgiven = _decodeSet(await db.getPreference(_forgivenDatesPrefKey))
      ..add(todayKey);
    final rescheduled = _decodeSet(
      await db.getPreference(_rescheduledDatesPrefKey),
    )..remove(todayKey);

    final current = state.asData?.value ?? await _loadSnapshot();
    final occupied = <String>{
      todayKey,
      ...forgiven,
      ...rescheduled,
      for (final day in current.days)
        if (day.status == DayConsistencyStatus.completed) day.dateKey,
    };

    final targetDate = ForgivingStreakEngine.pickNextRescheduleDate(
      today: now,
      occupiedDateKeys: occupied,
    );
    rescheduled.add(ForgivingStreakEngine.dateKey(targetDate));

    await db.setPreference(
      _forgivenDatesPrefKey,
      jsonEncode(forgiven.toList()),
    );
    await db.setPreference(
      _rescheduledDatesPrefKey,
      jsonEncode(rescheduled.toList()),
    );

    // Bridge seamlessly to Fuel-to-Train Rest Day targets
    ref.read(fuelDayModeProvider.notifier).select(FuelDayMode.rest);

    final updated = await _loadSnapshot();
    state = AsyncData(updated);
    return ForgivingStreakEngine.fullDayNames[targetDate.weekday - 1];
  }

  Future<void> setWeeklyTarget(int daysPerWeek) async {
    final clamped = daysPerWeek.clamp(2, 6);
    await ref
        .read(appDatabaseProvider)
        .setPreference(_weeklyTargetPrefKey, '$clamped');
    state = AsyncData(await _loadSnapshot());
  }

  static Set<String> _decodeSet(String? raw) {
    if (raw == null || raw.isEmpty) return <String>{};
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) {
        return decoded.map((e) => e.toString()).toSet();
      }
    } catch (_) {}
    return <String>{};
  }
}

final forgivingStreakProvider =
    AsyncNotifierProvider<ForgivingStreakNotifier, ForgivingStreakSnapshot>(
      ForgivingStreakNotifier.new,
    );
