import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/editorial_primitives.dart';
import '../../domain/workout_models.dart';

/// Lightweight 2-frame exercise demonstration modal using [AnimatedSwitcher]
/// looping between start & end position frames every 900ms, paired with
/// 3-line Kinetic Editorial form cues (Setup, Execution, Breathing).
class ExerciseDemoSheet extends StatefulWidget {
  const ExerciseDemoSheet({required this.exercise, super.key});

  final ExerciseItem exercise;

  @override
  State<ExerciseDemoSheet> createState() => _ExerciseDemoSheetState();
}

class _ExerciseDemoSheetState extends State<ExerciseDemoSheet> {
  Timer? _loopTimer;
  int _frameIndex = 0;
  bool _isPlaying = true;

  @override
  void initState() {
    super.initState();
    _startLoop();
  }

  @override
  void dispose() {
    _loopTimer?.cancel();
    super.dispose();
  }

  void _startLoop() {
    _loopTimer?.cancel();
    _loopTimer = Timer.periodic(const Duration(milliseconds: 900), (_) {
      if (!mounted || !_isPlaying) return;
      final count = widget.exercise.demoFrames.length;
      if (count < 2) return;
      setState(() {
        _frameIndex = (_frameIndex + 1) % count;
      });
    });
  }

  void _togglePlay() {
    setState(() => _isPlaying = !_isPlaying);
  }

  void _selectFrame(int index) {
    setState(() {
      _frameIndex = index;
      _isPlaying = false;
    });
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final frames = widget.exercise.demoFrames;
    final currentFrame = frames[_frameIndex % frames.length];
    final cues = widget.exercise.formCues;

    return SafeArea(
      key: const Key('exercise_demo_sheet'),
      top: false,
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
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
            Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Wrap(
                    spacing: 8,
                    runSpacing: 6,
                    children: [
                      SignalTag(label: widget.exercise.complexityTier.label),
                      SignalTag(
                        label: widget.exercise.primaryMuscleLabel,
                        muted: true,
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 8),
                IconButton(
                  key: const Key('close_demo_sheet_button'),
                  visualDensity: VisualDensity.compact,
                  onPressed: () => Navigator.of(context).pop(),
                  icon: Icon(Icons.close_rounded, color: colors.textSecondary),
                ),
              ],
            ),
            const SizedBox(height: 10),
            Text(widget.exercise.name, style: textTheme.headlineSmall),
            const SizedBox(height: 14),

            // 2-Frame Lightweight Demo Viewer driven by AnimatedSwitcher (900ms loop)
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xFF0A0A0A),
                borderRadius: BorderRadius.circular(18),
                border: Border.all(color: colors.hairline),
              ),
              clipBehavior: Clip.antiAlias,
              child: Column(
                children: [
                  SizedBox(
                    height: 196,
                    width: double.infinity,
                    child: AnimatedSwitcher(
                      key: const Key('demo_animated_switcher'),
                      duration: const Duration(milliseconds: 240),
                      child: _DemoFrameCanvas(
                        key: ValueKey(
                          'frame_${_frameIndex}_${currentFrame.phase}',
                        ),
                        exerciseName: widget.exercise.name,
                        frame: currentFrame,
                        frameIndex: _frameIndex,
                      ),
                    ),
                  ),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 14,
                      vertical: 10,
                    ),
                    decoration: const BoxDecoration(
                      color: Color(0xFF161716),
                      border: Border(top: BorderSide(color: Color(0xFF2A2C2A))),
                    ),
                    child: Row(
                      children: [
                        Expanded(
                          child: Text(
                            currentFrame.label,
                            key: const Key('demo_frame_label'),
                            maxLines: 1,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.labelSmall?.copyWith(
                              color: colors.accent,
                            ),
                          ),
                        ),
                        const SizedBox(width: 8),
                        for (var i = 0; i < frames.length.clamp(0, 2); i++) ...[
                          InkWell(
                            key: Key('demo_frame_$i'),
                            borderRadius: BorderRadius.circular(999),
                            onTap: () => _selectFrame(i),
                            child: Container(
                              margin: const EdgeInsets.only(right: 6),
                              padding: const EdgeInsets.symmetric(
                                horizontal: 10,
                                vertical: 4,
                              ),
                              decoration: BoxDecoration(
                                color: _frameIndex == i
                                    ? colors.accent
                                    : const Color(0xFF2A2C2A),
                                borderRadius: BorderRadius.circular(999),
                              ),
                              child: Text(
                                'F${i + 1}',
                                style: textTheme.labelSmall?.copyWith(
                                  color: _frameIndex == i
                                      ? colors.onAccent
                                      : const Color(0xFFFFFFFF),
                                ),
                              ),
                            ),
                          ),
                        ],
                        IconButton(
                          key: const Key('demo_play_pause_button'),
                          visualDensity: VisualDensity.compact,
                          constraints: const BoxConstraints(),
                          padding: const EdgeInsets.all(4),
                          onPressed: _togglePlay,
                          icon: Icon(
                            _isPlaying
                                ? Icons.pause_circle_outline_rounded
                                : Icons.play_circle_outline_rounded,
                            size: 20,
                            color: const Color(0xFFFFFFFF),
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),

            // 3-Line Form Cues: Setup, Execution, Breathing
            const TechnicalCalloutLine(
              index: '01',
              label: '3-Line Form Cues',
              trailing: 'Technique',
            ),
            const SizedBox(height: 12),
            EditorialCard(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _FormCueRow(
                    index: '01',
                    title: 'SETUP',
                    body: cues.setup,
                    bodyKey: const Key('form_cue_setup'),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 10),
                    child: Divider(),
                  ),
                  _FormCueRow(
                    index: '02',
                    title: 'EXECUTION',
                    body: cues.execution,
                    bodyKey: const Key('form_cue_execution'),
                  ),
                  const Padding(
                    padding: EdgeInsets.symmetric(vertical: 10),
                    child: Divider(),
                  ),
                  _FormCueRow(
                    index: '03',
                    title: 'BREATHING',
                    body: cues.breathing,
                    bodyKey: const Key('form_cue_breathing'),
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

class _FormCueRow extends StatelessWidget {
  const _FormCueRow({
    required this.index,
    required this.title,
    required this.body,
    this.bodyKey,
  });

  final String index;
  final String title;
  final String body;
  final Key? bodyKey;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;

    return Row(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          index,
          style: textTheme.labelSmall?.copyWith(color: colors.accent),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(title, style: textTheme.labelSmall),
              const SizedBox(height: 3),
              Text(body, key: bodyKey, style: textTheme.bodyMedium),
            ],
          ),
        ),
      ],
    );
  }
}

class _DemoFrameCanvas extends StatelessWidget {
  const _DemoFrameCanvas({
    required this.exerciseName,
    required this.frame,
    required this.frameIndex,
    super.key,
  });

