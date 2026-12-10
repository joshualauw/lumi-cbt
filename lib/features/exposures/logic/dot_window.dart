/// Which of a pager's page dots show. Dots are numbered from the oldest
/// exposure, 0, to the newest, `total - 1`.
class DotWindow {
  const DotWindow({
    required this.start,
    required this.count,
    required this.smallFirst,
    required this.smallLast,
  });

  /// The window around [current]. It shows every dot when they fit, otherwise
  /// at most [maxDots], with [current] in the middle until an end is reached.
  factory DotWindow.of(int total, int current, {int maxDots = 7}) {
    if (total <= maxDots) {
      return DotWindow(
        start: 0,
        count: total,
        smallFirst: false,
        smallLast: false,
      );
    }
    final start = (current - maxDots ~/ 2).clamp(0, total - maxDots);
    return DotWindow(
      start: start,
      count: maxDots,
      smallFirst: start > 0,
      smallLast: start + maxDots < total,
    );
  }

  /// The index of the first dot shown.
  final int start;

  /// How many dots are shown.
  final int count;

  /// Whether the first or last dot shown is drawn small, because more
  /// exposures lie beyond it.
  final bool smallFirst;
  final bool smallLast;

  /// The index just past the last dot shown.
  int get end => start + count;
}
