import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/app_database.dart';
import 'package:lumi_cbt/features/summary/logic/exposure_bucket.dart';
import 'package:lumi_cbt/features/summary/logic/summary_period.dart';
import 'package:lumi_cbt/features/summary/logic/thought_summary.dart';
import 'package:lumi_cbt/features/thoughts/logic/belief_band.dart';

BeliefRating _rating(
  int id,
  int value,
  DateTime localTime, {
  int thoughtId = 1,
}) => BeliefRating(
  id: id,
  thoughtId: thoughtId,
  value: value,
  createdAt: localTime.millisecondsSinceEpoch,
);

Exposure _exposure(int id, String day, int score, {int thoughtId = 1}) =>
    Exposure(
      id: id,
      thoughtId: thoughtId,
      day: day,
      score: score,
      note: '',
      createdAt: 0,
      updatedAt: 0,
    );

void main() {
  const dec = SummaryMonth(2026, 12);

  // TS-018, TS-019, TS-020, TS-021, TS-022, TS-023, TS-030, TS-031
  test('buildThoughtMonthSummary resolves last-of-day belief ratings, bands, and average', () {
    final summary = buildThoughtMonthSummary(
      month: dec,
      ratings: [
        // Other month excluded from December series and counts.
        _rating(1, 9, DateTime(2026, 11, 20, 14)),
        // Capture day (Dec 3).
        _rating(2, 8, DateTime(2026, 12, 3, 9)),
        // Two ratings on Dec 5 -> latest timestamp (4) wins.
        _rating(3, 7, DateTime(2026, 12, 5, 10)),
        _rating(4, 4, DateTime(2026, 12, 5, 18)),
        // Same-millisecond tie on Dec 6 -> highest id (6) wins.
        _rating(5, 8, DateTime(2026, 12, 6, 12)),
        _rating(6, 6, DateTime(2026, 12, 6, 12)),
        // Local-day boundary 23:59 vs 00:01 on adjacent days.
        _rating(7, 5, DateTime(2026, 12, 8, 23, 59)),
        _rating(8, 3, DateTime(2026, 12, 9, 0, 1)),
        // Legacy zero clamped to 1.
        _rating(9, 0, DateTime(2026, 12, 12, 15)),
      ],
      exposures: const [],
    );

    expect(summary.hasBelief, isTrue);
    expect(summary.hasExposure, isFalse);
    expect(summary.hasAnyData, isTrue);
    expect(summary.beliefDays.length, 31);
    expect(summary.beliefDays[2], 8); // Dec 3
    expect(summary.beliefDays[4], 4); // Dec 5
    expect(summary.beliefDays[5], 6); // Dec 6
    expect(summary.beliefDays[7], 5); // Dec 8 23:59
    expect(summary.beliefDays[8], 3); // Dec 9 00:01
    expect(summary.beliefDays[11], 1); // Dec 12 legacy 0 -> 1

    // Day values: 8 (high), 4 (low), 6 (medium), 5 (medium), 3 (low), 1 (low).
    expect(summary.beliefBandCounts[BeliefBand.high], 1);
    expect(summary.beliefBandCounts[BeliefBand.medium], 2);
    expect(summary.beliefBandCounts[BeliefBand.low], 3);
    expect(summary.beliefAverage, closeTo((8 + 4 + 6 + 5 + 3 + 1) / 6, 0.001));
    expect(summary.beliefAverage!.toStringAsFixed(2), '4.50');
    expect(summary.latestActivity, dec);
  });

  // TS-024, TS-025, TS-026, TS-027, TS-034, TS-035
  test('buildThoughtMonthSummary resolves exposures, buckets, and average', () {
    final summary = buildThoughtMonthSummary(
      month: dec,
      ratings: const [],
      exposures: [
        _exposure(1, '2026-11-30', 10), // excluded from December
        _exposure(2, '2026-12-02', 9),
        _exposure(3, '2026-12-05', 7),
        _exposure(4, '2026-12-07', 7),
        _exposure(5, '2026-12-10', 2),
        _exposure(6, '2026-12-12', 0),
      ],
    );

    expect(summary.hasBelief, isFalse);
    expect(summary.hasExposure, isTrue);
    expect(summary.exposureDays.length, 31);
    expect(summary.exposureDays[1], 9);
    expect(summary.exposureDays[4], 7);
    expect(summary.exposureDays[6], 7);
    expect(summary.exposureDays[9], 2);
    expect(summary.exposureDays[11], 0);
    expect(summary.exposureDays[29], isNull);

    expect(summary.exposureBucketCounts[ExposureBucket.great], 1);
    expect(summary.exposureBucketCounts[ExposureBucket.good], 2);
    expect(summary.exposureBucketCounts[ExposureBucket.mixed], 0);
    expect(summary.exposureBucketCounts[ExposureBucket.rough], 0);
    expect(summary.exposureBucketCounts[ExposureBucket.veryRough], 2);
    expect(summary.exposureAverage, closeTo((9 + 7 + 7 + 2 + 0) / 5, 0.001));
    expect(summary.exposureAverage!.toStringAsFixed(2), '5.00');
    expect(summary.beliefAverage, isNull);
  });

  // TS-032, TS-035, TS-037, TS-038
  test('buildThoughtMonthSummary reports empty month and latestActivity across both streams', () {
    final emptyAll = buildThoughtMonthSummary(
      month: dec,
      ratings: const [],
      exposures: const [],
    );
    expect(emptyAll.hasAnyData, isFalse);
    expect(emptyAll.beliefAverage, isNull);
    expect(emptyAll.exposureAverage, isNull);
    expect(emptyAll.beliefBandCounts.values.every((c) => c == 0), isTrue);
    expect(emptyAll.exposureBucketCounts.values.every((c) => c == 0), isTrue);
    expect(emptyAll.latestActivity, isNull);

    final priorOnly = buildThoughtMonthSummary(
      month: dec,
      ratings: [_rating(1, 6, DateTime(2026, 9, 10, 11))],
      exposures: [_exposure(1, '2026-11-15', 8)],
    );
    expect(priorOnly.hasAnyData, isFalse);
    expect(priorOnly.latestActivity, const SummaryMonth(2026, 11));
  });
}
