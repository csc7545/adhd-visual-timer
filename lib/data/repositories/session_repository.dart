import 'dart:convert';

import 'package:shared_preferences/shared_preferences.dart';

import '../../common/constants.dart';
import '../models/focus_session.dart';

/// Local store for focus sessions: one JSON string in shared_preferences.
///
/// No account, no server, no sync. Clearing the app data clears the history,
/// which is exactly what the privacy copy promises.
class SessionRepository {
  /// [SharedPreferences] can be injected in tests; leave it out in the app.
  SessionRepository([this._preferences]);

  final SharedPreferences? _preferences;
  SharedPreferences? _cached;

  Future<SharedPreferences> get _prefs async {
    final SharedPreferences? injected = _preferences;
    if (injected != null) return injected;
    final SharedPreferences? cached = _cached;
    if (cached != null) return cached;
    final SharedPreferences loaded = await SharedPreferences.getInstance();
    _cached = loaded;
    return loaded;
  }

  /// Every stored session, oldest first.
  Future<List<FocusSession>> loadAll() async {
    final SharedPreferences prefs = await _prefs;
    final String? raw = prefs.getString(AppConstants.sessionsKey);
    if (raw == null || raw.isEmpty) return <FocusSession>[];
    try {
      final Object? decoded = jsonDecode(raw);
      if (decoded is! List) return <FocusSession>[];
      final List<FocusSession> sessions = <FocusSession>[];
      for (final Object? item in decoded) {
        if (item is Map<String, dynamic>) {
          sessions.add(FocusSession.fromJson(item));
        } else if (item is Map) {
          sessions.add(FocusSession.fromJson(Map<String, dynamic>.from(item)));
        }
      }
      return sessions;
    } catch (_) {
      // Corrupt or from an older schema: start clean instead of crashing.
      return <FocusSession>[];
    }
  }

  /// Appends [session], keeping only the newest [AppConstants.maxStoredSessions].
  Future<void> add(FocusSession session) async {
    final SharedPreferences prefs = await _prefs;
    final List<FocusSession> sessions = await loadAll();
    sessions.add(session);
    final List<FocusSession> trimmed =
        sessions.length > AppConstants.maxStoredSessions
            ? sessions.sublist(sessions.length - AppConstants.maxStoredSessions)
            : sessions;
    final String encoded = jsonEncode(
      trimmed.map((FocusSession item) => item.toJson()).toList(),
    );
    await prefs.setString(AppConstants.sessionsKey, encoded);
  }

  Future<void> clear() async {
    final SharedPreferences prefs = await _prefs;
    await prefs.remove(AppConstants.sessionsKey);
  }
}
