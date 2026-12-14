import 'package:material_ui/material_ui.dart';

import '../../../theme/spacing.dart';
import '../../../theme/summary_colors.dart';
import '../logic/mood_summary.dart';

enum _TrendMetric {
  mood('Mood', summaryMoodColor, 0, 5, ['5', '4', '3', '2', '1', '0'], 'No mood logs this month'),
  sleep('Sleep', summarySleepColor, 1, 3, ['3', '2', '1'], 'No sleep logs this month'),
  movement('Movement', summaryMovementColor, 1, 3, ['3', '2', '1'], 'No movement logs this month'),
  eating('Eating', summaryEatingColor, 1, 3, ['3', '2', '1'], 'No eating logs this month');

  const _TrendMetric(
    this.label,
    this.color,
    this.minScore,
    this.maxScore,
    this.ticks,
    this.emptyMessage,
  );

  final String label;
  final Color color;
  final int minScore;
  final int maxScore;
  final List<String> ticks;
  final String emptyMessage;
}

/// Month-scoped `Monthly trend` card plotting a single selected metric on its
/// native scale (`0–5` Mood; `1–3` Sleep, Movement, Eating) across all days of
/// the month with `W1`–`W4` week-band labels and no tap selection behavior.
class MoodTrendCard extends StatefulWidget {
  const MoodTrendCard({super.key, required this.summary});

  final MoodMonthSummary summary;

  @override
  State<MoodTrendCard> createState() => _MoodTrendCardState();
}

class _MoodTrendCardState extends State<MoodTrendCard> {
  _TrendMetric _selected = _TrendMetric.mood;

  List<int?> _valuesFor(_TrendMetric metric) => switch (metric) {
    _TrendMetric.mood => widget.summary.moodScores,
    _TrendMetric.sleep => widget.summary.sleepScores,
    _TrendMetric.movement => widget.summary.movementScores,
    _TrendMetric.eating => widget.summary.eatingScores,
  };

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final values = _valuesFor(_selected);
    final hasMetricData = values.any((v) => v != null);

    return Container(
      padding: const EdgeInsets.all(Spacing.lg),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  'Monthly trend',
                  style: theme.textTheme.titleMedium,
                ),
              ),
              Text(
                '${_selected.minScore}–${_selected.maxScore}',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: Spacing.sm),
          Wrap(
            spacing: Spacing.sm,
            runSpacing: Spacing.xs,
            children: [
              for (final metric in _TrendMetric.values)
                _MetricChip(
                  label: metric.label,
                  color: metric.color,
                  selected: _selected == metric,
                  onTap: () {
                    if (_selected != metric) {
                      setState(() => _selected = metric);
                    }
                  },
                ),
            ],
          ),
          const SizedBox(height: Spacing.md),
          SizedBox(
            height: 168,
            child: !hasMetricData
                ? Center(
                    child: Text(
                      _selected.emptyMessage,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  )
                : Row(
                    children: [
                      SizedBox(
                        width: 18,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 22, top: 4),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              for (final tick in _selected.ticks)
                                Text(
                                  tick,
                                  style: theme.textTheme.labelSmall?.copyWith(
                                    color: colors.onSurfaceVariant,
                                  ),
                                ),
                            ],
                          ),
                        ),
                      ),
                      const SizedBox(width: Spacing.sm),
                      Expanded(
                        child: Column(
                          children: [
                            Expanded(
                              child: CustomPaint(
                                size: Size.infinite,
                                painter: _MonthlyTrendPainter(
                                  values: values,
                                  minScore: _selected.minScore,
                                  maxScore: _selected.maxScore,
                                  lineColor: _selected.color,
                                  gridColor: colors.outlineVariant,
                                  haloColor: colors.surfaceContainerLow,
                                ),
                              ),
                            ),
                            const SizedBox(height: Spacing.xs),
                            Row(
                              children: [
                                for (final w in const ['W1', 'W2', 'W3', 'W4'])
                                  Expanded(
                                    child: Text(
                                      w,
                                      textAlign: TextAlign.center,
                                      style: theme.textTheme.labelSmall
                                          ?.copyWith(
                                            color: colors.onSurfaceVariant,
                                          ),
                                    ),
                                  ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
          ),
        ],
      ),
    );
  }
}

