import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/summary/widgets/metric_breakdown_card.dart';
import 'package:lumi_cbt/theme/app_theme.dart';
import 'package:lumi_cbt/theme/summary_colors.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  // SU-028, SU-029, SU-030, SU-031, SU-033
  testWidgets('renders title, average badge, rows in order, and counts', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: const Scaffold(
          body: MetricBreakdownCard(
            title: 'Sleep',
            color: summarySleepColor,
            averageLabel: 'Avg 2.40 / 3',
            rows: [
              MetricBarRowData(label: 'Good', subtitle: '7–9 h', count: 3),
              MetricBarRowData(
                label: 'Okay',
                subtitle: '6–6.5, 9.5–10 h',
                count: 1,
              ),
              MetricBarRowData(label: 'Poor', subtitle: '<6, >10 h', count: 1),
            ],
          ),
        ),
      ),
    );

    expect(find.text('Sleep'), findsOneWidget);
    expect(find.text('Avg 2.40 / 3'), findsOneWidget);
    expect(find.text('Good'), findsOneWidget);
    expect(find.text('7–9 h'), findsOneWidget);
    expect(find.text('3'), findsOneWidget);

    final goodY = tester.getTopLeft(find.text('Good')).dy;
    final okayY = tester.getTopLeft(find.text('Okay')).dy;
    final poorY = tester.getTopLeft(find.text('Poor')).dy;
    expect(goodY, lessThan(okayY));
    expect(okayY, lessThan(poorY));
  });

  // SU-033
  testWidgets('shows em-dash average and zero counts when unlogged', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: const Scaffold(
          body: MetricBreakdownCard(
            title: 'Movement',
            color: summaryMovementColor,
            averageLabel: 'Avg —',
            rows: [
              MetricBarRowData(label: 'Active', count: 0),
              MetricBarRowData(label: 'Light', count: 0),
              MetricBarRowData(label: 'None', count: 0),
            ],
          ),
        ),
      ),
    );

    expect(find.text('Avg —'), findsOneWidget);
    expect(find.text('0'), findsNWidgets(3));
  });
}
