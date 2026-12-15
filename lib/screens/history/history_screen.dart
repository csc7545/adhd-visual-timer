import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/tokens.dart';
import '../../common/utils.dart';
import '../../data/models/focus_session.dart';
import '../../providers/garden_provider.dart';
import '../../providers/session_provider.dart';
import '../../widgets/app_page_header.dart';
import '../../widgets/atoms.dart';
import '../../widgets/focus_garden_painter.dart';
import '../../widgets/hairline_card.dart';

/// Screen 2. Totals, the generative piece, and a week heatmap: collected blocks,
/// never a broken streak.
class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<FocusSession>> sessions = ref.watch(sessionsProvider);
    return SafeArea(
      bottom: false,
      child: sessions.when(
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (Object error, StackTrace stackTrace) => Center(
          child: Padding(
            padding: const EdgeInsets.all(AppSpace.xl),
            child: Text(
              'Could not load your blocks.\n$error',
              textAlign: TextAlign.center,
            ),
          ),
        ),
        data: (_) => const _HistoryBody(),
      ),
    );
  }
}

class _HistoryBody extends ConsumerWidget {
  const _HistoryBody();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppPalette p = AppPalette.of(context);
    final List<DailyFocus> week = ref.watch(weeklyFocusProvider);
    final int todayMinutes = ref.watch(todayFocusMinutesProvider);
    final List<FocusSession> recent = ref.watch(recentSessionsProvider);
    final List<FocusSession> all =
        ref.watch(sessionsProvider).valueOrNull ?? const <FocusSession>[];

    final int weekTotal = week.fold<int>(
      0,
      (int sum, DailyFocus day) => sum + day.minutes,
    );
    int best = 0;
    DailyFocus? bestDay;
    for (final DailyFocus day in week) {
      if (day.minutes > best) {
        best = day.minutes;
        bestDay = day;
      }
    }
    final int todayBlocks = all
        .where(
          (FocusSession s) => isSameDay(s.endedAt.toLocal(), DateTime.now()),
        )
        .length;

    return ListView(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.page,
        AppSpace.lg,
        AppSpace.page,
        AppSpace.dockReserve + AppSpace.lg,
      ),
      children: <Widget>[
        const AppPageHeader(
          eyebrow: 'History',
          title: 'Your focus',
          subtitle: 'Blocks you collected. Missing a day costs nothing.',
        ),
        const SizedBox(height: AppSpace.lg),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: <Widget>[
            Expanded(
              child: _BentoCard(
                label: 'Today',
                minutes: todayMinutes,
                footer: todayBlocks == 1 ? '1 block' : '$todayBlocks blocks',
                accent: true,
              ),
            ),
            const SizedBox(width: AppSpace.md),
            Expanded(
              child: _BentoCard(
                label: 'This week',
                minutes: weekTotal,
                footer: bestDay == null
                    ? 'No blocks yet'
                    : 'best ${weekdayLabel(bestDay.date)} · $best min',
              ),
            ),
          ],
        ),
        const SizedBox(height: AppSpace.lg),
        const _GardenCard(),
        const SizedBox(height: AppSpace.lg),
        Row(
          children: <Widget>[
            Text(
              'Last 7 days',
              style: AppText.sectionTitle.copyWith(color: p.ink),
            ),
            const Spacer(),
            Text(
              'no bad days',
              style: AppText.meta.copyWith(color: p.inkFaint),
            ),
          ],
        ),
        const SizedBox(height: AppSpace.md),
        _Heatmap(days: week, bestMinutes: best),
        const SizedBox(height: AppSpace.xl),
        Row(
          children: <Widget>[
            Text(
              'Recent blocks',
              style: AppText.sectionTitle.copyWith(color: p.ink),
            ),
            const Spacer(),
            if (recent.isNotEmpty)
              Text(
                'last ${recent.length}',
                style: AppText.meta.copyWith(color: p.inkFaint),
              ),
          ],
        ),
        const SizedBox(height: AppSpace.sm),
        if (recent.isEmpty)
          const _EmptyState()
        else
          for (int i = 0; i < recent.length; i++) ...<Widget>[
            _BlockRow(session: recent[i]),
            if (i < recent.length - 1)
              const HairlineDivider(indent: AppSpace.lg),
          ],
      ],
    );
  }
}

/// The hero of the screen: every finished block, woven into one picture.
///
/// It sits directly under the two bento tiles because it is the same idea at a
/// longer scale — a number you can read, then a number you can feel. The canvas
/// is cropped to a fixed height so the week and the recent blocks still fit on
/// one 390 × 844 screen.
class _GardenCard extends ConsumerWidget {
  const _GardenCard();

  /// Tall enough for the golden-angle arms to read, short enough that `Last 7
  /// days` and the first recent blocks stay on the first screen.
  static const double _canvasHeight = 168;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AppPalette p = AppPalette.of(context);
    final GardenPiece piece = ref.watch(gardenPieceProvider);
    final DateTime? planted = piece.plantedOn;
    final String sessions = piece.count == 1
        ? '1 session'
        : '${piece.count} sessions';

