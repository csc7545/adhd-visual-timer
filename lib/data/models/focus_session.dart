import 'package:flutter/foundation.dart';

/// One focus block that reached its planned time, stored on the device only.
@immutable
class FocusSession {
  const FocusSession({
    required this.id,
    required this.startedAt,
    required this.endedAt,
    required this.focused,
    required this.planned,
    this.overrun = Duration.zero,
    this.completed = false,
  });

  factory FocusSession.fromJson(Map<String, dynamic> json) {
    return FocusSession(
      id: json['id'] as String? ?? '',
      startedAt:
          DateTime.tryParse(json['startedAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      endedAt:
          DateTime.tryParse(json['endedAt'] as String? ?? '') ??
          DateTime.fromMillisecondsSinceEpoch(0),
      focused: Duration(milliseconds: _readMs(json['focusedMs'])),
      planned: Duration(milliseconds: _readMs(json['plannedMs'])),
      overrun: Duration(milliseconds: _readMs(json['overrunMs'])),
      completed: json['completed'] as bool? ?? false,
    );
  }

  final String id;
  final DateTime startedAt;
  final DateTime endedAt;

  /// Focus time collected in this block.
  final Duration focused;

  /// The preset this block was started with.
  final Duration planned;

  /// Extra time counted after the plan was done.
  final Duration overrun;

  /// True when the planned time was fully reached.
  final bool completed;

  int get focusedMinutes => focused.inSeconds ~/ 60;

  Map<String, dynamic> toJson() {
    return <String, dynamic>{
      'id': id,
      'startedAt': startedAt.toIso8601String(),
      'endedAt': endedAt.toIso8601String(),
      'focusedMs': focused.inMilliseconds,
      'plannedMs': planned.inMilliseconds,
      'overrunMs': overrun.inMilliseconds,
      'completed': completed,
    };
  }

  static int _readMs(Object? value) {
    if (value is int) return value;
    if (value is num) return value.toInt();
    return 0;
  }
}
