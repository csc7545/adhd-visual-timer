import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/utils.dart';
import '../../data/models/focus_session.dart';
import '../../providers/session_provider.dart';

/// Screen 2. Totals and a week heatmap: collected blocks, never a broken streak.
class HistoryScreen extends ConsumerWidget {
  const HistoryScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final AsyncValue<List<FocusSession>> sessions = ref.watch(sessionsProvider);
    return SafeArea(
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
    final ThemeData theme = Theme.of(context);
    final List<DailyFocus> week = ref.watch(weeklyFocusProvider);
    final int todayMinutes = ref.watch(todayFocusMinutesProvider);
    final List<FocusSession> recent = ref.watch(recentSessionsProvider);
    final int weekTotal = week.fold<int>(
      0,
      (int sum, DailyFocus day) => sum + day.minutes,
    );
    final int best = week.fold<int>(
      0,
      (int value, DailyFocus day) => day.minutes > value ? day.minutes : value,
    );

    return ListView(
      padding: const EdgeInsets.fromLTRB(20, 20, 20, 28),
      children: <Widget>[
        Text('Your focus', style: theme.textTheme.headlineSmall),
        const SizedBox(height: 4),
        Text(
          'Blocks you collected. Missing a day costs nothing.',
          style: theme.textTheme.bodySmall?.copyWith(
            color: theme.colorScheme.onSurface.withAlpha(150),
          ),
        ),
        const SizedBox(height: 20),
        Container(
          padding: const EdgeInsets.all(20),
          decoration: BoxDecoration(
            color: theme.colorScheme.primary.withAlpha(16),
            borderRadius: BorderRadius.circular(18),
          ),
          child: Row(
            children: <Widget>[
              Expanded(child: _Stat(label: 'Today', minutes: todayMinutes)),
              Container(
                width: 1,
                height: 44,
                color: theme.colorScheme.onSurface.withAlpha(20),
              ),
              Expanded(child: _Stat(label: 'This week', minutes: weekTotal)),
            ],
          ),
        ),
        const SizedBox(height: 28),
        Text('Last 7 days', style: theme.textTheme.titleMedium),
        const SizedBox(height: 12),
        _Heatmap(days: week, bestMinutes: best),
        const SizedBox(height: 28),
        Text('Recent blocks', style: theme.textTheme.titleMedium),
        const SizedBox(height: 8),
        if (recent.isEmpty)
          const _EmptyState()
        else
          for (final FocusSession session in recent)
            _SessionTile(session: session),
      ],
    );
  }
}

class _Stat extends StatelessWidget {
  const _Stat({required this.label, required this.minutes});

  final String label;
  final int minutes;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.center,
      children: <Widget>[
        Text(label, style: theme.textTheme.labelMedium),
        const SizedBox(height: 6),
        RichText(
          text: TextSpan(
            children: <InlineSpan>[
              TextSpan(
                text: '$minutes',
                style: theme.textTheme.headlineMedium?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              TextSpan(
                text: '  min',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurface.withAlpha(140),
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

class _Heatmap extends StatelessWidget {
  const _Heatmap({required this.days, required this.bestMinutes});

  final List<DailyFocus> days;
  final int bestMinutes;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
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
                  Text(
                    day.minutes == 0 ? '' : '${day.minutes}',
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.onSurface.withAlpha(140),
                    ),
                  ),
                  const SizedBox(height: 4),
                  Container(
                    height: 58,
                    decoration: BoxDecoration(
                      color: day.minutes == 0
                          ? scheme.onSurface.withAlpha(12)
                          : scheme.primary.withAlpha(
                              40 +
                                  (140 * (day.minutes / baseline))
                                      .round()
                                      .clamp(0, 175)
                                      .toInt(),
                            ),
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    weekdayLabel(day.date),
                    style: theme.textTheme.labelSmall?.copyWith(
                      color: scheme.onSurface.withAlpha(130),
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

class _SessionTile extends StatelessWidget {
  const _SessionTile({required this.session});

  final FocusSession session;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final DateTime ended = session.endedAt.toLocal();
    // `15:05`, not `15:05:00`: seconds of a finished block say nothing.
    final String clock = formatHourMinute(ended);
    final String overtime = session.overrun > Duration.zero
        ? ' · +${formatClock(session.overrun)} overtime'
        : '';

    return ListTile(
      contentPadding: EdgeInsets.zero,
      leading: Icon(
        session.completed ? Icons.check_circle_outline : Icons.timelapse_rounded,
        color: theme.colorScheme.primary,
      ),
      title: Text('${session.focusedMinutes} min focus'),
      subtitle: Text('${ended.month}/${ended.day} $clock$overtime'),
      trailing: Text(
        '${session.planned.inMinutes} min plan',
        style: theme.textTheme.labelSmall,
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withAlpha(14),
        borderRadius: BorderRadius.circular(16),
      ),
      child: Text(
        'Nothing here yet. Ten minutes is enough to start.',
        style: theme.textTheme.bodyMedium,
      ),
    );
  }
}
