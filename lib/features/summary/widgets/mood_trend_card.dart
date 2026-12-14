import 'package:material_ui/material_ui.dart';

import '../../../theme/spacing.dart';
import '../../../theme/summary_colors.dart';
import '../../diary/logic/daily_basics.dart';
import '../../diary/logic/diary_day.dart';
import '../logic/mood_summary.dart';

/// Interactive 7-day 0–5 normalized trend card for Mood and Daily basics,
/// with within-month week navigation, toggleable series chips, and tappable
/// day columns that reveal each day's real logged values.
class MoodTrendCard extends StatefulWidget {
  const MoodTrendCard({
    super.key,
    required this.trend,
    required this.canGoPrevWeek,
    required this.canGoNextWeek,
    required this.onPreviousWeek,
    required this.onNextWeek,
  });

  final MoodWeekTrend trend;
  final bool canGoPrevWeek;
  final bool canGoNextWeek;
  final VoidCallback onPreviousWeek;
  final VoidCallback onNextWeek;

  @override
  State<MoodTrendCard> createState() => _MoodTrendCardState();
}

class _MoodTrendCardState extends State<MoodTrendCard> {
  bool _showMood = true;
  bool _showSleep = true;
  bool _showMovement = true;
  bool _showEating = true;
  int? _selectedDayIndex;

  @override
  void didUpdateWidget(covariant MoodTrendCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (oldWidget.trend.week != widget.trend.week) {
      _selectedDayIndex = null;
    }
  }

