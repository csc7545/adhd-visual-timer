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

/// Screen 1. One tap starts focus; the disk shows time physically shrinking.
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
              math.min(constraints.maxWidth - 56, 320).clamp(180.0, 320.0).toDouble();
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 16, 20, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: <Widget>[
                _PresetBar(
                  customPresets: _customPresets,
                  onAddCustom: _addCustomPreset,
                ),
                const SizedBox(height: 28),
                Center(
                  child: SizedBox.square(
                    dimension: diskSize,
                    child: _Disk(state: state),
                  ),
                ),
                const SizedBox(height: 28),
                _SoundRow(state: state),
                const SizedBox(height: 18),
                _Controls(state: state),
              ],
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
              child: Center(
                child: SizedBox.square(
                  dimension: 380,
                  child: _Disk(state: state),
                ),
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
                    const SizedBox(height: 24),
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

class _PresetBar extends ConsumerWidget {
  const _PresetBar({required this.customPresets, required this.onAddCustom});

  final List<int> customPresets;
  final VoidCallback onAddCustom;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TimerState state = ref.watch(timerProvider);
    final List<int> minutes = <int>[
      ...AppConstants.presetMinutes,
      ...customPresets,
    ];
    return Wrap(
      spacing: 8,
      runSpacing: 8,
      children: <Widget>[
        for (final int value in minutes)
          ChoiceChip(
            label: Text('$value min'),
            selected: state.totalMinutes == value,
            onSelected: (_) =>
                ref.read(timerProvider.notifier).selectPreset(value),
          ),
        ActionChip(
          avatar: const Icon(Icons.add, size: 18),
          label: const Text('Custom'),
          onPressed: onAddCustom,
        ),
      ],
    );
  }
}

class _Disk extends StatelessWidget {
  const _Disk({required this.state});

  final TimerState state;

  @override
  Widget build(BuildContext context) {
    final ThemeData theme = Theme.of(context);
    final bool isDark = theme.brightness == Brightness.dark;
    final Color focusColor = isDark ? AppColors.focusSoft : AppColors.focus;
    final Color restColor = isDark ? AppColors.restSoft : AppColors.rest;
    final Color diskColor = state.isOverrun
        ? restColor
        : state.isPaused
            ? focusColor.withAlpha(150)
            : focusColor;

    return VisualDisk(
      progress: state.progress,
      diskColor: diskColor,
      trackColor: theme.colorScheme.onSurface.withAlpha(22),
      tickColor: theme.colorScheme.onSurface.withAlpha(34),
      strokeWidth: 16,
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

    final String caption = state.isOverrun ? 'overtime' : '${state.totalMinutes} min focus';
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

    return Padding(
      padding: const EdgeInsets.all(28),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: <Widget>[
          Text(
            caption,
            textAlign: TextAlign.center,
            style: theme.textTheme.labelMedium?.copyWith(
              color: scheme.onSurface.withAlpha(150),
              letterSpacing: 1.2,
            ),
          ),
          const SizedBox(height: 6),
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(
              clock,
              style: AppTheme.timeDisplay(scheme.onSurface),
            ),
          ),
          const SizedBox(height: 10),
          Text(
            hint,
            textAlign: TextAlign.center,
            style: theme.textTheme.bodySmall?.copyWith(
              color: scheme.onSurface.withAlpha(140),
            ),
          ),
        ],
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

    return Row(
      children: <Widget>[
        Icon(
          enabled ? Icons.graphic_eq : Icons.volume_off_outlined,
          size: 20,
          color: theme.colorScheme.onSurface.withAlpha(160),
        ),
        const SizedBox(width: 8),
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
          OutlinedButton.icon(
            onPressed: notifier.pause,
            icon: const Icon(Icons.pause_rounded),
            label: const Text('Pause'),
            style: OutlinedButton.styleFrom(
              minimumSize: const Size.fromHeight(56),
            ),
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
        const SizedBox(height: 4),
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
