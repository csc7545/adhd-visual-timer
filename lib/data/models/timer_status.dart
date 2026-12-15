import 'package:flutter/foundation.dart';

import '../../common/constants.dart';

/// Where the timer currently is.
enum TimerPhase {
  /// Nothing running yet: a length is picked, waiting for the first tap.
  idle,

  /// Focus time is flowing.
  running,

  /// The person paused on purpose. Not a failure, just a break.
  paused,

  /// The planned time is done; extra time is counting up quietly.
  overrun,
}

/// Immutable snapshot of the timer.
///
/// Hand-written on purpose: no `part` files, no build_runner step, so the app
/// compiles right after `flutter pub get`. Moving to Freezed later is a local
/// change — call sites only use the fields and [copyWith].
@immutable
class TimerState {
  const TimerState({
    required this.phase,
    required this.total,
    required this.remaining,
    required this.elapsed,
    required this.accumulated,
    required this.sound,
    this.segmentStartedAt,
  });

  /// A fresh, not-yet-started timer for [minutes].
  factory TimerState.initial({
    int minutes = AppConstants.defaultPresetMinutes,
    SoundOption sound = SoundOption.none,
  }) {
    final Duration total = Duration(minutes: minutes);
    return TimerState(
      phase: TimerPhase.idle,
      total: total,
      remaining: total,
      elapsed: Duration.zero,
      accumulated: Duration.zero,
      sound: sound,
    );
  }

  final TimerPhase phase;

  /// The length that was chosen for this block.
  final Duration total;

  /// Time left in the plan. Never negative.
  final Duration remaining;

  /// Time spent on this block so far, overtime included.
  final Duration elapsed;

  /// Time collected before the current running segment. Pauses add to it.
  final Duration accumulated;

  /// Start of the current running segment, or null when not running.
  final DateTime? segmentStartedAt;

  final SoundOption sound;

  bool get isIdle => phase == TimerPhase.idle;
  bool get isRunning => phase == TimerPhase.running;
  bool get isPaused => phase == TimerPhase.paused;
  bool get isOverrun => phase == TimerPhase.overrun;

  /// True once the person has pressed start at least once in this block.
  bool get hasStarted => phase != TimerPhase.idle;

  int get totalMinutes => total.inMinutes;

  /// 1.0 right after start, 0.0 when the plan is used up.
  double get progress {
    final int totalMs = total.inMilliseconds;
    if (totalMs <= 0) return 0;
    final double ratio = remaining.inMilliseconds / totalMs;
    return ratio.clamp(0.0, 1.0).toDouble();
  }

  /// Time spent past the plan; zero until [TimerPhase.overrun].
  Duration get overrunTime => elapsed > total ? elapsed - total : Duration.zero;

  static const Object _sentinel = Object();

  TimerState copyWith({
    TimerPhase? phase,
    Duration? total,
    Duration? remaining,
    Duration? elapsed,
    Duration? accumulated,
    SoundOption? sound,
    Object? segmentStartedAt = _sentinel,
  }) {
    return TimerState(
      phase: phase ?? this.phase,
      total: total ?? this.total,
      remaining: remaining ?? this.remaining,
      elapsed: elapsed ?? this.elapsed,
      accumulated: accumulated ?? this.accumulated,
      sound: sound ?? this.sound,
      segmentStartedAt: identical(segmentStartedAt, _sentinel)
          ? this.segmentStartedAt
          : segmentStartedAt as DateTime?,
    );
  }

  @override
  String toString() =>
      'TimerState(phase: ${phase.name}, remaining: $remaining, total: $total)';
}
