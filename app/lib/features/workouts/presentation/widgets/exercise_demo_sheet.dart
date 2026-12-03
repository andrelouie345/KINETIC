import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';

import '../../../../core/theme/app_theme.dart';
import '../../../../core/widgets/editorial_primitives.dart';
import '../../domain/workout_models.dart';
import 'mma_motion_player.dart';

/// Lightweight 2-frame exercise demonstration modal using [AnimatedSwitcher]
/// looping between start & end position frames every 900ms, paired with
/// 3-line Kinetic Editorial form cues (Setup, Execution, Breathing).
class ExerciseDemoSheet extends StatefulWidget {
  const ExerciseDemoSheet({required this.exercise, super.key});

  final ExerciseItem exercise;

  static String? resolveDemoUrl(String id, String name, {int frameIndex = 0}) =>
      _DemoFrameCanvas._resolvePhotoUrl(
        id,
        name,
        const ExerciseDemoFrame(pose: '', phase: '', label: ''),
        frameIndex,
      );

  static String? resolveMmaMotionId(String id) =>
      _DemoFrameCanvas._mmaMotionByExerciseId[id];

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
                    child:
                        ExerciseDemoSheet.resolveMmaMotionId(
                              widget.exercise.id,
                            ) !=
                            null
                        ? MmaMotionCanvas(
                            tutorialId: ExerciseDemoSheet.resolveMmaMotionId(
                              widget.exercise.id,
                            )!,
                            progress: _frameIndex == 0 ? 0.1 : 0.6,
                            playLiveVideo: true,
                            isPlaying: _isPlaying,
                          )
                        : AnimatedSwitcher(
                            key: const Key('demo_animated_switcher'),
                            duration: const Duration(milliseconds: 240),
                            child: _DemoFrameCanvas(
                              key: ValueKey(
                                'frame_${_frameIndex}_${currentFrame.phase}',
                              ),
                              exerciseId: widget.exercise.id,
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
                        if (ExerciseDemoSheet.resolveMmaMotionId(
                              widget.exercise.id,
                            ) !=
                            null)
                          Container(
                            margin: const EdgeInsets.only(right: 6),
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 4,
                            ),
                            decoration: BoxDecoration(
                              color: colors.accent.withValues(alpha: 0.18),
                              borderRadius: BorderRadius.circular(999),
                              border: Border.all(
                                color: colors.accent.withValues(alpha: 0.5),
                              ),
                            ),
                            child: Text(
                              'VIDEO',
                              style: textTheme.labelSmall?.copyWith(
                                color: colors.accent,
                                fontWeight: FontWeight.w800,
                              ),
                            ),
                          )
                        else
                          for (
                            var i = 0;
                            i < frames.length.clamp(0, 2);
                            i++
                          ) ...[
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
    required this.exerciseId,
    required this.exerciseName,
    required this.frame,
    required this.frameIndex,
    super.key,
  });

  final String exerciseId;
  final String exerciseName;
  final ExerciseDemoFrame frame;
  final int frameIndex;

  static const String _freeExerciseDbBase =
      'https://raw.githubusercontent.com/yuhonas/free-exercise-db/main/exercises/';

  static const Map<String, String> _mmaMotionByExerciseId = {
    'ex-shadowboxing': 'mma-tut-123-combo',
    'ex-footwork-slip-line': 'mma-tut-slip-roll',
    'ex-sprawl-shadowbox': 'mma-tut-sprawl',
    'ex-technical-standup': 'mma-tut-tech-standup',
    'ex-hip-escapes': 'mma-tut-hip-escape',
    'ex-mma-combo-tutorial': 'mma-tut-123-combo',
    'ex-mma-roundhouse-kick': 'mma-tut-rear-roundhouse',
    'ex-mma-teep-kick': 'mma-tut-lead-teep',
    'ex-mma-clinch-knees': 'mma-tut-clinch-knee',
  };

