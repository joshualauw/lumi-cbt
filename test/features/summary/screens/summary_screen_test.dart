import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/app_database.dart';
import 'package:lumi_cbt/db/database_provider.dart';
import 'package:lumi_cbt/db/tables/thoughts.dart';
import 'package:lumi_cbt/features/diary/logic/mood.dart';
import 'package:lumi_cbt/features/summary/providers/summary_providers.dart';
import 'package:lumi_cbt/features/summary/screens/summary_screen.dart';
import 'package:lumi_cbt/features/summary/widgets/thought_breakdown_cards.dart';
import 'package:lumi_cbt/features/summary/widgets/thought_chooser.dart';
import 'package:lumi_cbt/features/summary/widgets/thought_heatmap_card.dart';
import 'package:lumi_cbt/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

Future<void> _settleDb(WidgetTester tester) async {
  for (var i = 0; i < 3; i++) {
    await tester.pump(const Duration(milliseconds: 100));
    await tester.runAsync(
      () => Future<void>.delayed(const Duration(milliseconds: 30)),
    );
  }
  await tester.pump(const Duration(milliseconds: 200));
}

Future<AppDatabase> _pumpSummary(
  WidgetTester tester, {
  DateTime? today,
  Future<void> Function(AppDatabase db)? seed,
}) async {
  final db = AppDatabase(NativeDatabase.memory());
  addTearDown(() async {
    await tester.pumpWidget(const SizedBox());
    await tester.pump(const Duration(seconds: 1));
    await tester.runAsync(db.close);
  });

  if (seed != null) {
    await tester.runAsync(() => seed(db));
  }

  final now = today ?? DateTime(2026, 12, 14);
  await tester.pumpWidget(
    ProviderScope(
      overrides: [
        databaseProvider.overrideWithValue(db),
        summaryTodayProvider.overrideWithValue(() => now),
      ],
      child: MaterialApp(
        theme: buildAppTheme(),
        home: const SummaryScreen(),
      ),
    ),
  );
  await _settleDb(tester);
  return db;
}

