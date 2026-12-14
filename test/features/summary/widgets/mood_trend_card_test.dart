import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/app_database.dart';
import 'package:lumi_cbt/features/diary/logic/mood.dart';
import 'package:lumi_cbt/features/summary/logic/mood_summary.dart';
import 'package:lumi_cbt/features/summary/logic/summary_period.dart';
import 'package:lumi_cbt/features/summary/widgets/mood_trend_card.dart';
import 'package:lumi_cbt/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

DiaryEntry _entry(String day, Mood mood) => DiaryEntry(
  id: 1,
  day: day,
  mood: mood.value,
  body: '',
  createdAt: 0,
  updatedAt: 0,
);

DailyBasicsLog _basics(
  String day, {
  double? sleepHours,
  String sleepNote = '',
  String? movement,
  String? eating,
}) => DailyBasicsLog(
  id: 1,
  day: day,
  sleepHours: sleepHours,
  sleepNote: sleepNote,
  movement: movement,
  movementNote: '',
  eating: eating,
  eatingNote: '',
  createdAt: 0,
  updatedAt: 0,
);

void main() {
  const dec = SummaryMonth(2026, 12);

  MoodMonthSummary sampleSummary({bool includeMovement = false}) =>
      buildMoodMonthSummary(
        month: dec,
        entries: [
          _entry('2026-12-01', Mood.good),
          _entry('2026-12-02', Mood.great),
          _entry('2026-12-04', Mood.okay), // gap on day 3
        ],
        basics: [
          _basics(
            '2026-12-01',
            sleepHours: 7.5,
            movement: includeMovement ? 'active' : null,
            eating: 'okay',
          ),
          _basics('2026-12-02', sleepHours: 6.5), // partial
          _basics('2026-12-05', eating: 'good'), // isolated
          _basics('2026-12-06', sleepNote: 'restless'), // notes only
        ],
      );

  // SU-016, SU-017, SU-018, SU-019, SU-045, SU-046, SU-047, SU-048, SU-049, SU-050
  testWidgets('defaults to Mood 0-5 with W1-W4, switches metrics on 1-3, shows no-logs state, and has no tap readout', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(body: MoodTrendCard(summary: sampleSummary())),
      ),
    );

    expect(find.text('Monthly trend'), findsOneWidget);
    expect(find.text('0–5'), findsOneWidget);
    for (final tick in ['5', '4', '3', '2', '1', '0']) {
      expect(find.text(tick), findsOneWidget);
    }
    for (final weekLabel in ['W1', 'W2', 'W3', 'W4']) {
      expect(find.text(weekLabel), findsOneWidget);
    }

    // Re-tapping Mood keeps it selected (SU-048).
    await tester.tap(find.text('Mood'));
    await tester.pump();
    expect(find.text('0–5'), findsOneWidget);

    // Switch to Sleep -> 1–3 axis (SU-046).
    await tester.tap(find.text('Sleep'));
    await tester.pump();
    expect(find.text('1–3'), findsOneWidget);
    expect(find.text('0–5'), findsNothing);
    for (final tick in ['3', '2', '1']) {
      expect(find.text(tick), findsOneWidget);
    }
    expect(find.text('5'), findsNothing);
    expect(find.text('0'), findsNothing);

    // Switch to Eating -> 1–3 axis (SU-047).
    await tester.tap(find.text('Eating'));
    await tester.pump();
    expect(find.text('1–3'), findsOneWidget);

    // Switch to Movement -> unlogged in sample -> calm no-logs message (SU-049).
    await tester.tap(find.text('Movement'));
    await tester.pump();
    expect(find.text('No movement logs this month'), findsOneWidget);

    // Switch back to Mood and tap the plot -> no day readout opens (SU-050).
    await tester.tap(find.text('Mood'));
    await tester.pump();
    await tester.tap(find.byType(CustomPaint).first);
    await tester.pump();
    expect(find.textContaining('December 2026'), findsNothing);
    expect(find.text('No data logged for this day.'), findsNothing);
  });
}
