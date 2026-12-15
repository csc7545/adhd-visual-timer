import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

/// Paints the shrinking focus disk: a ring that empties clockwise from 12
/// o'clock, a soft inner area whose *area* shrinks with the remaining time, and
/// minute ticks so the eye can judge how much is left without reading digits.
class VisualDiskPainter extends CustomPainter {
  const VisualDiskPainter({
    required this.progress,
    required this.diskColor,
    required this.trackColor,
    required this.tickColor,
    this.strokeWidth = 16,
    this.tickCount = 60,
  });

  /// 1.0 = full time left, 0.0 = plan used up.
  final double progress;
  final Color diskColor;
  final Color trackColor;
  final Color tickColor;
  final double strokeWidth;
  final int tickCount;

  @override
  void paint(Canvas canvas, Size size) {
    final double safeProgress =
        progress.isNaN ? 0.0 : progress.clamp(0.0, 1.0).toDouble();
    final Offset center = Offset(size.width / 2, size.height / 2);
    final double radius =
        (math.min(size.width, size.height) - strokeWidth) / 2;
    if (radius <= 0) return;

    final Paint track = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..color = trackColor;
    canvas.drawCircle(center, radius, track);

    _paintTicks(canvas, center, radius);

    final double sweep = 2 * math.pi * safeProgress;
    if (sweep > 0.01) {
      final Paint arc = Paint()
        ..style = PaintingStyle.stroke
        ..strokeWidth = strokeWidth
        ..strokeCap = StrokeCap.round
        ..color = diskColor;
      canvas.drawArc(
        Rect.fromCircle(center: center, radius: radius),
        -math.pi / 2,
        sweep,
        false,
        arc,
      );
    }

    // Inner area shrinks by area, not by radius: sqrt keeps the perceived
    // amount of "left" honest.
    final double innerRadius = radius * math.sqrt(safeProgress);
    if (innerRadius > 0.5) {
      final Paint fill = Paint()
        ..style = PaintingStyle.fill
        ..color = diskColor.withAlpha(26);
      canvas.drawCircle(center, innerRadius, fill);
    }
  }

  void _paintTicks(Canvas canvas, Offset center, double radius) {
    final Paint paint = Paint()
      ..color = tickColor
      ..strokeWidth = 1.5
      ..strokeCap = StrokeCap.round;
    final double outer = radius - strokeWidth / 2 - 6;
    final double inner = outer - 7;
    if (inner <= 0) return;
    for (int i = 0; i < tickCount; i++) {
      final double angle = -math.pi / 2 + (2 * math.pi * i / tickCount);
      final double cos = math.cos(angle);
      final double sin = math.sin(angle);
      canvas.drawLine(
        Offset(center.dx + cos * inner, center.dy + sin * inner),
        Offset(center.dx + cos * outer, center.dy + sin * outer),
        paint,
      );
    }
  }

  @override
  bool shouldRepaint(covariant VisualDiskPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.diskColor != diskColor ||
        oldDelegate.trackColor != trackColor ||
        oldDelegate.tickColor != tickColor ||
        oldDelegate.strokeWidth != strokeWidth;
  }
}

/// [VisualDiskPainter] with a short tween so a 10 fps state update still looks
/// like a smoothly sliding disk.
class VisualDisk extends StatelessWidget {
  const VisualDisk({
    super.key,
    required this.progress,
    required this.diskColor,
    required this.trackColor,
    required this.tickColor,
    this.strokeWidth = 16,
    this.child,
  });

  final double progress;
  final Color diskColor;
  final Color trackColor;
  final Color tickColor;
  final double strokeWidth;
  final Widget? child;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: progress, end: progress),
        duration: const Duration(milliseconds: 140),
        curve: Curves.linear,
        builder: (BuildContext context, double value, Widget? inner) {
          return CustomPaint(
            painter: VisualDiskPainter(
              progress: value,
              diskColor: diskColor,
              trackColor: trackColor,
              tickColor: tickColor,
              strokeWidth: strokeWidth,
            ),
            child: inner,
          );
        },
        child: Center(child: child),
      ),
    );
  }
}
