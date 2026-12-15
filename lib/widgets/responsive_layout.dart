import 'package:material_ui/material_ui.dart';

/// Two layouts from one codebase: phone in portrait, and a 2-column layout for
/// tablets (`width >= 650`) that suits a stand on a desk.
///
/// Breakpoints follow the learn-flutter guide this project is based on.
class ResponsiveLayout extends StatelessWidget {
  const ResponsiveLayout({
    super.key,
    required this.mobile,
    this.tablet,
    this.desktop,
    this.tabletBreakpoint = 650,
    this.desktopBreakpoint = 1100,
  });

  /// Layout used below [tabletBreakpoint].
  final Widget mobile;

  /// Layout used from [tabletBreakpoint] up. Falls back to [mobile].
  final Widget? tablet;

  /// Layout used from [desktopBreakpoint] up. Falls back to [tablet].
  final Widget? desktop;

  final double tabletBreakpoint;
  final double desktopBreakpoint;

  static double _width(BuildContext context) =>
      MediaQuery.of(context).size.width;

  static bool isMobile(BuildContext context) => _width(context) < 650;

  static bool isTablet(BuildContext context) {
    final double width = _width(context);
    return width >= 650 && width < 1100;
  }

  static bool isDesktop(BuildContext context) => _width(context) >= 1100;

  /// True on tablets and larger — the case the 2-column timer cares about.
  static bool isTabletOrWider(BuildContext context) => _width(context) >= 650;

  @override
  Widget build(BuildContext context) {
    final double width = _width(context);
    if (width >= desktopBreakpoint && desktop != null) {
      return desktop!;
    }
    if (width >= tabletBreakpoint && tablet != null) {
      return tablet!;
    }
    return mobile;
  }
}
