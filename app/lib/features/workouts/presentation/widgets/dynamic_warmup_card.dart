import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/editorial_primitives.dart';
import '../../domain/workout_models.dart';

@immutable
class WarmupMove {
  const WarmupMove({
    required this.name,
    required this.durationLabel,
    required this.cue,
  });

  final String name;
  final String durationLabel;
  final String cue;
}

/// Generates a 3-move (3-minute) dynamic warm-up matched to the session's
/// primary muscles so joints and prime movers are primed before Set 1.
abstract final class DynamicWarmupGenerator {
  static List<WarmupMove> buildForSession(List<ActiveExerciseBlock> blocks) {
    final muscles = blocks
        .expand((b) => b.exercise.primaryMuscles)
        .map((m) => m.toLowerCase())
        .toList();

    final hasLower = muscles.any(
      (m) =>
          m.contains('quad') ||
          m.contains('glute') ||
          m.contains('biceps femoris') ||
          m.contains('gastroc') ||
          m.contains('soleus'),
    );
    final hasPush = muscles.any(
      (m) =>
          m.contains('pectoralis') ||
          m.contains('deltoid') ||
          m.contains('triceps'),
    );
    final hasPull = muscles.any(
      (m) => m.contains('latissimus') || m.contains('rhomboid'),
    );

    final moves = <WarmupMove>[];
    if (hasLower) {
      moves.add(
        const WarmupMove(
          name: 'World\'s Greatest Stretch',
          durationLabel: '60s',
          cue: 'Lunge deep, drop inside elbow, then rotate chest skyward.',
        ),
      );
      moves.add(
        const WarmupMove(
          name: 'Deep Squat Pry & Hip Opener',
          durationLabel: '60s',
          cue: 'Sit tall in bottom squat, drive knees wide with elbows.',
        ),
      );
    }
    if (hasPush) {
      moves.add(
        const WarmupMove(
          name: 'Scapular Push-Up & Shoulder Circles',
          durationLabel: '60s',
          cue: 'Keep arms locked; protract and retract shoulder blades smoothly.',
        ),
      );
    }
    if (hasPull) {
      moves.add(
        const WarmupMove(
          name: 'Thoracic Open-Book & Band Pull-Aparts',
          durationLabel: '60s',
          cue: 'Open upper back cleanly and squeeze mid-back on every rep.',
        ),
      );
    }

    // Guarantee exactly 3 moves (3 minutes total).
    const fallbacks = [
      WarmupMove(
        name: 'Inchworm Walkout to Cobra',
        durationLabel: '60s',
        cue: 'Hinge hamstrings, walk hands to plank, mobilize hips & spine.',
      ),
      WarmupMove(
        name: 'Standing Hip Circles & Leg Swings',
        durationLabel: '60s',
        cue: 'Controlled rhythmic swings warming hip flexors and posterior chain.',
      ),
      WarmupMove(
        name: 'Athletic Pogo Hops & Torso Rotations',
        durationLabel: '60s',
        cue: 'Light bounces on balls of feet elevating core temp for Set 1.',
      ),
    ];

    for (final fb in fallbacks) {
      if (moves.length >= 3) break;
      if (!moves.any((m) => m.name == fb.name)) {
        moves.add(fb);
      }
    }

    return moves.take(3).toList();
  }
}

/// Optional collapsible 3-Minute Dynamic Warm-Up card displayed at the top of
/// the Active Workout Player.
class DynamicWarmupCard extends StatefulWidget {
  const DynamicWarmupCard({required this.blocks, super.key});

  final List<ActiveExerciseBlock> blocks;

  @override
  State<DynamicWarmupCard> createState() => _DynamicWarmupCardState();
}

class _DynamicWarmupCardState extends State<DynamicWarmupCard> {
  bool _expanded = false;
  final Set<int> _completedMoves = <int>{};

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final moves = DynamicWarmupGenerator.buildForSession(widget.blocks);
    final allDone = _completedMoves.length == moves.length;

    return EditorialCard(
      key: const Key('dynamic_warmup_card'),
      padding: const EdgeInsets.all(14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          InkWell(
            key: const Key('warmup_collapse_toggle'),
            borderRadius: BorderRadius.circular(12),
            onTap: () => setState(() => _expanded = !_expanded),
            child: Row(
              children: [
                Icon(
                  allDone
                      ? Icons.check_circle_rounded
                      : Icons.local_fire_department_rounded,
                  size: 18,
                  color: colors.accent,
                ),
                const SizedBox(width: 10),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        '3-Minute Dynamic Warm-Up',
                        style: textTheme.titleSmall,
                      ),
                      Text(
                        allDone
                            ? 'Warm-up complete · Joints primed for Set 1'
                            : '3 targeted 60s moves matched to today\'s muscles (${_completedMoves.length}/3)',
                        style: textTheme.bodySmall,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                Icon(
                  _expanded
                      ? Icons.keyboard_arrow_up_rounded
                      : Icons.keyboard_arrow_down_rounded,
                  color: colors.textSecondary,
                ),
              ],
            ),
          ),
          if (_expanded) ...[
            const Padding(
              padding: EdgeInsets.symmetric(vertical: 10),
              child: Divider(),
            ),
            for (var i = 0; i < moves.length; i++) ...[
              if (i > 0) const SizedBox(height: 8),
              InkWell(
                key: Key('warmup_move_$i'),
                borderRadius: BorderRadius.circular(12),
                onTap: () {
                  setState(() {
                    if (_completedMoves.contains(i)) {
                      _completedMoves.remove(i);
                    } else {
                      _completedMoves.add(i);
                    }
                  });
                },
                child: Container(
                  padding: const EdgeInsets.all(10),
                  decoration: BoxDecoration(
                    color: colors.canvas,
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: _completedMoves.contains(i)
                          ? colors.accent
                          : colors.hairline,
                    ),
                  ),
                  child: Row(
                    children: [
                      Icon(
                        _completedMoves.contains(i)
                            ? Icons.check_circle_rounded
                            : Icons.radio_button_unchecked_rounded,
                        size: 18,
                        color: _completedMoves.contains(i)
                            ? colors.accent
                            : colors.textSecondary,
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(moves[i].name, style: textTheme.titleSmall),
                            Text(moves[i].cue, style: textTheme.bodySmall),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),
                      SignalTag(label: moves[i].durationLabel, muted: true),
                    ],
                  ),
                ),
              ),
            ],
          ],
        ],
      ),
    );
  }
}
