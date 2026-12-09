import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/app_database.dart';
import 'package:lumi_cbt/features/diary/logic/mood.dart';
import 'package:lumi_cbt/features/diary/widgets/day_cell.dart';
import 'package:lumi_cbt/features/diary/widgets/day_panel.dart';
import 'package:lumi_cbt/features/diary/widgets/mood_picker.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/diary_test_app.dart';

const _text = 'Exam went better than I feared.';

Future<DiaryTestApp> _open(WidgetTester tester, {bool seed = false}) {
  return DiaryTestApp.pump(
    tester,
    seed: seed
        ? (dao) async {
            await dao.saveEntry(
              day: '2026-12-08',
              mood: Mood.good.value,
              text: _text,
              now: 1000,
            );
          }
        : null,
  );
}

Future<List<DiaryEntry>> _rows(DiaryTestApp app) async {
  final rows = await app.tester.runAsync(
    () => app.db.select(app.db.diaryEntries).get(),
  );
  return rows!;
}

Finder get _title =>
    find.descendant(of: find.byType(AppBar), matching: find.byType(Text));

Finder _panel(Finder matching) =>
    find.descendant(of: find.byType(DayPanel), matching: matching);

Future<void> _save(DiaryTestApp app) async {
  await app.tester.tap(find.text('Save'));
  await app.settle();
}

