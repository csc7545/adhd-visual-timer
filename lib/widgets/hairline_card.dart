import 'package:material_ui/material_ui.dart';

import '../common/tokens.dart';

/// A hairline-bordered surface on paper: the one way this app raises anything.
///
/// [HairlineCard] and [HairlineSurface] are the same object at two strengths, so
/// a card, a capsule and a dialog can never disagree about how a surface is
/// drawn — only [AppRadius.card] or [AppRadius.control] changes.
class HairlineSurface extends StatelessWidget {
  const HairlineSurface({
    super.key,
    required this.child,
    this.padding,
    this.radius = AppRadius.control,
    this.color,
    this.borderColor,
    this.height,
    this.shadow = false,
    this.alignment,
  });

  final Widget child;
  final EdgeInsetsGeometry? padding;

  /// One of [AppRadius]. Never an invented number.
  final double radius;

  final Color? color;
  final Color? borderColor;
  final double? height;

  /// True only where a surface genuinely floats above the page.
  final bool shadow;

  final AlignmentGeometry? alignment;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = AppPalette.of(context);
    return Container(
      height: height,
      padding: padding,
      alignment: alignment,
      decoration: BoxDecoration(
        color: color ?? p.surface,
        borderRadius: BorderRadius.circular(radius),
        border: Border.all(
          color: borderColor ?? p.hairline,
          width: AppStroke.hairline,
        ),
        boxShadow: shadow
            ? <BoxShadow>[
                BoxShadow(
                  color: p.shadow,
                  blurRadius: 10,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: child,
    );
  }
}

/// A white card on warm paper: 1 px hairline first, the faintest shadow second.
///
/// Used for every bento tile, inset group and empty state, so elevation in this
/// app always reads the same way.
class HairlineCard extends StatelessWidget {
  const HairlineCard({
    super.key,
    required this.child,
    this.padding = const EdgeInsets.all(AppSpace.lg),
    this.color,
    this.borderColor,
  });

  final Widget child;
  final EdgeInsetsGeometry padding;
  final Color? color;
  final Color? borderColor;

  @override
  Widget build(BuildContext context) {
    return HairlineSurface(
      padding: padding,
      radius: AppRadius.card,
      color: color,
      borderColor: borderColor,
      shadow: true,
      child: child,
    );
  }
}

/// The 1 px line between rows inside a card or list.
class HairlineDivider extends StatelessWidget {
  const HairlineDivider({super.key, this.indent = 0, this.endIndent = 0});

  final double indent;
  final double endIndent;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = AppPalette.of(context);
    return Container(
      height: AppStroke.hairline,
      margin: EdgeInsetsDirectional.only(start: indent, end: endIndent),
      color: p.divider,
    );
  }
}

/// The small uppercase label that introduces a screen, a group or a trailing
/// value: `TODAY`, `APPEARANCE`, `60 MIN TODAY`.
class Eyebrow extends StatelessWidget {
  const Eyebrow(this.text, {super.key, this.color});

  final String text;
  final Color? color;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = AppPalette.of(context);
    return Text(
      text.toUpperCase(),
      style: AppText.eyebrow.copyWith(color: color ?? p.inkFaint),
    );
  }
}
