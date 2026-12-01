import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../core/services/audio_cue_service.dart';

enum RoundTimerPhase { idle, fight, cornerRest, finished }

@immutable
class WorkoutTimersState {
  const WorkoutTimersState({
    this.restTotalSeconds = 0,
    this.restRemainingSeconds = 0,
    this.isRestRunning = false,
    this.roundDurationMinutes = 3,
    int? roundDurationSeconds,
    this.roundRestSeconds = 60,
    this.totalRounds = 3,
    this.currentRound = 1,
    this.roundRemainingSeconds = 180,
    this.roundPhase = RoundTimerPhase.idle,
    this.isRoundRunning = false,
    this.audioEnabled = true,
    this.lastCueLabel,
    this.activeDrillName,
  }) : roundDurationSeconds =
           roundDurationSeconds ?? (roundDurationMinutes * 60);

  // Auto-rest countdown
  final int restTotalSeconds;
  final int restRemainingSeconds;
  final bool isRestRunning;

  // MMA / HIIT round timer (3-min, 5-min, or custom drill round seconds)
  final int roundDurationMinutes;
  final int roundDurationSeconds;
  final int roundRestSeconds;
  final int totalRounds;
  final int currentRound;
  final int roundRemainingSeconds;
  final RoundTimerPhase roundPhase;
  final bool isRoundRunning;

  // Audio cue feedback & active timed-round drill context
  final bool audioEnabled;
  final String? lastCueLabel;
  final String? activeDrillName;

  bool get hasActiveRest => restTotalSeconds > 0 && restRemainingSeconds > 0;

  double get restProgress => restTotalSeconds <= 0
      ? 0
      : (restRemainingSeconds / restTotalSeconds).clamp(0.0, 1.0);

  int get currentRoundPhaseTotalSeconds => switch (roundPhase) {
    RoundTimerPhase.cornerRest => roundRestSeconds,
    _ => roundDurationSeconds,
  };

  double get roundProgress {
    final total = currentRoundPhaseTotalSeconds;
    if (total <= 0) return 0;
    return (roundRemainingSeconds / total).clamp(0.0, 1.0);
  }

  bool get isTenSecondWarning =>
      roundPhase == RoundTimerPhase.fight &&
      roundRemainingSeconds <= 10 &&
      roundRemainingSeconds > 0;

  WorkoutTimersState copyWith({
    int? restTotalSeconds,
    int? restRemainingSeconds,
    bool? isRestRunning,
    int? roundDurationMinutes,
    int? roundDurationSeconds,
    int? roundRestSeconds,
    int? totalRounds,
    int? currentRound,
    int? roundRemainingSeconds,
    RoundTimerPhase? roundPhase,
    bool? isRoundRunning,
    bool? audioEnabled,
    String? lastCueLabel,
    bool clearCueLabel = false,
    String? activeDrillName,
    bool clearDrillName = false,
  }) {
    return WorkoutTimersState(
      restTotalSeconds: restTotalSeconds ?? this.restTotalSeconds,
      restRemainingSeconds: restRemainingSeconds ?? this.restRemainingSeconds,
      isRestRunning: isRestRunning ?? this.isRestRunning,
      roundDurationMinutes: roundDurationMinutes ?? this.roundDurationMinutes,
      roundDurationSeconds: roundDurationSeconds ?? this.roundDurationSeconds,
      roundRestSeconds: roundRestSeconds ?? this.roundRestSeconds,
      totalRounds: totalRounds ?? this.totalRounds,
      currentRound: currentRound ?? this.currentRound,
      roundRemainingSeconds:
          roundRemainingSeconds ?? this.roundRemainingSeconds,
      roundPhase: roundPhase ?? this.roundPhase,
      isRoundRunning: isRoundRunning ?? this.isRoundRunning,
      audioEnabled: audioEnabled ?? this.audioEnabled,
      lastCueLabel: clearCueLabel ? null : (lastCueLabel ?? this.lastCueLabel),
      activeDrillName: clearDrillName
          ? null
          : (activeDrillName ?? this.activeDrillName),
    );
  }
}

/// Manages both the auto-rest set countdown and the MMA/HIIT 3- or 5-minute
/// round timer with synchronized audio/haptic cues.
class WorkoutTimersNotifier extends Notifier<WorkoutTimersState> {
  Timer? _ticker;