void main() {
  // IS-039, IS-040, SU-001, SU-002, SU-034, SU-035, SU-038, SU-039, SU-040, SU-042
  testWidgets('empty month state, month navigation bounds, and About Summary sheet', (
    tester,
  ) async {
    await _pumpSummary(
      tester,
      seed: (db) async {
        // Notes-only basics row should still count as empty month (SU-035).
        await db.dailyBasicsDao.saveForDay(
          day: '2026-12-14',
          sleepNote: 'woke up early',
          now: 1,
        );
      },
    );

    expect(find.text('Summary'), findsOneWidget);
    expect(find.text('Mood'), findsOneWidget);
    expect(find.text('December 2026'), findsOneWidget);
    expect(find.text('No entries this month'), findsOneWidget);

    final prevMonth = find.byTooltip('Previous month');
    final nextMonth = find.byTooltip('Next month');
    final nextMonthButton = find.ancestor(
      of: nextMonth,
      matching: find.byType(IconButton),
    );
    expect(tester.getSize(prevMonth).height, greaterThanOrEqualTo(48));
    expect(tester.getSize(nextMonth).height, greaterThanOrEqualTo(48));
    expect(tester.widget<IconButton>(nextMonthButton).onPressed, isNull);

    await tester.tap(prevMonth);
    await _settleDb(tester);
    expect(find.text('November 2026'), findsOneWidget);
    expect(tester.widget<IconButton>(nextMonthButton).onPressed, isNotNull);

    await tester.tap(nextMonth);
    await _settleDb(tester);
    expect(find.text('December 2026'), findsOneWidget);
    expect(tester.widget<IconButton>(nextMonthButton).onPressed, isNull);

    // Open About Summary intro sheet (IS-039, IS-040).
    final infoBtn = find.byTooltip('About Summary');
    expect(tester.getSize(infoBtn).height, greaterThanOrEqualTo(48));
    await tester.tap(infoBtn);
    await tester.pumpAndSettle();
    expect(find.text("What's here"), findsOneWidget);
    expect(find.textContaining('monthly trend chart'), findsOneWidget);
    expect(find.textContaining('month calendar of its belief ratings'), findsOneWidget);
    expect(find.text('I understand'), findsOneWidget);
    await tester.tap(find.text('I understand'));
    await tester.pumpAndSettle();
  });

  // SU-028, SU-029, SU-030, SU-031, SU-032, SU-033, SU-036, SU-037
  testWidgets('renders Monthly trend, monthly counts/averages, and live updates', (
    tester,
  ) async {
    final db = await _pumpSummary(
      tester,
      seed: (db) async {
        await db.diaryEntriesDao.saveEntry(day: '2026-12-08', mood: Mood.great.value, now: 1);
        await db.diaryEntriesDao.saveEntry(day: '2026-12-09', mood: Mood.good.value, now: 2);
        await db.dailyBasicsDao.saveForDay(
          day: '2026-12-08',
          sleepHours: 8.0,
          eating: 'good',
          now: 3,
        );
      },
    );

    expect(find.text('Monthly trend'), findsOneWidget);
    expect(find.text('W1'), findsOneWidget);
    expect(find.text('Monthly averages & counts'), findsOneWidget);
    expect(find.text('Avg 4.50 / 5'), findsOneWidget);

    // Stepping to empty previous month updates both trend and breakdown cards.
    await tester.tap(find.byTooltip('Previous month'));
    await _settleDb(tester);
    expect(find.text('No entries this month'), findsOneWidget);
    expect(find.text('Monthly trend'), findsNothing);

    await tester.tap(find.byTooltip('Next month'));
    await _settleDb(tester);

    // Live update on new entry (SU-036).
    await tester.runAsync(() async {
      await db.diaryEntriesDao.saveEntry(day: '2026-12-14', mood: Mood.okay.value, now: 10);
    });
    await _settleDb(tester);
    expect(find.text('Avg 4.00 / 5'), findsOneWidget);

    // Live update on delete -> reverts to empty month (SU-037).
    await tester.runAsync(() => db.diaryEntriesDao.deleteEntry('2026-12-08'));
    await _settleDb(tester);
    await tester.runAsync(() => db.diaryEntriesDao.deleteEntry('2026-12-09'));
    await _settleDb(tester);
    await tester.runAsync(() => db.diaryEntriesDao.deleteEntry('2026-12-14'));
    await _settleDb(tester);
    await tester.runAsync(() => db.dailyBasicsDao.deleteForDay('2026-12-08'));
    await _settleDb(tester);
    expect(find.text('No entries this month'), findsOneWidget);
  });

  // SU-001, SU-002, SU-051, SU-052, SU-053, SU-054, TS-041, TS-042
  testWidgets('switches between Mood and Thoughts keeping month, and shows calm empty state when no thoughts exist', (
    tester,
  ) async {
    await _pumpSummary(tester);

    expect(find.widgetWithText(ChoiceChip, 'Mood'), findsOneWidget);
    expect(find.widgetWithText(ChoiceChip, 'Thoughts'), findsOneWidget);
    expect(find.text('No entries this month'), findsOneWidget);

    // Step to November on Mood, then switch to Thoughts -> November is kept.
    await tester.tap(find.byTooltip('Previous month'));
    await _settleDb(tester);
    expect(find.text('November 2026'), findsOneWidget);

    await tester.tap(find.widgetWithText(ChoiceChip, 'Thoughts'));
    await _settleDb(tester);
    expect(find.text('November 2026'), findsOneWidget);
    expect(find.text('No thoughts yet'), findsOneWidget);
    expect(find.byType(ThoughtChooser), findsNothing);
    expect(find.byType(ThoughtHeatmapCard), findsNothing);

    // Month chooser still works in the no-thoughts state (TS-042).
    await tester.tap(find.byTooltip('Previous month'));
    await _settleDb(tester);
    expect(find.text('October 2026'), findsOneWidget);

    // Switch back to Mood -> still on October 2026.
    await tester.tap(find.widgetWithText(ChoiceChip, 'Mood'));
    await _settleDb(tester);
    expect(find.text('October 2026'), findsOneWidget);
    expect(find.text('No entries this month'), findsOneWidget);
  });

  // TS-001, TS-002, TS-037, TS-038, TS-043, TS-044
  testWidgets('Thoughts summary shows chooser, heatmap, breakdown cards, month reload, empty month jump, and live updates', (
    tester,
  ) async {
    late int highId;
    final db = await _pumpSummary(
      tester,
      seed: (db) async {
        final nov10 = DateTime(2026, 11, 10, 9).millisecondsSinceEpoch;
        await db.thoughtsDao.createThought(
          situation: 'Lunch',
          anxiousThought: 'Low priority thought',
          rating: 5,
          priority: ThoughtPriority.low,
          now: nov10,
        );
        highId = await db.thoughtsDao.createThought(
          situation: 'Presentation',
          anxiousThought: 'I will fail the talk',
          rating: 8,
          priority: ThoughtPriority.high,
          now: nov10,
        );
        await db.exposuresDao.saveExposure(
          thoughtId: highId,
          day: '2026-11-12',
          score: 7,
          now: nov10,
        );
      },
    );

    await tester.tap(find.widgetWithText(ChoiceChip, 'Thoughts'));
    await _settleDb(tester);

    // Defaults to December 2026 (empty for highId) and highest Priority thought.
    expect(find.byType(ThoughtChooser), findsOneWidget);
    expect(find.text('I will fail the talk'), findsOneWidget);
    expect(
      find.text('Nothing for this thought in December 2026'),
      findsOneWidget,
    );
    expect(find.text('Go to November 2026'), findsOneWidget);

    // Tap Go to November 2026 -> jumps month and shows heatmap & cards (TS-038).
    await tester.tap(find.text('Go to November 2026'));
    await _settleDb(tester);
    expect(find.text('November 2026'), findsOneWidget);
    expect(find.byType(ThoughtHeatmapCard), findsOneWidget);

    await tester.scrollUntilVisible(
      find.byType(ThoughtExposureBreakdownCard),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.byType(ThoughtBeliefBreakdownCard), findsOneWidget);
    expect(find.byType(ThoughtExposureBreakdownCard), findsOneWidget);
    expect(find.text('Avg 8.00 / 10'), findsOneWidget);
    expect(find.text('Avg 7.00 / 10'), findsOneWidget);

    // Stepping back to December reloads empty state (TS-002), and live rescore updates it.
    await tester.tap(find.byTooltip('Next month'));
    await _settleDb(tester);
    expect(
      find.text('Nothing for this thought in December 2026'),
      findsOneWidget,
    );

    await tester.runAsync(() async {
      await db.thoughtsDao.addRating(
        thoughtId: highId,
        value: 3,
        now: DateTime(2026, 12, 14, 10).millisecondsSinceEpoch,
      );
    });
    await _settleDb(tester);
    expect(find.byType(ThoughtHeatmapCard), findsOneWidget);
    await tester.scrollUntilVisible(
      find.byType(ThoughtBeliefBreakdownCard),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(find.text('Avg 3.00 / 10'), findsOneWidget);
  });
}
