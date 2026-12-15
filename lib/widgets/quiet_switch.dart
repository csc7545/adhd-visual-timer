import 'package:material_ui/material_ui.dart';

import '../common/tokens.dart';

/// A quiet toggle: 46 × 28 sunken track, sage when on, paper knob.
///
/// Material's `Switch` is too loud for this app — its thumb, outline and ripple
/// read as an operating-system control rather than part of the page. Geometry is
/// [AppRadius.full] because a switch is a circle, like the dots.
class QuietSwitch extends StatelessWidget {
  const QuietSwitch({
    super.key,
    required this.value,
    required this.onChanged,
    this.semanticsLabel,
  });

  final bool value;
  final ValueChanged<bool> onChanged;
  final String? semanticsLabel;

  static const double _width = 46;
  static const double _height = 28;
  static const double _knob = 22;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = AppPalette.of(context);

    return Semantics(
      toggled: value,
      label: semanticsLabel,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: () => onChanged(!value),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          curve: Curves.easeInOut,
          width: _width,
          height: _height,
          padding: const EdgeInsets.all(2),
          decoration: BoxDecoration(
            color: value ? p.sage : p.sunken,
            borderRadius: BorderRadius.circular(AppRadius.full),
            border: Border.all(
              color: value ? p.sage : p.hairline,
              width: AppStroke.hairline,
            ),
          ),
          child: AnimatedAlign(
            duration: const Duration(milliseconds: 200),
            curve: Curves.easeInOut,
            alignment: value ? Alignment.centerRight : Alignment.centerLeft,
            child: Container(
              width: _knob,
              height: _knob,
              decoration: BoxDecoration(
                color: p.surface,
                shape: BoxShape.circle,
                boxShadow: <BoxShadow>[
                  BoxShadow(
                    color: p.shadow,
                    blurRadius: 3,
                    offset: const Offset(0, 1),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
