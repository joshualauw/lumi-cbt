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
  String? movement,
  String? eating,
}) => DailyBasicsLog(
  id: 1,
  day: day,
  sleepHours: sleepHours,
  sleepNote: '',
  movement: movement,
  movementNote: '',
  eating: eating,
  eatingNote: '',
  createdAt: 0,
  updatedAt: 0,
);

void main() {
  final decWeek = SummaryWeek.containing(DateTime(2026, 12, 9)); // 7..13 Dec

  MoodWeekTrend sampleTrend() => buildMoodWeekTrend(
    week: decWeek,
    entries: [
      _entry('2026-12-08', Mood.good), // Tue
      _entry('2026-12-09', Mood.okay), // Wed (partial)
    ],
    basics: [
      _basics('2026-12-08', sleepHours: 7.5, movement: 'active', eating: 'okay'),
      _basics('2026-12-09', sleepHours: 6.5), // Wed (partial)
      _basics('2026-12-11', eating: 'good'), // Fri (isolated)
    ],
  );

  // SU-009, SU-016, SU-017, SU-018, SU-019, SU-020, SU-021, SU-022
  testWidgets('series chips toggle visibility and all-off shows prompt', (
    tester,
  ) async {
    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: MoodTrendCard(
            trend: sampleTrend(),
            canGoPrevWeek: true,
            canGoNextWeek: false,
            onPreviousWeek: () {},
            onNextWeek: () {},
          ),
        ),
      ),
    );

    expect(find.text('7 – 13 Dec 2026'), findsOneWidget);
    expect(find.text('0–5 score'), findsOneWidget);
    for (final tick in ['5', '4', '3', '2', '1', '0']) {
      expect(find.text(tick), findsOneWidget);
    }

    // 48dp touch targets on week controls.
    final prevBtn = find.byTooltip('Previous week');
    final nextBtn = find.byTooltip('Next week');
    expect(tester.getSize(prevBtn).height, greaterThanOrEqualTo(48));
    expect(tester.getSize(nextBtn).height, greaterThanOrEqualTo(48));

    // Toggle all 4 chips off -> prompt shown.
    for (final label in ['Mood', 'Sleep', 'Movement', 'Eating']) {
      await tester.tap(find.text(label));
      await tester.pump();
    }
    expect(find.text('Select at least one metric to plot'), findsOneWidget);

    // Re-enable Sleep -> chart returns.
    await tester.tap(find.text('Sleep'));
    await tester.pump();
    expect(find.text('Select at least one metric to plot'), findsNothing);
  });

  // SU-008, SU-023, SU-024, SU-025, SU-026, SU-027
  testWidgets('tapping day columns inspects logged, partial, unlogged days and clears on re-tap or week change', (
    tester,
  ) async {
    var currentTrend = sampleTrend();
    late StateSetter outerSetState;

    await tester.pumpWidget(
      MaterialApp(
        theme: buildAppTheme(),
        home: Scaffold(
          body: StatefulBuilder(
            builder: (context, setState) {
              outerSetState = setState;
              return MoodTrendCard(
                trend: currentTrend,
                canGoPrevWeek: true,
                canGoNextWeek: true,
                onPreviousWeek: () {},
                onNextWeek: () {},
              );
            },
          ),
        ),
      ),
    );

    // Select Tuesday (fully logged).
    await tester.tap(find.bySemanticsLabel('Tuesday 8 December 2026'));
    await tester.pump();
    expect(find.text('Tuesday 8 December 2026'), findsOneWidget);
    expect(find.text('😊 Good'), findsOneWidget);
    expect(find.text('7.5 h · Good'), findsOneWidget);
    expect(find.text('Active'), findsOneWidget);
    expect(find.text('Okay'), findsOneWidget);

    // Switch to Wednesday (partially logged).
    await tester.tap(find.bySemanticsLabel('Wednesday 9 December 2026'));
    await tester.pump();
    expect(find.text('Wednesday 9 December 2026'), findsOneWidget);
    expect(find.text('🙂 Okay'), findsOneWidget);
    expect(find.text('6.5 h · Okay'), findsOneWidget);
    expect(find.text('—'), findsNWidgets(2));

    // Switch to Thursday (unlogged).
    await tester.tap(find.bySemanticsLabel('Thursday 10 December 2026'));
    await tester.pump();
    expect(find.text('Thursday 10 December 2026'), findsOneWidget);
    expect(find.text('No data logged for this day.'), findsOneWidget);

    // Tap Thursday again to deselect.
    await tester.tap(find.bySemanticsLabel('Thursday 10 December 2026').first);
    await tester.pump();
    expect(find.text('No data logged for this day.'), findsNothing);

    // Re-select Tuesday, then change week -> selection clears.
    await tester.tap(find.bySemanticsLabel('Tuesday 8 December 2026'));
    await tester.pump();
    expect(find.text('Tuesday 8 December 2026'), findsOneWidget);

    outerSetState(() {
      currentTrend = buildMoodWeekTrend(
        week: decWeek.previous(),
        entries: const [],
        basics: const [],
      );
    });
    await tester.pump();
    expect(find.text('Tuesday 8 December 2026'), findsNothing);
    // SU-044: empty week message inside card.
    expect(find.text('No entries this week'), findsOneWidget);
    expect(find.text('30 Nov – 6 Dec 2026'), findsOneWidget);
  });
}