  @override
  WorkoutTimersState build() {
    ref.onDispose(_cancelTicker);
    return const WorkoutTimersState();
  }

  // ---- Auto-Rest Countdown ----

  void startRest(int seconds) {
    if (seconds <= 0) return;
    state = state.copyWith(
      restTotalSeconds: seconds,
      restRemainingSeconds: seconds,
      isRestRunning: true,
      clearCueLabel: true,
    );
    _ensureTicker();
  }

  void adjustRest(int deltaSeconds) {
    if (state.restTotalSeconds <= 0) return;
    final nextRemaining = (state.restRemainingSeconds + deltaSeconds).clamp(
      5,
      600,
    );
    final nextTotal = nextRemaining > state.restTotalSeconds
        ? nextRemaining
        : state.restTotalSeconds;
    state = state.copyWith(
      restTotalSeconds: nextTotal,
      restRemainingSeconds: nextRemaining,
    );
  }

  void togglePauseRest() {
    if (!state.hasActiveRest) return;
    state = state.copyWith(isRestRunning: !state.isRestRunning);
    _syncTickerLifecycle();
  }

  void skipRest() {
    state = state.copyWith(
      restTotalSeconds: 0,
      restRemainingSeconds: 0,
      isRestRunning: false,
    );
    _syncTickerLifecycle();
  }

  // ---- MMA / HIIT Round Timer ----

  void configureRoundMinutes(int minutes) {
    final normalized = minutes == 5 ? 5 : 3;
    final seconds = normalized * 60;
    state = state.copyWith(
      roundDurationMinutes: normalized,
      roundDurationSeconds: seconds,
      currentRound: 1,
      roundRemainingSeconds: seconds,
      roundPhase: RoundTimerPhase.idle,
      isRoundRunning: false,
      clearCueLabel: true,
      clearDrillName: true,
    );
    _syncTickerLifecycle();
  }

  void configureTotalRounds(int rounds) {
    final clamped = rounds.clamp(1, 12);
    state = state.copyWith(
      totalRounds: clamped,
      currentRound: 1,
      roundRemainingSeconds: state.roundDurationSeconds,
      roundPhase: RoundTimerPhase.idle,
      isRoundRunning: false,
    );
    _syncTickerLifecycle();
  }

  /// Launches an immediate fight round for an exercise's configured duration
  /// (wired directly to the 1-tap "Start Round" button on `timed_rounds` cards).
  void startCustomRound({
    required int durationSeconds,
    int? totalRounds,
    int? roundNumber,
    int? restSeconds,
    String? drillName,
  }) {
    final clampedSeconds = durationSeconds.clamp(30, 600);
    final nextTotal = (totalRounds ?? state.totalRounds).clamp(1, 12);
    final nextRound = (roundNumber ?? 1).clamp(1, nextTotal);
    final minutesApprox = (clampedSeconds / 60).round().clamp(1, 10);

    state = state.copyWith(
      roundDurationMinutes: minutesApprox,
      roundDurationSeconds: clampedSeconds,
      roundRestSeconds: restSeconds ?? state.roundRestSeconds,
      totalRounds: nextTotal,
      currentRound: nextRound,
      roundRemainingSeconds: clampedSeconds,
      roundPhase: RoundTimerPhase.fight,
      isRoundRunning: true,
      activeDrillName: drillName,
      clearDrillName: drillName == null,
    );
    _fireCue(TimerCue.roundStartBell);
    _ensureTicker();
  }

  void startOrResumeRoundTimer() {
    if (state.roundPhase == RoundTimerPhase.idle ||
        state.roundPhase == RoundTimerPhase.finished) {
      state = state.copyWith(
        currentRound: 1,
        roundPhase: RoundTimerPhase.fight,
        roundRemainingSeconds: state.roundDurationSeconds,
        isRoundRunning: true,
      );
      _fireCue(TimerCue.roundStartBell);
    } else {
      state = state.copyWith(isRoundRunning: true);
    }
    _ensureTicker();
  }

  void pauseRoundTimer() {
    state = state.copyWith(isRoundRunning: false);
    _syncTickerLifecycle();
  }

  void resetRoundTimer() {
    state = state.copyWith(
      currentRound: 1,
      roundPhase: RoundTimerPhase.idle,
      roundRemainingSeconds: state.roundDurationSeconds,
      isRoundRunning: false,
      clearCueLabel: true,
    );
    _syncTickerLifecycle();
  }

