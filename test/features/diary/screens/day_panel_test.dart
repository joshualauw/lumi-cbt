import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/app_database.dart';
import 'package:lumi_cbt/features/diary/logic/mood.dart';
import 'package:lumi_cbt/features/diary/widgets/day_cell.dart';
import 'package:lumi_cbt/features/diary/widgets/day_panel.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/diary_test_app.dart';

const _text = 'Exam went better than I feared.';

Future<DiaryTestApp> _open(WidgetTester tester, {String? long}) {
  return DiaryTestApp.pump(
    tester,
    seed: (dao) async {
      await dao.saveEntry(day: '2026-12-07', mood: Mood.great.value);
      await dao.saveEntry(
        day: '2026-12-08',
        mood: Mood.good.value,
        text: long ?? _text,
      );
    },
  );
}

Finder _inPanel(Finder matching) =>
    find.descendant(of: find.byType(DayPanel), matching: matching);

Future<DiaryEntry?> _entry(DiaryTestApp app, String day) async {
  final result = await app.tester.runAsync(
    () async => (await app.dao.watchDay(day).first),
  );
  return result;
}

void main() {
  // DN-004, DN-005, DC-013
  testWidgets('an entry shows its date, mood and text', (tester) async {
    final app = await _open(tester);
    expect(find.text('Wednesday 9 December 2026'), findsOneWidget);

    await tester.tap(app.cell(8));
    await app.settle();

    expect(find.text('Tuesday 8 December 2026'), findsOneWidget);
    expect(_inPanel(find.text('😊')), findsOneWidget);
    expect(_inPanel(find.text('Good')), findsOneWidget);
    expect(_inPanel(find.text(_text)), findsOneWidget);
  });

  // DN-003
  testWidgets('the mood is never shown as a number', (tester) async {
    final app = await _open(tester);

    await tester.tap(app.cell(8));
    await app.settle();

    final texts = tester
        .widgetList<Text>(_inPanel(find.byType(Text)))
        .map((t) => t.data!)
        .toList();
    expect(texts.where((t) => RegExp(r'^\d$').hasMatch(t)), isEmpty);
    expect(texts.any((t) => t.contains('4')), isFalse);
  });

  // DN-006
  testWidgets('a twenty line entry is shown in full and the page scrolls', (
    tester,
  ) async {
    final long = [for (var i = 1; i <= 20; i++) 'Line $i of the day']
        .join('\n');
    final app = await _open(tester, long: long);

    await tester.tap(app.cell(8));
    await app.settle();
    await tester.scrollUntilVisible(
      find.text(long),
      200,
      scrollable: find.byType(Scrollable).first,
    );

    expect(find.text(long), findsOneWidget);
    expect(find.byType(Scrollable), findsOneWidget);
  });

  // DN-007
  testWidgets('a mood only entry shows no empty text area', (tester) async {
    final app = await _open(tester);

    await tester.tap(app.cell(7));
    await app.settle();

    expect(_inPanel(find.text('Great')), findsOneWidget);
    final texts = tester
        .widgetList<Text>(_inPanel(find.byType(Text)))
        .map((t) => t.data)
        .toList();
    expect(texts, ['Monday 7 December 2026', '😄', 'Great']);
  });

  testWidgets('an empty day shows the message and no trash icon', (
    tester,
  ) async {
    final app = await _open(tester);

    expect(
      _inPanel(find.text('Nothing written for this day.')),
      findsOneWidget,
    );
    expect(find.byTooltip('Delete entry'), findsNothing);

    await tester.tap(app.cell(8));
    await app.settle();

    expect(_inPanel(find.text('Nothing written for this day.')), findsNothing);
    expect(find.byTooltip('Delete entry'), findsOneWidget);
  });

  // DN-025, DN-026
  testWidgets('the trash asks first, names the day and deletes nothing yet', (
    tester,
  ) async {
    final app = await _open(tester);
    await tester.tap(app.cell(8));
    await app.settle();

    await tester.tap(find.byTooltip('Delete entry'));
    await app.settle();

    expect(find.text('Delete this entry?'), findsOneWidget);
    expect(
      find.text(
        'The entry for 8 December 2026 will be deleted. This cannot be undone.',
      ),
      findsOneWidget,
    );
    expect(await _entry(app, '2026-12-08'), isNotNull);
  });

  // DN-027, DN-029, DC-027
  testWidgets('Delete empties the day, which can be written again', (
    tester,
  ) async {
    final app = await _open(tester);
    await tester.tap(app.cell(8));
    await app.settle();

    await tester.tap(find.byTooltip('Delete entry'));
    await app.settle();
    await tester.tap(find.text('Delete'));
    await app.settle();

    expect(
      _inPanel(find.text('Nothing written for this day.')),
      findsOneWidget,
    );
    expect(_inPanel(find.text(_text)), findsNothing);
    expect(
      find.descendant(of: app.cell(8), matching: find.text('😊')),
      findsNothing,
    );
    expect(
      find.descendant(of: app.cell(8), matching: find.byType(MoodPlaceholder)),
      findsOneWidget,
    );
    expect(await _entry(app, '2026-12-08'), isNull);
    final rows = await tester.runAsync(
      () => app.db.select(app.db.diaryEntries).get(),
    );
    expect(rows!.map((r) => r.body), isNot(contains(_text)));

    await app.write((dao) => dao.saveEntry(day: '2026-12-08', mood: 2));
    expect((await _entry(app, '2026-12-08'))?.mood, 2);
  });

  // DN-028
  testWidgets('Cancel, tapping outside and going back keep the entry', (
    tester,
  ) async {
    final app = await _open(tester);
    await tester.tap(app.cell(8));
    await app.settle();

    for (final dismiss in <Future<void> Function()>[
      () => tester.tap(find.text('Cancel')),
      () => tester.tapAt(const Offset(5, 5)),
      () => tester.binding.handlePopRoute(),
    ]) {
      await tester.tap(find.byTooltip('Delete entry'));
      await app.settle();
      await dismiss();
      await app.settle();

      expect(find.text('Delete this entry?'), findsNothing);
      expect(_inPanel(find.text(_text)), findsOneWidget);
      expect(await _entry(app, '2026-12-08'), isNotNull);
    }
  });
}
