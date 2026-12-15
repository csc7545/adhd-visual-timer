import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../common/tokens.dart';

/// A round mark: the leading dot on a history row, the today marker, and the
/// four position dots in the sound capsule.
///
/// The only shape in the app allowed to be a perfect circle besides the switch
/// knob, because a dot is data, not a surface.
class AppDot extends StatelessWidget {
  const AppDot({
    super.key,
    this.size = AppSpace.xs,
    this.color,
    this.visible = true,
  });

  final double size;

  /// Defaults to [AppPalette.sage], the single accent.
  final Color? color;

  /// False reserves the same space without painting — so a row of days never
  /// jumps when today moves.
  final bool visible;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = AppPalette.of(context);
    return SizedBox(
      width: size,
      height: size,
      child: DecoratedBox(
        decoration: BoxDecoration(
          shape: BoxShape.circle,
          color: visible ? (color ?? p.sage) : p.canvas,
        ),
      ),
    );
  }
}

/// A 44 px icon target with the control radius: `+` for a custom length.
///
/// Not a filled accent button — a control sits on the same hairline surface as
/// everything else and only borrows the ink for its glyph.
class SquircleIconButton extends StatelessWidget {
  const SquircleIconButton({
    super.key,
    required this.icon,
    required this.onPressed,
    this.semanticsLabel,
    this.size = 44,
    this.iconSize = 18,
  });

  final IconData icon;
  final VoidCallback? onPressed;
  final String? semanticsLabel;
  final double size;
  final double iconSize;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = AppPalette.of(context);
    final bool enabled = onPressed != null;

    return Semantics(
      button: true,
      enabled: enabled,
      label: semanticsLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onPressed,
        child: SizedBox.square(
          dimension: size,
          child: DecoratedBox(
            decoration: BoxDecoration(
              color: p.surface,
              borderRadius: BorderRadius.circular(AppRadius.control),
              border: Border.all(
                color: p.hairline,
                width: AppStroke.hairline,
              ),
            ),
            child: Icon(
              icon,
              size: iconSize,
              color: enabled ? p.ink : p.inkFaint,
            ),
          ),
        ),
      ),
    );
  }
}

/// A filled data mark: one day of the seven-day heatmap.
///
/// Grows from a 6 px stub to a full bar, always with [AppRadius.control] (or half
/// its own height when it is shorter than that), so a column reads as the same
/// squircle family as every control above it.
class BentoBar extends StatelessWidget {
  const BentoBar({super.key, required this.height, required this.color});

  final double height;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return Container(
      height: height,
      decoration: BoxDecoration(
        color: color,
        borderRadius: BorderRadius.circular(
          math.min(AppRadius.control, height / 2),
        ),
      ),
    );
  }
}