  void toggleAudio() {
    state = state.copyWith(audioEnabled: !state.audioEnabled);
  }

  void stopAll() {
    _cancelTicker();
    state = WorkoutTimersState(
      roundDurationMinutes: state.roundDurationMinutes,
      roundDurationSeconds: state.roundDurationSeconds,
      totalRounds: state.totalRounds,
      roundRemainingSeconds: state.roundDurationSeconds,
      audioEnabled: state.audioEnabled,
    );
  }

  /// Advances active timers by exactly one second (public for deterministic tests).
  void tickOneSecond() {
    var next = state;
    final cuesToPlay = <TimerCue>[];

    // 1. Tick auto-rest countdown
    if (next.isRestRunning && next.restRemainingSeconds > 0) {
      final remaining = next.restRemainingSeconds - 1;
      if (remaining > 0 && remaining <= 3) {
        cuesToPlay.add(TimerCue.restCountdownTick);
      }
      if (remaining <= 0) {
        next = next.copyWith(
          restRemainingSeconds: 0,
          restTotalSeconds: 0,
          isRestRunning: false,
        );
        cuesToPlay.add(TimerCue.restComplete);
      } else {
        next = next.copyWith(restRemainingSeconds: remaining);
      }
    }

    // 2. Tick MMA / HIIT round timer
    if (next.isRoundRunning &&
        (next.roundPhase == RoundTimerPhase.fight ||
            next.roundPhase == RoundTimerPhase.cornerRest)) {
      final remaining = next.roundRemainingSeconds - 1;
      if (next.roundPhase == RoundTimerPhase.fight && remaining == 10) {
        cuesToPlay.add(TimerCue.tenSecondClapper);
      }

      if (remaining <= 0) {
        if (next.roundPhase == RoundTimerPhase.fight) {
          cuesToPlay.add(TimerCue.roundEndBell);
          if (next.currentRound >= next.totalRounds) {
            next = next.copyWith(
              roundPhase: RoundTimerPhase.finished,
              roundRemainingSeconds: 0,
              isRoundRunning: false,
            );
          } else {
            next = next.copyWith(
              roundPhase: RoundTimerPhase.cornerRest,
              roundRemainingSeconds: next.roundRestSeconds,
            );
          }
        } else {
          // Corner rest complete -> begin next fight round
          cuesToPlay.add(TimerCue.roundStartBell);
          next = next.copyWith(
            currentRound: next.currentRound + 1,
            roundPhase: RoundTimerPhase.fight,
            roundRemainingSeconds: next.roundDurationSeconds,
          );
        }
      } else {
        next = next.copyWith(roundRemainingSeconds: remaining);
      }
    }

    state = next;
    for (final cue in cuesToPlay) {
      _fireCue(cue);
    }
    _syncTickerLifecycle();
  }

  void _fireCue(TimerCue cue) {
    state = state.copyWith(lastCueLabel: cue.label);
    if (!state.audioEnabled) return;
    unawaited(ref.read(audioCuePlayerProvider).play(cue));
  }

  void _ensureTicker() {
    _ticker ??= Timer.periodic(
      const Duration(seconds: 1),
      (_) => tickOneSecond(),
    );
  }

  void _syncTickerLifecycle() {
    if (!state.isRestRunning && !state.isRoundRunning) {
      _cancelTicker();
    }
  }

  void _cancelTicker() {
    _ticker?.cancel();
    _ticker = null;
  }

  static String formatClock(int totalSeconds) {
    final safe = totalSeconds < 0 ? 0 : totalSeconds;
    final mins = safe ~/ 60;
    final secs = safe % 60;
    return '${mins.toString().padLeft(2, '0')}:${secs.toString().padLeft(2, '0')}';
  }

  /// Compact round duration display (e.g. `3:00`, `2:30`, `0:45`).
  static String formatShortClock(int totalSeconds) {
    final safe = totalSeconds < 0 ? 0 : totalSeconds;
    final mins = safe ~/ 60;
    final secs = safe % 60;
    return '$mins:${secs.toString().padLeft(2, '0')}';
  }
}

final workoutTimersProvider =
    NotifierProvider<WorkoutTimersNotifier, WorkoutTimersState>(
      WorkoutTimersNotifier.new,
    );