void main() {
  // DN-008, DN-010, DN-019, DN-033
  testWidgets('Add entry opens a blank form for that day', (tester) async {
    final app = await _open(tester);

    await tester.tap(find.text('Add entry'));
    await app.settle();

    expect(tester.widget<Text>(_title.first).data, 'Add entry');
    expect(find.text('Wednesday 9 December 2026'), findsOneWidget);
    expect(tester.widget<MoodPicker>(find.byType(MoodPicker)).selected, isNull);
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      '',
    );
    expect(find.text('What happened'), findsOneWidget);
    expect(
      tester.getSize(find.widgetWithText(FilledButton, 'Save')).width,
      360 - 32,
    );
  });

  // DN-012
  testWidgets('a Good mood with text saves and shows on the Diary', (
    tester,
  ) async {
    final app = await _open(tester);
    await tester.tap(find.text('Add entry'));
    await app.settle();

    await tester.tap(find.text('😊'));
    await tester.enterText(find.byType(TextField), _text);
    await _save(app);

    expect(tester.widget<Text>(_title.first).data, 'Diary');
    expect(_panel(find.text(_text)), findsOneWidget);
    expect(_panel(find.text('Good')), findsOneWidget);
    expect(
      find.descendant(of: app.cell(9), matching: find.text('😊')),
      findsOneWidget,
    );
    expect(
      find.descendant(of: app.cell(9), matching: find.byType(MoodPlaceholder)),
      findsNothing,
    );
    final cell = tester.widget<DayCell>(app.cell(9));
    expect(cell.isSelected, isTrue);
  });

  // DN-013, DN-015
  testWidgets('mood only, or spaces only, saves with no text', (tester) async {
    final app = await _open(tester);
    await tester.tap(find.text('Add entry'));
    await app.settle();
    await tester.tap(find.text('🙂'));
    await _save(app);
    expect((await _rows(app)).single.body, '');

    await tester.tap(find.byTooltip('Delete entry'));
    await app.settle();
    await tester.tap(find.text('Delete'));
    await app.settle();

    await tester.tap(find.text('Add entry'));
    await app.settle();
    await tester.tap(find.text('🙂'));
    await tester.enterText(find.byType(TextField), '    ');
    await _save(app);
    expect((await _rows(app)).single.body, '');
  });

  // DN-014
  testWidgets('saving without a mood shows the error and saves nothing', (
    tester,
  ) async {
    final app = await _open(tester);
    await tester.tap(find.text('Add entry'));
    await app.settle();
    await tester.enterText(find.byType(TextField), _text);

    await _save(app);

    expect(find.text('Pick a mood'), findsOneWidget);
    expect(tester.widget<Text>(_title.first).data, 'Add entry');
    expect(await _rows(app), isEmpty);

    await tester.tap(find.text('😊'));
    await tester.pump();
    expect(find.text('Pick a mood'), findsNothing);
  });

  // DN-016
  testWidgets('a past day is saved for that day, not today', (tester) async {
    final app = await _open(tester);
    await tester.tap(app.cell(5));
    await app.settle();

    await tester.tap(find.text('Add entry'));
    await app.settle();
    expect(find.text('Saturday 5 December 2026'), findsOneWidget);
    await tester.tap(find.text('😞'));
    await _save(app);

    expect((await _rows(app)).map((r) => r.day), ['2026-12-05']);
  });

  // DN-018
  testWidgets('leaving without saving changes nothing', (tester) async {
    final app = await _open(tester, seed: true);
    await tester.tap(app.cell(8));
    await app.settle();
    await tester.tap(find.byTooltip('Edit entry'));
    await app.settle();
    await tester.tap(find.text('😞'));
    await tester.enterText(find.byType(TextField), 'changed');

    await tester.tap(find.byType(BackButton));
    await app.settle();

    expect(_panel(find.text(_text)), findsOneWidget);
    final row = (await _rows(app)).single;
    expect(row.mood, Mood.good.value);
    expect(row.body, _text);

    await tester.tap(app.cell(9));
    await app.settle();
    await tester.tap(find.text('Add entry'));
    await app.settle();
    await tester.tap(find.byType(BackButton));
    await app.settle();
    expect(await _rows(app), hasLength(1));
  });

  // DN-011
  testWidgets('the pencil opens the saved mood and text', (tester) async {
    final app = await _open(tester, seed: true);
    await tester.tap(app.cell(8));
    await app.settle();

    await tester.tap(find.byTooltip('Edit entry'));
    await app.settle();

    expect(tester.widget<Text>(_title.first).data, 'Edit entry');
    expect(
      tester.widget<MoodPicker>(find.byType(MoodPicker)).selected,
      Mood.good,
    );
    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      _text,
    );
    expect(find.text('Tuesday 8 December 2026'), findsOneWidget);
  });

  // DN-021, DC-025, DC-026
  testWidgets('changing the mood and saving updates one entry', (tester) async {
    final app = await _open(tester, seed: true);
    await tester.tap(app.cell(8));
    await app.settle();
    await tester.tap(find.byTooltip('Edit entry'));
    await app.settle();

    await tester.tap(find.text('🙁'));
    await _save(app);

    expect(_panel(find.text('Bad')), findsOneWidget);
    expect(
      find.descendant(of: app.cell(8), matching: find.text('🙁')),
      findsOneWidget,
    );
    final rows = await _rows(app);
    expect(rows, hasLength(1));
    expect(rows.single.createdAt, 1000);
  });

  // DN-020
  testWidgets('long text grows the field and stays editable', (tester) async {
    final app = await _open(tester);
    await tester.tap(find.text('Add entry'));
    await app.settle();
    final before = tester.getSize(find.byType(TextField)).height;

    final long = [for (var i = 1; i <= 30; i++) 'Line $i of the day']
        .join('\n');
    await tester.enterText(find.byType(TextField), long);
    await tester.pump();

    expect(
      tester.widget<TextField>(find.byType(TextField)).controller!.text,
      long,
    );
    expect(tester.getSize(find.byType(TextField)).height, greaterThan(before));
  });

  // DN-008, DN-009
  testWidgets(
    'the panel offers Add entry on an empty day, icons on a full one',
    (tester) async {
      final app = await _open(tester, seed: true);

      expect(find.text('Add entry'), findsOneWidget);
      expect(find.byTooltip('Edit entry'), findsNothing);
      expect(find.byTooltip('Delete entry'), findsNothing);

      await tester.tap(app.cell(8));
      await app.settle();

      expect(find.text('Add entry'), findsNothing);
      final panel = tester.getRect(find.byType(DayPanel));
      for (final tooltip in ['Edit entry', 'Delete entry']) {
        final center = tester.getCenter(find.byTooltip(tooltip));
        expect(center.dx, greaterThan(panel.center.dx));
        expect(center.dy, lessThan(panel.top + 56));
      }
    },
  );
}
