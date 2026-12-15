import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import '../common/tokens.dart';
import '../data/models/focus_session.dart';

/// The generative focus canvas: one picture out of every finished block.
///
/// Each grain is a session laid on the golden angle (137.507…°), the same angle
/// the disk above it uses, so the piece draws itself the way a sunflower packs
/// its seeds: an arm of dots that never repeats a spoke, filling a circle from
/// the centre outward. The oldest block is the seed in the middle; the newest
/// sits at the rim, which is why the picture can only ever grow.
///
/// How long a block was is told by light and size, never by colour-coding a
/// failure: 5–14 minutes is a pale sage seed, 15–24 a settled sage leaf, and 25
/// minutes and up blooms into warm gold with a soft halo. There is no empty-day
/// grain, no missing seat and no red in [GardenColors] at all: a day you did not
/// focus simply does not exist here.
class FocusGardenPainter extends CustomPainter {
  const FocusGardenPainter({required this.grains, required this.colors});

  /// Completed blocks, oldest first. The order *is* the composition.
  final List<FocusSession> grains;

  final GardenColors colors;

  /// 360° × (1 − 1/φ) = 137.507…°, the angle that never repeats a spoke.
  static final double goldenAngle = math.pi * (3 - math.sqrt(5));

  /// Where grain [index] of [count] sits, in unit coordinates around the centre.
  ///
  /// Radius grows with the square root of the index so the grains are evenly
  /// spread by area instead of crowding the rim; the oldest stays near the
  /// middle.
  static Offset unitOffset(int index, int count) {
    final double fraction = count <= 0 ? 1 : (index + 0.62) / count;
    final double radius = math.sqrt(fraction.clamp(0.0, 1.0)) * 0.97;
    final double angle = index * goldenAngle - math.pi / 2;
    return Offset(math.cos(angle) * radius, math.sin(angle) * radius);
  }

  @override
  void paint(Canvas canvas, Size size) {
    final double shortest = math.min(size.width, size.height);
    if (shortest <= 0) return;

    final Offset center = Offset(size.width / 2, size.height / 2);
    final double outer = shortest / 2 - AppSpace.xs;
    if (outer <= 0) return;

    // Dot sizes were tuned on a 160 px canvas; keep them proportional.
    final double unit = shortest / 160;

    // The loom: three hairlines the piece is planted on, plus the watermark of
    // the disk above it — a faint phyllotaxis of unplanted seeds, so the paper
    // itself is made of the same angle.
    final Paint loom = Paint()
      ..style = PaintingStyle.stroke
      ..strokeWidth = AppStroke.hairline
      ..color = colors.loom.withAlpha(150);
    for (final double ring in <double>[0.34, 0.67, 1.0]) {
      canvas.drawCircle(center, outer * ring, loom);
    }

    final Paint watermark = Paint()
      ..isAntiAlias = true
      ..color = colors.loom.withAlpha(120);
    const int seeds = 89; // a Fibonacci number, like the disk's 233
    for (int i = 0; i < seeds; i++) {
      final double radius = math.sqrt((i + 0.5) / seeds) * outer * 0.99;
      final double angle = i * goldenAngle - math.pi / 2;
      canvas.drawCircle(
        center + Offset(math.cos(angle) * radius, math.sin(angle) * radius),
        0.85 * unit,
        watermark,
      );
    }

    if (grains.isEmpty) {
      // Nothing woven yet: one unplanted grain, waiting. Not an empty state
      // message in paint form — just the first seed's place.
      canvas.drawCircle(
        center,
        2.2 * unit,
        Paint()..color = colors.seed.withAlpha(150),
      );
      return;
    }

    final int count = grains.length;
    final Paint grain = Paint()..isAntiAlias = true;

    for (int i = 0; i < count; i++) {
      final double minutes = grains[i].focusedMinutes.toDouble().clamp(1, 90);
      // 0 at a five-minute block, 1 at forty-five and beyond.
      final double weight = (minutes / 45).clamp(0.0, 1.0);
      final double dot = (1.8 + 3.1 * math.pow(weight, 0.55)) * unit;

      final Offset point = center + unitOffset(i, count) * outer;
      final Color tint = _tint(weight);

      if (minutes >= 25) {
        // Long blocks bloom: a warm breath of light behind the flower.
        canvas.drawCircle(
          point,
          dot * 3.1,
          Paint()
            ..color = colors.halo.withAlpha(105)
            ..maskFilter = MaskFilter.blur(BlurStyle.normal, dot * 1.7),
        );
      }

      // Petals: a five-minute block is a small seed, a forty-five minute block a
      // full eight-petal flower. Same gesture, different richness.
      final int petals = 4 + (weight * 5).round();
      final double orbit = dot * 2.3;
      final Paint petal = Paint()
        ..isAntiAlias = true
        ..color = tint.withAlpha((128 + 72 * weight).round());
      for (int p = 0; p < petals; p++) {
        final double angle = (2 * math.pi * p) / petals + i * 0.9;
        canvas.drawCircle(
          point + Offset(math.cos(angle) * orbit, math.sin(angle) * orbit),
          dot * 0.46,
          petal,
        );
      }

      grain.color = tint.withAlpha((186 + 69 * weight).round());
      canvas.drawCircle(point, dot, grain);

      if (weight >= 0.7) {
        // The flower's lit centre, so the gold reads as a bloom, not a bead.
        canvas.drawCircle(
          point,
          dot * 0.34,
          Paint()..color = colors.halo.withAlpha(180),
        );
      }
    }
  }

  /// Pale seed → sage leaf → warm gold, blended so neighbouring lengths never
  /// step.
  Color _tint(double weight) {
    final Color seed = colors.seed;
    final Color leaf = colors.leaf;
    final Color gold = colors.gold;
    if (weight <= 0.3) {
      return Color.lerp(seed, leaf, weight / 0.3)!;
    }
    if (weight <= 0.55) return leaf;
    return Color.lerp(leaf, gold, ((weight - 0.55) / 0.45).clamp(0.0, 1.0))!;
  }

  @override
  bool shouldRepaint(covariant FocusGardenPainter oldDelegate) {
    return oldDelegate.grains.length != grains.length ||
        oldDelegate.colors != colors ||
        (grains.isNotEmpty &&
            oldDelegate.grains.isNotEmpty &&
            oldDelegate.grains.last.id != grains.last.id);
  }
}

/// The canvas widget: a piece of art with no controls, no taps and no numbers
/// of its own. It fills whatever box it is given.
class FocusGardenCanvas extends StatelessWidget {
  const FocusGardenCanvas({super.key, required this.grains});

  final List<FocusSession> grains;

  @override
  Widget build(BuildContext context) {
    return RepaintBoundary(
      child: CustomPaint(
        painter: FocusGardenPainter(
          grains: grains,
          colors: GardenColors.of(context),
        ),
        size: Size.infinite,
      ),
    );
  }
}
