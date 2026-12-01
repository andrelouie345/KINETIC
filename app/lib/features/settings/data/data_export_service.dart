import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:supabase_flutter/supabase_flutter.dart';

import '../../../core/database/app_database.dart';
import '../../../core/database/database_provider.dart';
import '../../auth/auth_repository.dart';

@immutable
class AccountDeletionResult {
  const AccountDeletionResult({
    required this.remoteDeleted,
    required this.localWiped,
    required this.message,
  });

  final bool remoteDeleted;
  final bool localWiped;
  final String message;
}

/// Privacy & Data Control service providing full JSON / CSV data portability
/// and a compliant 1-tap account + local data deletion workflow.
class DataControlService {
  DataControlService({required this.db, required this.client});

  final AppDatabase db;
  final SupabaseClient? client;

  /// Generates a versioned, human-readable JSON export of all personal records.
  Future<String> buildJsonExport() async {
    final workouts = await db.getAllWorkouts();
    final sets = await db.getAllWorkoutSets();
    final meals = await db.getAllMealLogs();
    final savedMeals = await db.getSavedMeals();

    final payload = <String, dynamic>{
      'schema': 'athletic-performance-export-v1',
      'exportedAt': DateTime.now().toUtc().toIso8601String(),
      'counts': {
        'workouts': workouts.length,
        'workoutSets': sets.length,
        'mealLogs': meals.length,
        'savedMeals': savedMeals.length,
      },
      'workouts': [
        for (final w in workouts)
          {
            'id': w.id,
            'title': w.title,
            'discipline': w.discipline,
            'recoveryMode': w.recoveryMode,
            'startedAt': w.startedAt.toUtc().toIso8601String(),
            'completedAt': w.completedAt?.toUtc().toIso8601String(),
            'durationSeconds': w.durationSeconds,
            'totalVolumeKg': w.totalVolumeKg,
            'syncStatus': w.syncStatus,
          },
      ],
      'workoutSets': [
        for (final s in sets)
          {
            'id': s.id,
            'workoutId': s.workoutId,
            'exerciseId': s.exerciseId,
            'setNumber': s.setNumber,
            'reps': s.reps,
            'weightKg': s.weightKg,
            'e1rmKg': s.e1rmKg,
            'isPr': s.isPr,
            'prType': s.prType,
            'completedAt': s.completedAt.toUtc().toIso8601String(),
          },
      ],
      'mealLogs': [
        for (final m in meals)
          {
            'id': m.id,
            'name': m.name,
            'mealType': m.mealType,
            'source': m.source,
            'calories': m.calories,
            'proteinG': m.proteinG,
            'carbsG': m.carbsG,
            'fatG': m.fatG,
            'fiberG': m.fiberG,
            'loggedAt': m.loggedAt.toUtc().toIso8601String(),
          },
      ],
      'savedMeals': [
        for (final sm in savedMeals)
          {
            'id': sm.id,
            'name': sm.name,
            'source': sm.source,
            'calories': sm.calories,
            'proteinG': sm.proteinG,
            'carbsG': sm.carbsG,
            'fatG': sm.fatG,
          },
      ],
    };

    return const JsonEncoder.withIndent('  ').convert(payload);
  }

  /// Generates an RFC-4180 escaped CSV export combining workout sets and meal logs.
  Future<String> buildCsvExport() async {
    final sets = await db.getAllWorkoutSets();
    final meals = await db.getAllMealLogs();

    final buf = StringBuffer();
    buf.writeln(
      'record_type,id,timestamp_utc,name_or_exercise,metric_a,metric_b,metric_c,extra',
    );

    for (final s in sets) {
      buf.writeln(
        [
          'workout_set',
          s.id,
          s.completedAt.toUtc().toIso8601String(),
          s.exerciseId,
          '${s.weightKg}kg',
          '${s.reps}reps',
          'e1rm:${s.e1rmKg}',
          s.isPr ? 'PR:${s.prType ?? 'e1rm'}' : '',
        ].map(_csvEscape).join(','),
      );
    }

    for (final m in meals) {
      buf.writeln(
        [
          'meal_log',
          m.id,
          m.loggedAt.toUtc().toIso8601String(),
          m.name,
          '${m.calories}kcal',
          '${m.proteinG}gP',
          '${m.carbsG}gC/${m.fatG}gF',
          '${m.mealType}:${m.source}',
        ].map(_csvEscape).join(','),
      );
    }

    return buf.toString();
  }

  /// Deletes the remote Supabase account (via `delete-account` Edge Function)
  /// if signed in, wipes all local Drift personal data, and signs out.
  Future<AccountDeletionResult> deleteAccountAndLocalData() async {
    final supabase = client;
    final user = supabase?.auth.currentUser;
    var remoteDeleted = false;

    if (supabase != null && user != null) {
      final response = await supabase.functions.invoke('delete-account');
      if (response.status >= 400) {
        throw StateError(
          'Remote account deletion failed (HTTP ${response.status}).',
        );
      }
      remoteDeleted = true;
      try {
        await supabase.auth.signOut();
      } catch (_) {}
    }

    await db.deleteAllUserData();

    return AccountDeletionResult(
      remoteDeleted: remoteDeleted,
      localWiped: true,
      message: remoteDeleted
          ? 'Cloud account and all local data permanently deleted.'
          : 'All local workouts, meals, streaks, and preferences deleted.',
    );
  }

  static String _csvEscape(String value) {
    final needsQuote =
        value.contains(',') || value.contains('"') || value.contains('\n');
    if (!needsQuote) return value;
    return '"${value.replaceAll('"', '""')}"';
  }
}

final dataControlServiceProvider = Provider<DataControlService>((ref) {
  return DataControlService(
    db: ref.watch(appDatabaseProvider),
    client: ref.watch(supabaseClientProvider),
  );
});
