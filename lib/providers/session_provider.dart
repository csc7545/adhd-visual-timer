import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../common/utils.dart';
import '../data/models/focus_session.dart';
import '../data/repositories/session_repository.dart';

final Provider<SessionRepository> sessionRepositoryProvider =
    Provider<SessionRepository>((ref) => SessionRepository());

/// Focus minutes collected on one calendar day (a heatmap column).
class DailyFocus {
  const DailyFocus({required this.date, required this.minutes});

  final DateTime date;
  final int minutes;

  bool get isEmpty => minutes == 0;
}

class SessionsNotifier extends AsyncNotifier<List<FocusSession>> {
  @override
  Future<List<FocusSession>> build() {
    return ref.read(sessionRepositoryProvider).loadAll();
  }

  /// Stores a finished block, then refreshes the in-memory list.
  Future<void> add(FocusSession session) async {
    final SessionRepository repository = ref.read(sessionRepositoryProvider);
    await repository.add(session);
    state = AsyncData<List<FocusSession>>(await repository.loadAll());
  }

  Future<void> clear() async {
    final SessionRepository repository = ref.read(sessionRepositoryProvider);
    await repository.clear();
    state = const AsyncData<List<FocusSession>>(<FocusSession>[]);
  }
}

final AsyncNotifierProvider<SessionsNotifier, List<FocusSession>>
sessionsProvider = AsyncNotifierProvider<SessionsNotifier, List<FocusSession>>(
  SessionsNotifier.new,
);

/// Today's total, in whole minutes.
final Provider<int> todayFocusMinutesProvider = Provider<int>((ref) {
  final List<FocusSession> sessions =
      ref.watch(sessionsProvider).valueOrNull ?? const <FocusSession>[];
  return _minutesOn(sessions, DateTime.now());
});

/// One entry per day for the last seven days, oldest first (today is last).
final Provider<List<DailyFocus>> weeklyFocusProvider =
    Provider<List<DailyFocus>>((ref) {
      final List<FocusSession> sessions =
          ref.watch(sessionsProvider).valueOrNull ?? const <FocusSession>[];
      final DateTime now = DateTime.now();
      final DateTime today = DateTime(now.year, now.month, now.day);
      return List<DailyFocus>.generate(7, (int index) {
        final DateTime day = today.subtract(Duration(days: 6 - index));
        return DailyFocus(date: day, minutes: _minutesOn(sessions, day));
      });
    });

/// The five newest blocks, newest first.
final Provider<List<FocusSession>> recentSessionsProvider =
    Provider<List<FocusSession>>((ref) {
      final List<FocusSession> sessions =
          ref.watch(sessionsProvider).valueOrNull ?? const <FocusSession>[];
      final List<FocusSession> sorted = List<FocusSession>.of(sessions)
        ..sort(
          (FocusSession a, FocusSession b) => b.endedAt.compareTo(a.endedAt),
        );
      return sorted.take(5).toList();
    });

int _minutesOn(List<FocusSession> sessions, DateTime day) {
  int seconds = 0;
  for (final FocusSession session in sessions) {
    if (isSameDay(session.endedAt.toLocal(), day)) {
      seconds += session.focused.inSeconds;
    }
  }
  return seconds ~/ 60;
}