  void _toggleDay(int index) {
    setState(() {
      _selectedDayIndex = _selectedDayIndex == index ? null : index;
    });
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final anyEnabled = _showMood || _showSleep || _showMovement || _showEating;
    final days = widget.trend.days;

    final series = <_ChartSeries>[
      if (_showMood)
        _ChartSeries(
          color: summaryMoodColor,
          values: [for (final d in days) d.moodScore],
        ),
      if (_showSleep)
        _ChartSeries(
          color: summarySleepColor,
          values: [for (final d in days) d.sleepScore],
        ),
      if (_showMovement)
        _ChartSeries(
          color: summaryMovementColor,
          values: [for (final d in days) d.movementScore],
        ),
      if (_showEating)
        _ChartSeries(
          color: summaryEatingColor,
          values: [for (final d in days) d.eatingScore],
        ),
    ];

    const dayLetters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];
    const yTicks = ['5', '4', '3', '2', '1', '0'];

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
                child: Text('Weekly trend', style: theme.textTheme.titleMedium),
              ),
              Text(
                '0–5 score',
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ],
          ),
          const SizedBox(height: Spacing.xs),
          Row(
            children: [
              IconButton(
                tooltip: 'Previous week',
                onPressed: widget.canGoPrevWeek ? widget.onPreviousWeek : null,
                style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
                icon: const Icon(Icons.chevron_left, size: 20),
              ),
              Expanded(
                child: Text(
                  widget.trend.week.label,
                  textAlign: TextAlign.center,
                  style: theme.textTheme.labelLarge,
                ),
              ),
              IconButton(
                tooltip: 'Next week',
                onPressed: widget.canGoNextWeek ? widget.onNextWeek : null,
                style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
                icon: const Icon(Icons.chevron_right, size: 20),
              ),
            ],
          ),
          const SizedBox(height: Spacing.xs),
          Wrap(
            spacing: Spacing.sm,
            runSpacing: Spacing.xs,
            children: [
              _SeriesChip(
                label: 'Mood',
                color: summaryMoodColor,
                selected: _showMood,
                onTap: () => setState(() => _showMood = !_showMood),
              ),
              _SeriesChip(
                label: 'Sleep',
                color: summarySleepColor,
                selected: _showSleep,
                onTap: () => setState(() => _showSleep = !_showSleep),
              ),
              _SeriesChip(
                label: 'Movement',
                color: summaryMovementColor,
                selected: _showMovement,
                onTap: () => setState(() => _showMovement = !_showMovement),
              ),
              _SeriesChip(
                label: 'Eating',
                color: summaryEatingColor,
                selected: _showEating,
                onTap: () => setState(() => _showEating = !_showEating),
              ),
            ],
          ),
          const SizedBox(height: Spacing.md),
          SizedBox(
            height: 168,
            child: !widget.trend.hasAnyData
                ? Center(
                    child: Text(
                      'No entries this week',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  )
                : !anyEnabled
                ? Center(
                    child: Text(
                      'Select at least one metric to plot',
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                  )
                : Row(
                    children: [
                      SizedBox(
                        width: 22,
                        child: Padding(
                          padding: const EdgeInsets.only(bottom: 24, top: 4),
                          child: Column(
                            mainAxisAlignment: MainAxisAlignment.spaceBetween,
                            crossAxisAlignment: CrossAxisAlignment.end,
                            children: [
                              for (final tick in yTicks)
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
                        child: Stack(
                          children: [
                            Column(
                              children: [
                                Expanded(
                                  child: CustomPaint(
                                    size: Size.infinite,
                                    painter: _MoodTrendPainter(
                                      series: series,
                                      selectedIndex: _selectedDayIndex,
                                      gridColor: colors.outlineVariant,
                                      highlightColor: colors.primaryContainer
                                          .withValues(alpha: 0.45),
                                      haloColor: colors.surfaceContainerLow,
                                    ),
                                  ),
                                ),
                                const SizedBox(height: Spacing.xs),
                                Row(
                                  children: [
                                    for (var i = 0; i < 7; i++)
                                      Expanded(
                                        child: Center(
                                          child: Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                              vertical: 2,
                                            ),
                                            decoration: i == _selectedDayIndex
                                                ? BoxDecoration(
                                                    color:
                                                        colors.primaryContainer,
                                                    borderRadius:
                                                        BorderRadius.circular(
                                                          8,
                                                        ),
                                                  )
                                                : null,
                                            child: Text(
                                              dayLetters[i],
                                              style: theme.textTheme.labelSmall
                                                  ?.copyWith(
                                                    fontWeight:
                                                        i == _selectedDayIndex
                                                        ? FontWeight.w700
                                                        : FontWeight.w500,
                                                    color:
                                                        i == _selectedDayIndex
                                                        ? colors
                                                              .onPrimaryContainer
                                                        : colors
                                                              .onSurfaceVariant,
                                                  ),
                                            ),
                                          ),
                                        ),
                                      ),
                                  ],
                                ),
                              ],
                            ),
                            Positioned.fill(
                              child: Row(
                                children: [
                                  for (var i = 0; i < 7; i++)
                                    Expanded(
                                      child: Semantics(
                                        button: true,
                                        selected: _selectedDayIndex == i,
                                        label: formatDayLong(days[i].date),
                                        child: InkWell(
                                          borderRadius: BorderRadius.circular(
                                            8,
                                          ),
                                          onTap: () => _toggleDay(i),
                                          child: const SizedBox.expand(),
                                        ),
                                      ),
                                    ),
                                ],
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
          ),
          if (_selectedDayIndex != null && widget.trend.hasAnyData) ...[
            const SizedBox(height: Spacing.md),
            _SelectedDayPanel(point: days[_selectedDayIndex!]),
          ],
        ],
      ),
    );
  }
}

class _SelectedDayPanel extends StatelessWidget {
  const _SelectedDayPanel({required this.point});

  final MoodDayPoint point;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final moodValue = point.mood == null
        ? '—'
        : '${point.mood!.emoji} ${point.mood!.label}';
    final sleepValue = point.sleepHours == null || point.sleepBucket == null
        ? '—'
        : '${formatSleepHours(point.sleepHours!)} · ${point.sleepBucket!.label}';
    final movementValue = point.movement?.label ?? '—';
    final eatingValue = point.eating?.label ?? '—';

    return Container(
      padding: const EdgeInsets.all(Spacing.md),
      decoration: BoxDecoration(
        color: colors.surfaceContainer,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(formatDayLong(point.date), style: theme.textTheme.titleSmall),
          const SizedBox(height: Spacing.sm),
          if (!point.hasAnyData)
            Text(
              'No data logged for this day.',
              style: theme.textTheme.bodyMedium?.copyWith(
                color: colors.onSurfaceVariant,
              ),
            )
          else ...[
            Row(
              children: [
                Expanded(
                  child: _DayMetricItem(
                    color: summaryMoodColor,
                    label: 'Mood',
                    value: moodValue,
                  ),
                ),
                Expanded(
                  child: _DayMetricItem(
                    color: summarySleepColor,
                    label: 'Sleep',
                    value: sleepValue,
                  ),
                ),
              ],
            ),
            const SizedBox(height: Spacing.sm),
            Row(
              children: [
                Expanded(
                  child: _DayMetricItem(
                    color: summaryMovementColor,
                    label: 'Movement',
                    value: movementValue,
                  ),
                ),
                Expanded(
                  child: _DayMetricItem(
                    color: summaryEatingColor,
                    label: 'Eating',
                    value: eatingValue,
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }
}

class _DayMetricItem extends StatelessWidget {
  const _DayMetricItem({
    required this.color,
    required this.label,
    required this.value,
  });

  final Color color;
  final String label;
  final String value;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Row(
      children: [
        Container(
          width: 8,
          height: 8,
          decoration: BoxDecoration(color: color, shape: BoxShape.circle),
        ),
        const SizedBox(width: Spacing.sm),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              Text(value, style: theme.textTheme.bodyMedium),
            ],
          ),
        ),
      ],
    );
  }
}

class _SeriesChip extends StatelessWidget {
  const _SeriesChip({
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
      toggled: selected,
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

class _ChartSeries {
  const _ChartSeries({required this.color, required this.values});

  final Color color;
  final List<double?> values;
}

class _MoodTrendPainter extends CustomPainter {
  _MoodTrendPainter({
    required this.series,
    required this.selectedIndex,
    required this.gridColor,
    required this.highlightColor,
    required this.haloColor,
  });

  final List<_ChartSeries> series;
  final int? selectedIndex;
  final Color gridColor;
  final Color highlightColor;
  final Color haloColor;

  @override
  void paint(Canvas canvas, Size size) {
    const padTop = 10.0;
    const padBottom = 10.0;
    final chartHeight = size.height - padTop - padBottom;
    final stepX = size.width / 7;

    double xFor(int day) => stepX * day + stepX / 2;
    double yFor(double score) => padTop + (1.0 - (score / 5.0)) * chartHeight;

    if (selectedIndex != null) {
      final bandRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(selectedIndex! * stepX, 0, stepX, size.height),
        const Radius.circular(8),
      );
      canvas.drawRRect(bandRect, Paint()..color = highlightColor);
    }

    final gridPaint = Paint()
      ..color = gridColor.withValues(alpha: 0.5)
      ..strokeWidth = 1;
    for (var score = 0; score <= 5; score++) {
      final y = yFor(score.toDouble());
      canvas.drawLine(Offset(0, y), Offset(size.width, y), gridPaint);
    }

    for (final s in series) {
      final linePaint = Paint()
        ..color = s.color
        ..strokeWidth = 2.5
        ..strokeCap = StrokeCap.round
        ..style = PaintingStyle.stroke;

      for (var i = 0; i < 6; i++) {
        final a = s.values[i];
        final b = s.values[i + 1];
        if (a != null && b != null) {
          canvas.drawLine(
            Offset(xFor(i), yFor(a)),
            Offset(xFor(i + 1), yFor(b)),
            linePaint,
          );
        }
      }
    }

    final haloPaint = Paint()..color = haloColor;
    for (final s in series) {
      final dotPaint = Paint()..color = s.color;
      for (var i = 0; i < 7; i++) {
        final v = s.values[i];
        if (v == null) continue;
        final center = Offset(xFor(i), yFor(v));
        final radius = i == selectedIndex ? 5.5 : 4.2;
        canvas.drawCircle(center, radius + 1.6, haloPaint);
        canvas.drawCircle(center, radius, dotPaint);
      }
    }
  }

  @override
  bool shouldRepaint(covariant _MoodTrendPainter oldDelegate) => true;
}
