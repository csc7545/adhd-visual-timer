import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:wakelock_plus/wakelock_plus.dart';

import '../common/constants.dart';
import '../common/sound_player.dart';
import '../data/models/focus_session.dart';
import '../data/models/timer_status.dart';
import 'session_provider.dart';
import 'settings_provider.dart';

final Provider<SoundPlayer> soundPlayerProvider = Provider<SoundPlayer>((ref) {
  final SoundPlayer player = SoundPlayer();
  ref.onDispose(player.dispose);
  return player;
});

final NotifierProvider<TimerNotifier, TimerState> timerProvider =
    NotifierProvider<TimerNotifier, TimerState>(TimerNotifier.new);

/// Drift-free timer state machine.
///
/// Remaining time is always derived from `DateTime.now()`, never by subtracting
/// from a tick counter, so a slow frame, a locked screen, or a backgrounded app
/// cannot make the timer lose time. The 100 ms ticker only decides how often
/// the UI is told about it.
///
/// No-Shame rules baked in here:
/// * [reset] throws the block away without recording anything,
/// * overtime is counted up in [TimerPhase.overrun] instead of ringing an alarm,
/// * a block is only written to history once the plan was actually finished.
class TimerNotifier extends Notifier<TimerState> {
  Timer? _ticker;
  DateTime? _sessionStartedAt;

  @override
  TimerState build() {
    ref.onDispose(_stopTicker);
    return TimerState.initial();
  }

  /// Picks a length. Ignored while running so a mis-tap cannot move the goal.
  void selectPreset(int minutes) {
    if (state.isRunning) return;
    _stopTicker();
    _sessionStartedAt = null;
    state = TimerState.initial(minutes: minutes, sound: state.sound);
    unawaited(ref.read(soundPlayerProvider).pause());
  }

  /// Starts, or resumes after a pause. From [TimerPhase.overrun] it starts a
  /// fresh block with the same length instead of stacking extra time.
  void start() {
    if (state.isRunning) return;
    final DateTime now = DateTime.now();
    if (state.isOverrun) {
      state = TimerState.initial(
        minutes: state.totalMinutes,
        sound: state.sound,
      );
      _sessionStartedAt = now;
    } else if (state.isIdle) {
      _sessionStartedAt = now;
    }
    state = state.copyWith(phase: TimerPhase.running, segmentStartedAt: now);
    _startTicker();
    _applyKeepAwake(true);
    _playAmbience();
  }

  void pause() {
    if (!state.isRunning) return;
    final DateTime now = DateTime.now();
    final Duration elapsed = _elapsedAt(now);
    _stopTicker();
    state = state.copyWith(
      phase: TimerPhase.paused,
      elapsed: elapsed,
      remaining: _remainingFor(state.total, elapsed),
      accumulated: elapsed,
      segmentStartedAt: null,
    );
    _applyKeepAwake(false);
    unawaited(ref.read(soundPlayerProvider).pause());
  }

  /// "Take a breath." Drops the current block with no record and no warning.
  void reset() {
    _stopTicker();
    _sessionStartedAt = null;
    state = TimerState.initial(minutes: state.totalMinutes, sound: state.sound);
    _applyKeepAwake(false);
    unawaited(ref.read(soundPlayerProvider).pause());
  }

  void setSound(SoundOption sound) {
    state = state.copyWith(sound: sound);
    if (!state.isRunning) return;
    if (sound == SoundOption.none) {
      unawaited(ref.read(soundPlayerProvider).pause());
    } else {
      _playAmbience();
    }
  }

  void toggleSound() {
    setSound(
      state.sound == SoundOption.none ? SoundOption.brown : SoundOption.none,
    );
  }

  // --- internals -----------------------------------------------------------

  void _onTick() {
    if (!state.isRunning && !state.isOverrun) return;
    final DateTime now = DateTime.now();
    final Duration elapsed = _elapsedAt(now);
    final Duration total = state.total;
    if (elapsed >= total) {
      if (state.isRunning) {
        _finishBlock(now, elapsed);
      }
      state = state.copyWith(
        phase: TimerPhase.overrun,
        elapsed: elapsed,
        remaining: Duration.zero,
      );
    } else {
      state = state.copyWith(elapsed: elapsed, remaining: total - elapsed);
    }
  }

  /// Called exactly once per block, when the plan is reached.
  void _finishBlock(DateTime now, Duration elapsed) {
    final DateTime startedAt = _sessionStartedAt ?? now.subtract(elapsed);
    final Duration planned = state.total;
    final Duration focused = elapsed > planned ? planned : elapsed;
    final FocusSession session = FocusSession(
      id: now.microsecondsSinceEpoch.toString(),
      startedAt: startedAt,
      endedAt: now,
      focused: focused,
      planned: planned,
      overrun: elapsed > planned ? elapsed - planned : Duration.zero,
      completed: true,
    );
    unawaited(ref.read(sessionsProvider.notifier).add(session));
    _applyKeepAwake(false);
    if (ref.read(settingsProvider).haptics) {
      unawaited(HapticFeedback.mediumImpact());
    }
  }

  Duration _elapsedAt(DateTime now) {
    final DateTime? segmentStart = state.segmentStartedAt;
    final Duration inSegment = segmentStart == null
        ? Duration.zero
        : now.difference(segmentStart);
    return state.accumulated + inSegment;
  }

  Duration _remainingFor(Duration total, Duration elapsed) {
    final Duration left = total - elapsed;
    return left.isNegative ? Duration.zero : left;
  }

  void _startTicker() {
    _ticker?.cancel();
    _ticker = Timer.periodic(AppConstants.tickInterval, (_) => _onTick());
  }

  void _stopTicker() {
    _ticker?.cancel();
    _ticker = null;
  }

  void _playAmbience() {
    final String? assetPath = state.sound.assetPath;
    if (assetPath == null) return;
    unawaited(ref.read(soundPlayerProvider).play(assetPath));
  }

  void _applyKeepAwake(bool wanted) {
    final bool keepOn = wanted && ref.read(settingsProvider).keepScreenOn;
    unawaited(_setWakelock(keepOn));
  }

  Future<void> _setWakelock(bool enabled) async {
    try {
      if (enabled) {
        await WakelockPlus.enable();
      } else {
        await WakelockPlus.disable();
      }
    } catch (error) {
      // Desktop/web targets without a wakelock implementation land here.
      debugPrint('Wakelock toggle failed: $error');
    }
  }
}