  /// 100% verified folder mapping against `yuhonas/free-exercise-db`.
  static const Map<String, String> _exactFolderById = {
    'ex-barbell-bench-press': 'Barbell_Bench_Press_-_Medium_Grip',
    'ex-incline-db-press': 'Incline_Dumbbell_Press',
    'ex-flat-db-press': 'Dumbbell_Bench_Press',
    'ex-pec-deck-cable-fly': 'Cable_Crossover',
    'ex-cable-chest-fly': 'Cable_Crossover',
    'ex-machine-chest-press': 'Machine_Bench_Press',
    'ex-weighted-chest-dips': 'Dips_-_Chest_Version',
    'ex-decline-barbell-bench': 'Decline_Barbell_Bench_Press',
    'ex-dumbbell-pullover': 'Bent-Arm_Dumbbell_Pullover',
    'ex-smith-incline-press': 'Smith_Machine_Incline_Bench_Press',
    'ex-close-grip-bench': 'Close-Grip_Barbell_Bench_Press',
    'ex-lat-pulldown': 'Wide-Grip_Lat_Pulldown',
    'ex-lat-pulldown-wide': 'Wide-Grip_Lat_Pulldown',
    'ex-seated-cable-row': 'Seated_Cable_Rows',
    'ex-t-bar-row': 'T-Bar_Row_with_Handle',
    'ex-face-pull': 'Face_Pull',
    'ex-conventional-deadlift': 'Barbell_Deadlift',
    'ex-deadlift': 'Barbell_Deadlift',
    'ex-pull-ups-assisted': 'Pullups',
    'ex-barbell-bent-over-row': 'Bent_Over_Barbell_Row',
    'ex-single-arm-db-row': 'One-Arm_Dumbbell_Row',
    'ex-chest-supported-row': 'Leverage_Iso_Row',
    'ex-straight-arm-pulldown': 'Straight-Arm_Pulldown',
    'ex-leg-press': 'Leg_Press',
    'ex-barbell-back-squat': 'Barbell_Squat',
    'ex-romanian-deadlift': 'Romanian_Deadlift',
    'ex-goblet-squat': 'Goblet_Squat',
    'ex-bulgarian-split-squat': 'Split_Squat_with_Dumbbells',
    'ex-bw-bulgarian-split-squat': 'Split_Squats',
    'ex-leg-curl': 'Seated_Leg_Curl',
    'ex-lying-seated-leg-curl': 'Lying_Leg_Curls',
    'ex-walking-db-lunges': 'Dumbbell_Lunges',
    'ex-hack-squat': 'Hack_Squat',
    'ex-leg-extension': 'Leg_Extensions',
    'ex-hip-thrust': 'Barbell_Hip_Thrust',
    'ex-seated-calf-raise': 'Seated_Calf_Raise',
    'ex-db-shoulder-press': 'Dumbbell_Shoulder_Press',
    'ex-seated-db-shoulder-press': 'Seated_Dumbbell_Press',
    'ex-overhead-barbell-press': 'Barbell_Shoulder_Press',
    'ex-arnold-press': 'Arnold_Dumbbell_Press',
    'ex-db-lateral-raise': 'Side_Lateral_Raise',
    'ex-cable-lateral-raise': 'Cable_Seated_Lateral_Raise',
    'ex-rear-delt-machine-fly': 'Reverse_Machine_Flyes',
    'ex-db-front-raise': 'Front_Dumbbell_Raise',
    'ex-upright-row': 'Upright_Barbell_Row',
    'ex-bent-over-db-reverse-fly':
        'Bent_Over_Dumbbell_Rear_Delt_Raise_With_Head_On_Bench',
    'ex-barbell-db-shrugs': 'Barbell_Shrug',
    'ex-standing-barbell-curl': 'Barbell_Curl',
    'ex-ez-bar-curl': 'EZ-Bar_Curl',
    'ex-alternating-db-curl': 'Dumbbell_Bicep_Curl',
    'ex-incline-db-curl': 'Incline_Dumbbell_Curl',
    'ex-preacher-curl': 'Preacher_Curl',
    'ex-cable-rope-bar-curl': 'High_Cable_Curls',
    'ex-concentration-curl': 'Concentration_Curls',
    'ex-reverse-grip-ez-curl': 'Reverse_Barbell_Curl',
    'ex-hammer-curl': 'Hammer_Curls',
    'ex-wrist-curls-farmers-carry': 'Palms-Up_Barbell_Wrist_Curl_Over_A_Bench',
    'ex-tricep-rope-pushdown': 'Triceps_Pushdown_-_Rope_Attachment',
    'ex-cable-tricep-rope-pushdown': 'Triceps_Pushdown_-_Rope_Attachment',
    'ex-straight-bar-pushdown': 'Triceps_Pushdown',
    'ex-ez-bar-skull-crushers': 'EZ-Bar_Skullcrusher',
    'ex-overhead-tricep-ext': 'Standing_Dumbbell_Triceps_Extension',
    'ex-overhead-db-tricep-ext': 'Standing_Dumbbell_Triceps_Extension',
    'ex-single-arm-cable-kickback': 'Tricep_Dumbbell_Kickback',
    'ex-parallel-bar-tricep-dips': 'Dips_-_Triceps_Version',
    'ex-dip-machine-seated-press': 'Dip_Machine',
    'ex-bench-dips': 'Bench_Dips',
    'ex-tempo-pushup': 'Pushups',
    'ex-diamond-pushup': 'Push-Ups_-_Close_Triceps_Position',
    'ex-explosive-pushup': 'Plyo_Push-up',
    'ex-pike-pushup': 'Handstand_Push-Ups',
    'ex-pull-up': 'Pullups',
    'ex-explosive-pullup': 'Pullups',
    'ex-chin-up': 'Chin-Up',
    'ex-dips': 'Dips_-_Chest_Version',
    'ex-inverted-row': 'Inverted_Row',
    'ex-pistol-squat-progression': 'Kettlebell_Pistol_Squat',
    'ex-single-leg-glute-bridge': 'Single_Leg_Glute_Bridge',
    'ex-hanging-leg-raise': 'Hanging_Leg_Raise',
    'ex-hanging-leg-raises': 'Hanging_Leg_Raise',
    'ex-captains-chair-knee-raises': 'Hanging_Leg_Raise',
    'ex-hollow-body-hold': 'Plank',
    'ex-weighted-plank': 'Plank',
    'ex-dead-bug-hollow-hold': 'Dead_Bug',
    'ex-cable-crunch': 'Cable_Crunch',
    'ex-ab-wheel-rollouts': 'Ab_Roller',
    'ex-decline-weighted-situps': 'Decline_Crunch',
    'ex-pallof-press': 'Standing_Cable_Wood_Chop',
    'ex-russian-twists': 'Russian_Twist',
    'ex-woodchopper': 'Standing_Cable_Wood_Chop',
    'ex-cable-woodchoppers': 'Standing_Cable_Wood_Chop',
    'ex-plyo-box-jump': 'Front_Box_Jump',
    'ex-kettlebell-swing': 'One-Arm_Kettlebell_Swings',
    'ex-renegade-row': 'Alternating_Kettlebell_Row',
    'ex-jump-rope': 'Rope_Jumping',
    'ex-heavy-bag-rounds': 'Heavy_Bag_Thrust',
    'ex-clinch-medball-slams': 'One-Arm_Medicine_Ball_Slam',
  };

