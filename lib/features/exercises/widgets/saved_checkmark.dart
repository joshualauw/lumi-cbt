import 'package:material_ui/material_ui.dart';

/// A checkmark in a green circle. It pops in once (the circle scales and
/// fades, then the check draws itself) and holds its end state. With
/// reduced motion it starts complete.
class SavedCheckmark extends StatefulWidget {
  const SavedCheckmark({super.key, this.size = 48});

  final double size;

  /// Total length of the animation.
  static const Duration duration = Duration(milliseconds: 500);

  @override
  State<SavedCheckmark> createState() => _SavedCheckmarkState();
}

class _SavedCheckmarkState extends State<SavedCheckmark>
    with SingleTickerProviderStateMixin {
  late final AnimationController _controller = AnimationController(
    vsync: this,
    duration: SavedCheckmark.duration,
  );
  bool _started = false;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    if (_started) return;
    _started = true;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.value = 1;
    } else {
      _controller.forward();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final colors = Theme.of(context).colorScheme;
    final circle = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0, 0.6, curve: Curves.easeOutBack),
    );
    final fade = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0, 0.4, curve: Curves.easeOut),
    );
    final check = CurvedAnimation(
      parent: _controller,
      curve: const Interval(0.4, 1, curve: Curves.easeOut),
    );

    return ExcludeSemantics(
      child: FadeTransition(
        opacity: fade,
        child: ScaleTransition(
          scale: circle,
          child: Container(
            width: widget.size,
            height: widget.size,
            decoration: BoxDecoration(
              color: colors.primary,
              shape: BoxShape.circle,
            ),
            child: AnimatedBuilder(
              animation: check,
              builder: (context, _) => CustomPaint(
                painter: SavedCheckPainter(
                  progress: check.value,
                  color: colors.onPrimary,
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Draws the check mark up to [progress] (0 to 1) of its length.
class SavedCheckPainter extends CustomPainter {
  const SavedCheckPainter({required this.progress, required this.color});

  final double progress;
  final Color color;

  @override
  void paint(Canvas canvas, Size size) {
    final path = Path()
      ..moveTo(size.width * 0.28, size.height * 0.53)
      ..lineTo(size.width * 0.44, size.height * 0.69)
      ..lineTo(size.width * 0.73, size.height * 0.36);
    final paint = Paint()
      ..color = color
      ..style = PaintingStyle.stroke
      ..strokeWidth = size.width * 0.09
      ..strokeCap = StrokeCap.round
      ..strokeJoin = StrokeJoin.round;

    final metric = path.computeMetrics().first;
    canvas.drawPath(metric.extractPath(0, metric.length * progress), paint);
  }

  @override
  bool shouldRepaint(SavedCheckPainter old) =>
      old.progress != progress || old.color != color;
}
