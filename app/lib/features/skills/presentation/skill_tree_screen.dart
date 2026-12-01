import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/theme/app_theme.dart';
import '../../../core/widgets/editorial_primitives.dart';
import '../application/skill_tree_providers.dart';
import '../domain/skill_tree_models.dart';

/// Phase 5 Discipline Skill Progression Trees (Calisthenics & MMA).
///
/// Renders connected visual node trees (e.g., Push-up -> Archer Push-up ->
/// One-Arm Push-up; Pull-up -> Explosive Pull-up -> Muscle-up) with unlocked
/// milestones displayed in Kinetic Editorial style.
class SkillTreeScreen extends ConsumerWidget {
  const SkillTreeScreen({super.key});

  Future<void> _openNodeLogSheet(
    BuildContext context,
    WidgetRef ref,
    SkillNodeView view,
  ) async {
    if (view.status == SkillNodeStatus.locked) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Master the previous node in ${view.node.branch} to unlock ${view.node.title}.',
          ),
        ),
      );
      return;
    }

    final controller = TextEditingController(text: '${view.node.targetValue}');
    final achieved = await showModalBottomSheet<int>(
      context: context,
      isScrollControlled: true,
      builder: (sheetContext) {
        final colors = sheetContext.appColors;
        final textTheme = Theme.of(sheetContext).textTheme;
        return Padding(
          padding: EdgeInsets.only(
            left: 20,
            right: 20,
            top: 16,
            bottom: MediaQuery.of(sheetContext).viewInsets.bottom + 24,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 40,
                  height: 4,
                  decoration: BoxDecoration(
                    color: colors.hairline,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              SignalTag(
                label: '${view.node.branch} · Tier 0${view.node.tierOrder}',
              ),
              const SizedBox(height: 10),
              Text(view.node.title, style: textTheme.headlineSmall),
              const SizedBox(height: 4),
              Text(view.node.description, style: textTheme.bodySmall),
              const SizedBox(height: 14),
              Text(
                'UNLOCK TARGET: ${view.node.targetLabel.toUpperCase()}',
                style: textTheme.labelSmall?.copyWith(color: colors.accent),
              ),
              const SizedBox(height: 10),
              TextField(
                key: const Key('skill_attempt_input'),
                controller: controller,
                keyboardType: TextInputType.number,
                decoration: InputDecoration(
                  labelText: view.node.metricType == SkillMetricType.holdSeconds
                      ? 'Achieved hold (seconds)'
                      : 'Achieved reps',
                ),
              ),
              const SizedBox(height: 16),
              SizedBox(
                width: double.infinity,
                child: FilledButton(
                  key: const Key('confirm_skill_attempt_button'),
                  onPressed: () {
                    final parsed = int.tryParse(controller.text.trim()) ?? 0;
                    Navigator.of(sheetContext).pop(parsed);
                  },
                  child: const Text('Log Skill Attempt'),
                ),
              ),
            ],
          ),
        );
      },
    );
    controller.dispose();

    if (achieved == null || achieved <= 0 || !context.mounted) return;

    final events = await ref
        .read(skillTreeActionsProvider)
        .logSkillAttempt(node: view.node, achievedValue: achieved);
    if (!context.mounted) return;

    final messenger = ScaffoldMessenger.of(context);
    messenger.hideCurrentSnackBar();
    if (events.isNotEmpty) {
      messenger.showSnackBar(SnackBar(content: Text(events.first.headline)));
    } else {
      messenger.showSnackBar(
        SnackBar(
          content: Text(
            'Logged $achieved ${view.node.metricType.unitLabel.toLowerCase()} on ${view.node.title}.',
          ),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final selectedDiscipline = ref.watch(selectedSkillDisciplineProvider);
    final branchesAsync = ref.watch(filteredSkillBranchesProvider);
    final milestonesAsync = ref.watch(masteredMilestonesProvider);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Skill Progression Trees'),
        bottom: PreferredSize(
          preferredSize: const Size.fromHeight(1),
          child: Container(height: 1, color: colors.hairline),
        ),
      ),
      body: ListView(
        key: const Key('skill_tree_scroll_view'),
        padding: const EdgeInsets.fromLTRB(20, 20, 20, 40),
        children: [
          const Row(
            children: [
              SignalTag(label: 'Skill Trees'),
              SizedBox(width: 8),
              SignalTag(label: 'Auto-Unlock', muted: true),
            ],
          ),
          const SizedBox(height: 14),
          Text('DISCIPLINE\nMASTERY', style: textTheme.displaySmall),
          const SizedBox(height: 8),
          Text(
            'Hit target reps or hold times during any active workout—or log a '
            'direct skill attempt—to automatically unlock the next tier.',
            style: textTheme.bodyMedium?.copyWith(color: colors.textSecondary),
          ),
          const SizedBox(height: 18),

          // Discipline Switcher: Calisthenics vs MMA
          Row(
            children: [
              for (var i = 0; i < SkillDiscipline.values.length; i++) ...[
                if (i > 0) const SizedBox(width: 8),
                Expanded(
                  child: InkWell(
                    key: Key(
                      'skill_discipline_${SkillDiscipline.values[i].name}',
                    ),
                    borderRadius: BorderRadius.circular(999),
                    onTap: () => ref
                        .read(selectedSkillDisciplineProvider.notifier)
                        .select(SkillDiscipline.values[i]),
                    child: AnimatedContainer(
                      duration: const Duration(milliseconds: 140),
                      padding: const EdgeInsets.symmetric(vertical: 11),
                      alignment: Alignment.center,
                      decoration: BoxDecoration(
                        color: selectedDiscipline == SkillDiscipline.values[i]
                            ? colors.accent
                            : colors.surface,
                        borderRadius: BorderRadius.circular(999),
                        border: Border.all(
                          color: selectedDiscipline == SkillDiscipline.values[i]
                              ? colors.accent
                              : colors.hairline,
                        ),
                      ),
                      child: Text(
                        SkillDiscipline.values[i].label.toUpperCase(),
                        style: textTheme.labelLarge?.copyWith(
                          color: selectedDiscipline == SkillDiscipline.values[i]
                              ? colors.onAccent
                              : colors.textPrimary,
                        ),
                      ),
                    ),
                  ),
                ),
              ],
            ],
          ),
          const SizedBox(height: 22),

          // Kinetic Editorial Unlocked Milestones Strip
          milestonesAsync.when(
            loading: () => const SizedBox.shrink(),
            error: (_, _) => const SizedBox.shrink(),
            data: (milestones) {
              if (milestones.isEmpty) return const SizedBox.shrink();
              return Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  TechnicalCalloutLine(
                    index: '00',
                    label: 'Unlocked Milestones',
                    trailing: '${milestones.length} Mastered',
                  ),
                  const SizedBox(height: 12),
                  EditorialCard(
                    key: const Key('unlocked_milestones_card'),
                    padding: const EdgeInsets.all(14),
                    child: Wrap(
                      spacing: 8,
                      runSpacing: 8,
                      children: [
                        for (final item in milestones)
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: colors.canvas,
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(color: colors.accent),
                            ),
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              children: [
                                Icon(
                                  Icons.verified_rounded,
                                  size: 14,
                                  color: colors.accent,
                                ),
                                const SizedBox(width: 6),
                                Text(
                                  '${item.node.title.toUpperCase()} · ${item.node.targetLabel.toUpperCase()}',
                                  style: textTheme.labelSmall?.copyWith(
                                    color: colors.textPrimary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 22),
                ],
              );
            },
          ),

          // Visual Node-Based Progression Tree Branches
          branchesAsync.when(
            loading: () => const Center(child: CircularProgressIndicator()),
            error: (err, _) =>
                EditorialCard(child: Text('Unable to load skill tree: $err')),
            data: (branches) => Column(
              children: [
                for (var b = 0; b < branches.length; b++) ...[
                  TechnicalCalloutLine(
                    index: '0${b + 1}',
                    label: branches[b].branchName,
                    trailing:
                        '${branches[b].masteredCount}/${branches[b].nodes.length} Mastered',
                  ),
                  const SizedBox(height: 12),
                  _SkillBranchTreeCard(
                    branch: branches[b],
                    onNodeTap: (view) => _openNodeLogSheet(context, ref, view),
                  ),
                  const SizedBox(height: 22),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

/// Visual vertical node-and-connector progression tree rendered in Kinetic
/// Editorial monochrome + dynamic accent lines.
class _SkillBranchTreeCard extends StatelessWidget {
  const _SkillBranchTreeCard({required this.branch, required this.onNodeTap});

  final SkillBranchView branch;
  final ValueChanged<SkillNodeView> onNodeTap;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return EditorialCard(
      padding: const EdgeInsets.all(16),
      child: Column(
        children: [
          for (var i = 0; i < branch.nodes.length; i++) ...[
            if (i > 0)
              _NodeConnectorEdge(
                unlocked: branch.nodes[i].status != SkillNodeStatus.locked,
              ),
            _SkillNodeTile(
              view: branch.nodes[i],
              onTap: () => onNodeTap(branch.nodes[i]),
              colors: colors,
              textTheme: textTheme,
            ),
          ],
        ],
      ),
    );
  }
}

class _NodeConnectorEdge extends StatelessWidget {
  const _NodeConnectorEdge({required this.unlocked});

  final bool unlocked;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    return Padding(
      padding: const EdgeInsets.only(left: 17),
      child: Row(
        children: [
          CustomPaint(
            size: const Size(2, 22),
            painter: _VerticalEdgePainter(
              color: unlocked ? colors.accent : colors.hairline,
              dashed: !unlocked,
            ),
          ),
          const SizedBox(width: 14),
          Icon(
            Icons.south_rounded,
            size: 12,
            color: unlocked ? colors.accent : colors.textSecondary,
          ),
        ],
      ),
    );
  }
}

class _VerticalEdgePainter extends CustomPainter {
  _VerticalEdgePainter({required this.color, required this.dashed});

  final Color color;
  final bool dashed;

  @override
  void paint(Canvas canvas, Size size) {
    final paint = Paint()
      ..color = color
      ..strokeWidth = 2;

    if (!dashed) {
      canvas.drawLine(
        Offset(size.width / 2, 0),
        Offset(size.width / 2, size.height),
        paint,
      );
      return;
    }

    for (double y = 0; y < size.height; y += 6) {
      canvas.drawLine(
        Offset(size.width / 2, y),
        Offset(size.width / 2, (y + 3).clamp(0, size.height)),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant _VerticalEdgePainter oldDelegate) {
    return oldDelegate.color != color || oldDelegate.dashed != dashed;
  }
}

class _SkillNodeTile extends StatelessWidget {
  const _SkillNodeTile({
    required this.view,
    required this.onTap,
    required this.colors,
    required this.textTheme,
  });

  final SkillNodeView view;
  final VoidCallback onTap;
  final AppColorsExtension colors;
  final TextTheme textTheme;

  @override
  Widget build(BuildContext context) {
    final isMastered = view.status == SkillNodeStatus.mastered;
    final isUnlocked = view.status == SkillNodeStatus.unlocked;
    final isLocked = view.status == SkillNodeStatus.locked;

    final badgeLabel = switch (view.status) {
      SkillNodeStatus.mastered => 'MASTERED',
      SkillNodeStatus.unlocked => 'UNLOCKED',
      SkillNodeStatus.locked => 'LOCKED',
    };

    return InkWell(
      key: Key('skill_node_${view.node.slug}'),
      borderRadius: BorderRadius.circular(14),
      onTap: onTap,
      child: Container(
        padding: const EdgeInsets.all(12),
        decoration: BoxDecoration(
          color: colors.canvas,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: isMastered || isUnlocked ? colors.accent : colors.hairline,
            width: isMastered ? 1.5 : 1.0,
          ),
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              width: 34,
              height: 34,
              alignment: Alignment.center,
              decoration: BoxDecoration(
                color: isMastered
                    ? colors.accent
                    : (isUnlocked ? colors.surface : colors.muted),
                shape: BoxShape.circle,
                border: Border.all(
                  color: isLocked ? colors.hairline : colors.accent,
                  width: 1.5,
                ),
              ),
              child: Icon(
                isMastered
                    ? Icons.verified_rounded
                    : (isUnlocked
                          ? Icons.bolt_rounded
                          : Icons.lock_outline_rounded),
                size: 16,
                color: isMastered
                    ? colors.onAccent
                    : (isUnlocked ? colors.accent : colors.textSecondary),
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          view.node.title,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: textTheme.titleSmall?.copyWith(
                            color: isLocked
                                ? colors.textSecondary
                                : colors.textPrimary,
                          ),
                        ),
                      ),
                      const SizedBox(width: 8),
                      Text(
                        badgeLabel,
                        key: Key('skill_status_${view.node.slug}'),
                        style: textTheme.labelSmall?.copyWith(
                          color: isLocked
                              ? colors.textSecondary
                              : colors.accent,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 3),
                  Text(
                    view.node.description,
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                    style: textTheme.bodySmall,
                  ),
                  const SizedBox(height: 8),
                  Row(
                    children: [
                      Expanded(
                        child: ClipRRect(
                          borderRadius: BorderRadius.circular(999),
                          child: LinearProgressIndicator(
                            value: isMastered ? 1.0 : view.progressRatio,
                            minHeight: 4,
                            backgroundColor: colors.muted,
                            valueColor: AlwaysStoppedAnimation<Color>(
                              isLocked ? colors.textSecondary : colors.accent,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Text(
                        view.bestLabel,
                        style: textTheme.labelSmall?.copyWith(
                          color: isLocked
                              ? colors.textSecondary
                              : colors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
