import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/app_database.dart';
import 'package:lumi_cbt/features/summary/logic/exposure_bucket.dart';
import 'package:lumi_cbt/features/summary/logic/summary_period.dart';
import 'package:lumi_cbt/features/summary/logic/thought_summary.dart';
import 'package:lumi_cbt/features/summary/widgets/thought_breakdown_cards.dart';
import 'package:lumi_cbt/features/summary/widgets/thought_heatmap_card.dart';
import 'package:lumi_cbt/theme/app_theme.dart';
import 'package:lumi_cbt/theme/summary_colors.dart';
import 'package:material_ui/material_ui.dart';

BeliefRating _rating(int id, int value, DateTime time) => BeliefRating(
  id: id,
  thoughtId: 1,
  value: value,
  createdAt: time.millisecondsSinceEpoch,
);

Exposure _exposure(int id, String day, int score) => Exposure(
  id: id,
  thoughtId: 1,
  day: day,
  score: score,
  note: '',
  createdAt: 0,
  updatedAt: 0,
);

Color? _barColorForRow(WidgetTester tester, String label) {
  final rowFinder = find.ancestor(
    of: find.text(label),
    matching: find.byType(Row),
  ).first;
  final decorated = tester.widgetList<DecoratedBox>(
    find.descendant(of: rowFinder, matching: find.byType(DecoratedBox)),
  );
  return (decorated.last.decoration as BoxDecoration).color;
}

void main() {
  const dec = SummaryMonth(2026, 12);

  // TS-030, TS-031, TS-032, TS-033, TS-034, TS-035, TS-036
  testWidgets('Belief and Exposure breakdown cards display averages, highest-first counts, empty states, and matching bar colors', (
    tester,
  ) async {
    final summary = buildThoughtMonthSummary(
      month: dec,
      ratings: [
        _rating(1, 8, DateTime(2026, 12, 1, 9)),
        _rating(2, 6, DateTime(2026, 12, 2, 9)),
        // Two ratings on Dec 3 -> 4 wins (counts once).
        _rating(3, 7, DateTime(2026, 12, 3, 9)),
        _rating(4, 4, DateTime(2026, 12, 3, 18)),
        _rating(5, 2, DateTime(2026, 12, 4, 9)),
      ],
      exposures: [
        _exposure(1, '2026-12-01', 9),
        _exposure(2, '2026-12-02', 7),
        _exposure(3, '2026-12-03', 7),
        _exposure(4, '2026-12-04', 2),
      ],
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: SingleChildScrollView(
            child: Column(
              children: [
                ThoughtBeliefBreakdownCard(summary: summary),
                ThoughtExposureBreakdownCard(summary: summary),
              ],
            ),
          ),
        ),
      ),
    );

    // Belief average: (8 + 6 + 4 + 2) / 4 = 5.00 / 10.
    expect(find.text('Belief rating'), findsOneWidget);
    expect(find.text('Avg 5.00 / 10'), findsOneWidget);
    // Order highest first: Unapproachable -> Manageable -> Comfortable.
    final unappY = tester.getTopLeft(find.text('Unapproachable')).dy;
    final managY = tester.getTopLeft(find.text('Manageable')).dy;
    final comfY = tester.getTopLeft(find.text('Comfortable')).dy;
    expect(unappY, lessThan(managY));
    expect(managY, lessThan(comfY));

    // Belief bar colors match heatmap bands.
    expect(_barColorForRow(tester, 'Unapproachable'), summaryBeliefHighColor);
    expect(_barColorForRow(tester, 'Manageable'), summaryBeliefMediumColor);
    expect(_barColorForRow(tester, 'Comfortable'), summaryBeliefLowColor);

    // Exposure average: (9 + 7 + 7 + 2) / 4 = 6.25 / 10.
    expect(find.text('Exposure'), findsOneWidget);
    expect(find.text('Avg 6.25 / 10'), findsOneWidget);
    final greatY = tester.getTopLeft(find.text('Great')).dy;
    final goodY = tester.getTopLeft(find.text('Good')).dy;
    final mixedY = tester.getTopLeft(find.text('Mixed')).dy;
    final roughY = tester.getTopLeft(find.text('Rough')).dy;
    final veryRoughY = tester.getTopLeft(find.text('Very rough')).dy;
    expect(greatY, lessThan(goodY));
    expect(goodY, lessThan(mixedY));
    expect(mixedY, lessThan(roughY));
    expect(roughY, lessThan(veryRoughY));

    // Exposure bar colors match heatmap buckets (non-zero rows have bars).
    expect(
      _barColorForRow(tester, 'Great'),
      exposureBucketColorFor(ExposureBucket.great),
    );
    expect(
      _barColorForRow(tester, 'Good'),
      exposureBucketColorFor(ExposureBucket.good),
    );
    expect(
      _barColorForRow(tester, 'Very rough'),
      exposureBucketColorFor(ExposureBucket.veryRough),
    );

    // Counts rendered inside cards.
    expect(find.text('1'), findsNWidgets(4)); // Unapproachable 1, Manageable 1, Great 1, Very rough 1
    expect(find.text('2'), findsNWidgets(2)); // Comfortable 2, Good 2
    expect(find.text('0'), findsNWidgets(2)); // Mixed 0, Rough 0

    // Empty month shows Avg — and 0 counts.
    final empty = buildThoughtMonthSummary(
      month: dec,
      ratings: const [],
      exposures: const [],
    );
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: SingleChildScrollView(
            child: Column(
              children: [
                ThoughtBeliefBreakdownCard(summary: empty),
                ThoughtExposureBreakdownCard(summary: empty),
              ],
            ),
          ),
        ),
      ),
    );
    expect(find.text('Avg —'), findsNWidgets(2));
    expect(find.text('0'), findsNWidgets(8));
  });
}
