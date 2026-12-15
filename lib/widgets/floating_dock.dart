import 'dart:ui' show ImageFilter;

import 'package:material_ui/material_ui.dart';

import '../common/tokens.dart';

/// One destination in the [FloatingDock].
class DockDestination {
  const DockDestination({
    required this.label,
    required this.icon,
    required this.activeIcon,
  });

  final String label;
  final IconData icon;
  final IconData activeIcon;
}

/// Floating dock: the app's only navigation.
///
/// A translucent surface over a blur, one hairline, and a sage-tinted capsule
/// that slides between three items. It floats above the page instead of sitting
/// on its edge, so nothing about it looks like the stock bottom bar.
///
/// Radius is [AppRadius.dock] outside and [AppRadius.card] inside, with
/// [AppSpace.xs] of padding: 20 − 4 = 16, so the two curves stay concentric.
/// The active capsule is [AppPalette.activeFill] with a [AppPalette.sage] glyph —
/// the same point colour as the switch, the heatmap and the spiral.
class FloatingDock extends StatelessWidget {
  const FloatingDock({
    super.key,
    required this.index,
    required this.destinations,
    required this.onSelected,
  });

  final int index;
  final List<DockDestination> destinations;
  final ValueChanged<int> onSelected;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = AppPalette.of(context);
    final BorderRadius shell = BorderRadius.circular(AppRadius.dock);

    return SafeArea(
      top: false,
      minimum: const EdgeInsets.only(bottom: 14),
      child: Align(
        alignment: Alignment.bottomCenter,
        heightFactor: 1,
        child: DecoratedBox(
          decoration: BoxDecoration(
            borderRadius: shell,
            boxShadow: <BoxShadow>[
              BoxShadow(
                color: p.shadow,
                blurRadius: 30,
                spreadRadius: -6,
                offset: const Offset(0, 10),
              ),
            ],
          ),
          child: ClipRRect(
            borderRadius: shell,
            child: BackdropFilter(
              filter: ImageFilter.blur(sigmaX: 24, sigmaY: 24),
              child: Container(
                padding: const EdgeInsets.all(AppSpace.xs),
                decoration: BoxDecoration(
                  color: p.dockFill,
                  borderRadius: shell,
                  border: Border.all(
                    color: p.hairline,
                    width: AppStroke.hairline,
                  ),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: <Widget>[
                    for (int i = 0; i < destinations.length; i++)
                      _DockItem(
                        key: ValueKey<String>(
                          'dock-${destinations[i].label.toLowerCase()}',
                        ),
                        destination: destinations[i],
                        selected: i == index,
                        onTap: () => onSelected(i),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

class _DockItem extends StatelessWidget {
  const _DockItem({
    super.key,
    required this.destination,
    required this.selected,
    required this.onTap,
  });

  final DockDestination destination;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final AppPalette p = AppPalette.of(context);
    final Color iconColor = selected ? p.sage : p.inkFaint;
    final Color labelColor = selected ? p.ink : p.inkMuted;

    return Semantics(
      button: true,
      selected: selected,
      label: destination.label,
      child: GestureDetector(
        behavior: HitTestBehavior.opaque,
        onTap: onTap,
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 220),
          curve: Curves.easeOutCubic,
          padding: const EdgeInsets.symmetric(
            horizontal: AppSpace.lg,
            vertical: AppSpace.sm,
          ),
          decoration: BoxDecoration(
            color: selected ? p.activeFill : Colors.transparent,
            borderRadius: BorderRadius.circular(AppRadius.card),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: <Widget>[
              Icon(
                selected ? destination.activeIcon : destination.icon,
                size: 20,
                color: iconColor,
              ),
              const SizedBox(height: AppSpace.xs),
              Text(
                destination.label,
                style: AppText.hint.copyWith(
                  fontWeight: FontWeight.w600,
                  color: labelColor,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
