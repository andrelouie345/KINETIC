import 'dart:math' as math;

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:video_player/video_player.dart';

import '../../../../core/theme/app_theme.dart';

/// Real continuous MP4/WebM demonstration video + poster asset for an MMA skill.
@immutable
class MmaDemoVideoSpec {
  const MmaDemoVideoSpec({required this.videoUrl, required this.posterUrl});

  final String videoUrl;
  final String posterUrl;
}

bool _isWidgetTestBinding() =>
    WidgetsBinding.instance.runtimeType.toString().contains('Test');

/// Interactive continuous-playback MMA video demonstration player for every
/// technique in [LocalSeedData.mmaTutorials].
class MmaMotionPlayer extends StatefulWidget {
  const MmaMotionPlayer({
    required this.tutorialId,
    required this.frames,
    required this.onFrameIndexChanged,
    super.key,
  });

  final String tutorialId;
  final List<Map<String, dynamic>> frames;
  final ValueChanged<int> onFrameIndexChanged;

  @override
  State<MmaMotionPlayer> createState() => _MmaMotionPlayerState();
}

class _MmaMotionPlayerState extends State<MmaMotionPlayer> {
  VideoPlayerController? _controller;
  bool _videoReady = false;
  bool _videoFailed = false;
  double _progress = 0.0;
  bool _isPlaying = true;
  double _speedMultiplier = 1.0;
  int _lastReportedFrame = 0;

  @override
  void initState() {
    super.initState();
    _initVideo();
  }

