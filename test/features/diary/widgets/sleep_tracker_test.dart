import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/diary/widgets/sleep_tracker.dart';
import 'package:lumi_cbt/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  // BA-017, BA-019, BA-029
  testWidgets('unset shows Not set and pickers; set shows duration, times, and Clear', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: SleepTracker(
            sleepHours: null,
            sleepStart: null,
            sleepEnd: null,
            onPickBedtime: () {},
            onPickWakeTime: () {},
            onClear: () {},
          ),
        ),
      ),
    );

    expect(find.text('Not set'), findsOneWidget);
    expect(find.text('Clear'), findsNothing);
    expect(find.text('Bedtime'), findsOneWidget);
    expect(find.text('Wake up'), findsOneWidget);

    final startMs = DateTime(2026, 12, 14, 23, 40).millisecondsSinceEpoch;
    final endMs = DateTime(2026, 12, 15, 7, 0).millisecondsSinceEpoch;
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: SleepTracker(
            sleepHours: 7 + 20 / 60,
            sleepStart: startMs,
            sleepEnd: endMs,
            onPickBedtime: () {},
            onPickWakeTime: () {},
            onClear: () {},
          ),
        ),
      ),
    );

    expect(find.text('7 h 20 m'), findsOneWidget);
    expect(find.text('23:40'), findsOneWidget);
    expect(find.text('07:00'), findsOneWidget);
    expect(find.text('Clear'), findsOneWidget);
  });
}
