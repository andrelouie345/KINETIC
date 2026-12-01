import 'package:flutter/foundation.dart';

enum DayConsistencyStatus {
  completed,
  scheduled,
  forgivenFlex,
  rescheduled,
  open,
}

@immutable
class WeekDaySlot {
  const WeekDaySlot({
    required this.date,
    required this.dateKey,
    required this.shortLabel,
    required this.status,
    required this.isToday,
  });

  final DateTime date;
  final String dateKey;
  final String shortLabel;
  final DayConsistencyStatus status;
  final bool isToday;
}

@immutable
class ForgivingStreakSnapshot {
  const ForgivingStreakSnapshot({
    required this.weeklyTarget,
    required this.completedThisWeek,
    required this.weeklyStreakCount,
    required this.days,
    required this.todayCompleted,
    required this.todayForgiven,
    this.rescheduledToLabel,
  });

  final int weeklyTarget;
  final int completedThisWeek;
  final int weeklyStreakCount;
  final List<WeekDaySlot> days;
  final bool todayCompleted;
  final bool todayForgiven;
  final String? rescheduledToLabel;

  bool get goalMetThisWeek => completedThisWeek >= weeklyTarget;

  bool get canTriggerMissedToday =>
      !todayCompleted && !todayForgiven && !goalMetThisWeek;
}

/// "Forgiving Streaks" weekly consistency engine.
///
/// Tracks consecutive weeks meeting the athlete's weekly target instead of
/// punishing single missed days, and supports 1-tap "Missed Today" rescheduling
/// to the next open slot without breaking the streak.
abstract final class ForgivingStreakEngine {
  static const List<String> weekdayLabels = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  static const List<String> fullDayNames = [
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];

  static String dateKey(DateTime date) {
    final y = date.year.toString().padLeft(4, '0');
    final m = date.month.toString().padLeft(2, '0');
    final d = date.day.toString().padLeft(2, '0');
    return '$y-$m-$d';
  }

  static DateTime startOfWeekMonday(DateTime date) {
    final local = DateTime(date.year, date.month, date.day);
    return local.subtract(Duration(days: local.weekday - 1));
  }

  static ForgivingStreakSnapshot evaluate({
    required DateTime now,
    required List<DateTime> completedWorkoutDates,
    required int weeklyTarget,
    required Set<String> forgivenDateKeys,
    required Set<String> rescheduledDateKeys,
  }) {
    final clampedTarget = weeklyTarget.clamp(2, 6);
    final today = DateTime(now.year, now.month, now.day);
    final todayKey = dateKey(today);
    final monday = startOfWeekMonday(today);

    final completedDayKeys = completedWorkoutDates
        .map((d) => dateKey(d.toLocal()))
        .toSet();

    // Count completed distinct training days this week
    var completedThisWeek = 0;
    final slots = <WeekDaySlot>[];

    // Default preferred training weekdays (e.g., Mon, Tue, Thu, Fri for target=4)
    final defaultScheduledWeekdays = _defaultWeekdaysForTarget(clampedTarget);

    for (var i = 0; i < 7; i++) {
      final dayDate = monday.add(Duration(days: i));
      final key = dateKey(dayDate);
      final isToday = key == todayKey;

      DayConsistencyStatus status;
      if (completedDayKeys.contains(key)) {
        status = DayConsistencyStatus.completed;
        completedThisWeek++;
      } else if (forgivenDateKeys.contains(key)) {
        status = DayConsistencyStatus.forgivenFlex;
      } else if (rescheduledDateKeys.contains(key)) {
        status = DayConsistencyStatus.rescheduled;
      } else if (defaultScheduledWeekdays.contains(dayDate.weekday)) {
        status = DayConsistencyStatus.scheduled;
      } else {
        status = DayConsistencyStatus.open;
      }

      slots.add(
        WeekDaySlot(
          date: dayDate,
          dateKey: key,
          shortLabel: weekdayLabels[i],
          status: status,
          isToday: isToday,
        ),
      );
    }

    // Count consecutive weekly streaks (prior completed weeks + current week if met)
    var streakWeeks = completedThisWeek >= clampedTarget ? 1 : 0;
    var checkMonday = monday.subtract(const Duration(days: 7));
    for (var w = 0; w < 12; w++) {
      var weekCount = 0;
      for (var d = 0; d < 7; d++) {
        final k = dateKey(checkMonday.add(Duration(days: d)));
        if (completedDayKeys.contains(k)) {
          weekCount++;
        }
      }
      if (weekCount >= clampedTarget) {
        streakWeeks++;
        checkMonday = checkMonday.subtract(const Duration(days: 7));
      } else {
        break;
      }
    }

    String? rescheduledLabel;
    for (final slot in slots) {
      if (slot.status == DayConsistencyStatus.rescheduled &&
          !slot.date.isBefore(today)) {
        rescheduledLabel = fullDayNames[slot.date.weekday - 1];
        break;
      }
    }

    return ForgivingStreakSnapshot(
      weeklyTarget: clampedTarget,
      completedThisWeek: completedThisWeek,
      weeklyStreakCount: streakWeeks,
      days: slots,
      todayCompleted: completedDayKeys.contains(todayKey),
      todayForgiven: forgivenDateKeys.contains(todayKey),
      rescheduledToLabel: rescheduledLabel,
    );
  }

  /// Picks the next available open day to shift today's missed workout onto.
  static DateTime pickNextRescheduleDate({
    required DateTime today,
    required Set<String> occupiedDateKeys,
  }) {
    final base = DateTime(today.year, today.month, today.day);
    for (var offset = 1; offset <= 7; offset++) {
      final candidate = base.add(Duration(days: offset));
      if (!occupiedDateKeys.contains(dateKey(candidate))) {
        return candidate;
      }
    }
    return base.add(const Duration(days: 1));
  }

  static Set<int> _defaultWeekdaysForTarget(int target) {
    return switch (target) {
      2 => const {1, 4},
      3 => const {1, 3, 5},
      4 => const {1, 2, 4, 5},
      5 => const {1, 2, 3, 5, 6},
      _ => const {1, 2, 3, 4, 5, 6},
    };
  }
}
