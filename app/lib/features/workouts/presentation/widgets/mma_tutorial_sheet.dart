import 'dart:async';
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../../core/database/app_database.dart';
import '../../../../core/theme/app_theme.dart';
import '../../application/workout_timers_controller.dart';

/// Opens the Kinetic Editorial MMA Technique Tutorial detail sheet.
Future<void> showMmaTutorialSheet(
  BuildContext context,
  CachedMmaTutorial tutorial,
) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    backgroundColor: Colors.transparent,
    builder: (context) => MmaTutorialDetailSheet(tutorial: tutorial),
  );
}

class MmaTutorialDetailSheet extends ConsumerStatefulWidget {
  const MmaTutorialDetailSheet({super.key, required this.tutorial});

  final CachedMmaTutorial tutorial;

  @override
  ConsumerState<MmaTutorialDetailSheet> createState() =>
      _MmaTutorialDetailSheetState();
}

class _MmaTutorialDetailSheetState
    extends ConsumerState<MmaTutorialDetailSheet> {
  late final List<Map<String, dynamic>> _frames;
  late final List<String> _steps;
  late final List<String> _mistakes;

  int _frameIndex = 0;
  bool _isPlaying = true;
  bool _slowMotion = false;
  Timer? _timer;

  @override
  void initState() {
    super.initState();
    _frames = _decodeFrames(widget.tutorial.demoFramesJson);
    _steps = _decodeStringList(widget.tutorial.stepByStepJson);
    _mistakes = _decodeStringList(widget.tutorial.commonMistakesJson);
    _startTicker();
  }

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  void _startTicker() {
    _timer?.cancel();
    if (!_isPlaying || _frames.length <= 1) return;
    final interval = Duration(milliseconds: _slowMotion ? 2600 : 1400);
    _timer = Timer.periodic(interval, (_) {
      if (!mounted) return;
      setState(() {
        _frameIndex = (_frameIndex + 1) % _frames.length;
      });
    });
  }

  List<Map<String, dynamic>> _decodeFrames(String raw) {
    try {
      final decoded = jsonDecode(raw) as List<dynamic>;
      return decoded
          .map((e) => Map<String, dynamic>.from(e as Map))
          .toList(growable: false);
    } catch (_) {
      return const [
        {
          'phase': 'STANCE',
          'label': '01 // FIGHT STANCE',
          'cue': 'Balanced base, hands high, chin tucked.',
        },
        {
          'phase': 'EXECUTION',
          'label': '02 // IMPACT',
          'cue': 'Drive through hips and snap back to guard.',
        },
      ];
    }
  }

  List<String> _decodeStringList(String raw) {
    try {
      return (jsonDecode(raw) as List<dynamic>)
          .map((e) => e.toString())
          .toList(growable: false);
    } catch (_) {
      return const [];
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final frame = _frames[_frameIndex % _frames.length];
    final phase = (frame['phase'] ?? 'STANCE').toString();
    final label = (frame['label'] ?? '01 // PHASE').toString();
    final cue = (frame['cue'] ?? widget.tutorial.stanceNotes).toString();

    return Container(
      decoration: BoxDecoration(
        color: colors.surface,
        borderRadius: const BorderRadius.vertical(top: Radius.circular(24)),
        border: Border.all(color: colors.hairline),
      ),
      child: DraggableScrollableSheet(
        expand: false,
        initialChildSize: 0.88,
        minChildSize: 0.55,
        maxChildSize: 0.96,
        builder: (context, scrollController) {
          return ListView(
            controller: scrollController,
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            children: [
              Center(
                child: Container(
                  width: 44,
                  height: 4,
                  decoration: BoxDecoration(
                    color: colors.hairline,
                    borderRadius: BorderRadius.circular(999),
                  ),
                ),
              ),
              const SizedBox(height: 14),
              Row(
                children: [
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 8,
                      vertical: 4,
                    ),
                    decoration: BoxDecoration(
                      color: colors.accent.withValues(alpha: 0.14),
                      borderRadius: BorderRadius.circular(6),
                    ),
                    child: Text(
                      '${widget.tutorial.category.toUpperCase()} · ${widget.tutorial.difficulty.toUpperCase()}',
                      style: textTheme.labelSmall?.copyWith(
                        color: colors.accent,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                  const Spacer(),
                  IconButton(
                    onPressed: () => Navigator.of(context).pop(),
                    icon: const Icon(Icons.close_rounded),
                  ),
                ],
              ),
              Text(
                widget.tutorial.title,
                style: textTheme.headlineSmall?.copyWith(
                  fontWeight: FontWeight.w800,
                ),
              ),
              if (widget.tutorial.stanceNotes.isNotEmpty) ...[
                const SizedBox(height: 4),
                Text(
                  widget.tutorial.stanceNotes,
                  style: textTheme.bodySmall?.copyWith(
                    color: colors.textSecondary,
                  ),
                ),
              ],
              const SizedBox(height: 16),

              // Visual Frame Player
              Container(
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: Theme.of(context).scaffoldBackgroundColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: colors.hairline),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    AnimatedSwitcher(
                      duration: Duration(
                        milliseconds: _slowMotion ? 500 : 260,
                      ),
                      child: Container(
                        key: ValueKey('frame_$_frameIndex'),
                        width: double.infinity,
                        padding: const EdgeInsets.all(16),
                        decoration: BoxDecoration(
                          color: colors.surface,
                          borderRadius: BorderRadius.circular(12),
                          border: Border.all(
                            color: colors.accent.withValues(alpha: 0.45),
                          ),
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Row(
                              children: [
                                Icon(
                                  Icons.sports_mma_rounded,
                                  color: colors.accent,
                                  size: 20,
                                ),
                                const SizedBox(width: 8),
                                Text(
                                  label,
                                  style: textTheme.labelLarge?.copyWith(
                                    color: colors.accent,
                                    fontWeight: FontWeight.w800,
                                  ),
                                ),
                                const Spacer(),
                                Text(
                                  phase,
                                  style: textTheme.labelSmall?.copyWith(
                                    color: colors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                            const SizedBox(height: 10),
                            Text(
                              cue,
                              style: textTheme.bodyMedium?.copyWith(
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                    const SizedBox(height: 12),
                    Row(
                      children: [
                        IconButton.filledTonal(
                          onPressed: () {
                            setState(() => _isPlaying = !_isPlaying);
                            _startTicker();
                          },
                          icon: Icon(
                            _isPlaying
                                ? Icons.pause_rounded
                                : Icons.play_arrow_rounded,
                          ),
                        ),
                        const SizedBox(width: 8),
                        FilterChip(
                          label: Text(_slowMotion ? '0.5x Slow-Mo' : '1x Speed'),
                          selected: _slowMotion,
                          onSelected: (val) {
                            setState(() => _slowMotion = val);
                            _startTicker();
                          },
                        ),
                        const Spacer(),
                        Text(
                          '${_frameIndex + 1}/${_frames.length}',
                          style: textTheme.labelSmall?.copyWith(
                            color: colors.textSecondary,
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),

              // Numbered Step-by-Step Breakdown
              Text(
                'STEP-BY-STEP BREAKDOWN',
                style: textTheme.labelSmall?.copyWith(
                  color: colors.textSecondary,
                  letterSpacing: 1.2,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 8),
              ..._steps.asMap().entries.map((entry) {
                final numStr = (entry.key + 1).toString().padLeft(2, '0');
                return Padding(
                  padding: const EdgeInsets.only(bottom: 8),
                  child: Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Container(
                        width: 28,
                        height: 24,
                        alignment: Alignment.center,
                        decoration: BoxDecoration(
                          color: colors.accent.withValues(alpha: 0.14),
                          borderRadius: BorderRadius.circular(6),
                        ),
                        child: Text(
                          numStr,
                          style: textTheme.labelSmall?.copyWith(
                            color: colors.accent,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: Text(
                          entry.value,
                          style: textTheme.bodyMedium,
                        ),
                      ),
                    ],
                  ),
                );
              }),
              const SizedBox(height: 14),

              // Avoid These Mistakes callout box
              if (_mistakes.isNotEmpty)
                Container(
                  padding: const EdgeInsets.all(14),
                  decoration: BoxDecoration(
                    color: colors.warning.withValues(alpha: 0.10),
                    borderRadius: BorderRadius.circular(12),
                    border: Border.all(
                      color: colors.warning.withValues(alpha: 0.45),
                    ),
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Icon(
                            Icons.warning_amber_rounded,
                            color: colors.warning,
                            size: 18,
                          ),
                          const SizedBox(width: 6),
                          Text(
                            'AVOID THESE MISTAKES',
                            style: textTheme.labelSmall?.copyWith(
                              color: colors.warning,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 8),
                      ..._mistakes.map(
                        (m) => Padding(
                          padding: const EdgeInsets.only(bottom: 4),
                          child: Text(
                            '• $m',
                            style: textTheme.bodySmall,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              const SizedBox(height: 20),

              // Primary Signal Green CTA
              FilledButton.icon(
                style: FilledButton.styleFrom(
                  backgroundColor: colors.accent,
                  foregroundColor: Colors.black,
                  padding: const EdgeInsets.symmetric(vertical: 14),
                ),
                onPressed: () {
                  ref
                      .read(workoutTimersProvider.notifier)
                      .startCustomRound(
                        durationSeconds: 180,
                        drillName: widget.tutorial.title,
                      );
                  Navigator.of(context).pop();
                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        'Round Timer started: ${widget.tutorial.title} (3:00)',
                      ),
                    ),
                  );
                },
                icon: const Icon(Icons.timer_rounded),
                label: Text(
                  'Practice in Round Timer · ${widget.tutorial.recommendedDrill}',
                  style: const TextStyle(fontWeight: FontWeight.w800),
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
