import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/constants.dart';
import '../../common/theme.dart';
import '../../common/utils.dart';
import '../../data/models/timer_status.dart';
import '../../providers/session_provider.dart';
import '../../providers/timer_provider.dart';
import '../../widgets/responsive_layout.dart';
import '../../widgets/visual_disk_painter.dart';

/// Screen 1. One tap starts focus; the spiral shows time physically shrinking.
///
/// No onboarding, no task entry, no login: the first thing a person sees is a
/// start button they can already press.
class TimerScreen extends ConsumerStatefulWidget {
  const TimerScreen({super.key});

  @override
  ConsumerState<TimerScreen> createState() => _TimerScreenState();
}

class _TimerScreenState extends ConsumerState<TimerScreen> {
  final List<int> _customPresets = <int>[];

  @override
  Widget build(BuildContext context) {
    final TimerState state = ref.watch(timerProvider);

    ref.listen<TimerState>(timerProvider, (TimerState? previous, TimerState next) {
      if (previous == null) return;
      if (next.isOverrun && !previous.isOverrun) {
        _celebrate(next);
      }
    });

    return ResponsiveLayout(
      mobile: _buildMobile(context, state),
      tablet: _buildTablet(context, state),
    );
  }

  Widget _buildMobile(BuildContext context, TimerState state) {
    return SafeArea(
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double diskSize =
              math.min(constraints.maxWidth - 12, 360).clamp(200.0, 360.0).toDouble();
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 18, 20, 24),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight - 42,
              ),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    _PresetBar(
                      customPresets: _customPresets,
                      onAddCustom: _addCustomPreset,
                    ),
                    const Spacer(),
                    Center(
                      child: SizedBox.square(
                        dimension: diskSize,
                        child: _Disk(state: state),
                      ),
                    ),
                    const Spacer(),
                    _ProgressFooter(state: state),
                    const SizedBox(height: 6),
                    _HintLine(state: state),
                    const Spacer(),
                    _SoundRow(state: state),
                    const SizedBox(height: 16),
                    _Controls(state: state),
                  ],
                ),
              ),
            ),
          );
        },
      ),
    );
  }

  Widget _buildTablet(BuildContext context, TimerState state) {
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(32, 24, 32, 32),
        child: Row(
          children: <Widget>[
            Expanded(
              flex: 5,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Flexible(
                    child: AspectRatio(
                      aspectRatio: 1,
                      child: _Disk(state: state),
                    ),
                  ),
                  const SizedBox(height: 14),
                  _ProgressFooter(state: state),
                  const SizedBox(height: 6),
                  _HintLine(state: state),
                ],
              ),
            ),
            const SizedBox(width: 36),
            Expanded(
              flex: 4,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    _PresetBar(
                      customPresets: _customPresets,
                      onAddCustom: _addCustomPreset,
                    ),
                    const SizedBox(height: 24),
                    _SoundRow(state: state),
                    const SizedBox(height: 20),
                    _Controls(state: state),
                    const SizedBox(height: 28),
                    const _TodayCard(),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  void _celebrate(TimerState state) {
    if (!mounted) return;
    ScaffoldMessenger.maybeOf(context)?.showSnackBar(
      SnackBar(
        content: Text('${state.totalMinutes} min done. That counts.'),
        duration: const Duration(seconds: 3),
      ),
    );
  }

  Future<void> _addCustomPreset() async {
    final TextEditingController controller = TextEditingController();
    final int? result = await showDialog<int>(
      context: context,
      builder: (BuildContext dialogContext) {
        return AlertDialog(
          title: const Text('How long?'),
          content: TextField(
            controller: controller,
            autofocus: true,
            keyboardType: TextInputType.number,
            decoration: const InputDecoration(
              hintText: 'Minutes, e.g. 90',
              suffixText: 'min',
            ),
            onSubmitted: (String value) =>
                Navigator.of(dialogContext).pop(int.tryParse(value.trim())),
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: const Text('Cancel'),
            ),
            FilledButton(
              onPressed: () => Navigator.of(dialogContext)
                  .pop(int.tryParse(controller.text.trim())),
              child: const Text('Use'),
            ),
          ],
        );
      },
    );
    controller.dispose();
    if (result == null || !mounted) return;
    final int minutes = result
        .clamp(AppConstants.minCustomMinutes, AppConstants.maxCustomMinutes)
        .toInt();
    if (!_customPresets.contains(minutes)) {
      setState(() => _customPresets.add(minutes));
    }
    ref.read(timerProvider.notifier).selectPreset(minutes);
  }
}