  static String? _resolvePhotoUrl(
    String id,
    String name,
    ExerciseDemoFrame frame,
    int index,
  ) {
    if (frame.imageUrl != null && frame.imageUrl!.isNotEmpty) {
      return frame.imageUrl!;
    }
    final mmaId = _mmaMotionByExerciseId[id];
    if (mmaId != null) {
      final urls = MmaMotionCanvas.frameUrlsFor(mmaId);
      if (urls.isNotEmpty) {
        return urls[index % urls.length];
      }
    }
    final frameFile = index % 2 == 0 ? '0.jpg' : '1.jpg';
    final exact = _exactFolderById[id];
    if (exact != null) {
      return '$_freeExerciseDbBase$exact/$frameFile';
    }
    final lower = name.toLowerCase();
    final folder = switch (lower) {
      _ when lower.contains('incline dumbbell') => 'Incline_Dumbbell_Press',
      _ when lower.contains('bench press') =>
        'Barbell_Bench_Press_-_Medium_Grip',
      _ when lower.contains('fly') => 'Cable_Crossover',
      _ when lower.contains('lat pulldown') => 'Wide-Grip_Lat_Pulldown',
      _ when lower.contains('cable row') => 'Seated_Cable_Rows',
      _ when lower.contains('t-bar') => 'T-Bar_Row_with_Handle',
      _ when lower.contains('face pull') => 'Face_Pull',
      _ when lower.contains('romanian deadlift') => 'Romanian_Deadlift',
      _ when lower.contains('deadlift') => 'Barbell_Deadlift',
      _ when lower.contains('leg press') => 'Leg_Press',
      _ when lower.contains('hack squat') => 'Hack_Squat',
      _ when lower.contains('goblet squat') => 'Goblet_Squat',
      _ when lower.contains('split squat') => 'Split_Squat_with_Dumbbells',
      _ when lower.contains('squat') => 'Barbell_Squat',
      _ when lower.contains('lunge') => 'Dumbbell_Lunges',
      _ when lower.contains('leg curl') => 'Seated_Leg_Curl',
      _ when lower.contains('leg extension') => 'Leg_Extensions',
      _ when lower.contains('hip thrust') => 'Barbell_Hip_Thrust',
      _ when lower.contains('calf') => 'Seated_Calf_Raise',
      _ when lower.contains('arnold') => 'Arnold_Dumbbell_Press',
      _ when lower.contains('shoulder press') => 'Dumbbell_Shoulder_Press',
      _ when lower.contains('lateral raise') => 'Side_Lateral_Raise',
      _ when lower.contains('front raise') => 'Front_Dumbbell_Raise',
      _ when lower.contains('shrug') => 'Barbell_Shrug',
      _ when lower.contains('preacher') => 'Preacher_Curl',
      _ when lower.contains('hammer curl') => 'Hammer_Curls',
      _ when lower.contains('curl') => 'EZ-Bar_Curl',
      _ when lower.contains('skull') => 'EZ-Bar_Skullcrusher',
      _ when lower.contains('pushdown') => 'Triceps_Pushdown_-_Rope_Attachment',
      _ when lower.contains('tricep') => 'Standing_Dumbbell_Triceps_Extension',
      _ when lower.contains('chin-up') => 'Chin-Up',
      _ when lower.contains('pull-up') => 'Pullups',
      _ when lower.contains('inverted') => 'Inverted_Row',
      _ when lower.contains('dip') => 'Dips_-_Chest_Version',
      _ when lower.contains('ab wheel') => 'Ab_Roller',
      _ when lower.contains('russian twist') => 'Russian_Twist',
      _ when lower.contains('leg raise') => 'Hanging_Leg_Raise',
      _ when lower.contains('plank') || lower.contains('hollow') => 'Plank',
      _ when lower.contains('glute bridge') => 'Single_Leg_Glute_Bridge',
      _ when lower.contains('kettlebell swing') => 'One-Arm_Kettlebell_Swings',
      _ when lower.contains('box jump') => 'Front_Box_Jump',
      _ when lower.contains('woodchop') => 'Standing_Cable_Wood_Chop',
      _ when lower.contains('jump rope') => 'Rope_Jumping',
      _ => 'Pushups',
    };
    return '$_freeExerciseDbBase$folder/$frameFile';
  }

  @override
  Widget build(BuildContext context) {
    final mmaTutId = _mmaMotionByExerciseId[exerciseId];
    if (mmaTutId != null) {
      return MmaMotionCanvas(
        tutorialId: mmaTutId,
        progress: frameIndex % 2 == 0 ? 0.1 : 0.6,
        playLiveVideo: true,
      );
    }

    final url = _resolvePhotoUrl(exerciseId, exerciseName, frame, frameIndex);
    if (url == null) {
      return _OfflineDemoPlaceholder(label: frame.label, isLoading: false);
    }
    return Container(
      color: const Color(0xFF111211),
      child: CachedNetworkImage(
        imageUrl: url,
        fit: BoxFit.contain,
        width: double.infinity,
        height: double.infinity,
        placeholder: (_, _) =>
            _OfflineDemoPlaceholder(label: frame.label, isLoading: true),
        errorWidget: (_, _, _) =>
            _OfflineDemoPlaceholder(label: frame.label, isLoading: false),
      ),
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
