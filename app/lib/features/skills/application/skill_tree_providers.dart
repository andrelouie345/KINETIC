import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/database/database_provider.dart';
import '../../auth/auth_repository.dart';
import '../domain/skill_progression_engine.dart';
import '../domain/skill_tree_models.dart';

class SelectedSkillDisciplineNotifier extends Notifier<SkillDiscipline> {
  @override
  SkillDiscipline build() => SkillDiscipline.calisthenics;

  void select(SkillDiscipline discipline) {
    state = discipline;
  }
}

final selectedSkillDisciplineProvider =
    NotifierProvider<SelectedSkillDisciplineNotifier, SkillDiscipline>(
      SelectedSkillDisciplineNotifier.new,
    );

/// All Calisthenics & MMA skill branches merged with local Drift progress.
final allSkillBranchesProvider = FutureProvider<List<SkillBranchView>>((
  ref,
) async {
  final db = ref.watch(appDatabaseProvider);
  final nodeRows = await db.getAllSkillNodes();
  final progressRows = await db.getAllSkillProgress();
  final nodes = nodeRows.map(SkillNodeItem.fromRow).toList();
  return SkillProgressionEngine.buildBranches(
    nodes: nodes,
    progressRows: progressRows,
  );
});

/// Branches filtered to the active Skill Tree discipline switcher.
final filteredSkillBranchesProvider =
    Provider<AsyncValue<List<SkillBranchView>>>((ref) {
      final selected = ref.watch(selectedSkillDisciplineProvider);
      final allAsync = ref.watch(allSkillBranchesProvider);
      return allAsync.whenData(
        (branches) => branches
            .where(
              (b) => b.discipline.toLowerCase() == selected.label.toLowerCase(),
            )
            .toList(),
      );
    });

/// Mastered milestones across all disciplines for Kinetic Editorial display.
final masteredMilestonesProvider = Provider<AsyncValue<List<SkillNodeView>>>((
  ref,
) {
  final allAsync = ref.watch(allSkillBranchesProvider);
  return allAsync.whenData((branches) {
    final mastered = <SkillNodeView>[];
    for (final branch in branches) {
      for (final node in branch.nodes) {
        if (node.status == SkillNodeStatus.mastered) {
          mastered.add(node);
        }
      }
    }
    mastered.sort(
      (a, b) => (b.masteredAt ?? DateTime(2000)).compareTo(
        a.masteredAt ?? DateTime(2000),
      ),
    );
    return mastered;
  });
});

class SkillTreeActions {
  SkillTreeActions(this._ref);

  final Ref _ref;

  /// Logs a direct skill attempt from the Skill Tree screen (for hold drills or
  /// standalone skill practice) and auto-unlocks the next node if target hit.
  Future<List<SkillUnlockEvent>> logSkillAttempt({
    required SkillNodeItem node,
    required int achievedValue,
  }) async {
    final db = _ref.read(appDatabaseProvider);
    final auth = _ref.read(authRepositoryProvider).currentSnapshot;
    final userId = auth.user?.id ?? 'local-athlete';

    final events = await SkillProgressionEngine.evaluateCompletedSet(
      db: db,
      userId: userId,
      exerciseId: node.exerciseId ?? node.id,
      exerciseName: node.title,
      achievedValue: achievedValue,
      specificSkillNodeId: node.id,
    );

    _ref.invalidate(allSkillBranchesProvider);
    _ref.invalidate(localCacheSummaryProvider);
    return events;
  }
}

final skillTreeActionsProvider = Provider<SkillTreeActions>((ref) {
  return SkillTreeActions(ref);
});
