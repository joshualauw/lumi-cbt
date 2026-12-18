import 'dart:math';

import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/app_database.dart';
import 'package:lumi_cbt/features/summary/logic/exposure_bucket.dart';
import 'package:lumi_cbt/features/summary/logic/summary_period.dart';
import 'package:lumi_cbt/features/summary/logic/thought_summary.dart';
import 'package:lumi_cbt/features/summary/providers/summary_providers.dart';
import 'package:lumi_cbt/features/summary/widgets/thought_heatmap_card.dart';
import 'package:lumi_cbt/theme/app_theme.dart';
import 'package:lumi_cbt/theme/summary_colors.dart';
import 'package:material_ui/material_ui.dart';

double _contrast(Color a, Color b) {
  final la = a.computeLuminance();
  final lb = b.computeLuminance();
  return (max(la, lb) + 0.05) / (min(la, lb) + 0.05);
}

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

Color? _cellFill(WidgetTester tester, String valueText) {
  final container = tester.widget<Container>(
    find.ancestor(of: find.text(valueText), matching: find.byType(Container)).first,
  );
  return (container.decoration as BoxDecoration?)?.color;
}

void main() {
  const dec = SummaryMonth(2026, 12);

  ThoughtMonthSummary fullSample() => buildThoughtMonthSummary(
    month: dec,
    ratings: [
      _rating(1, 8, DateTime(2026, 12, 3, 10)),
      _rating(2, 7, DateTime(2026, 12, 5, 10)),
      _rating(3, 5, DateTime(2026, 12, 8, 10)),
      _rating(4, 3, DateTime(2026, 12, 14, 10)),
    ],
    exposures: [
      _exposure(1, '2026-12-02', 0),
      _exposure(2, '2026-12-04', 2),
      _exposure(3, '2026-12-06', 3),
      _exposure(4, '2026-12-07', 4),
      _exposure(5, '2026-12-09', 5),
      _exposure(6, '2026-12-10', 6),
      _exposure(7, '2026-12-11', 7),
      _exposure(8, '2026-12-12', 8),
      _exposure(9, '2026-12-13', 9),
      _exposure(10, '2026-12-15', 10),
    ],
  );

  // TS-011, TS-012, TS-013, TS-014, TS-015, TS-016, TS-018, TS-020, TS-021, TS-024, TS-025, TS-026, TS-028, TS-046, TS-047
  testWidgets('ThoughtHeatmapCard switches Belief/Exposure chips, lays out Monday-first grid, styles quiet numbers, and ignores cell taps', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final summary = fullSample();

    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(body: SingleChildScrollView(child: ThoughtHeatmapCard(summary: summary))),
      ),
    );

    // Defaults to Belief.
    expect(find.text('Heatmap'), findsOneWidget);
    expect(find.text('8'), findsOneWidget);
    expect(find.text('7'), findsOneWidget);
    expect(find.text('5'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);
    // Exposure-only values are not shown on Belief.
    expect(find.text('0'), findsNothing);
    expect(find.text('10'), findsNothing);

    // Band colors (soft tinted over surfaceContainerLow).
    final cardSurface = buildAppTheme().colorScheme.surfaceContainerLow;
    Color tinted(Color accent) => summaryHeatmapCellFill(accent, cardSurface);
    expect(_cellFill(tester, '8'), tinted(summaryBeliefHighColor));
    expect(_cellFill(tester, '7'), tinted(summaryBeliefMediumColor));
    expect(_cellFill(tester, '5'), tinted(summaryBeliefMediumColor));
    expect(_cellFill(tester, '3'), tinted(summaryBeliefLowColor));

    // Quiet number style: labelSmall, regular weight.
    final numberText = tester.widget<Text>(find.text('8'));
    final resolvedLabelSmall = Theme.of(
      tester.element(find.text('8')),
    ).textTheme.labelSmall;
    expect(numberText.style?.fontWeight, FontWeight.w400);
    expect(numberText.style?.fontSize, resolvedLabelSmall?.fontSize);

    // December 2026 starts on Tuesday -> weekday header starts with Monday,
    // first row has 1 blank slot before day 1 (Tuesday).
    final monX = tester.getCenter(find.text('M')).dx;
    final tueX = tester.getCenter(find.text('T').first).dx;
    expect(monX, lessThan(tueX));
    expect(find.bySemanticsLabel('Monday'), findsOneWidget);
    expect(find.bySemanticsLabel('Sunday'), findsOneWidget);
    expect(find.bySemanticsLabel('5 December, 7 out of 10, Manageable'), findsOneWidget);

    // Tapping a cell does nothing (no dialog/sheet/readout, same chip active).
    await tester.tap(find.text('8'));
    await tester.pump();
    expect(find.text('8'), findsOneWidget);

    // Re-tapping active Belief chip keeps it selected.
    await tester.tap(find.text('Belief'));
    await tester.pump();
    expect(find.text('8'), findsOneWidget);

    // Switch to Exposure -> shows 0..10 with five bucket colors and semantics.
    await tester.tap(find.text('Exposure'));
    await tester.pump();
    for (final v in ['0', '2', '3', '4', '5', '6', '7', '8', '9', '10']) {
      expect(find.text(v), findsOneWidget);
    }
    expect(_cellFill(tester, '0'), tinted(summaryExposureVeryRoughColor));
    expect(_cellFill(tester, '2'), tinted(summaryExposureVeryRoughColor));
    expect(_cellFill(tester, '3'), tinted(summaryExposureRoughColor));
    expect(_cellFill(tester, '4'), tinted(summaryExposureRoughColor));
    expect(_cellFill(tester, '5'), tinted(summaryExposureMixedColor));
    expect(_cellFill(tester, '6'), tinted(summaryExposureMixedColor));
    expect(_cellFill(tester, '7'), tinted(summaryExposureGoodColor));
    expect(_cellFill(tester, '8'), tinted(summaryExposureGoodColor));
    expect(_cellFill(tester, '9'), tinted(summaryExposureGreatColor));
    expect(_cellFill(tester, '10'), tinted(summaryExposureGreatColor));
    expect(find.bySemanticsLabel('13 December, 9 out of 10, Great'), findsOneWidget);
    handle.dispose();
  });

  // TS-017, TS-039, TS-040
  testWidgets('ThoughtHeatmapCard keeps controlled metric across month/thought changes and shows calm empty lines', (
    tester,
  ) async {
    var metric = ThoughtHeatmapMetric.exposure;
    final ratingsOnly = buildThoughtMonthSummary(
      month: dec,
      ratings: [_rating(1, 6, DateTime(2026, 12, 5))],
      exposures: const [],
    );
    final exposuresOnly = buildThoughtMonthSummary(
      month: const SummaryMonth(2026, 11),
      ratings: const [],
      exposures: [_exposure(1, '2026-11-10', 8)],
    );

    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: ThoughtHeatmapCard(
            summary: ratingsOnly,
            selectedMetric: metric,
            onSelectMetric: (m) => metric = m,
          ),
        ),
      ),
    );
    expect(find.text('No exposures this month'), findsOneWidget);

    // Rebuild with another month/thought while keeping Exposure selected.
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: ThoughtHeatmapCard(
            summary: exposuresOnly,
            selectedMetric: metric,
            onSelectMetric: (m) => metric = m,
          ),
        ),
      ),
    );
    expect(find.text('8'), findsOneWidget);

    // Switch to Belief when month has exposures only -> calm message.
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: ThoughtHeatmapCard(
            summary: exposuresOnly,
            selectedMetric: ThoughtHeatmapMetric.belief,
            onSelectMetric: (_) {},
          ),
        ),
      ),
    );
    expect(find.text('No ratings this month'), findsOneWidget);
  });

  // TS-029
  test('every tinted belief band and exposure bucket cell fill reaches 4.5:1 contrast with onSurface in Light and Dark', () {
    final accents = [
      summaryBeliefLowColor,
      summaryBeliefMediumColor,
      summaryBeliefHighColor,
      for (final b in ExposureBucket.values) exposureBucketColorFor(b),
    ];

    for (final brightness in Brightness.values) {
      final scheme = buildAppTheme(brightness: brightness).colorScheme;
      for (final accent in accents) {
        final fill = summaryHeatmapCellFill(accent, scheme.surfaceContainerLow);
        expect(
          _contrast(fill, scheme.onSurface),
          greaterThanOrEqualTo(4.5),
          reason: '${brightness.name} fill $fill vs onSurface ${scheme.onSurface}',
        );
      }
    }
  });
}
