import 'package:material_ui/material_ui.dart';

import '../common/tokens.dart';

/// How the one primary action is drawn.
///
/// Two variants, one colour family: [solid] is the ink fill that starts
/// something, [outlined] is the same ink as a 1 px edge and label, used while a
/// block is already in flight (`Pause`). The fill never flips to a different
/// colour, so the button means the same thing in every state.
enum PrimaryPillStyle { solid, outlined }

/// The primary action: a 54 px ink pill with [AppRadius.control] corners, and a
/// 0.98 press scale instead of a ripple.
class PrimaryPill extends StatefulWidget {
  const PrimaryPill({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.style = PrimaryPillStyle.solid,
  });

  final String label;
  final IconData? icon;
  final PrimaryPillStyle style;
  final VoidCallback? onPressed;

  @override
  State<PrimaryPill> createState() => _PrimaryPillState();
}

class _PrimaryPillState extends State<PrimaryPill> {
  bool _pressed = false;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = AppPalette.of(context);
    final bool enabled = widget.onPressed != null;
    final bool outlined = widget.style == PrimaryPillStyle.outlined;
    final Color background = outlined ? p.surface : p.ctaBg;
    final Color foreground = outlined ? p.ink : p.ctaLabel;
    final IconData? icon = widget.icon;

    return Semantics(
      button: true,
      enabled: enabled,
      label: widget.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTapDown: enabled ? (_) => setState(() => _pressed = true) : null,
        onTapUp: enabled ? (_) => setState(() => _pressed = false) : null,
        onTapCancel: enabled ? () => setState(() => _pressed = false) : null,
        onTap: widget.onPressed,
        child: AnimatedScale(
          scale: _pressed ? 0.98 : 1,
          duration: const Duration(milliseconds: 120),
          curve: Curves.easeOutCubic,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            height: 54,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: background,
              borderRadius: BorderRadius.circular(AppRadius.control),
              border: outlined
                  ? Border.all(color: p.ink, width: AppStroke.hairline)
                  : null,
              boxShadow: outlined
                  ? null
                  : <BoxShadow>[
                      BoxShadow(
                        color: p.shadow,
                        blurRadius: 12,
                        offset: const Offset(0, 3),
                      ),
                    ],
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: <Widget>[
                if (icon != null) ...<Widget>[
                  Icon(icon, size: 18, color: foreground),
                  const SizedBox(width: AppSpace.sm),
                ],
                Text(
                  widget.label,
                  style: AppText.button.copyWith(color: foreground),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

/// A 38 px tall, borderless text action (`Take a breath`). Always visible on the
/// timer screen so the way out is never hidden.
class TextAction extends StatelessWidget {
  const TextAction({super.key, required this.label, required this.onPressed});

  final String label;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = AppPalette.of(context);
    final bool enabled = onPressed != null;
    return Semantics(
      button: true,
      enabled: enabled,
      label: label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onPressed,
        child: SizedBox(
          height: 38,
          child: Center(
            child: Text(
              label,
              style: AppText.body.copyWith(
                fontWeight: FontWeight.w500,
                color: enabled ? p.inkMuted : p.inkFaint.withAlpha(165),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
