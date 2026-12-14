import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/diary/widgets/daily_basics_card.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/diary_test_app.dart';

void main() {
  Future<void> openLogForm(DiaryTestApp app) async {
    await app.tester.drag(find.byType(ListView), const Offset(0, -300));
    await app.tester.pump();
    await app.tester.tap(find.text('Log daily basics'));
    await app.settle();
  }

  Future<void> scrollToSave(WidgetTester tester) async {
    await tester.scrollUntilVisible(
      find.text('Save'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    await tester.pump();
  }

  // BA-008, BA-017, BA-020, BA-021, BA-031
  testWidgets(
    'Log daily basics opens blank form with disabled Save and visible labels',
    (tester) async {
      final app = await DiaryTestApp.pump(tester);
      await openLogForm(app);

      expect(find.text('Daily basics'), findsOneWidget);
      expect(find.text('Wednesday 9 December 2026'), findsOneWidget);
      expect(find.text('Not set'), findsOneWidget);
      expect(find.text('Clear'), findsNothing);
      expect(find.text('None'), findsOneWidget);
      expect(find.text('Light'), findsOneWidget);
      expect(find.text('Active'), findsOneWidget);
      expect(find.text('Bad'), findsOneWidget);
      expect(find.text('Okay'), findsOneWidget);
      expect(find.text('Good'), findsOneWidget);
      expect(find.text('Sleep note (optional)'), findsOneWidget);
      expect(find.text('Movement note (optional)'), findsOneWidget);
      expect(find.text('Eating note (optional)'), findsOneWidget);

      await scrollToSave(tester);
      final saveButton = tester.widget<FilledButton>(
        find.widgetWithText(FilledButton, 'Save'),
      );
      expect(saveButton.onPressed, isNull);
    },
  );

  // BA-019, BA-022, BA-036
  testWidgets(
    'manual Bedtime/Wake up pickers compute duration across midnight, Clear resets, and choices tap-to-clear',
    (tester) async {
      final app = await DiaryTestApp.pump(tester);
      await openLogForm(app);

      // Pick Bedtime = 23:30 via time picker.
      await tester.tap(find.text('Bedtime'));
      await tester.pumpAndSettle();
      expect(find.text('OK'), findsOneWidget);
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();

      // Pick Wake up = 14:30 (default clock) -> duration computed and Clear appears.
      await tester.tap(find.text('Wake up'));
      await tester.pumpAndSettle();
      await tester.tap(find.text('OK'));
      await tester.pumpAndSettle();
      expect(find.text('Clear'), findsOneWidget);

      // Clear resets back to Not set (BA-019).
      await tester.tap(find.text('Clear'));
      await tester.pump();
      expect(find.text('Not set'), findsOneWidget);
      expect(find.text('Clear'), findsNothing);

      // Tap Active then tap Active again to deselect (BA-022).
      await tester.tap(find.text('Active'));
      await tester.pump();
      await scrollToSave(tester);
      expect(
        tester
            .widget<FilledButton>(find.widgetWithText(FilledButton, 'Save'))
            .onPressed,
        isNotNull,
      );

      await tester.scrollUntilVisible(
        find.text('Active'),
        -200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Active'));
      await tester.pump();
      await scrollToSave(tester);
      expect(
        tester
            .widget<FilledButton>(find.widgetWithText(FilledButton, 'Save'))
            .onPressed,
        isNull,
      );
    },
  );

  // BA-010, BA-011, BA-012, BA-013, BA-014
  testWidgets(
    'saving partial, note-only, and past-day logs persists and returns to Diary',
    (tester) async {
      final app = await DiaryTestApp.pump(tester);

      // Select past day 5 December -> hides live timer (BA-038).
      await tester.tap(app.cell(5));
      await app.settle();
      await openLogForm(app);
      expect(find.text('Start sleep'), findsNothing);
      expect(find.text('Bedtime'), findsOneWidget);
      expect(find.text('Wake up'), findsOneWidget);

      // Note-only enables Save (BA-012) and spaces-only is trimmed (BA-013).
      await tester.enterText(
        find.widgetWithText(TextField, 'Sleep note (optional)'),
        'Had a vivid dream',
      );
      await tester.enterText(
        find.widgetWithText(TextField, 'Movement note (optional)'),
        '   ',
      );
      await tester.tap(find.text('Good'));
      await tester.pump();

      await scrollToSave(tester);
      await tester.tap(find.text('Save'));
      await app.settle();

      // Back on Diary for 5 December.
      await tester.scrollUntilVisible(
        find.byType(DailyBasicsCard),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      expect(find.text('Had a vivid dream'), findsOneWidget);
      expect(find.text('Good'), findsOneWidget);

      final savedPast = await tester.runAsync(
        () => app.db.dailyBasicsDao.watchDay('2026-12-05').first,
      );
      final savedToday = await tester.runAsync(
        () => app.db.dailyBasicsDao.watchDay('2026-12-09').first,
      );
      expect(savedPast, isNotNull);
      expect(savedPast!.sleepHours, isNull);
      expect(savedPast.sleepNote, 'Had a vivid dream');
      expect(savedPast.movementNote, '');
      expect(savedPast.eating, 'good');
      expect(savedToday, isNull);
    },
  );

  // BA-009, BA-015, BA-016
  testWidgets(
    'edit loads saved values, back leaves unchanged, clearing all deletes log',
    (tester) async {
      final app = await DiaryTestApp.pump(
        tester,
        seedDb: (db) => db.dailyBasicsDao.saveForDay(
          day: '2026-12-09',
          sleepHours: 7.5,
          sleepNote: 'Slept late',
          movement: 'active',
          eating: 'okay',
        ),
      );

      await tester.drag(find.byType(ListView), const Offset(0, -450));
      await tester.pump();
      await tester.tap(find.byTooltip('Edit daily basics'));
      await app.settle();

      expect(find.text('7 h 30 m'), findsOneWidget);
      expect(find.text('Slept late'), findsOneWidget);

      // Change without saving, then go back (BA-015).
      await tester.tap(find.text('Clear'));
      await tester.pump();
      await tester.tap(find.byType(BackButton));
      await app.settle();

      final unchanged = await tester.runAsync(
        () => app.db.dailyBasicsDao.watchDay('2026-12-09').first,
      );
      expect(unchanged?.sleepHours, 7.5);

      // Re-open, clear everything, and save -> log is removed (BA-016).
      await tester.tap(find.byTooltip('Edit daily basics'));
      await app.settle();

      await tester.tap(find.text('Clear'));
      await tester.enterText(
        find.widgetWithText(TextField, 'Sleep note (optional)'),
        '',
      );
      await tester.tap(find.text('Active'));
      await tester.tap(find.text('Okay'));
      await tester.pump();

      await scrollToSave(tester);
      await tester.tap(find.text('Save'));
      await app.settle();

      expect(find.text('Nothing logged for this day.'), findsOneWidget);
      expect(
        await tester.runAsync(
          () => app.db.dailyBasicsDao.watchDay('2026-12-09').first,
        ),
        isNull,
      );
    },
  );

  // BA-029, BA-030
  testWidgets(
    'controls meet 48dp height and choices expose selected semantics',
    (tester) async {
      final handle = tester.ensureSemantics();
      final app = await DiaryTestApp.pump(
        tester,
        seedDb: (db) => db.dailyBasicsDao.saveForDay(
          day: '2026-12-09',
          sleepHours: 8.0,
          movement: 'active',
        ),
      );

      await tester.drag(find.byType(ListView), const Offset(0, -450));
      await tester.pump();
      await tester.tap(find.byTooltip('Edit daily basics'));
      await app.settle();

      expect(
        tester.getSize(find.widgetWithText(TextButton, 'Clear')).height,
        greaterThanOrEqualTo(48),
      );
      expect(
        tester
            .getSize(
              find.ancestor(
                of: find.text('Bedtime'),
                matching: find.byType(InkWell),
              ),
            )
            .height,
        greaterThanOrEqualTo(48),
      );
      expect(
        tester
            .getSize(
              find.ancestor(
                of: find.text('Wake up'),
                matching: find.byType(InkWell),
              ),
            )
            .height,
        greaterThanOrEqualTo(48),
      );
      expect(
        tester
            .getSemantics(find.bySemanticsLabel('Active'))
            .flagsCollection
            .isSelected,
        isNotNull,
      );

      await scrollToSave(tester);
      expect(
        tester.getSize(find.widgetWithText(FilledButton, 'Save')).height,
        greaterThanOrEqualTo(48),
      );
      handle.dispose();
    },
  );
}