    return HairlineCard(
      padding: const EdgeInsets.fromLTRB(
        AppSpace.lg,
        AppSpace.md,
        AppSpace.lg,
        AppSpace.md,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Row(
            children: <Widget>[
              const Eyebrow("This month's piece"),
              const Spacer(),
              if (planted != null)
                Text(
                  'since ${monthLabel(planted)}',
                  style: AppText.footnote.copyWith(color: p.inkFaint),
                ),
            ],
          ),
          const SizedBox(height: AppSpace.md),
          SizedBox(
            height: _canvasHeight,
            width: double.infinity,
            child: Semantics(
              label: piece.isEmpty
                  ? 'A golden-angle canvas with no grains yet.'
                  : 'A golden-angle canvas of ${piece.count} finished blocks, '
                        'each grain sized by how long it lasted.',
              child: FocusGardenCanvas(grains: piece.grains),
            ),
          ),
          const SizedBox(height: AppSpace.md),
          Text(
            '$sessions · ${piece.minutes} min woven',
            style: AppText.meta.copyWith(color: p.inkFaint),
          ),
          if (piece.isEmpty) ...<Widget>[
            const SizedBox(height: AppSpace.xs),
            Text(
              'Your first finished block plants the first seed.',
              style: AppText.body.copyWith(color: p.inkMuted),
            ),
          ],
        ],
      ),
    );
  }
}

class _BentoCard extends StatelessWidget {
  const _BentoCard({
    required this.label,
    required this.minutes,
    required this.footer,
    this.accent = false,
  });

  final String label;
  final int minutes;
  final String footer;

  /// The "today" tile gets the one sage mark on the screen.
  final bool accent;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = AppPalette.of(context);
    return HairlineCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Eyebrow(label),
          const SizedBox(height: AppSpace.md),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: <Widget>[
              Text('$minutes', style: AppText.cardValue.copyWith(color: p.ink)),
              const SizedBox(width: AppSpace.xs),
              Text('min', style: AppText.unit.copyWith(color: p.inkMuted)),
            ],
          ),
          const SizedBox(height: AppSpace.md),
          Row(
            children: <Widget>[
              if (accent) ...<Widget>[
                const AppDot(size: 4),
                const SizedBox(width: AppSpace.xs),
              ],
              Flexible(
                child: Text(
                  footer,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.footnote.copyWith(color: p.inkFaint),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}

class _Heatmap extends StatelessWidget {
  const _Heatmap({required this.days, required this.bestMinutes});

  final List<DailyFocus> days;
  final int bestMinutes;

  static const double _minBar = 6;
  static const double _maxBar = 76;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = AppPalette.of(context);
    final DateTime now = DateTime.now();
    final double baseline = bestMinutes <= 0 ? 1 : bestMinutes.toDouble();

    return Row(
      crossAxisAlignment: CrossAxisAlignment.end,
      children: <Widget>[
        for (final DailyFocus day in days)
          Expanded(
            child: Padding(
              padding: const EdgeInsets.symmetric(horizontal: AppSpace.xs),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  SizedBox(
                    height: 14,
                    child: Text(
                      day.minutes == 0 ? '' : '${day.minutes}',
                      style: AppText.footnote.copyWith(color: p.inkFaint),
                    ),
                  ),
                  const SizedBox(height: AppSpace.xs),
                  BentoBar(
                    height:
                        _minBar + (_maxBar - _minBar) * (day.minutes / baseline),
                    color: day.minutes == 0
                        ? p.sunken
                        : p.sageWash(
                            (28 + 72 * (day.minutes / baseline)).round(),
                          ),
                  ),
                  const SizedBox(height: AppSpace.sm),
                  Text(
                    weekdayLabel(day.date),
                    style: AppText.footnote.copyWith(
                      fontWeight: isSameDay(day.date, now)
                          ? FontWeight.w600
                          : FontWeight.w400,
                      color: isSameDay(day.date, now) ? p.ink : p.inkFaint,
                    ),
                  ),
                  const SizedBox(height: AppSpace.xs),
                  AppDot(
                    size: 3,
                    visible: isSameDay(day.date, now),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }
}

class _BlockRow extends StatelessWidget {
  const _BlockRow({required this.session});

  final FocusSession session;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = AppPalette.of(context);
    final DateTime ended = session.endedAt.toLocal();
    // `15:05`, not `15:05:00`: seconds of a finished block say nothing.
    final String clock = formatHourMinute(ended);
    final String overtime = session.overrun > Duration.zero
        ? ' · +${formatClock(session.overrun)} over'
        : '';

    return SizedBox(
      height: 58,
      child: Row(
        children: <Widget>[
          AppDot(size: 6, color: session.completed ? p.sage : p.amber),
          const SizedBox(width: AppSpace.lg),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Text(
                  '${session.focusedMinutes} min focus',
                  style: AppText.rowTitle.copyWith(color: p.ink),
                ),
                const SizedBox(height: AppSpace.xs),
                Text(
                  '${ended.month}/${ended.day} · $clock$overtime',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.meta.copyWith(color: p.inkFaint),
                ),
              ],
            ),
          ),
          const SizedBox(width: AppSpace.md),
          Text(
            '${session.planned.inMinutes}m plan',
            style: AppText.footnote.copyWith(color: p.inkFaint),
          ),
        ],
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final AppPalette p = AppPalette.of(context);
    return HairlineCard(
      child: Text(
        'Nothing here yet. Ten minutes is enough to start.',
        style: AppText.body.copyWith(color: p.inkMuted),
      ),
    );
  }
}
