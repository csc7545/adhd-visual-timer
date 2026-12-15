import 'package:material_ui/material_ui.dart';

import '../common/tokens.dart';
import 'atoms.dart';
import 'hairline_card.dart';

/// The timer's whole control surface, in one 52 px row.
///
/// Three pieces, one line: the sound capsule on the left, the primary action
/// filling what is left, and a reset squircle that exists only while a block is
/// in flight. Idle is deliberately two pieces — with nothing to reset, a third
/// slot would just be a hole in the row.
///
/// Every piece shares [height], so the deck reads as one shelf instead of three
/// stacked controls, and the paper it frees goes back to the spiral above.
class ControlDeck extends StatelessWidget {
  const ControlDeck({
    super.key,
    required this.soundIcon,
    required this.soundLabel,
    required this.soundSemantics,
    required this.soundOn,
    required this.onSoundTap,
    required this.action,
    this.onReset,
  });

  /// The height every piece in the deck shares: capsule, pill and reset square.
  static const double height = 52;

  /// The sound capsule's fixed slot. Fixed, not intrinsic, so cycling
  /// `Silence → Brown → Rain → Fire` never moves the action pill beside it;
  /// wide enough for `Silence` at 1.2 × text scale, and it still leaves the
  /// action ~170 px at 390 px wide (and ~140 px at 360).
  static const double soundWidth = 104;

  /// Below this much deck, the sound capsule drops its word and becomes a
  /// 52 px icon square, so the action keeps room for `Another round`. The phone
  /// (346 px of deck at 390) never gets here; a tablet's narrow right column
  /// and a 320 px phone do.
  static const double compactBelow = 300;

  /// Speaker glyph: equaliser when a soundscape is on, muted speaker when not.
  final IconData soundIcon;

  /// One word: `Silence` · `Brown` · `Rain` · `Fire`.
  final String soundLabel;

  /// What a screen reader hears instead: `Sound: Brown noise. Tap to change.`
  final String soundSemantics;

  final bool soundOn;
  final VoidCallback onSoundTap;

  /// The primary action, already built for the current phase.
  final Widget action;

  /// Drops the block and returns to idle. Null in idle: the deck is two pieces.
  final VoidCallback? onReset;

  @override
  Widget build(BuildContext context) {
    final VoidCallback? reset = onReset;
    return SizedBox(
      height: height,
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final bool compact = constraints.maxWidth < compactBelow;
          return Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: <Widget>[
              SizedBox(
                width: compact ? height : soundWidth,
                child: _SoundButton(
                  icon: soundIcon,
                  label: soundLabel,
                  semantics: soundSemantics,
                  on: soundOn,
                  compact: compact,
                  onTap: onSoundTap,
                ),
              ),
              const SizedBox(width: AppSpace.sm),
              Expanded(child: action),
              // 8 + 52 appear only while something is in flight, and fade in so
              // the pill's width change reads as a settle rather than a jump.
              AnimatedSize(
                duration: const Duration(milliseconds: 200),
                curve: Curves.easeOutCubic,
                alignment: Alignment.centerRight,
                child: reset == null
                    ? const SizedBox.shrink()
                    : Padding(
                        padding: const EdgeInsets.only(left: AppSpace.sm),
                        child: Tooltip(
                          message: 'Take a breath',
                          child: SquircleIconButton(
                            key: const ValueKey<String>('deck-reset'),
                            icon: Icons.refresh_rounded,
                            size: height,
                            iconSize: 20,
                            semanticsLabel: 'Take a breath',
                            onPressed: reset,
                          ),
                        ),
                      ),
              ),
            ],
          );
        },
      ),
    );
  }
}

/// The sound end of the deck: a 52 px hairline squircle, icon plus one word.
///
/// Tapping cycles silence → brown → rain → fire. No switch, no dropdown, no
/// panel; the word itself is the state, which is why it stays short.
class _SoundButton extends StatelessWidget {
  const _SoundButton({
    required this.icon,
    required this.label,
    required this.semantics,
    required this.on,
    required this.compact,
    required this.onTap,
  });

  final IconData icon;
  final String label;
  final String semantics;
  final bool on;

  /// Icon only: the word does not fit beside the action, so it moves to the
  /// tooltip's job and stays in the spoken label.
  final bool compact;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = AppPalette.of(context);
    final Color glyph = on ? p.sage : p.inkFaint;
    return Semantics(
      button: true,
      label: semantics,
      child: GestureDetector(
        key: const ValueKey<String>('deck-sound'),
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: HairlineSurface(
          radius: AppRadius.control,
          padding: compact
              ? null
              : const EdgeInsets.symmetric(horizontal: AppSpace.md),
          alignment: compact ? Alignment.center : null,
          child: compact
              ? Icon(icon, size: 18, color: glyph)
              : Row(
                  children: <Widget>[
                    Icon(icon, size: 16, color: glyph),
                    const SizedBox(width: AppSpace.sm),
                    Flexible(
                      child: Text(
                        label,
                        maxLines: 1,
                        softWrap: false,
                        overflow: TextOverflow.fade,
                        style: AppText.body.copyWith(
                          fontWeight: FontWeight.w500,
                          color: on ? p.ink : p.inkMuted,
                        ),
                      ),
                    ),
                  ],
                ),
        ),
      ),
    );
  }
}
