import 'dart:async';

import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/athletes/domain/athlete_models.dart';
import '../../features/workouts/domain/workout_models.dart';
import '../theme/accent_presets.dart';

@immutable
class MediaPrecacheSummary {
  const MediaPrecacheSummary({
    required this.demoSvgsWarmed,
    required this.athletePhotosAttempted,
    required this.demoFramesAttempted,
  });

  final int demoSvgsWarmed;
  final int athletePhotosAttempted;
  final int demoFramesAttempted;
}

/// Controls whether network image pre-caching executes (can be disabled cleanly
/// in headless tests that have no outbound network).
final enableNetworkPrecacheProvider = Provider<bool>((ref) => true);

/// Pre-caches B&W famous athlete photos (via `CachedNetworkImageProvider`) and
/// 2-frame exercise demo vectors locally so scrolling and demo playback stay
/// smooth at 60fps on mid/low-end devices.
class MediaPrecacheService {
  const MediaPrecacheService({this.enableNetworkPrecache = true});

  final bool enableNetworkPrecache;

  Future<MediaPrecacheSummary> warmLocalMedia({
    required BuildContext context,
    required List<AthleteProfile> athletes,
    required List<ExerciseItem> exercises,
    required AccentPreset accentPreset,
  }) async {
    // 1. Photo-based 2-frame exercise demos are cached on-demand via
    // CachedNetworkImage; no in-memory SVG stick-figure cache needed.
    const warmedSvgs = 0;

    if (!enableNetworkPrecache || !context.mounted) {
      return const MediaPrecacheSummary(
        demoSvgsWarmed: warmedSvgs,
        athletePhotosAttempted: 0,
        demoFramesAttempted: 0,
      );
    }

    var athleteCount = 0;
    for (final athlete in athletes) {
      final url = athlete.imageUrl ?? athlete.heroImageUrl;
      if (url == null || url.isEmpty || !context.mounted) continue;
      athleteCount++;
      unawaited(
        precacheImage(
          CachedNetworkImageProvider(url, maxWidth: 640),
          context,
          onError: (_, _) {},
        ).catchError((_) {}),
      );
    }

    var demoCount = 0;
    for (final ex in exercises) {
      for (final frame in ex.demoFrames) {
        final url = frame.imageUrl;
        if (url == null || url.isEmpty || !context.mounted) continue;
        demoCount++;
        unawaited(
          precacheImage(
            CachedNetworkImageProvider(url, maxWidth: 480),
            context,
            onError: (_, _) {},
          ).catchError((_) {}),
        );
      }
    }

    return MediaPrecacheSummary(
      demoSvgsWarmed: warmedSvgs,
      athletePhotosAttempted: athleteCount,
      demoFramesAttempted: demoCount,
    );
  }
}

final mediaPrecacheServiceProvider = Provider<MediaPrecacheService>((ref) {
  return MediaPrecacheService(
    enableNetworkPrecache: ref.watch(enableNetworkPrecacheProvider),
  );
});
