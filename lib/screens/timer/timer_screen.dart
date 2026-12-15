import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../common/constants.dart';
import '../../common/tokens.dart';
import '../../common/utils.dart';
import '../../data/models/timer_status.dart';
import '../../providers/presence_provider.dart';
import '../../providers/session_provider.dart';
import '../../providers/timer_provider.dart';
import '../../widgets/app_page_header.dart';
import '../../widgets/atoms.dart';
import '../../widgets/control_deck.dart';
import '../../widgets/hairline_card.dart';
import '../../widgets/inset_segmented.dart';
import '../../widgets/presence_line.dart';
import '../../widgets/primary_pill.dart';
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

  /// The disk is the one element measured in geometry rather than tokens: it
  /// takes whatever the page width allows, up to this size, and gives ground
  /// back on a short screen (360 × 640) so the deck never slides under the dock.
  static const double _maxDisk = 346;
  static const double _minDisk = 200;

  /// Everything on this page that is not the disk: page padding, header, preset
  /// bar, the meta / presence / hint block, the deck and the dock reserve —
  /// plus a little air for the three spacers. At 390 × 844 it leaves the disk
  /// its full 346 px; at 360 × 640 it trims the disk instead of pushing `Start
  /// focus` behind the floating dock.
  static const double _mobileChrome = 378;

  @override
  Widget build(BuildContext context) {
    final TimerState state = ref.watch(timerProvider);

    ref.listen<TimerState>(timerProvider, (
      TimerState? previous,
      TimerState next,
    ) {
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
    // The control deck sits one `lg` above the dock reserve, so the single row
    // floats over the paper instead of leaning on the dock.
    const double bottomInset = AppSpace.dockReserve + AppSpace.lg;
    return SafeArea(
      bottom: false,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double diskSize = math
              .min(
                math.min(constraints.maxWidth - AppSpace.page * 2, _maxDisk),
                constraints.maxHeight - _mobileChrome,
              )
              .clamp(_minDisk, _maxDisk)
              .toDouble();
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(
              AppSpace.page,
              AppSpace.lg,
              AppSpace.page,
              bottomInset,
            ),
            child: ConstrainedBox(
              constraints: BoxConstraints(
                minHeight: constraints.maxHeight - AppSpace.lg - bottomInset,
              ),
              child: IntrinsicHeight(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    const _TimerHeader(),
                    const SizedBox(height: AppSpace.lg),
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
                    _MetaLine(state: state),
                    const SizedBox(height: AppSpace.xs),
                    const _PresenceRow(),
                    const SizedBox(height: AppSpace.xs),
                    _HintLine(state: state),
                    const Spacer(),
                    _Deck(state: state),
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
      bottom: false,
      child: Padding(
        padding: const EdgeInsets.fromLTRB(
          AppSpace.pageWide,
          AppSpace.lg,
          AppSpace.pageWide,
          AppSpace.dockReserve,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: <Widget>[
            Expanded(
              flex: 5,
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: <Widget>[
                  Flexible(
                    child: ConstrainedBox(
                      constraints: const BoxConstraints(maxWidth: 420),
                      child: AspectRatio(
                        aspectRatio: 1,
                        child: _Disk(state: state),
                      ),
                    ),
                  ),
                  const SizedBox(height: AppSpace.xl),
                  _MetaLine(state: state),
                  const SizedBox(height: AppSpace.xs),
                  const _PresenceRow(),
                  const SizedBox(height: AppSpace.xs),
                  _HintLine(state: state),
                ],
              ),
            ),
            const SizedBox(width: AppSpace.xxl + AppSpace.xs),
            Expanded(
              flex: 4,
              child: SingleChildScrollView(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: <Widget>[
                    const _TimerHeader(),
                    const SizedBox(height: AppSpace.lg),
                    _PresetBar(
                      customPresets: _customPresets,
                      onAddCustom: _addCustomPreset,
                    ),
                    const SizedBox(height: AppSpace.xl),
                    _Deck(state: state),
                    const SizedBox(height: AppSpace.xl),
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
          title: const Text('Custom length'),
          content: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: <Widget>[
              TextField(
                controller: controller,
                autofocus: true,
                keyboardType: TextInputType.number,
                style: AppText.fieldValue.copyWith(
                  color: AppPalette.of(dialogContext).ink,
                ),
                decoration: const InputDecoration(
                  hintText: 'Minutes',
                  suffixText: 'min',
                ),
                onSubmitted: (String value) =>
                    Navigator.of(dialogContext).pop(int.tryParse(value.trim())),
              ),
              const SizedBox(height: AppSpace.md),
              const _DialogNote('Anywhere from 1 to 180. No wrong answer.'),
            ],
          ),
          actions: <Widget>[
            TextButton(
              onPressed: () => Navigator.of(dialogContext).pop(),
              child: Text(
                'Cancel',
                style: AppText.body.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppPalette.of(dialogContext).inkFaint,
                ),
              ),
            ),
            TextButton(
              onPressed: () =>
                  Navigator.of(dialogContext)
                      .pop(int.tryParse(controller.text.trim())),
              child: Text(
                'Use',
                style: AppText.body.copyWith(
                  fontWeight: FontWeight.w600,
                  color: AppPalette.of(dialogContext).sage,
                ),
              ),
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

/// The page top, identical to History and Settings: same eyebrow, same title
/// size, same paddings. The day's collected minutes ride on the eyebrow line so
/// the header never grows taller than the disk can afford.
class _TimerHeader extends ConsumerWidget {
  const _TimerHeader();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final int minutes = ref.watch(todayFocusMinutesProvider);
    return AppPageHeader(
      eyebrow: 'Timer',
      title: 'Right now',
      subtitle: 'Time you can see, not a number to read.',
      // Nothing collected yet is not a score of zero: the slot stays empty.
      trailing: minutes == 0 ? null : Eyebrow('$minutes min today'),
    );
  }
}

/// The preset control: an inset track with the active length floating on it,
/// and one compact `+` at the end for anything else.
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

    return Row(
      children: <Widget>[
        Expanded(
          child: InsetSegmented<int>(
            options: <SegmentOption<int>>[
              for (final int value in minutes)
                SegmentOption<int>(
                  value: value,
                  label: '$value',
                  unit: 'm',
                  keyName: '$value',
                  semanticsLabel: '$value minutes',
                ),
            ],
            selected: state.totalMinutes,
            keyPrefix: 'preset',
            onSelected: (int value) =>
                ref.read(timerProvider.notifier).selectPreset(value),
          ),
        ),
        const SizedBox(width: AppSpace.sm),
        SquircleIconButton(
          key: const ValueKey<String>('preset-add'),
          icon: Icons.add_rounded,
          semanticsLabel: 'Custom length',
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
    final int totalMs = state.total.inMilliseconds;
    final double overtime = totalMs <= 0
        ? 0
        : (state.overrunTime.inMilliseconds / totalMs)
              .clamp(0.0, 1.0)
              .toDouble();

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
    final AppPalette p = AppPalette.of(context);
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
      padding: const EdgeInsets.all(AppSpace.xl),
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        mainAxisSize: MainAxisSize.min,
        children: <Widget>[
          FittedBox(
            fit: BoxFit.scaleDown,
            child: Text(clock, style: AppText.clock.copyWith(color: p.ink)),
          ),
          const SizedBox(height: AppSpace.md),
          Text(
            caption,
            textAlign: TextAlign.center,
            style: AppText.diskCaption.copyWith(color: p.inkFaint),
          ),
        ],
      ),
    );
  }
}

/// How much ran, and how many of the 233 dots are still lit.
class _MetaLine extends StatelessWidget {
  const _MetaLine({required this.state});

  final TimerState state;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = AppPalette.of(context);
    const int total = AppSpiral.particleCount;
    final int lit = (total * (state.isOverrun ? 0 : state.progress)).round();

    return Text(
      'ELAPSED ${formatClock(state.elapsed)}   ·   $lit / $total DOTS',
      textAlign: TextAlign.center,
      style: AppText.metaLine.copyWith(color: p.inkFaint),
    );
  }
}

/// Silent body doubling: the number of people focusing at the same moment,
/// with this phone counted while a block is actually in flight.
///
/// No names, no avatars, no notifications — the line is there so the empty
/// room is never quite empty, and it is quiet enough to ignore on a good day.
class _PresenceRow extends ConsumerWidget {
  const _PresenceRow();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final bool running = ref.watch(
      timerProvider.select((TimerState state) => state.isRunning),
    );
    final Presence? room = ref.watch(presenceProvider).valueOrNull;
    return PresenceLine(presence: room, active: running);
  }
}

/// The quiet line under the disk: the app's voice, small enough that it never
/// competes with the countdown.
class _HintLine extends StatelessWidget {
  const _HintLine({required this.state});

  final TimerState state;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = AppPalette.of(context);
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
      style: AppText.hint.copyWith(color: p.inkMuted),
    );
  }
}

/// Every control the timer has, in one 52 px row: sound capsule, one primary
/// action, and a reset square that only exists while a block is in flight.
///
/// The three-storey stack that used to sit here (sound capsule, full-width CTA,
/// text action) took 168 px and crowded the floating dock; this takes 52 and
/// hands the difference back to the spiral.
class _Deck extends ConsumerWidget {
  const _Deck({required this.state});

  final TimerState state;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final TimerNotifier notifier = ref.read(timerProvider.notifier);
    final bool sounding = state.sound != SoundOption.none;

    final Widget action;
    if (state.isIdle) {
      action = PrimaryPill(
        key: const ValueKey<String>('deck-action'),
        label: 'Start focus',
        icon: Icons.play_arrow_rounded,
        height: ControlDeck.height,
        onPressed: notifier.start,
      );
    } else if (state.isRunning) {
      action = PrimaryPill(
        key: const ValueKey<String>('deck-action'),
        label: 'Pause',
        icon: Icons.pause_rounded,
        style: PrimaryPillStyle.outlined,
        height: ControlDeck.height,
        onPressed: notifier.pause,
      );
    } else if (state.isPaused) {
      action = PrimaryPill(
        key: const ValueKey<String>('deck-action'),
        label: 'Resume',
        icon: Icons.play_arrow_rounded,
        height: ControlDeck.height,
        onPressed: notifier.start,
      );
    } else {
      action = PrimaryPill(
        key: const ValueKey<String>('deck-action'),
        label: 'Another round',
        icon: Icons.play_arrow_rounded,
        height: ControlDeck.height,
        onPressed: notifier.start,
      );
    }

    return ControlDeck(
      soundIcon: sounding
          ? Icons.graphic_eq_rounded
          : Icons.volume_off_outlined,
      soundLabel: state.sound.shortLabel,
      soundSemantics: 'Sound: ${state.sound.label}. Tap to change.',
      soundOn: sounding,
      onSoundTap: () {
        const List<SoundOption> options = SoundOption.values;
        final int next = (options.indexOf(state.sound) + 1) % options.length;
        notifier.setSound(options[next]);
      },
      action: action,
      onReset: state.isIdle ? null : notifier.reset,
    );
  }
}

class _TodayCard extends ConsumerWidget {
  const _TodayCard();

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final int minutes = ref.watch(todayFocusMinutesProvider);
    final AppPalette p = AppPalette.of(context);
    return HairlineCard(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: <Widget>[
          const Eyebrow('Today'),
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
          const SizedBox(height: AppSpace.xs),
          Text(
            'No streaks to break here.',
            style: AppText.meta.copyWith(color: p.inkFaint),
          ),
        ],
      ),
    );
  }
}

class _DialogNote extends StatelessWidget {
  const _DialogNote(this.text);

  final String text;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = AppPalette.of(context);
    return Text(text, style: AppText.footnote.copyWith(color: p.inkFaint));
  }
}