class _MetricChip extends StatelessWidget {
  const _MetricChip({
    required this.label,
    required this.color,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final Color color;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(20),
        child: Container(
          padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
          decoration: BoxDecoration(
            color: selected
                ? color.withValues(alpha: 0.16)
                : colors.surfaceContainerHighest.withValues(alpha: 0.5),
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: selected ? color : colors.outlineVariant),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                width: 8,
                height: 8,
                decoration: BoxDecoration(
                  color: selected ? color : colors.onSurfaceVariant,
                  shape: BoxShape.circle,
                ),
              ),
              const SizedBox(width: 6),
              Text(
                label,
                style: theme.textTheme.labelMedium?.copyWith(
                  color: selected ? colors.onSurface : colors.onSurfaceVariant,
                  fontWeight: selected ? FontWeight.w600 : FontWeight.w400,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _MonthlyTrendPainter extends CustomPainter {
  _MonthlyTrendPainter({
    required this.values,
    required this.minScore,
    required this.maxScore,
    required this.lineColor,
    required this.gridColor,
    required this.haloColor,
  });

  final List<int?> values;
  final int minScore;
  final int maxScore;
  final Color lineColor;
  final Color gridColor;
  final Color haloColor;

  @override
  void paint(Canvas canvas, Size size) {
    const padTop = 8.0;
    const padBottom = 8.0;
    const padX = 6.0;
    final chartHeight = size.height - padTop - padBottom;
    final chartWidth = size.width - padX * 2;
    final count = values.length;
    if (count == 0) return;

    double xFor(int index) =>
        count == 1 ? size.width / 2 : padX + (index / (count - 1)) * chartWidth;
    double yFor(int score) =>
        padTop + (1.0 - (score - minScore) / (maxScore - minScore)) * chartHeight;

    final gridPaint = Paint()
      ..color = gridColor.withValues(alpha: 0.5)
      ..strokeWidth = 1;
    for (var s = minScore; s <= maxScore; s++) {
      final y = yFor(s);
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    // Subtle W1/W2/W3/W4 boundary dividers at days 7, 14, 21.
    final dividerPaint = Paint()
      ..color = gridColor.withValues(alpha: 0.25)
      ..strokeWidth = 1;
    for (final boundary in const [7, 14, 21]) {
      if (boundary < count) {
        final x = (xFor(boundary - 1) + xFor(boundary)) / 2;
        canvas.drawLine(
          Offset(x, padTop),
          Offset(x, size.height - padBottom),
          dividerPaint,
        );
      }
    }

    final linePaint = Paint()
      ..color = lineColor
      ..strokeWidth = 2.0
      ..strokeCap = StrokeCap.round
      ..style = PaintingStyle.stroke;

    for (var i = 0; i < count - 1; i++) {
      final a = values[i];
      final b = values[i + 1];
      if (a != null && b != null) {
        canvas.drawLine(
          Offset(xFor(i), yFor(a)),
          Offset(xFor(i + 1), yFor(b)),
          linePaint,
        );
      }
    }

    final haloPaint = Paint()..color = haloColor;
    final dotPaint = Paint()..color = lineColor;
    for (var i = 0; i < count; i++) {
      final v = values[i];
      if (v == null) continue;
      final center = Offset(xFor(i), yFor(v));
      canvas.drawCircle(center, 4.2, haloPaint);
      canvas.drawCircle(center, 2.8, dotPaint);
    }
  }

  @override
  bool shouldRepaint(covariant _MonthlyTrendPainter oldDelegate) => true;
}
