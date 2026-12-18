import 'package:material_ui/material_ui.dart';

import '../../../theme/summary_colors.dart';
import '../../thoughts/logic/belief_band.dart';
import '../logic/exposure_bucket.dart';
import '../logic/thought_summary.dart';
import 'metric_breakdown_card.dart';
import 'thought_heatmap_card.dart';

String _formatTenAverage(double? average) {
  if (average == null) return 'Avg —';
  return 'Avg ${average.toStringAsFixed(2)} / 10';
}

/// Belief rating breakdown card for one thought and month, with bars colored
/// by Belief band.
class ThoughtBeliefBreakdownCard extends StatelessWidget {
  const ThoughtBeliefBreakdownCard({super.key, required this.summary});

  final ThoughtMonthSummary summary;

  @override
  Widget build(BuildContext context) {
    final counts = summary.beliefBandCounts;
    return MetricBreakdownCard(
      title: 'Belief rating',
      color: summaryBeliefMediumColor,
      averageLabel: _formatTenAverage(summary.beliefAverage),
      rows: [
        MetricBarRowData(
          label: BeliefBand.high.label,
          subtitle: '8–10',
          count: counts[BeliefBand.high] ?? 0,
          color: summaryBeliefHighColor,
        ),
        MetricBarRowData(
          label: BeliefBand.medium.label,
          subtitle: '5–7',
          count: counts[BeliefBand.medium] ?? 0,
          color: summaryBeliefMediumColor,
        ),
        MetricBarRowData(
          label: BeliefBand.low.label,
          subtitle: '1–4',
          count: counts[BeliefBand.low] ?? 0,
          color: summaryBeliefLowColor,
        ),
      ],
    );
  }
}

/// Exposure breakdown card for one thought and month, with bars colored by
/// Exposure bucket.
class ThoughtExposureBreakdownCard extends StatelessWidget {
  const ThoughtExposureBreakdownCard({super.key, required this.summary});

  final ThoughtMonthSummary summary;

  @override
  Widget build(BuildContext context) {
    final counts = summary.exposureBucketCounts;
    return MetricBreakdownCard(
      title: 'Exposure',
      color: summaryExposureGoodColor,
      averageLabel: _formatTenAverage(summary.exposureAverage),
      rows: [
        for (final bucket in ExposureBucket.values.reversed)
          MetricBarRowData(
            label: bucket.label,
            subtitle: bucket.rangeHint,
            count: counts[bucket] ?? 0,
            color: exposureBucketColorFor(bucket),
          ),
      ],
    );
  }
}