/// Five compact chips on one line: `10m · 15m · 25m · 45m · + Custom`.
///
/// The checkmark is off on purpose — it moves the label sideways when a length
/// is picked, and it was the extra few pixels that pushed `+ Custom` onto a
/// second line on a 390 px phone.
class _PresetBar extends ConsumerWidget {
  const _PresetBar({required this.customPresets, required this.onAddCustom});

  final List<int> customPresets;
  final VoidCallback onAddCustom;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final ThemeData theme = Theme.of(context);
    final TimerState state = ref.watch(timerProvider);
    final List<int> minutes = <int>[
      ...AppConstants.presetMinutes,
      ...customPresets,
    ];

    TextStyle? chipLabel(bool selected) => theme.textTheme.labelLarge?.copyWith(
          fontSize: 13,
          letterSpacing: 0,
          fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
        );

    return SingleChildScrollView(
      scrollDirection: Axis.horizontal,
      child: Row(
        children: <Widget>[
          for (final int value in minutes) ...<Widget>[
            ChoiceChip(
              label: Text('${value}m'),
              selected: state.totalMinutes == value,
              showCheckmark: false,
              visualDensity: VisualDensity.compact,
              materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
              labelStyle: chipLabel(state.totalMinutes == value),
              onSelected: (_) =>
                  ref.read(timerProvider.notifier).selectPreset(value),
            ),
            const SizedBox(width: 6),
          ],
          ActionChip(
            label: const Text('+ Custom'),
            visualDensity: VisualDensity.compact,
            materialTapTargetSize: MaterialTapTargetSize.shrinkWrap,
            labelStyle: chipLabel(false),
            onPressed: onAddCustom,
          ),
        ],
      ),
    );
  }
}

class _Disk extends StatelessWidget {
  const _Disk({required this.state});

  final TimerState state;

  @override
  Widget build(BuildContext context) {
    final int totalMs = state.total.inMilliseconds;
    final double overtime = totalMs <= 0
        ? 0
        : (state.overrunTime.inMilliseconds / totalMs).clamp(0.0, 1.0).toDouble();

    return VisualDisk(
      progress: state.progress,
      overtime: state.isOverrun ? overtime : 0,
      colors: SpiralColors.of(context),
      child: _Readout(state: state),
    );
  }
}

class _Readout extends StatelessWidget {
  const _Readout({required this.state});

  final TimerState state;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final ColorScheme scheme = theme.colorScheme;
    final String clock = state.isOverrun
        ? '+${formatClock(state.overrunTime)}'
        : formatClock(state.remaining);

    final String caption;
    if (state.isOverrun) {
      caption = 'OVERTIME';
    } else if (state.isPaused) {
      caption = 'PAUSED  ·  ${state.totalMinutes} MIN';
    } else {
      caption = '${state.totalMinutes} MIN FOCUS';
    }

    return Padding(
      padding: const EdgeInsets.all(24),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              clock,
              style: AppTheme.timeDisplay(scheme.onSurface),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            caption,
            textAlign: TextAlign.center,
            style: theme.textTheme.labelSmall?.copyWith(
              fontSize: 10.5,
              fontWeight: FontWeight.w600,
              letterSpacing: 2.8,
              color: scheme.onSurface.withAlpha(150),
            ),
          ),
        ],
      ),
    );
  }
}

/// The quiet line under the disk: the same voice the app uses everywhere, small
/// enough that it never competes with the countdown.
class _HintLine extends StatelessWidget {
  const _HintLine({required this.state});

  final TimerState state;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final String hint;
    if (state.isIdle) {
      hint = 'Tap start. That is the whole setup.';
    } else if (state.isRunning) {
      hint = 'Breathe. Only the time is moving.';
    } else if (state.isPaused) {
      hint = 'Paused. Pick it up whenever.';
    } else {
      hint = 'Plan done. Stay or stop, both fine.';
    }
    return Text(
      hint,
      textAlign: TextAlign.center,
      style: theme.textTheme.bodySmall?.copyWith(
        fontSize: 11.5,
        height: 1.3,
        color: theme.colorScheme.onSurface.withAlpha(125),
      ),
    );
  }
}

/// One quiet line under the disk: how much ran, and how many of the 233 dots
/// are still lit. Same idea as the concept's `ELAPSED 2:00 · 200 TOTAL DOTS`.
class _ProgressFooter extends StatelessWidget {
  const _ProgressFooter({required this.state});

