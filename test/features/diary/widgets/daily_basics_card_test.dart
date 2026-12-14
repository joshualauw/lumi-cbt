import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/diary/widgets/daily_basics_card.dart';
import 'package:lumi_cbt/features/diary/widgets/day_panel.dart';
import 'package:lumi_cbt/features/exposures/widgets/exposures_card.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/diary_test_app.dart';

void main() {
  Future<void> scrollToCard(WidgetTester tester) async {
    await tester.scrollUntilVisible(
      find.byType(DailyBasicsCard),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump();
  }

  // BA-001, BA-002
  testWidgets(
    'card appears between DayPanel and ExposuresCard with empty state',
    (tester) async {
      await DiaryTestApp.pump(tester);

      await tester.drag(find.byType(ListView), const Offset(0, -300));
      await tester.pump();

      expect(
        tester.getTopLeft(find.byType(DailyBasicsCard)).dy,
        greaterThan(tester.getTopLeft(find.byType(DayPanel)).dy),
      );
      expect(find.text('Daily basics'), findsOneWidget);
      expect(find.text('Nothing logged for this day.'), findsOneWidget);
      expect(find.text('Log daily basics'), findsOneWidget);
      expect(find.byTooltip('Edit daily basics'), findsNothing);
      expect(find.byTooltip('Delete daily basics'), findsNothing);

      await tester.drag(find.byType(ListView), const Offset(0, -300));
      await tester.pump();
      expect(
        tester.getTopLeft(find.byType(ExposuresCard)).dy,
        greaterThan(tester.getTopLeft(find.byType(DailyBasicsCard)).dy),
      );
    },
  );

  // BA-003, BA-005
  testWidgets(
    'full log shows values, notes, and edit/delete icons without entry',
    (tester) async {
      await DiaryTestApp.pump(
        tester,
        seedDb: (db) => db.dailyBasicsDao.saveForDay(
          day: '2026-12-09',
          sleepHours: 7.5,
          sleepNote: 'Watched tournament late',
          movement: 'active',
          movementNote: 'Badminton with friends',
          eating: 'okay',
          eatingNote: 'Skipped breakfast',
        ),
      );

      expect(find.text('Nothing written for this day.'), findsOneWidget);
      await scrollToCard(tester);

      expect(find.text('7 h 30 m'), findsOneWidget);
      expect(find.text('Watched tournament late'), findsOneWidget);
      expect(find.text('Active'), findsOneWidget);
      expect(find.text('Badminton with friends'), findsOneWidget);
      expect(find.text('Okay'), findsOneWidget);
      expect(find.text('Skipped breakfast'), findsOneWidget);
      expect(find.byTooltip('Edit daily basics'), findsOneWidget);
      expect(find.byTooltip('Delete daily basics'), findsOneWidget);
    },
  );

  // BA-004, BA-007
  testWidgets('partial log mutes unlogged items and shows note-only items', (
    tester,
  ) async {
    await DiaryTestApp.pump(
      tester,
      seedDb: (db) => db.dailyBasicsDao.saveForDay(
        day: '2026-12-09',
        sleepHours: 6.5,
        movementNote: 'Short stretch at desk',
      ),
    );

    await scrollToCard(tester);

    expect(find.text('6 h 30 m'), findsOneWidget);
    expect(find.text('Not logged'), findsNWidgets(2));
    expect(find.text('Short stretch at desk'), findsOneWidget);
  });

  // BA-006
  testWidgets('selecting another day updates the Daily basics card', (
    tester,
  ) async {
    final app = await DiaryTestApp.pump(
      tester,
      seedDb: (db) => db.dailyBasicsDao.saveForDay(
        day: '2026-12-05',
        sleepHours: 8.0,
        movement: 'light',
      ),
    );

    await tester.tap(app.cell(5));
    await app.settle();
    await scrollToCard(tester);

    expect(find.text('8 h'), findsOneWidget);
    expect(find.text('Light'), findsOneWidget);
  });

  // BA-025, BA-026, BA-027, BA-028
  testWidgets('trash icon asks first, cancels safely, and deletes on confirm', (
    tester,
  ) async {
    final app = await DiaryTestApp.pump(
      tester,
      seedDb: (db) => db.dailyBasicsDao.saveForDay(
        day: '2026-12-08',
        sleepHours: 7.0,
        eating: 'good',
      ),
    );

    await tester.tap(app.cell(8));
    await app.settle();
    await scrollToCard(tester);

    await tester.tap(find.byTooltip('Delete daily basics'));
    await app.settle();

    expect(find.text('Delete daily basics?'), findsOneWidget);
    expect(
      find.text(
        'The daily basics for 8 December 2026 will be deleted. This cannot be '
        'undone.',
      ),
      findsOneWidget,
    );

    // Cancel keeps the log.
    await tester.tap(find.text('Cancel'));
    await app.settle();
    expect(find.text('7 h'), findsOneWidget);

    // Confirm removes it.
    await tester.tap(find.byTooltip('Delete daily basics'));
    await app.settle();
    await tester.tap(find.text('Delete'));
    await app.settle();

    expect(find.text('Nothing logged for this day.'), findsOneWidget);
    expect(
      await tester.runAsync(
        () => app.db.dailyBasicsDao.watchDay('2026-12-08').first,
      ),
      isNull,
    );
  });

  // BA-032
  testWidgets(
    'logged rows render in borderless tonal sub-tiles without Divider',
    (tester) async {
      await DiaryTestApp.pump(
        tester,
        seedDb: (db) => db.dailyBasicsDao.saveForDay(
          day: '2026-12-09',
          sleepHours: 7.5,
          movement: 'active',
          eating: 'good',
        ),
      );
      await scrollToCard(tester);

      final card = find.byType(DailyBasicsCard);
      expect(
        find.descendant(of: card, matching: find.byType(Divider)),
        findsNothing,
      );

      final sleepBox = tester.widget<Container>(
        find
            .ancestor(of: find.text('Sleep'), matching: find.byType(Container))
            .first,
      );
      final decoration = sleepBox.decoration! as BoxDecoration;
      expect(decoration.border, isNull);
      expect(decoration.color, isNotNull);
    },
  );
}