  final String exerciseName;
  final ExerciseDemoFrame frame;
  final int frameIndex;

  static const String _freeExerciseDbBase =
      'https://raw.githubusercontent.com/yuhonas/free-exercise-db/main/exercises/';

  static String _resolvePhotoUrl(
    String name,
    ExerciseDemoFrame frame,
    int index,
  ) {
    if (frame.imageUrl != null && frame.imageUrl!.isNotEmpty) {
      return frame.imageUrl!;
    }
    final lower = name.toLowerCase();
    final frameFile = index % 2 == 0 ? '0.jpg' : '1.jpg';
    final folder = switch (lower) {
      _ when lower.contains('incline dumbbell') => 'Incline_Dumbbell_Press',
      _ when lower.contains('bench press') =>
        'Barbell_Bench_Press_-_Medium_Grip',
      _ when lower.contains('pec deck') || lower.contains('cable fly') =>
        'Butterfly',
      _ when lower.contains('lat pulldown') => 'Wide-Grip_Lat_Pulldown',
      _ when lower.contains('seated cable row') => 'Seated_Cable_Rows',
      _ when lower.contains('romanian deadlift') => 'Romanian_Deadlift',
      _ when lower.contains('goblet squat') => 'Goblet_Squat',
      _ when lower.contains('bulgarian split') => 'Single_Leg_Push-off',
      _ when lower.contains('back squat') || lower.contains('leg press') =>
        'Barbell_Squat',
      _ when lower.contains('leg curl') => 'Seated_Leg_Curl',
      _ when lower.contains('shoulder press') => 'Dumbbell_Shoulder_Press',
      _ when lower.contains('lateral raise') => 'Side_Lateral_Raise',
      _ when lower.contains('ez-bar curl') || lower.contains('bicep') =>
        'EZ-Bar_Curl',
      _ when lower.contains('tricep') || lower.contains('pushdown') =>
        'Triceps_Pushdown',
      _ when lower.contains('diamond push-up') => 'Close-Grip_Push-Up',
      _ when lower.contains('pike push-up') => 'Pike_Push_Press',
      _ when lower.contains('push-up') => 'Pushups',
      _ when lower.contains('chin-up') => 'Chin-Up',
      _ when lower.contains('pull-up') => 'Pullups',
      _ when lower.contains('inverted') => 'Inverted_Row',
      _ when lower.contains('dip') => 'Dips_-_Chest_Version',
      _ when lower.contains('hanging leg raise') => 'Hanging_Leg_Raise',
      _ when lower.contains('hollow') || lower.contains('l-sit') => 'Plank',
      _ when lower.contains('glute bridge') => 'Barbell_Glute_Bridge',
      _ when lower.contains('kettlebell swing') => 'One-Arm_Kettlebell_Swings',
      _ when lower.contains('box jump') => 'Front_Box_Jump',
      _ when lower.contains('woodchopper') => 'Standing_Cable_Wood_Chop',
      _ when lower.contains('shadowbox') => 'Shadow_Boxing',
      _ when lower.contains('heavy bag') => 'Heavy_Bag_Thrust',
      _ when lower.contains('jump rope') => 'Rope_Jumping',
      _ => 'Pushups',
    };
    return '$_freeExerciseDbBase$folder/$frameFile';
  }

  @override
  Widget build(BuildContext context) {
    final url = _resolvePhotoUrl(exerciseName, frame, frameIndex);
    return CachedNetworkImage(
      imageUrl: url,
      fit: BoxFit.cover,
      width: double.infinity,
      height: double.infinity,
      placeholder: (_, _) =>
          _OfflineDemoPlaceholder(label: frame.label, isLoading: true),
      errorWidget: (_, _, _) =>
          _OfflineDemoPlaceholder(label: frame.label, isLoading: false),
    );
  }
}

class _OfflineDemoPlaceholder extends StatelessWidget {
  const _OfflineDemoPlaceholder({required this.label, required this.isLoading});

  final String label;
  final bool isLoading;

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    return Container(
      color: const Color(0xFF111211),
      alignment: Alignment.center,
      padding: const EdgeInsets.all(16),
      child: Column(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(
            isLoading
                ? Icons.motion_photos_on_rounded
                : Icons.fitness_center_rounded,
            size: 32,
            color: colors.accent,
          ),
          const SizedBox(height: 8),
          Text(
            label,
            textAlign: TextAlign.center,
            style: textTheme.labelSmall?.copyWith(
              color: const Color(0xFFDADCD9),
            ),
          ),
        ],
      ),
    );
  }
}