  final TimerState state;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    const int total = AppSpiral.particleCount;
    final int lit = (total * (state.isOverrun ? 0 : state.progress)).round();

    return Text(
      'ELAPSED ${formatClock(state.elapsed)}   ·   $lit / $total DOTS LEFT',
      textAlign: TextAlign.center,
      style: theme.textTheme.labelSmall?.copyWith(
        fontSize: 10,
        letterSpacing: 1.6,
        color: theme.colorScheme.onSurface.withAlpha(120),
      ),
    );
  }
}

class _SoundRow extends ConsumerWidget {
  const _SoundRow({required this.state});

  final TimerState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TimerNotifier notifier = ref.read(timerProvider.notifier);
    final bool enabled = state.sound != SoundOption.none;
    final ThemeData theme = Theme.of(context);

    return Container(
      padding: const EdgeInsets.fromLTRB(14, 2, 6, 2),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withAlpha(12),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Row(
        children: <Widget>[
          Icon(
            enabled ? Icons.graphic_eq : Icons.volume_off_outlined,
            size: 20,
            color: theme.colorScheme.onSurface.withAlpha(160),
          ),
          const SizedBox(width: 10),
          PopupMenuButton<SoundOption>(
            enabled: enabled,
            onSelected: notifier.setSound,
            itemBuilder: (BuildContext context) => <PopupMenuEntry<SoundOption>>[
              for (final SoundOption option in SoundOption.values)
                if (option != SoundOption.none)
                  PopupMenuItem<SoundOption>(
                    value: option,
                    child: Text(option.label),
                  ),
            ],
            child: Text(
              enabled ? state.sound.label : 'Silence',
              style: theme.textTheme.labelLarge,
            ),
          ),
          const Spacer(),
          Switch.adaptive(
            value: enabled,
            onChanged: (bool value) =>
                notifier.setSound(value ? SoundOption.brown : SoundOption.none),
          ),
        ],
      ),
    );
  }
}

class _Controls extends ConsumerWidget {
  const _Controls({required this.state});

  final TimerState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TimerNotifier notifier = ref.read(timerProvider.notifier);
    final ButtonStyle big = FilledButton.styleFrom(
      minimumSize: const Size.fromHeight(56),
      shape: const StadiumBorder(),
    );
    final ButtonStyle tonal = FilledButton.styleFrom(
      minimumSize: const Size.fromHeight(56),
      shape: const StadiumBorder(),
      backgroundColor: Theme.of(context).colorScheme.primary.withAlpha(38),
      foregroundColor: Theme.of(context).colorScheme.onSurface,
    );

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: <Widget>[
        if (state.isIdle)
          FilledButton.icon(
            onPressed: notifier.start,
            icon: const Icon(Icons.play_arrow_rounded),
            label: const Text('Start focus'),
            style: big,
          ),
        if (state.isRunning)
          FilledButton.icon(
            onPressed: notifier.pause,
            icon: const Icon(Icons.pause_rounded),
            label: const Text('Pause'),
            style: tonal,
          ),
        if (state.isPaused)
          FilledButton.icon(
            onPressed: notifier.start,
            icon: const Icon(Icons.play_arrow_rounded),
            label: const Text('Keep going'),
            style: big,
          ),
        if (state.isOverrun)
          FilledButton.icon(
            onPressed: notifier.start,
            icon: const Icon(Icons.refresh_rounded),
            label: const Text('Another round'),
            style: big,
          ),
        const SizedBox(height: 2),
        TextButton(
          onPressed: state.isIdle ? null : notifier.reset,
          child: Text(state.isOverrun ? 'Stop here' : 'Take a breath (reset)'),
        ),
      ],
    );
  }
}

class _TodayCard extends ConsumerWidget {
  const _TodayCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final int minutes = ref.watch(todayFocusMinutesProvider);
    final ThemeData theme = Theme.of(context);
    return Container(
      padding: const EdgeInsets.all(18),
      decoration: BoxDecoration(
        color: theme.colorScheme.primary.withAlpha(18),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          Text('Today', style: theme.textTheme.labelLarge),
          const SizedBox(height: 4),
          Text('$minutes min', style: theme.textTheme.headlineSmall),
          const SizedBox(height: 4),
          Text(
            'No streaks to break here.',
            style: theme.textTheme.bodySmall?.copyWith(
              color: theme.colorScheme.onSurface.withAlpha(140),
            ),
          ),
        ],
      ),
    );
  }
}