  @override
  void didUpdateWidget(covariant MmaMotionPlayer oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.tutorialId != widget.tutorialId) {
      _disposeController();
      _initVideo();
    }
  }

  @override
  void dispose() {
    _disposeController();
    super.dispose();
  }

  void _disposeController() {
    final old = _controller;
    _controller = null;
    if (old != null) {
      old.removeListener(_onVideoTick);
      old.dispose();
    }
  }

  Future<void> _initVideo() async {
    _videoReady = false;
    _videoFailed = false;
    _progress = 0.0;

    if (_isWidgetTestBinding()) {
      return;
    }

    final spec = MmaMotionCanvas.videoSpecFor(widget.tutorialId);
    final ctrl = VideoPlayerController.networkUrl(Uri.parse(spec.videoUrl));
    _controller = ctrl;
    ctrl.addListener(_onVideoTick);
    if (mounted) {
      setState(() {});
    }

    try {
      await ctrl.initialize();
      if (!mounted || _controller != ctrl) return;
      await ctrl.setVolume(0.0);
      await ctrl.setLooping(true);
      await ctrl.setPlaybackSpeed(_speedMultiplier);
      if (mounted && _controller == ctrl) {
        setState(() => _videoReady = true);
        WidgetsBinding.instance.addPostFrameCallback((_) async {
          if (!mounted || _controller != ctrl) return;
          if (_isPlaying) {
            try {
              await ctrl.setVolume(0.0);
              await ctrl.play();
            } catch (_) {
              if (mounted && _controller == ctrl) {
                setState(() => _isPlaying = false);
              }
            }
          }
        });
      }
    } catch (_) {
      if (mounted && _controller == ctrl) {
        setState(() => _videoFailed = true);
      }
    }
  }

  void _onVideoTick() {
    final ctrl = _controller;
    if (!mounted || ctrl == null || !ctrl.value.isInitialized) return;
    final totalMs = ctrl.value.duration.inMilliseconds;
    if (totalMs <= 0) return;
    final posMs = ctrl.value.position.inMilliseconds;
    final nextProgress = (posMs / totalMs).clamp(0.0, 1.0);
    final mappedIdx = _frameIndexForProgress(nextProgress);
    if ((nextProgress - _progress).abs() >= 0.015 ||
        mappedIdx != _lastReportedFrame) {
      setState(() => _progress = nextProgress);
      if (mappedIdx != _lastReportedFrame) {
        _lastReportedFrame = mappedIdx;
        widget.onFrameIndexChanged(mappedIdx);
      }
    }
  }

  int _frameIndexForProgress(double p) {
    final len = widget.frames.length;
    if (len <= 1) return 0;
    return (p * len).floor().clamp(0, len - 1);
  }

  Future<void> _togglePlayPause() async {
    final nextPlaying = !_isPlaying;
    setState(() => _isPlaying = nextPlaying);
    if (_videoFailed || _controller == null) {
      if (nextPlaying) {
        await _initVideo();
      }
      return;
    }
    final ctrl = _controller!;
    if (ctrl.value.isInitialized) {
      if (nextPlaying) {
        await ctrl.setVolume(0.0);
        await ctrl.play();
      } else {
        await ctrl.pause();
      }
    }
  }

  Future<void> _scrubTo(double val) async {
    final clamped = val.clamp(0.0, 1.0);
    setState(() {
      _isPlaying = false;
      _progress = clamped;
    });
    final mapped = _frameIndexForProgress(clamped);
    if (mapped != _lastReportedFrame) {
      _lastReportedFrame = mapped;
    }
    widget.onFrameIndexChanged(mapped);

    final ctrl = _controller;
    if (ctrl != null && ctrl.value.isInitialized) {
      final totalMs = ctrl.value.duration.inMilliseconds;
      await ctrl.pause();
      if (totalMs > 0) {
        await ctrl.seekTo(Duration(milliseconds: (totalMs * clamped).round()));
      }
    }
  }

  Future<void> _jumpToFrame(int index) async {
    final len = math.max(1, widget.frames.length);
    final target = (index / len).clamp(0.0, 0.96);
    setState(() {
      _progress = target;
      _lastReportedFrame = index;
    });
    widget.onFrameIndexChanged(index);

    final ctrl = _controller;
    if (ctrl != null && ctrl.value.isInitialized) {
      final totalMs = ctrl.value.duration.inMilliseconds;
      if (totalMs > 0) {
        await ctrl.seekTo(Duration(milliseconds: (totalMs * target).round()));
      }
    }
  }

  Future<void> _cycleSpeed() async {
    final nextSpeed = _speedMultiplier >= 0.95
        ? 0.5
        : _speedMultiplier >= 0.45
        ? 0.25
        : 1.0;
    setState(() => _speedMultiplier = nextSpeed);
    final ctrl = _controller;
    if (ctrl != null && ctrl.value.isInitialized) {
      await ctrl.setPlaybackSpeed(nextSpeed);
    }
  }

  @override
  Widget build(BuildContext context) {
    final colors = context.appColors;
    final textTheme = Theme.of(context).textTheme;
    final spec = MmaMotionCanvas.videoSpecFor(widget.tutorialId);
    final currentIdx = _frameIndexForProgress(_progress);
    final activeFrame = widget.frames.isNotEmpty
        ? widget.frames[currentIdx % widget.frames.length]
        : const <String, dynamic>{};
    final label = (activeFrame['label'] ?? '01 // TECHNIQUE').toString();
    final cue = (activeFrame['cue'] ?? '').toString();
    final speedLabel = _speedMultiplier == 1.0
        ? '1x Live'
        : _speedMultiplier == 0.5
        ? '0.5x Slow-Mo'
        : '0.25x Study';

    return Container(
      key: const Key('mma_motion_player'),
      decoration: BoxDecoration(
        color: Theme.of(context).scaffoldBackgroundColor,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: colors.hairline),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          AspectRatio(
            aspectRatio: 16 / 10,
            child: Stack(
              fit: StackFit.expand,
              children: [
                _VideoSurface(
                  controller: _controller,
                  videoReady: _videoReady,
                  videoFailed: _videoFailed,
                  posterUrl: spec.posterUrl,
                  accent: colors.accent,
                ),
                // Top HUD overlay
                Positioned(
                  left: 12,
                  right: 12,
                  top: 10,
                  child: Row(
                    children: [
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.72),
                          borderRadius: BorderRadius.circular(999),
                          border: Border.all(
                            color: colors.accent.withValues(alpha: 0.55),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Container(
                              width: 7,
                              height: 7,
                              decoration: BoxDecoration(
                                color: _isPlaying
                                    ? colors.accent
                                    : colors.textSecondary,
                                shape: BoxShape.circle,
                              ),
                            ),
                            const SizedBox(width: 6),
                            Text(
                              _isPlaying ? 'LOOPING MOTION' : 'PAUSED',
                              style: textTheme.labelSmall?.copyWith(
                                color: Colors.white,
                                fontSize: 10,
                                fontWeight: FontWeight.w800,
                                letterSpacing: 0.8,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Spacer(),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 8,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.black.withValues(alpha: 0.72),
                          borderRadius: BorderRadius.circular(999),
                        ),
                        child: Text(
                          speedLabel.toUpperCase(),
                          style: textTheme.labelSmall?.copyWith(
                            color: colors.accent,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
                // Bottom Phase Banner overlay
                Positioned(
                  left: 12,
                  right: 12,
                  bottom: 10,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 10,
                      vertical: 8,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.black.withValues(alpha: 0.78),
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(
                        color: Colors.white.withValues(alpha: 0.14),
                      ),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          label,
                          style: textTheme.labelSmall?.copyWith(
                            color: colors.accent,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                        if (cue.isNotEmpty) ...[
                          const SizedBox(height: 2),
                          Text(
                            cue,
                            maxLines: 2,
                            overflow: TextOverflow.ellipsis,
                            style: textTheme.bodySmall?.copyWith(
                              color: Colors.white,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),

          // Timeline scrubber + controls + phase quick-jump chips
          Padding(
            padding: const EdgeInsets.fromLTRB(12, 8, 12, 12),
            child: Column(
              children: [
                SliderTheme(
                  data: SliderTheme.of(context).copyWith(
                    trackHeight: 4,
                    thumbShape: const RoundSliderThumbShape(
                      enabledThumbRadius: 7,
                    ),
                    overlayShape: const RoundSliderOverlayShape(
                      overlayRadius: 14,
                    ),
                  ),
                  child: Slider(
                    key: const Key('mma_motion_scrubber'),
                    value: _progress.clamp(0.0, 1.0),
                    activeColor: colors.accent,
                    inactiveColor: colors.hairline,
                    onChanged: _scrubTo,
                  ),
                ),
                Row(
                  children: [
                    IconButton.filledTonal(
                      key: const Key('mma_motion_play_pause'),
                      onPressed: _togglePlayPause,
                      icon: Icon(
                        _isPlaying
                            ? Icons.pause_rounded
                            : Icons.play_arrow_rounded,
                      ),
                    ),
                    const SizedBox(width: 8),
                    ActionChip(
                      key: const Key('mma_motion_speed_chip'),
                      label: Text(speedLabel),
                      onPressed: _cycleSpeed,
                    ),
                    const Spacer(),
                    Text(
                      '${currentIdx + 1}/${math.max(1, widget.frames.length)}',
                      style: textTheme.labelSmall?.copyWith(
                        color: colors.textSecondary,
                      ),
                    ),
                  ],
                ),
                if (widget.frames.isNotEmpty) ...[
                  const SizedBox(height: 8),
                  Row(
                    children: List.generate(widget.frames.length, (i) {
                      final phase =
                          (widget.frames[i]['phase'] ?? 'STEP ${i + 1}')
                              .toString();
                      final isActive = i == currentIdx;
                      return Expanded(
                        child: Padding(
                          padding: EdgeInsets.only(
                            right: i < widget.frames.length - 1 ? 6 : 0,
                          ),
                          child: InkWell(
                            borderRadius: BorderRadius.circular(8),
                            onTap: () => _jumpToFrame(i),
                            child: Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 7,
                              ),
                              alignment: Alignment.center,
                              decoration: BoxDecoration(
                                color: isActive
                                    ? colors.accent.withValues(alpha: 0.18)
                                    : colors.surface,
                                borderRadius: BorderRadius.circular(8),
                                border: Border.all(
                                  color: isActive
                                      ? colors.accent
                                      : colors.hairline,
                                ),
                              ),
                              child: Text(
                                phase,
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: textTheme.labelSmall?.copyWith(
                                  fontSize: 10,
                                  color: isActive
                                      ? colors.accent
                                      : colors.textSecondary,
                                  fontWeight: isActive
                                      ? FontWeight.w800
                                      : FontWeight.w600,
                                ),
                              ),
                            ),
                          ),
                        ),
                      );
                    }),
                  ),
                ],
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _VideoSurface extends StatelessWidget {
  const _VideoSurface({
    required this.controller,
    required this.videoReady,
    required this.videoFailed,
    required this.posterUrl,
    required this.accent,
  });

  final VideoPlayerController? controller;
  final bool videoReady;
  final bool videoFailed;
  final String posterUrl;
  final Color accent;

  @override
  Widget build(BuildContext context) {
    final ctrl = controller;
    final hasController = !videoFailed && ctrl != null;
    final isInitialized =
        videoReady && hasController && ctrl.value.isInitialized;
    final aspect = isInitialized && ctrl.value.aspectRatio > 0
        ? ctrl.value.aspectRatio
        : 16 / 9;

    return Container(
      color: const Color(0xFF111211),
      child: Stack(
        fit: StackFit.expand,
        children: [
          if (!isInitialized)
            CachedNetworkImage(
              imageUrl: posterUrl,
              fit: BoxFit.cover,
              alignment: const Alignment(0, -0.2),
              placeholder: (_, _) => Center(
                child: Icon(
                  Icons.play_circle_outline_rounded,
                  size: 36,
                  color: accent,
                ),
              ),
              errorWidget: (_, _, _) => Center(
                child: Icon(Icons.sports_mma_rounded, size: 36, color: accent),
              ),
            ),
          if (hasController)
            Center(
              child: AspectRatio(aspectRatio: aspect, child: VideoPlayer(ctrl)),
            ),
        ],
      ),
    );
  }
}

/// Renders either the continuous looping MMA video demonstration
/// (`playLiveVideo: true`) or the lightweight thumbnail preview (`compact: true`)
/// for [tutorialId]. Never renders stick figures or slide decks.
class MmaMotionCanvas extends StatefulWidget {
  const MmaMotionCanvas({
    required this.tutorialId,
    required this.progress,
    this.compact = false,
    this.playLiveVideo = false,
    this.isPlaying = true,
    super.key,
  });

  final String tutorialId;
  final double progress;
  final bool compact;
  final bool playLiveVideo;
  final bool isPlaying;

  static MmaDemoVideoSpec videoSpecFor(String tutorialId) =>
      _mmaVideosByTutorialId[tutorialId] ?? _defaultVideoSpec;

  static String videoUrlFor(String tutorialId) =>
      videoSpecFor(tutorialId).videoUrl;

  static List<String> frameUrlsFor(String tutorialId) {
    final spec = videoSpecFor(tutorialId);
    return [spec.posterUrl, spec.videoUrl];
  }

  @override
  State<MmaMotionCanvas> createState() => _MmaMotionCanvasState();
}

class _MmaMotionCanvasState extends State<MmaMotionCanvas> {
  VideoPlayerController? _controller;
  bool _videoReady = false;
  bool _videoFailed = false;

  @override
  void initState() {
    super.initState();
    if (widget.playLiveVideo && !widget.compact) {
      _initVideo();
    }
  }

  @override
  void didUpdateWidget(covariant MmaMotionCanvas oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.tutorialId != widget.tutorialId ||
        oldWidget.playLiveVideo != widget.playLiveVideo ||
        oldWidget.compact != widget.compact) {
      _disposeController();
      if (widget.playLiveVideo && !widget.compact) {
        _initVideo();
      }
    } else if (oldWidget.isPlaying != widget.isPlaying &&
        _controller != null &&
        _controller!.value.isInitialized) {
      if (widget.isPlaying) {
        _controller!.setVolume(0.0).then((_) => _controller?.play());
      } else {
        _controller!.pause();
      }
    }
  }

  @override
  void dispose() {
    _disposeController();
    super.dispose();
  }

  void _disposeController() {
    final old = _controller;
    _controller = null;
    _videoReady = false;
    _videoFailed = false;
    old?.dispose();
  }

  Future<void> _initVideo() async {
    if (_isWidgetTestBinding()) return;
    final spec = MmaMotionCanvas.videoSpecFor(widget.tutorialId);
    final ctrl = VideoPlayerController.networkUrl(Uri.parse(spec.videoUrl));
    _controller = ctrl;
    if (mounted) {
      setState(() {});
    }
    try {
      await ctrl.initialize();
      if (!mounted || _controller != ctrl) return;
      await ctrl.setVolume(0.0);
      await ctrl.setLooping(true);
      if (mounted && _controller == ctrl) {
        setState(() => _videoReady = true);
        WidgetsBinding.instance.addPostFrameCallback((_) async {
          if (!mounted || _controller != ctrl) return;
          if (widget.isPlaying) {
            try {
              await ctrl.setVolume(0.0);
              await ctrl.play();
            } catch (_) {
              // User gesture via play button will resume playback if blocked.
            }
          }
        });
      }
    } catch (_) {
      if (mounted && _controller == ctrl) {
        setState(() => _videoFailed = true);
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final spec = MmaMotionCanvas.videoSpecFor(widget.tutorialId);
    final accent = context.appColors.accent;

    if (widget.compact || !widget.playLiveVideo) {
      return Container(
        color: const Color(0xFF111211),
        child: CachedNetworkImage(
          imageUrl: spec.posterUrl,
          fit: BoxFit.cover,
          alignment: const Alignment(0, -0.2),
          width: double.infinity,
          height: double.infinity,
          placeholder: (_, _) => Center(
            child: Icon(
              Icons.motion_photos_on_rounded,
              size: widget.compact ? 20 : 32,
              color: accent,
            ),
          ),
          errorWidget: (_, _, _) => Center(
            child: Icon(
              Icons.sports_mma_rounded,
              size: widget.compact ? 20 : 32,
              color: accent,
            ),
          ),
        ),
      );
    }

    return _VideoSurface(
      controller: _controller,
      videoReady: _videoReady,
      videoFailed: _videoFailed,
      posterUrl: spec.posterUrl,
      accent: accent,
    );
  }
}

MmaDemoVideoSpec _mixkitSpec(String id) => MmaDemoVideoSpec(
  videoUrl: 'https://assets.mixkit.co/videos/$id/$id-360.mp4',
  posterUrl: 'https://assets.mixkit.co/videos/$id/$id-thumb-360-0.jpg',
);

final MmaDemoVideoSpec _defaultVideoSpec = _mixkitSpec('45874');

final Map<String, MmaDemoVideoSpec> _mmaVideosByTutorialId = {
  'mma-tut-jab': _mixkitSpec('45881'),
  'mma-tut-cross': _mixkitSpec('40968'),
  'mma-tut-lead-hook': _mixkitSpec('40967'),
  'mma-tut-rear-uppercut': _mixkitSpec('40958'),
  'mma-tut-123-combo': _mixkitSpec('40950'),
  'mma-tut-lead-teep': _mixkitSpec('40260'),
  'mma-tut-rear-roundhouse': _mixkitSpec('23909'),
  'mma-tut-low-kick': _mixkitSpec('40261'),
  'mma-tut-switch-kick': _mixkitSpec('49634'),
  'mma-tut-horizontal-elbow': _mixkitSpec('40985'),
  'mma-tut-clinch-knee': _mixkitSpec('40989'),
  'mma-tut-stance-guard': _mixkitSpec('45874'),
  'mma-tut-slip-roll': _mixkitSpec('23934'),
  'mma-tut-leg-kick-check': _mixkitSpec('47758'),
  'mma-tut-sprawl': _mixkitSpec('52108'),
  'mma-tut-double-leg': _mixkitSpec('40996'),
  'mma-tut-tech-standup': _mixkitSpec('40977'),
  'mma-tut-hip-escape': _mixkitSpec('41103'),
};
