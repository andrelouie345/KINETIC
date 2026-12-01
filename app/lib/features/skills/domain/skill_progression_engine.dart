import 'dart:math' as math;

import 'package:drift/drift.dart' as drift;

import '../../../core/database/app_database.dart';
import '../../../core/utils/id_generator.dart';
import 'skill_tree_models.dart';

/// Pure progression resolver + Drift persistence engine for Calisthenics & MMA
/// Discipline Skill Progression Trees.
///
/// Root nodes (tier 1) start unlocked. Whenever an athlete logs reps or hold
/// seconds meeting/exceeding an unlocked node's `targetValue`, that node is
/// marked `mastered` and its direct child node is automatically unlocked.
abstract final class SkillProgressionEngine {
  static List<SkillBranchView> buildBranches({
    required List<SkillNodeItem> nodes,
    required List<LocalUserSkillProgressData> progressRows,
    String? disciplineFilter,
  }) {
    final progressByNodeId = {for (final p in progressRows) p.skillNodeId: p};

    final filtered = disciplineFilter == null
        ? nodes
        : nodes
              .where(
                (n) =>
                    n.discipline.toLowerCase() ==
                    disciplineFilter.toLowerCase(),
              )
              .toList();

    final grouped = <String, List<SkillNodeItem>>{};
    for (final node in filtered) {
      final key = '${node.discipline}::${node.branch}';
      grouped.putIfAbsent(key, () => <SkillNodeItem>[]).add(node);
    }

    final branches = <SkillBranchView>[];
    for (final entry in grouped.entries) {
      final branchNodes = List<SkillNodeItem>.from(entry.value)
        ..sort((a, b) => a.tierOrder.compareTo(b.tierOrder));

      final views = <SkillNodeView>[];
      for (final node in branchNodes) {
        final saved = progressByNodeId[node.id];
        final parentSaved = node.parentNodeId == null
            ? null
            : progressByNodeId[node.parentNodeId];

        SkillNodeStatus status;
        if (saved != null) {
          status = _parseStatus(saved.status);
        } else if (node.parentNodeId == null ||
            parentSaved?.status == 'mastered') {
          status = SkillNodeStatus.unlocked;
        } else {
          status = SkillNodeStatus.locked;
        }

        views.add(
          SkillNodeView(
            node: node,
            status: status,
            bestValue: saved?.bestValue ?? 0,
            unlockedAt: saved?.unlockedAt,
            masteredAt: saved?.masteredAt,
          ),
        );
      }

      branches.add(
        SkillBranchView(
          discipline: branchNodes.first.discipline,
          branchName: branchNodes.first.branch,
          nodes: views,
        ),
      );
    }

    return branches;
  }

  /// Evaluates a completed workout set against all currently unlocked skill
  /// nodes, updating best values, marking mastered milestones, and
  /// auto-unlocking the next node in Drift.
  static Future<List<SkillUnlockEvent>> evaluateCompletedSet({
    required AppDatabase db,
    required String userId,
    required String exerciseId,
    required String exerciseName,
    required int achievedValue,
    String? workoutId,
    String? specificSkillNodeId,
  }) async {
    if (achievedValue <= 0) return const [];

    final nodeRows = await db.getAllSkillNodes();
    final nodes = nodeRows.map(SkillNodeItem.fromRow).toList();
    final progressRows = await db.getAllSkillProgress();
    final progressByNodeId = {for (final p in progressRows) p.skillNodeId: p};

    bool isNodeUnlocked(SkillNodeItem node) {
      final saved = progressByNodeId[node.id];
      if (saved != null) {
        return saved.status == 'unlocked';
      }
      if (node.parentNodeId == null) return true;
      return progressByNodeId[node.parentNodeId]?.status == 'mastered';
    }

    // Match unlocked nodes in tier order (only advance 1 tier per single set per branch).
    final candidates = nodes.where((node) {
      if (specificSkillNodeId != null) {
        return node.id == specificSkillNodeId && isNodeUnlocked(node);
      }
      return isNodeUnlocked(node) &&
          node.matchesExercise(
            exerciseId: exerciseId,
            exerciseName: exerciseName,
          );
    }).toList()..sort((a, b) => a.tierOrder.compareTo(b.tierOrder));

    final unlockedEvents = <SkillUnlockEvent>[];
    final processedBranches = <String>{};
    final now = DateTime.now().toUtc();

    for (final node in candidates) {
      final branchKey = '${node.discipline}::${node.branch}';
      if (processedBranches.contains(branchKey)) continue;
      processedBranches.add(branchKey);

      final existing = progressByNodeId[node.id];
      final nextBest = math.max(existing?.bestValue ?? 0, achievedValue);
      final masteredNow = achievedValue >= node.targetValue;

      await db.upsertSkillProgress(
        LocalUserSkillProgressCompanion.insert(
          id: existing?.id ?? IdGenerator.uuidV4(),
          userId: userId,
          skillNodeId: node.id,
          status: drift.Value(masteredNow ? 'mastered' : 'unlocked'),
          bestValue: drift.Value(nextBest),
          unlockedAt: drift.Value(existing?.unlockedAt ?? now),
          masteredAt: drift.Value(masteredNow ? now : existing?.masteredAt),
          sourceWorkoutId: drift.Value(workoutId ?? existing?.sourceWorkoutId),
          updatedAt: drift.Value(now),
          syncStatus: const drift.Value('pending'),
        ),
      );

      if (masteredNow) {
        SkillNodeItem? nextChild;
        for (final candidateChild in nodes) {
          if (candidateChild.parentNodeId == node.id) {
            nextChild = candidateChild;
            break;
          }
        }

        if (nextChild != null) {
          final existingChild = progressByNodeId[nextChild.id];
          if (existingChild == null || existingChild.status == 'locked') {
            await db.upsertSkillProgress(
              LocalUserSkillProgressCompanion.insert(
                id: existingChild?.id ?? IdGenerator.uuidV4(),
                userId: userId,
                skillNodeId: nextChild.id,
                status: const drift.Value('unlocked'),
                bestValue: drift.Value(existingChild?.bestValue ?? 0),
                unlockedAt: drift.Value(now),
                sourceWorkoutId: drift.Value(workoutId),
                updatedAt: drift.Value(now),
                syncStatus: const drift.Value('pending'),
              ),
            );
          }
        }

        unlockedEvents.add(
          SkillUnlockEvent(
            masteredNode: node,
            achievedValue: achievedValue,
            newlyUnlockedNode: nextChild,
          ),
        );
      }
    }

    return unlockedEvents;
  }

  static SkillNodeStatus _parseStatus(String raw) {
    return switch (raw) {
      'mastered' => SkillNodeStatus.mastered,
      'unlocked' => SkillNodeStatus.unlocked,
      _ => SkillNodeStatus.locked,
    };
  }
}
