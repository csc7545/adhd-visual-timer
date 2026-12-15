import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../common/theme.dart';

/// The focus disk as a phyllotaxis field: [particleCount] dots laid out on the
/// golden angle (≈137.508°), the way sunflower seeds pack, so the eye reads a
/// spiral of arms instead of a ring of ticks.
///
/// How much is left is told by light, not by numbers: the dots that are still
/// owed are drawn in sage-through-gold, and every dot already spent drops to a
/// paper-tone whisper. The lit wedge starts at twelve o'clock and gives way
/// clockwise, so a glance says "this much of the block is still mine".
///
/// Dots are placed on a doughnut (uniform area between [holeFactor] and the
/// rim) so the countdown typography in the middle never collides with them.
class FibonacciSpiralPainter extends CustomPainter {
  const FibonacciSpiralPainter({
    required this.progress,
    required this.colors,
    this.overtime = 0,
    this.particleCount = AppSpiral.particleCount,
    this.holeFactor = AppSpiral.holeFactor,
  });

  /// 1.0 = the whole block is still ahead, 0.0 = the plan is used up.
  final double progress;

  /// Overtime as a fraction of the planned block (0..1). It grows back out of
  /// twelve o'clock in amber, so extra time reads as a small bonus sweep.
  final double overtime;

  final SpiralColors colors;

  /// 233 is a Fibonacci number, which is what makes the arms line up.
  final int particleCount;

  /// Inner radius as a fraction of the outer radius — the hole the clock sits in.
  final double holeFactor;

  /// 360° × (1 − 1/φ) = 137.507…°, the angle that never repeats a spoke.
  static final double goldenAngle = math.pi * (3 - math.sqrt(5));

  static const double _twoPi = 2 * math.pi;

  @override
  void paint(Canvas canvas, Size size) {
    final double shortest = math.min(size.width, size.height);
    if (shortest <= 0 || particleCount <= 0) return;

    final Offset center = Offset(size.width / 2, size.height / 2);
    final double outerRadius = shortest / 2 - 2;
    final double innerRadius = outerRadius * holeFactor;
    if (outerRadius <= innerRadius) return;

    final double safeProgress = progress.isNaN
        ? 0
        : progress.clamp(0.0, 1.0).toDouble();
    final double safeOvertime = overtime.isNaN
        ? 0
        : overtime.clamp(0.0, 1.0).toDouble();
    final double remainingSweep = _twoPi * safeProgress;
    final double overtimeSweep = _twoPi * safeOvertime;

    // Dot sizes were tuned around a 270 px disk; keep them proportional.
    final double scale = shortest / AppSpiral.baseDiameter;
    final double innerSq = innerRadius * innerRadius;
    final double areaSpan = outerRadius * outerRadius - innerSq;

    final Paint paint = Paint()..isAntiAlias = true;

    for (int i = 0; i < particleCount; i++) {
      // Uniform by area, not by radius: equal dots per equal ring area.
      final double index = (i + 0.5) / particleCount;
      final double radius = math.sqrt(innerSq + index * areaSpan);

      // Clockwise angle from twelve o'clock, in canvas coordinates.
      final double angle = (i * goldenAngle) % _twoPi;
      final Offset dot = Offset(
        center.dx + radius * math.sin(angle),
        center.dy - radius * math.cos(angle),
      );

      // Colour follows distance from the middle, so the field reads as one
      // sage→gold gradient with the arms doing the texture.
      final double tint = index;

      if (overtimeSweep > 0 && angle <= overtimeSweep) {
        paint.color = Color.lerp(
          colors.overtimeInner,
          colors.overtimeOuter,
          tint,
        )!;
        canvas.drawCircle(dot, (1.15 + 1.55 * index) * scale, paint);
      } else if (angle <= remainingSweep) {
        paint.color = Color.lerp(colors.inner, colors.outer, tint)!;
        canvas.drawCircle(dot, (1.15 + 1.6 * index) * scale, paint);
      } else {
        paint.color = colors.faded;
        canvas.drawCircle(dot, (0.95 + 1.2 * index) * scale, paint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant FibonacciSpiralPainter oldDelegate) {
    return oldDelegate.progress != progress ||
        oldDelegate.overtime != overtime ||
        oldDelegate.colors != colors ||
        oldDelegate.particleCount != particleCount ||
        oldDelegate.holeFactor != holeFactor;
  }
}

/// Shared geometry for the spiral, so the painter and the caption count agree.
class AppSpiral {
  const AppSpiral._();

  /// Fibonacci, and big enough that the arms read as a field, not a sprinkle.
  static const int particleCount = 233;

  /// Inner edge of the dot field, as a fraction of the radius. Wide enough
  /// that the countdown digits and their caption sit in empty paper.
  static const double holeFactor = 0.58;

  /// Disk diameter the dot sizes were tuned on.
  static const double baseDiameter = 270;
}

/// [FibonacciSpiralPainter] with a short tween, so a 10 fps state update still
/// looks like time moving instead of numbers jumping.
class VisualDisk extends StatelessWidget {
  const VisualDisk({
    super.key,
    required this.progress,
    required this.colors,
    this.overtime = 0,
    this.child,
  });

  final double progress;
  final double overtime;
  final SpiralColors colors;
  final Widget? child;

  static const Duration _tween = Duration(milliseconds: 340);

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: TweenAnimationBuilder<double>(
        tween: Tween<double>(begin: progress, end: progress),
        duration: _tween,
        curve: Curves.linear,
        builder: (BuildContext context, double value, Widget? inner) {
          return TweenAnimationBuilder<double>(
            tween: Tween<double>(begin: overtime, end: overtime),
            duration: _tween,
            curve: Curves.linear,
            builder: (BuildContext context, double extra, Widget? painted) {
              return CustomPaint(
                painter: FibonacciSpiralPainter(
                  progress: value,
                  overtime: extra,
                  colors: colors,
                ),
                child: painted,
              );
            },
            child: inner,
          );
        },
        child: Center(child: child),
      ),
    );
  }
}
