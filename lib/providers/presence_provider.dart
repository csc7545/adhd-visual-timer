import 'dart:convert';
import 'dart:io';
import 'dart:math' as math;

import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/timer_status.dart';
import 'timer_provider.dart';

/// How many people are in the room right now.
///
/// [others] is everybody else; [you] is this phone, counted only while a block
/// is actually running. Nothing here is an avatar, a chat or a notification —
/// it is one number, and it exists so that starting a block never feels like
/// sitting alone in an empty app.
@immutable
class Presence {
  const Presence({required this.others, this.you = 0});

  /// Other people focusing right now.
  final int others;

  /// 1 while a block is in flight, otherwise 0.
  final int you;

  int get total => others + you;

  /// The one quiet sentence under the disk: `184 watching dots with you`.
  String get sentence =>
      '$total watching ${total == 1 ? 'dot' : 'dots'} with you';

  @override
  bool operator ==(Object other) =>
      other is Presence && other.others == others && other.you == you;

  @override
  int get hashCode => Object.hash(others, you);
}

/// Where the crowd number comes from.
///
/// The app ships with [LocalPresenceRepository]; swapping in
/// [RemotePresenceRepository] is one line at
/// [presenceRepositoryProvider]. Nothing above this interface knows which one
/// is answering, so the screen, the copy and the tests do not change.
abstract class PresenceRepository {
  /// People focusing right now, not counting this phone.
  Future<int> watchingNow(DateTime now);
}

/// The offline room: a believable, steady crowd derived from the clock.
///
/// No network, no account, no seeded profiles — just a number that behaves like
/// a real room (quiet at four in the morning, busy after dinner) so the line
/// reads as company rather than as telemetry.
class LocalPresenceRepository implements PresenceRepository {
  const LocalPresenceRepository();

  @override
  Future<int> watchingNow(DateTime now) async => localWatchingCount(now);
}

/// The same number, fetched instead of invented.
///
/// Point it at a Cloudflare Worker or a Supabase function that answers
/// `GET /presence` with `{"watching": 184}`. Any failure — offline, timeout, a
/// bad payload — quietly falls back to the local curve, because a missing
/// number must never become an error on this screen.
class RemotePresenceRepository implements PresenceRepository {
  const RemotePresenceRepository({
    required this.endpoint,
    this.timeout = const Duration(seconds: 3),
  });

  final Uri endpoint;
  final Duration timeout;

  @override
  Future<int> watchingNow(DateTime now) async {
    final HttpClient client = HttpClient()..connectionTimeout = timeout;
    try {
      final HttpClientRequest request = await client.getUrl(endpoint);
      final HttpClientResponse response = await request.close().timeout(timeout);
      if (response.statusCode != 200) return localWatchingCount(now);
      final Object? decoded = jsonDecode(
        await response.transform(utf8.decoder).join(),
      );
      final Object? value = decoded is Map ? decoded['watching'] : null;
      if (value is num) return value.round().clamp(0, 999999);
      return localWatchingCount(now);
    } catch (_) {
      return localWatchingCount(now);
    } finally {
      client.close(force: true);
    }
  }
}

/// Which repository the app uses. **This is the swap point.**
///
/// ```dart
/// return const RemotePresenceRepository(
///   endpoint: Uri.parse('https://presence.example.workers.dev'),
/// );
/// ```
final Provider<PresenceRepository> presenceRepositoryProvider =
    Provider<PresenceRepository>((ref) => const LocalPresenceRepository());

/// The room, including this phone while a block is running.
///
/// It re-counts when the timer starts, pauses or stops — and it keeps the last
/// number on screen while the next one is on its way, so the line never blinks.
final AsyncNotifierProvider<PresenceNotifier, Presence> presenceProvider =
    AsyncNotifierProvider<PresenceNotifier, Presence>(PresenceNotifier.new);

class PresenceNotifier extends AsyncNotifier<Presence> {
  @override
  Future<Presence> build() async {
    final bool running = ref.watch(
      timerProvider.select((TimerState state) => state.isRunning),
    );
    final int others = await ref
        .read(presenceRepositoryProvider)
        .watchingNow(DateTime.now());
    return Presence(others: others, you: running ? 1 : 0);
  }
}

/// The local room at [now]: between 140 and 240 people, shaped by the hour.
///
/// Two soft peaks (late morning, after dinner) and a small night-owl shelf,
/// plus a slow sway that changes from day to day. Deterministic for a given
/// minute, so a clock that ticks ten times a second cannot make the number
/// flicker.
int localWatchingCount(DateTime now) {
  final int minuteOfDay = now.hour * 60 + now.minute;

  // Sum of bells across the day, wrapped at midnight so 23:50 is close to 00:10.
  double crowd = 0;
  crowd += 1.00 * _bell(minuteOfDay, 9 * 60 + 20, 125); // start of the workday
  crowd += 0.62 * _bell(minuteOfDay, 13 * 60 + 40, 150); // the post-lunch dip
  crowd += 1.12 * _bell(minuteOfDay, 21 * 60 + 10, 165); // the evening sitting
  crowd += 0.30 * _bell(minuteOfDay, 2 * 60 + 40, 150); // night owls

  final double shape = (crowd / 1.35).clamp(0.0, 1.0);
  // ±4 people, moving by one a day: the same hour on two days never repeats.
  final int sway = (now.difference(DateTime(2026)).inDays * 7) % 9 - 4;
  // 144…236 before the sway, so the answer always lands inside 140…240.
  return ((144 + 92 * shape).round() + sway).clamp(140, 240);
}

double _bell(int minuteOfDay, int center, double width) {
  final double raw = (minuteOfDay - center).abs().toDouble();
  final double distance = math.min(raw, 1440 - raw);
  return math.exp(-(distance * distance) / (2 * width * width));
}
