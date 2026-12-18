import 'package:material_ui/material_ui.dart';

import '../../../theme/spacing.dart';
import '../../../theme/summary_colors.dart';
import '../../diary/logic/diary_day.dart';
import '../../diary/logic/month_grid.dart';
import '../../thoughts/logic/belief_band.dart';
import '../logic/exposure_bucket.dart';
import '../logic/thought_summary.dart';
import '../providers/summary_providers.dart';
import 'metric_chip.dart';

/// Thoughts-summary color for a Belief [rating] by its band.
Color summaryBeliefColorFor(int rating) => switch (beliefBandOf(rating)) {
  BeliefBand.low => summaryBeliefLowColor,
  BeliefBand.medium => summaryBeliefMediumColor,
  BeliefBand.high => summaryBeliefHighColor,
};

/// Heatmap color for an [ExposureBucket], ramping muted red to muted green.
Color exposureBucketColorFor(ExposureBucket bucket) => switch (bucket) {
  ExposureBucket.veryRough => summaryExposureVeryRoughColor,
  ExposureBucket.rough => summaryExposureRoughColor,
  ExposureBucket.mixed => summaryExposureMixedColor,
  ExposureBucket.good => summaryExposureGoodColor,
  ExposureBucket.great => summaryExposureGreatColor,
};

const _weekdayHeaders = [
  (short: 'M', full: 'Monday'),
  (short: 'T', full: 'Tuesday'),
  (short: 'W', full: 'Wednesday'),
  (short: 'T', full: 'Thursday'),
  (short: 'F', full: 'Friday'),
  (short: 'S', full: 'Saturday'),
  (short: 'S', full: 'Sunday'),
];

/// Month-scoped calendar heatmap showing daily Belief ratings or Exposure
/// scores for a single thought, with no tap interaction.
class ThoughtHeatmapCard extends StatefulWidget {
  const ThoughtHeatmapCard({
    super.key,
    required this.summary,
    this.selectedMetric,
    this.onSelectMetric,
  });

  final ThoughtMonthSummary summary;
  final ThoughtHeatmapMetric? selectedMetric;
  final ValueChanged<ThoughtHeatmapMetric>? onSelectMetric;

  @override
  State<ThoughtHeatmapCard> createState() => _ThoughtHeatmapCardState();
}

class _ThoughtHeatmapCardState extends State<ThoughtHeatmapCard> {
  ThoughtHeatmapMetric _localMetric = ThoughtHeatmapMetric.belief;

  ThoughtHeatmapMetric get _activeMetric =>
      widget.selectedMetric ?? _localMetric;

  void _select(ThoughtHeatmapMetric metric) {
    if (_activeMetric == metric) return;
    if (widget.onSelectMetric != null) {
      widget.onSelectMetric!(metric);
    } else {
      setState(() => _localMetric = metric);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final metric = _activeMetric;
    final isBelief = metric == ThoughtHeatmapMetric.belief;
    final hasMetricData = isBelief
        ? widget.summary.hasBelief
        : widget.summary.hasExposure;
    final values = isBelief
        ? widget.summary.beliefDays
        : widget.summary.exposureDays;
    final emptyText = isBelief
        ? 'No ratings this month'
        : 'No exposures this month';

    return Container(
      padding: const EdgeInsets.all(Spacing.lg),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Text('Heatmap', style: theme.textTheme.titleMedium),
          const SizedBox(height: Spacing.sm),
          Wrap(
            spacing: Spacing.sm,
            runSpacing: Spacing.xs,
            children: [
              MetricChip(
                label: 'Belief',
                color: summaryBeliefMediumColor,
                selected: isBelief,
                onTap: () => _select(ThoughtHeatmapMetric.belief),
              ),
              MetricChip(
                label: 'Exposure',
                color: summaryExposureGoodColor,
                selected: !isBelief,
                onTap: () => _select(ThoughtHeatmapMetric.exposure),
              ),
            ],
          ),
          const SizedBox(height: Spacing.md),
          if (!hasMetricData)
            SizedBox(
              height: 120,
              child: Center(
                child: Text(
                  emptyText,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
            )
          else
            Semantics(
              container: true,
              explicitChildNodes: true,
              label:
                  '${isBelief ? 'Belief' : 'Exposure'} heatmap for ${widget.summary.month.label}',
              child: Column(
                children: [
                  Row(
                    children: [
                      for (final w in _weekdayHeaders)
                        Expanded(
                          child: Semantics(
                            label: w.full,
                            excludeSemantics: true,
                            child: Center(
                              child: Text(
                                w.short,
                                style: theme.textTheme.labelSmall?.copyWith(
                                  color: colors.onSurfaceVariant,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                  const SizedBox(height: Spacing.xs),
                  for (final week in monthWeeks(
                    widget.summary.month.year,
                    widget.summary.month.month,
                  ))
                    Row(
                      children: [
                        for (final day in week)
                          Expanded(
                            child: ConstrainedBox(
                              constraints: const BoxConstraints(maxHeight: 44),
                              child: AspectRatio(
                                aspectRatio: 1,
                                child: day == null
                                    ? const SizedBox.shrink()
                                    : _HeatmapCell(
                                        day: day,
                                        month: widget.summary.month.month,
                                        value: values[day - 1],
                                        isBelief: isBelief,
                                      ),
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
    );
  }
}

class _HeatmapCell extends StatelessWidget {
  const _HeatmapCell({
    required this.day,
    required this.month,
    required this.value,
    required this.isBelief,
  });

  final int day;
  final int month;
  final int? value;
  final bool isBelief;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final v = value;
    if (v == null) {
      return Container(
        margin: const EdgeInsets.all(2),
        decoration: BoxDecoration(
          color: colors.surfaceContainerHighest.withValues(alpha: 0.6),
          borderRadius: BorderRadius.circular(8),
        ),
      );
    }

    final accent = isBelief
        ? summaryBeliefColorFor(v)
        : exposureBucketColorFor(ExposureBucket.fromScore(v));
    final fill = summaryHeatmapCellFill(accent, colors.surfaceContainerLow);
    final categoryLabel = isBelief
        ? beliefBandOf(v).label
        : ExposureBucket.fromScore(v).label;
    final semanticsLabel =
        '$day ${monthName(month)}, $v out of 10, $categoryLabel';

    return Semantics(
      label: semanticsLabel,
      excludeSemantics: true,
      child: Container(
        margin: const EdgeInsets.all(2),
        alignment: Alignment.center,
        decoration: BoxDecoration(
          color: fill,
          borderRadius: BorderRadius.circular(8),
        ),
        child: FittedBox(
          fit: BoxFit.scaleDown,
          child: Text(
            '$v',
            style: theme.textTheme.labelSmall?.copyWith(
              color: colors.onSurface,
              fontWeight: FontWeight.w400,
            ),
          ),
        ),
      ),
    );
  }
}
