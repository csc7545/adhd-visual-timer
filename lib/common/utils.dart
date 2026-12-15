/// Formats a duration as `mm:ss`, or `h:mm:ss` once it passes an hour.
///
/// Negative durations render as `00:00` instead of a minus sign: this app
/// never shows the user a number that looks like a penalty.
String formatClock(Duration duration) {
  final int safeSeconds = duration.inSeconds < 0 ? 0 : duration.inSeconds;
  final int hours = safeSeconds ~/ 3600;
  final int minutes = (safeSeconds % 3600) ~/ 60;
  final int seconds = safeSeconds % 60;
  final String mm = minutes.toString().padLeft(2, '0');
  final String ss = seconds.toString().padLeft(2, '0');
  if (hours > 0) {
    return '$hours:$mm:$ss';
  }
  return '$mm:$ss';
}

/// `15:05` — a wall-clock time of day, 24 h, no seconds.
///
/// History lists when a block ended, and `15:05:00` reads like a log line;
/// the seconds of a finished block never mattered.
String formatHourMinute(DateTime time) {
  final String hh = time.hour.toString().padLeft(2, '0');
  final String mm = time.minute.toString().padLeft(2, '0');
  return '$hh:$mm';
}

/// True when both instants fall on the same calendar day (local time).
bool isSameDay(DateTime a, DateTime b) {
  return a.year == b.year && a.month == b.month && a.day == b.day;
}

/// `1` -> `Mon`, `7` -> `Sun`.
String weekdayLabel(DateTime date) {
  const List<String> labels = <String>[
    'Mon',
    'Tue',
    'Wed',
    'Thu',
    'Fri',
    'Sat',
    'Sun',
  ];
  return labels[(date.weekday - 1) % 7];
}

/// `1` -> `Jan`, `12` -> `Dec`. Used for the `since …` note under the piece,
/// where a month is as precise as anyone needs.
String monthLabel(DateTime date) {
  const List<String> labels = <String>[
    'Jan',
    'Feb',
    'Mar',
    'Apr',
    'May',
    'Jun',
    'Jul',
    'Aug',
    'Sep',
    'Oct',
    'Nov',
    'Dec',
  ];
  return labels[(date.month - 1) % 12];
}
