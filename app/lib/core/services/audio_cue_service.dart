import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../features/profile/application/user_profile_provider.dart';

/// Distinct timer audio/haptic cues for rest intervals and MMA/HIIT rounds.
enum TimerCue {
  roundStartBell('BELL · ROUND START'),
  tenSecondClapper('10S CLAPPER'),
  roundEndBell('BELL · ROUND END'),
  restCountdownTick('3-2-1 TICK'),
  restComplete('REST COMPLETE');

  const TimerCue(this.label);

  final String label;
}

abstract class AudioCuePlayer {
  Future<void> play(TimerCue cue);
}

/// Native zero-dependency cue player using Flutter's [SystemSound] and
/// [HapticFeedback] patterns to deliver reliable offline audio & tactile cues.
class SystemAudioCuePlayer implements AudioCuePlayer {
  const SystemAudioCuePlayer({
    this.audioEnabled = true,
    this.hapticsEnabled = true,
  });

  final bool audioEnabled;
  final bool hapticsEnabled;

  @override
  Future<void> play(TimerCue cue) async {
    if (!audioEnabled && !hapticsEnabled) return;
    try {
      switch (cue) {
        case TimerCue.roundStartBell:
        case TimerCue.roundEndBell:
          for (var i = 0; i < 3; i++) {
            if (audioEnabled) await SystemSound.play(SystemSoundType.alert);
            if (hapticsEnabled) await HapticFeedback.heavyImpact();
            if (i < 2) {
              await Future<void>.delayed(const Duration(milliseconds: 110));
            }
          }
        case TimerCue.tenSecondClapper:
          for (var i = 0; i < 2; i++) {
            if (audioEnabled) await SystemSound.play(SystemSoundType.click);
            if (hapticsEnabled) await HapticFeedback.mediumImpact();
            if (i == 0) {
              await Future<void>.delayed(const Duration(milliseconds: 90));
            }
          }
        case TimerCue.restCountdownTick:
          if (audioEnabled) await SystemSound.play(SystemSoundType.click);
          if (hapticsEnabled) await HapticFeedback.selectionClick();
        case TimerCue.restComplete:
          if (audioEnabled) await SystemSound.play(SystemSoundType.alert);
          if (hapticsEnabled) await HapticFeedback.heavyImpact();
          await Future<void>.delayed(const Duration(milliseconds: 120));
          if (audioEnabled) await SystemSound.play(SystemSoundType.alert);
      }
    } catch (_) {
      // Gracefully ignore missing platform audio channels in headless tests.
    }
  }
}

final audioCuePlayerProvider = Provider<AudioCuePlayer>((ref) {
  final audio = ref.watch(
    userProfileProvider.select((p) => p.audioCuesEnabled),
  );
  final haptics = ref.watch(
    userProfileProvider.select((p) => p.hapticCuesEnabled),
  );
  return SystemAudioCuePlayer(audioEnabled: audio, hapticsEnabled: haptics);
});
