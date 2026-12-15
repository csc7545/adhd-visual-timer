import 'package:material_ui/material_ui.dart';

import '../common/theme.dart';

/// The primary action: a 54 px ink-charcoal pill (or a held, tonal one while a
/// block is running), with a 0.98 press scale instead of a ripple.
class PrimaryPill extends StatefulWidget {
  const PrimaryPill({
    super.key,
    required this.label,
    required this.onPressed,
    this.icon,
    this.tonal = false,
  });

  final String label;
  final IconData? icon;
  final bool tonal;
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
    final Color background = widget.tonal ? p.surface : p.ctaBg;
    final Color foreground = widget.tonal ? p.ink : p.ctaLabel;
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
              borderRadius: BorderRadius.circular(27),
              border: widget.tonal ? Border.all(color: p.hairline) : null,
              boxShadow: widget.tonal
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
                  const SizedBox(width: 8),
                ],
                Text(
                  widget.label,
                  style: AppText.segment.copyWith(
                    fontSize: 15,
                    fontWeight: FontWeight.w600,
                    color: foreground,
                  ),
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
                fontSize: 12.5,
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
