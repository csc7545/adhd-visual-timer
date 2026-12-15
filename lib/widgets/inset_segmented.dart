import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../common/theme.dart';

/// One cell of an [InsetSegmented] control.
class SegmentOption<T> {
  const SegmentOption({
    required this.value,
    required this.label,
    this.unit,
    this.keyName,
    this.semanticsLabel,
  });

  final T value;

  /// Main label, e.g. `25` or `System`.
  final String label;

  /// Thin unit beside the label, e.g. `m`.
  final String? unit;

  /// Stable name for the widget key (`preset-25`), used by tests.
  final String? keyName;

  final String? semanticsLabel;
}

/// Inset segmented capsule: a sunken track with the active cell floating on it
/// as a white pill.
///
/// This replaces `ChoiceChip` everywhere. Cells share the available width so the
/// control reads as one object; when there are more cells than fit (custom
/// presets), the track scrolls inside its own rounded clip.
class InsetSegmented<T> extends StatelessWidget {
  const InsetSegmented({
    super.key,
    required this.options,
    required this.selected,
    required this.onSelected,
    this.height = 44,
    this.minCellWidth = 54,
    this.radius = 22,
    this.cellRadius,
    this.padding = 4,
    this.keyPrefix = 'segment',
  });

  final List<SegmentOption<T>> options;
  final T selected;
  final ValueChanged<T> onSelected;
  final double height;
  final double minCellWidth;
  final double radius;
  final double? cellRadius;
  final double padding;
  final String keyPrefix;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = AppPalette.of(context);
    final double cellHeight = height - padding * 2;

    return Container(
      height: height,
      padding: EdgeInsets.all(padding),
      decoration: BoxDecoration(
        color: p.sunken,
        borderRadius: BorderRadius.circular(radius),
      ),
      child: LayoutBuilder(
        builder: (BuildContext context, BoxConstraints constraints) {
          final double available = constraints.maxWidth;
          final double cellWidth = math.max(
            minCellWidth,
            available / math.max(1, options.length),
          );
          return SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: options.length * cellWidth <= available
                ? const NeverScrollableScrollPhysics()
                : const ClampingScrollPhysics(),
            child: Row(
              children: <Widget>[
                for (final SegmentOption<T> option in options)
                  SizedBox(
                    width: cellWidth,
                    child: _Cell(
                      option: option,
                      selected: option.value == selected,
                      height: cellHeight,
                      radius: cellRadius ?? (cellHeight + 2) / 2,
                      palette: p,
                      onTap: () => onSelected(option.value),
                      keyPrefix: keyPrefix,
                    ),
                  ),
              ],
            ),
          );
        },
      ),
    );
  }
}

class _Cell<T> extends StatelessWidget {
  const _Cell({
    required this.option,
    required this.selected,
    required this.height,
    required this.radius,
    required this.palette,
    required this.onTap,
    required this.keyPrefix,
  });

  final SegmentOption<T> option;
  final bool selected;
  final double height;
  final double radius;
  final AppPalette palette;
  final VoidCallback onTap;
  final String keyPrefix;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = palette;
    final Text label = Text(
      option.label,
      maxLines: 1,
      style: AppText.segment.copyWith(
        fontSize: 13,
        fontWeight: selected ? FontWeight.w600 : FontWeight.w500,
        color: selected ? p.ink : p.inkMuted,
      ),
    );
    final String? unit = option.unit;

    return KeyedSubtree(
      key: ValueKey<String>('$keyPrefix-${option.keyName ?? option.label}'),
      child: Semantics(
        button: true,
        selected: selected,
        label: option.semanticsLabel ?? '${option.label}${unit ?? ''}',
        child: GestureDetector(
          behavior: HitTestBehavior.opaque,
          onTap: onTap,
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 180),
            curve: Curves.easeOutCubic,
            height: height,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: selected ? p.surface : Colors.transparent,
              borderRadius: BorderRadius.circular(radius),
              boxShadow: selected
                  ? <BoxShadow>[
                      BoxShadow(
                        color: p.shadow,
                        blurRadius: 6,
                        offset: const Offset(0, 1),
                      ),
                    ]
                  : const <BoxShadow>[],
            ),
            child: unit == null
                ? label
                : Row(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.baseline,
                    textBaseline: TextBaseline.alphabetic,
                    children: <Widget>[
                      label,
                      const SizedBox(width: 1),
                      Text(
                        unit,
                        style: AppText.segment.copyWith(
                          fontSize: 10.5,
                          fontWeight: FontWeight.w500,
                          color: selected ? p.inkMuted : p.inkFaint,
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
