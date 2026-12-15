import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/theme.dart';
import '../../common/utils.dart';
import '../../data/models/focus_session.dart';
import '../../providers/session_provider.dart';
import '../../widgets/hairline_card.dart';

/// Screen 2. Totals and a week heatmap: collected blocks, never a broken streak.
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
            padding: const EdgeInsets.all(24),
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
      padding: const EdgeInsets.fromLTRB(22, 14, 22, 110),
      children: <Widget>[
        Eyebrow('History', color: p.inkMuted),
        const SizedBox(height: 6),
        Text('Your focus', style: AppText.screenTitle.copyWith(color: p.ink)),
        const SizedBox(height: 6),
        Text(
          'Blocks you collected. Missing a day costs nothing.',
          style: AppText.body.copyWith(color: p.inkMuted),
        ),
        const SizedBox(height: 22),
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
            const SizedBox(width: 10),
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
        const SizedBox(height: 28),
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
        const SizedBox(height: 14),
        _Heatmap(days: week, bestMinutes: best),
        const SizedBox(height: 28),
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
        const SizedBox(height: 6),
        if (recent.isEmpty)
          const _EmptyState()
        else
          for (int i = 0; i < recent.length; i++) ...<Widget>[
            _BlockRow(session: recent[i]),
            if (i < recent.length - 1) const HairlineDivider(indent: 18),
          ],
      ],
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
      padding: const EdgeInsets.fromLTRB(18, 16, 18, 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Eyebrow(label),
          const SizedBox(height: 12),
          Row(
            crossAxisAlignment: CrossAxisAlignment.baseline,
            textBaseline: TextBaseline.alphabetic,
            children: <Widget>[
              Text('$minutes', style: AppText.cardValue.copyWith(color: p.ink)),
              const SizedBox(width: 5),
              Text('min', style: AppText.unit.copyWith(color: p.inkMuted)),
            ],
          ),
          const SizedBox(height: 10),
          Row(
            children: <Widget>[
              if (accent) ...<Widget>[
                Container(
                  width: 4,
                  height: 4,
                  decoration: BoxDecoration(
                    color: p.sage,
                    shape: BoxShape.circle,
                  ),
                ),
                const SizedBox(width: 6),
              ],
              Flexible(
                child: Text(
                  footer,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.meta.copyWith(
                    fontSize: 10.5,
                    color: p.inkFaint,
                  ),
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
              padding: const EdgeInsets.symmetric(horizontal: 3),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                children: <Widget>[
                  SizedBox(
                    height: 14,
                    child: Text(
                      day.minutes == 0 ? '' : '${day.minutes}',
                      style: AppText.meta.copyWith(
                        fontSize: 10.5,
                        color: p.inkFaint,
                      ),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Container(
                    height: 6 + 70 * (day.minutes / baseline),
                    decoration: BoxDecoration(
                      color: day.minutes == 0
                          ? p.sunken
                          : p.sageWash(
                              (28 + 72 * (day.minutes / baseline)).round(),
                            ),
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    weekdayLabel(day.date),
                    style: AppText.meta.copyWith(
                      fontSize: 10.5,
                      fontWeight: isSameDay(day.date, now)
                          ? FontWeight.w600
                          : FontWeight.w400,
                      color: isSameDay(day.date, now) ? p.ink : p.inkFaint,
                    ),
                  ),
                  const SizedBox(height: 5),
                  Container(
                    width: 3,
                    height: 3,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: isSameDay(day.date, now)
                          ? p.sage
                          : Colors.transparent,
                    ),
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
          Container(
            width: 6,
            height: 6,
            decoration: BoxDecoration(
              shape: BoxShape.circle,
              color: session.completed ? p.sage : p.amber,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                Text(
                  '${session.focusedMinutes} min focus',
                  style: AppText.rowTitle.copyWith(color: p.ink),
                ),
                const SizedBox(height: 3),
                Text(
                  '${ended.month}/${ended.day} · $clock$overtime',
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: AppText.meta.copyWith(color: p.inkFaint),
                ),
              ],
            ),
          ),
          const SizedBox(width: 12),
          Text(
            '${session.planned.inMinutes}m plan',
            style: AppText.meta.copyWith(fontSize: 10.5, color: p.inkFaint),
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
    return Padding(
      padding: const EdgeInsets.only(top: 6),
      child: HairlineCard(
        padding: const EdgeInsets.all(18),
        child: Text(
          'Nothing here yet. Ten minutes is enough to start.',
          style: AppText.body.copyWith(color: p.inkMuted),
        ),
      ),
    );
  }
}
