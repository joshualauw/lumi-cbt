import 'dart:ui' show Tristate;

import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/diary/logic/mood.dart';
import 'package:lumi_cbt/features/diary/widgets/day_cell.dart';
import 'package:lumi_cbt/features/diary/widgets/month_calendar.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/diary_test_app.dart';

Future<DiaryTestApp> _open(WidgetTester tester) {
  return DiaryTestApp.pump(
    tester,
    seed: (dao) async {
      await dao.saveEntry(day: '2026-12-05', mood: Mood.bad.value);
      await dao.saveEntry(day: '2026-12-07', mood: Mood.great.value);
      await dao.saveEntry(day: '2026-12-08', mood: Mood.good.value, text: 'x');
      await dao.saveEntry(day: '2026-11-30', mood: Mood.okay.value);
    },
  );
}

DayCell _widget(WidgetTester tester, Finder cell) =>
    tester.widget<DayCell>(cell);

Finder _in(Finder cell, Finder matching) =>
    find.descendant(of: cell, matching: matching);

void main() {
  // DC-001
  testWidgets('the screen is titled Diary', (tester) async {
    await _open(tester);

    expect(
      find.descendant(of: find.byType(AppBar), matching: find.text('Diary')),
      findsOneWidget,
    );
  });

  // DC-002, DC-003
  testWidgets('opens on the current month with today selected', (tester) async {
    final app = await _open(tester);

    expect(find.text('December 2026'), findsOneWidget);
    expect(find.byType(DayCell), findsNWidgets(31));
    expect(_widget(tester, app.cell(9)).isSelected, isTrue);
    expect(_widget(tester, app.cell(9)).isToday, isTrue);
    expect(find.text('Wednesday 9 December 2026'), findsOneWidget);
  });

  // DC-004, DC-005
  testWidgets('weeks start on Monday and the days before the 1st are blank', (
    tester,
  ) async {
    final app = await _open(tester);

    final firstTuesday = find.text('T').first;
    expect(
      tester.getCenter(app.cell(1)).dx,
      closeTo(tester.getCenter(firstTuesday).dx, 1),
    );
    expect(
      tester.getCenter(find.text('M')).dx,
      lessThan(tester.getCenter(find.text('W')).dx),
    );
    expect(
      tester.getCenter(find.text('W')).dx,
      lessThan(tester.getCenter(find.text('F')).dx),
    );
    // 7 December is a Monday, in the column left of the 1st, one row down.
    expect(
      tester.getCenter(app.cell(7)).dx,
      lessThan(tester.getCenter(app.cell(1)).dx),
    );
    expect(
      tester.getCenter(app.cell(7)).dy,
      greaterThan(tester.getCenter(app.cell(1)).dy),
    );
    expect(tester.getCenter(app.cell(8)).dx, tester.getCenter(app.cell(1)).dx);
  });

  // DC-007, DC-008, DC-012
  testWidgets('a day with an entry shows its mood, one without a placeholder', (
    tester,
  ) async {
    final app = await _open(tester);

    expect(_in(app.cell(8), find.text('😊')), findsOneWidget);
    expect(_in(app.cell(8), find.byType(MoodPlaceholder)), findsNothing);
    final texts = tester
        .widgetList<Text>(_in(app.cell(8), find.byType(Text)))
        .map((t) => t.data);
    expect(texts, ['8', '😊']);

    expect(_in(app.cell(6), find.text('6')), findsOneWidget);
    expect(_in(app.cell(6), find.byType(MoodPlaceholder)), findsOneWidget);
    for (final mood in Mood.values) {
      expect(_in(app.cell(6), find.text(mood.emoji)), findsNothing);
    }
  });

  // DC-009, DC-010, DC-011
  testWidgets('today is outlined, the selected day filled, both can apply', (
    tester,
  ) async {
    final app = await _open(tester);
    final colors = Theme.of(tester.element(find.byType(MonthCalendar)))
        .colorScheme;
    Material material(int day) => tester.widget<Material>(
      _in(app.cell(day), find.byType(Material)).first,
    );
    BorderSide side(Material m) => (m.shape! as RoundedRectangleBorder).side;

    // Today selected: outlined and filled.
    expect(material(9).color, colors.secondaryContainer);
    expect(side(material(9)).width, 1.5);

    await tester.tap(app.cell(5));
    await app.settle();

    // Today no longer filled, but still outlined; 5 filled and not outlined.
    expect(material(9).color, Colors.transparent);
    expect(side(material(9)).width, 1.5);
    expect(material(5).color, colors.secondaryContainer);
    expect(side(material(5)).width, 0);
    expect(_widget(tester, app.cell(9)).isSelected, isFalse);
  });

  // DC-013, DC-016
  testWidgets('tapping a day selects it and shows it in the panel', (
    tester,
  ) async {
    final app = await _open(tester);

    await tester.tap(app.cell(5));
    await app.settle();

    expect(_widget(tester, app.cell(5)).isSelected, isTrue);
    expect(find.text('Saturday 5 December 2026'), findsOneWidget);

    await tester.tap(app.cell(9));
    await app.settle();

    expect(_widget(tester, app.cell(9)).isSelected, isTrue);
    expect(find.text('Wednesday 9 December 2026'), findsOneWidget);
  });

  // DC-014, DC-015, DC-034
  testWidgets('days after today are muted, bare and cannot be selected', (
    tester,
  ) async {
    final app = await _open(tester);
    final muted = Theme.of(tester.element(find.byType(MonthCalendar)))
        .colorScheme
        .onSurface
        .withValues(alpha: 0.38);

    for (var d = 10; d <= 31; d++) {
      expect(_widget(tester, app.cell(d)).isFuture, isTrue);
      expect(_in(app.cell(d), find.byType(MoodPlaceholder)), findsNothing);
      expect(
        tester.widget<Text>(_in(app.cell(d), find.text('$d'))).style?.color,
        muted,
      );
    }
    expect(_widget(tester, app.cell(9)).isFuture, isFalse);

    await tester.tap(app.cell(10), warnIfMissed: false);
    await app.settle();

    expect(_widget(tester, app.cell(9)).isSelected, isTrue);
    expect(_widget(tester, app.cell(10)).isSelected, isFalse);
    expect(find.text('Wednesday 9 December 2026'), findsOneWidget);
  });

  // DC-006 (the grid of another month), DC-017, DC-018, DC-019
  testWidgets('Previous and Next month move the grid, Next stops at now', (
    tester,
  ) async {
    final app = await _open(tester);
    IconButton next() => tester.widget<IconButton>(
      find.widgetWithIcon(IconButton, Icons.chevron_right),
    );
    expect(next().onPressed, isNull);

    await tester.tap(find.byTooltip('Previous month'));
    await app.settle();

    expect(find.text('November 2026'), findsOneWidget);
    expect(find.byType(DayCell), findsNWidgets(30));
    expect(_in(app.cell(30, month: 11), find.text('🙂')), findsOneWidget);
    expect(next().onPressed, isNotNull);

    await tester.tap(find.byTooltip('Next month'));
    await app.settle();

    expect(find.text('December 2026'), findsOneWidget);
    expect(next().onPressed, isNull);
  });

  // DC-020
  testWidgets('stepping a month keeps the selected day and fills no cell', (
    tester,
  ) async {
    final app = await _open(tester);

    await tester.tap(find.byTooltip('Previous month'));
    await app.settle();

    expect(find.text('Wednesday 9 December 2026'), findsOneWidget);
    for (final cell in tester.widgetList<DayCell>(find.byType(DayCell))) {
      expect(cell.isSelected, isFalse);
    }
  });

  // DC-021, DC-022, DC-023
  testWidgets('Today shows when away and brings the view back', (tester) async {
    final app = await _open(tester);
    expect(find.text('Today'), findsNothing);

    await tester.tap(app.cell(5));
    await app.settle();
    expect(find.text('Today'), findsOneWidget);

    await tester.tap(find.byTooltip('Previous month'));
    await app.settle();
    expect(find.text('Today'), findsOneWidget);

    await tester.tap(find.text('Today'));
    await app.settle();

    expect(find.text('December 2026'), findsOneWidget);
    expect(_widget(tester, app.cell(9)).isSelected, isTrue);
    expect(find.text('Wednesday 9 December 2026'), findsOneWidget);
    expect(find.text('Today'), findsNothing);

    // Another month with today still selected also shows Today.
    await tester.tap(find.byTooltip('Previous month'));
    await app.settle();
    expect(find.text('Today'), findsOneWidget);
  });

  // DC-024
  testWidgets('there is no earliest month', (tester) async {
    final app = await _open(tester);

    for (var i = 0; i < 24; i++) {
      await tester.tap(find.byTooltip('Previous month'));
      await tester.pump();
    }
    await app.settle();

    expect(find.text('December 2024'), findsOneWidget);
  });

  // DC-025, DC-026, DC-027
  testWidgets('saved, changed and deleted entries reach the grid at once', (
    tester,
  ) async {
    final app = await _open(tester);
    expect(_in(app.cell(6), find.text('😄')), findsNothing);

    await app.write((dao) => dao.saveEntry(day: '2026-12-06', mood: 5));
    expect(_in(app.cell(6), find.text('😄')), findsOneWidget);
    expect(_in(app.cell(6), find.byType(MoodPlaceholder)), findsNothing);

    await app.write((dao) => dao.saveEntry(day: '2026-12-06', mood: 1));
    expect(_in(app.cell(6), find.text('🙁')), findsOneWidget);
    expect(_in(app.cell(6), find.text('😄')), findsNothing);

    await app.write((dao) => dao.deleteEntry('2026-12-06'));
    expect(_in(app.cell(6), find.text('🙁')), findsNothing);
    expect(_in(app.cell(6), find.byType(MoodPlaceholder)), findsOneWidget);
  });

  // DC-028
  testWidgets('every selectable cell is at least 48 by 48', (tester) async {
    final app = await _open(tester);

    for (var d = 1; d <= 9; d++) {
      final size = tester.getSize(app.cell(d));
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));
    }
  });

  // DC-029, DC-030, DC-031, DC-032, DC-035
  testWidgets('cells are read as their date, mood and state', (tester) async {
    final handle = tester.ensureSemantics();
    final app = await _open(tester);

    final withEntry = find.bySemanticsLabel('8 December 2026, Good');
    expect(withEntry, findsOneWidget);
    expect(tester.getSemantics(withEntry).flagsCollection.isButton, isTrue);
    expect(find.bySemanticsLabel('6 December 2026, no entry'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('placeholder|😶')), findsNothing);

    final selected = find.bySemanticsLabel('9 December 2026, no entry');
    expect(
      tester.getSemantics(selected).flagsCollection.isSelected,
      Tristate.isTrue,
    );
    expect(
      tester.getSemantics(withEntry).flagsCollection.isSelected,
      isNot(Tristate.isTrue),
    );

    final future = find.bySemanticsLabel('10 December 2026, no entry');
    expect(
      tester.getSemantics(future).flagsCollection.isEnabled,
      Tristate.isFalse,
    );
    expect(
      tester.getSemantics(withEntry).flagsCollection.isEnabled,
      Tristate.isTrue,
    );
    expect(app.cell(10), findsOneWidget);
    handle.dispose();
  });

  // DC-033
  testWidgets('the month buttons are labelled and at least 48 by 48', (
    tester,
  ) async {
    await _open(tester);

    for (final tooltip in ['Previous month', 'Next month']) {
      final size = tester.getSize(find.byTooltip(tooltip));
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));
    }
  });
}
