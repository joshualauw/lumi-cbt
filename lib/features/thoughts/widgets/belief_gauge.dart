import 'dart:math' as math;

import 'package:material_ui/material_ui.dart';

import 'belief_band_colors.dart';

/// A ring that shows a belief rating: the rating out of 10 as an arc over a
/// light track, starting at the top and running clockwise, colored by its
/// band, with the number in the middle in the theme's dark text.
class BeliefGauge extends StatelessWidget {
  const BeliefGauge({super.key, required this.rating});

  final int rating;

  static const double size = 72;
  static const double strokeWidth = 8;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return SizedBox(
      width: size,
      height: size,
      child: Stack(
        alignment: Alignment.center,
        children: [
          CustomPaint(
            size: const Size.square(size),
            painter: BeliefGaugePainter(
              progress: (rating / 10).clamp(0, 1).toDouble(),
              color: beliefRingColorFor(rating),
              trackColor: theme.colorScheme.outlineVariant,
              strokeWidth: strokeWidth,
            ),
          ),
          // Scaled down inside the ring, so a large text size never spills.
          Padding(
            padding: const EdgeInsets.all(strokeWidth + 6),
            child: FittedBox(
              child: Text('$rating', style: theme.textTheme.headlineMedium),
            ),
          ),
        ],
      ),
    );
  }
}

/// Draws a full-circle track and, on top, an arc of [progress] (0 to 1) of
/// the circle from the top, clockwise, with rounded ends. Zero draws no arc
/// and one draws a full ring.
class BeliefGaugePainter extends CustomPainter {
  const BeliefGaugePainter({
    required this.progress,
    required this.color,
    required this.trackColor,
    required this.strokeWidth,
  });

  final double progress;
  final Color color;
  final Color trackColor;
  final double strokeWidth;

  @override
  void paint(Canvas canvas, Size size) {
    final rect = (Offset.zero & size).deflate(strokeWidth / 2);
    final track = Paint()
      ..color = trackColor
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth;
    canvas.drawArc(rect, 0, 2 * math.pi, false, track);

    if (progress <= 0) return;
    final arc = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = strokeWidth
      ..strokeCap = StrokeCap.round;
    if (progress >= 1) {
      canvas.drawArc(rect, -math.pi / 2, 2 * math.pi, false, arc);
    } else {
      canvas.drawArc(rect, -math.pi / 2, 2 * math.pi * progress, false, arc);
    }
  }

  @override
  bool shouldRepaint(BeliefGaugePainter old) =>
      old.progress != progress ||
      old.color != color ||
      old.trackColor != trackColor ||
      old.strokeWidth != strokeWidth;
}
