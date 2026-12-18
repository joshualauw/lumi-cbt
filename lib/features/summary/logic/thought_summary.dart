import '../../../db/app_database.dart';
import '../../diary/logic/diary_day.dart';
import '../../thoughts/logic/belief_band.dart';
import 'exposure_bucket.dart';
import 'summary_period.dart';

/// Month-scoped Belief rating and Exposure score series, counts, and averages
/// for a single thought, plus the latest activity month across all records.
class ThoughtMonthSummary {
  const ThoughtMonthSummary({
    required this.month,
    required this.beliefDays,
    required this.exposureDays,
    required this.beliefBandCounts,
    required this.exposureBucketCounts,
    required this.beliefAverage,
    required this.exposureAverage,
    required this.latestActivity,
  });

  final SummaryMonth month;

  /// Last Belief rating (1–10, legacy 0 clamped to 1) per day of [month].
  final List<int?> beliefDays;

  /// Exposure score (0–10) per day of [month].
  final List<int?> exposureDays;

  final Map<BeliefBand, int> beliefBandCounts;
  final Map<ExposureBucket, int> exposureBucketCounts;

  /// Unrounded mean of [beliefDays], or null when none are in [month].
  final double? beliefAverage;

  /// Unrounded mean of [exposureDays], or null when none are in [month].
  final double? exposureAverage;

  /// Latest calendar month with any Belief rating or Exposure for the thought.
  final SummaryMonth? latestActivity;

  bool get hasBelief => beliefAverage != null;
  bool get hasExposure => exposureAverage != null;
  bool get hasAnyData => hasBelief || hasExposure;
}

SummaryMonth? _laterMonth(SummaryMonth? current, SummaryMonth candidate) {
  if (current == null) return candidate;
  if (candidate.year > current.year) return candidate;
  if (candidate.year == current.year && candidate.month > current.month) {
    return candidate;
  }
  return current;
}

/// Builds a [ThoughtMonthSummary] for [month] from a thought's [ratings] and
/// [exposures].
ThoughtMonthSummary buildThoughtMonthSummary({
  required SummaryMonth month,
  required List<BeliefRating> ratings,
  required List<Exposure> exposures,
}) {
  final days = month.daysInMonth;
  final latestRatingByDay = List<BeliefRating?>.filled(days, null);
  final exposureDays = List<int?>.filled(days, null);
  SummaryMonth? latestActivity;

  for (final r in ratings) {
    final local = DateTime.fromMillisecondsSinceEpoch(r.createdAt);
    latestActivity = _laterMonth(latestActivity, SummaryMonth.fromDate(local));
    if (local.year != month.year || local.month != month.month) continue;
    final index = local.day - 1;
    final prev = latestRatingByDay[index];
    if (prev == null ||
        r.createdAt > prev.createdAt ||
        (r.createdAt == prev.createdAt && r.id > prev.id)) {
      latestRatingByDay[index] = r;
    }
  }

  final beliefDays = List<int?>.filled(days, null);
  final beliefBandCounts = {for (final b in BeliefBand.values) b: 0};
  var beliefSum = 0;
  var beliefCount = 0;

  for (var i = 0; i < days; i++) {
    final winner = latestRatingByDay[i];
    if (winner == null) continue;
    final value = winner.value == 0 ? 1 : winner.value;
    beliefDays[i] = value;
    final band = beliefBandOf(value);
    beliefBandCounts[band] = beliefBandCounts[band]! + 1;
    beliefSum += value;
    beliefCount++;
  }

  for (final e in exposures) {
    final date = parseDayKey(e.day);
    if (date == null) continue;
    latestActivity = _laterMonth(latestActivity, SummaryMonth.fromDate(date));
    if (date.year != month.year || date.month != month.month) continue;
    exposureDays[date.day - 1] = e.score;
  }

  final exposureBucketCounts = {for (final b in ExposureBucket.values) b: 0};
  var exposureSum = 0;
  var exposureCount = 0;

  for (final score in exposureDays) {
    if (score == null) continue;
    final bucket = ExposureBucket.fromScore(score);
    exposureBucketCounts[bucket] = exposureBucketCounts[bucket]! + 1;
    exposureSum += score;
    exposureCount++;
  }

  return ThoughtMonthSummary(
    month: month,
    beliefDays: beliefDays,
    exposureDays: exposureDays,
    beliefBandCounts: beliefBandCounts,
    exposureBucketCounts: exposureBucketCounts,
    beliefAverage: beliefCount == 0 ? null : beliefSum / beliefCount,
    exposureAverage: exposureCount == 0 ? null : exposureSum / exposureCount,
    latestActivity: latestActivity,
  );
}
