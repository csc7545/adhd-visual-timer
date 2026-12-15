import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../data/models/focus_session.dart';
import 'session_provider.dart';

/// Everything the generative canvas draws, already ordered.
///
/// A piece is only ever made of blocks that reached their plan: there is no
/// entry for a day off, no gap to fill, nothing red to explain. [grains] is
/// oldest first, so the canvas plants the first block at the centre and grows
/// outward from there.
@immutable
class GardenPiece {
  const GardenPiece({required this.grains, required this.minutes});

  static const GardenPiece empty = GardenPiece(
    grains: <FocusSession>[],
    minutes: 0,
  );

  /// How many grains the canvas draws. A thousand stored sessions would be a
  /// soup rather than a mandala; the newest [maxGrains] keep the picture legible
  /// and the count in the caption still covers everything woven.
  static const int maxGrains = 240;

  /// Completed blocks, oldest first.
  final List<FocusSession> grains;

  /// Focus minutes behind the whole piece, capped grains or not.
  final int minutes;

  int get count => grains.length;
  bool get isEmpty => grains.isEmpty;

  /// When the piece was started, for the `since …` note.
  DateTime? get plantedOn =>
      grains.isEmpty ? null : grains.first.endedAt.toLocal();

  factory GardenPiece.from(Iterable<FocusSession> sessions) {
    final List<FocusSession> completed = <FocusSession>[
      for (final FocusSession session in sessions)
        if (session.completed) session,
    ]..sort((FocusSession a, FocusSession b) => a.endedAt.compareTo(b.endedAt));

    final int minutes = completed.fold<int>(
      0,
      (int sum, FocusSession session) => sum + session.focusedMinutes,
    );
    final List<FocusSession> grains = completed.length > maxGrains
        ? completed.sublist(completed.length - maxGrains)
        : completed;

    return GardenPiece(
      grains: List<FocusSession>.unmodifiable(grains),
      minutes: minutes,
    );
  }
}

/// The piece on the History screen: every completed block, in the order it was
/// lived. Rebuilt whenever history changes, and by nothing else.
final Provider<GardenPiece> gardenPieceProvider = Provider<GardenPiece>((
  Ref ref,
) {
  final List<FocusSession> sessions =
      ref.watch(sessionsProvider).valueOrNull ?? const <FocusSession>[];
  return GardenPiece.from(sessions);
});
