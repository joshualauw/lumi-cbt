import 'package:material_ui/material_ui.dart';

import '../logic/dot_window.dart';

/// Page dots for a pager of exposures, oldest at the left. At most seven show
/// at a time, sliding with [current]; an edge dot with more beyond it is
/// drawn small. Each dot sits in a 40 x 48 tap slot, wider than the dot, and
/// the row is hidden from screen readers because the cards say where they
/// are. Nothing is drawn for one exposure or none.
class WindowedDots extends StatelessWidget {
  const WindowedDots({
    super.key,
    required this.total,
    required this.current,
    required this.onSelected,
  });

  final int total;

  /// The dot of the exposure shown now, from the oldest.
  final int current;

  /// Called with the dot's index, from the oldest, when it is tapped.
  final ValueChanged<int> onSelected;

  static const double slotWidth = 40;
  static const double slotHeight = 48;

  @override
  Widget build(BuildContext context) {
    if (total <= 1) return const SizedBox.shrink();
    final colors = Theme.of(context).colorScheme;
    final window = DotWindow.of(total, current);

    return ExcludeSemantics(
      child: SizedBox(
        height: slotHeight,
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            for (var i = window.start; i < window.end; i++)
              _Slot(
                key: ValueKey('exposure-dot-$i'),
                onTap: () => onSelected(i),
                size: i == current
                    ? 10
                    : (i == window.start && window.smallFirst) ||
                          (i == window.end - 1 && window.smallLast)
                    ? 5
                    : 8,
                color: i == current ? colors.primary : colors.outline,
              ),
          ],
        ),
      ),
    );
  }
}

class _Slot extends StatelessWidget {
  const _Slot({
    super.key,
    required this.onTap,
    required this.size,
    required this.color,
  });

  final VoidCallback onTap;
  final double size;
  final Color color;

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      behavior: HitTestBehavior.opaque,
      onTap: onTap,
      child: SizedBox(
        width: WindowedDots.slotWidth,
        height: WindowedDots.slotHeight,
        child: Center(
          child: Container(
            width: size,
            height: size,
            decoration: BoxDecoration(color: color, shape: BoxShape.circle),
          ),
        ),
      ),
    );
  }
}
