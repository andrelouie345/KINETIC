import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../../core/database/app_database.dart';

enum SkillDiscipline {
  calisthenics('Calisthenics', 'Relative strength & bar mastery'),
  mma('MMA', 'Fight-pace striking & grappling power');

  const SkillDiscipline(this.label, this.tagline);

  final String label;
  final String tagline;
}

enum SkillNodeStatus { locked, unlocked, mastered }

enum SkillMetricType {
  reps('reps', 'REPS'),
  holdSeconds('hold_seconds', 'SEC HOLD');

  const SkillMetricType(this.dbValue, this.unitLabel);

  final String dbValue;
  final String unitLabel;

  static SkillMetricType fromDb(String raw) => raw == 'hold_seconds'
      ? SkillMetricType.holdSeconds
      : SkillMetricType.reps;
}

@immutable
class SkillNodeItem {
  const SkillNodeItem({
    required this.id,
    required this.slug,
    required this.discipline,
    required this.branch,
    required this.tierOrder,
    required this.title,
    required this.description,
    required this.metricType,
    required this.targetValue,
    required this.matchKeywords,
    this.parentNodeId,
    this.exerciseId,
  });

  factory SkillNodeItem.fromRow(CachedSkillNode row) {
    return SkillNodeItem(
      id: row.id,
      slug: row.slug,
      discipline: row.discipline,
      branch: row.branch,
      tierOrder: row.tierOrder,
      parentNodeId: row.parentNodeId,
      exerciseId: row.exerciseId,
      title: row.title,
      description: row.description,
      metricType: SkillMetricType.fromDb(row.metricType),
      targetValue: row.targetValue,
      matchKeywords: _decodeStrings(row.matchKeywordsJson),
    );
  }

  final String id;
  final String slug;
  final String discipline;
  final String branch;
  final int tierOrder;
  final String? parentNodeId;
  final String? exerciseId;
  final String title;
  final String description;
  final SkillMetricType metricType;
  final int targetValue;
  final List<String> matchKeywords;

  String get targetLabel => metricType == SkillMetricType.holdSeconds
      ? '${targetValue}s hold'
      : '$targetValue reps';

  bool matchesExercise({
    required String exerciseId,
    required String exerciseName,
  }) {
    if (this.exerciseId != null && this.exerciseId == exerciseId) {
      return true;
    }
    final normalizedName = exerciseName.toLowerCase();
    return matchKeywords.any(
      (kw) => kw.isNotEmpty && normalizedName.contains(kw.toLowerCase()),
    );
  }

  static List<String> _decodeStrings(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is List) return decoded.map((e) => e.toString()).toList();
    } catch (_) {}
    return const [];
  }
}

@immutable
class SkillNodeView {
  const SkillNodeView({
    required this.node,
    required this.status,
    required this.bestValue,
    this.unlockedAt,
    this.masteredAt,
  });

  final SkillNodeItem node;
  final SkillNodeStatus status;
  final int bestValue;
  final DateTime? unlockedAt;
  final DateTime? masteredAt;

  double get progressRatio => node.targetValue <= 0
      ? 0.0
      : (bestValue / node.targetValue).clamp(0.0, 1.0);

  String get bestLabel => node.metricType == SkillMetricType.holdSeconds
      ? '${bestValue}s / ${node.targetValue}s'
      : '$bestValue / ${node.targetValue} reps';
}

@immutable
class SkillBranchView {
  const SkillBranchView({
    required this.discipline,
    required this.branchName,
    required this.nodes,
  });

  final String discipline;
  final String branchName;
  final List<SkillNodeView> nodes;

  int get masteredCount =>
      nodes.where((n) => n.status == SkillNodeStatus.mastered).length;
}

/// Emitted whenever a workout set achieves a skill target and auto-unlocks the
/// next progression node.
@immutable
class SkillUnlockEvent {
  const SkillUnlockEvent({
    required this.masteredNode,
    required this.achievedValue,
    this.newlyUnlockedNode,
  });

  final SkillNodeItem masteredNode;
  final int achievedValue;
  final SkillNodeItem? newlyUnlockedNode;

  String get headline => newlyUnlockedNode != null
      ? '${masteredNode.title} mastered → ${newlyUnlockedNode!.title} unlocked!'
      : '${masteredNode.title} mastered!';
}
