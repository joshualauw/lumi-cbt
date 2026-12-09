import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/shared/line_list_field.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  Future<List<List<String>>> pump(
    WidgetTester tester, {
    List<String> initial = const [],
    int? maxItems,
  }) async {
    final reports = <List<String>>[];
    await tester.pumpWidget(
      MaterialApp(
        home: Scaffold(
          body: SingleChildScrollView(
            child: LineListField(
              title: 'Things',
              initial: initial,
              maxItems: maxItems,
              onChanged: reports.add,
              itemLabel: (n) => 'Thing $n',
              removeTooltip: (n) => 'Remove thing $n',
              addLabel: 'Add a line',
            ),
          ),
        ),
      ),
    );
    await tester.pump();
    return reports;
  }

  Finder field(String label) => find.widgetWithText(TextField, label);

  TextButton addButton(WidgetTester tester) =>
      tester.widget<TextButton>(find.widgetWithText(TextButton, 'Add a line'));

  testWidgets('starts with one empty field', (tester) async {
    final reports = await pump(tester);

    expect(field('Thing 1'), findsOneWidget);
    expect(field('Thing 2'), findsNothing);
    expect(reports.last, ['']);
  });

  testWidgets('starts with the initial lines filled in', (tester) async {
    final reports = await pump(tester, initial: ['Kind', 'Funny']);

    expect(find.text('Kind'), findsOneWidget);
    expect(find.text('Funny'), findsOneWidget);
    expect(field('Thing 2'), findsOneWidget);
    expect(reports.last, ['Kind', 'Funny']);
  });

  // TI-010
  testWidgets('Add adds an empty field at the end', (tester) async {
    final reports = await pump(tester, initial: ['Kind']);

    await tester.tap(find.text('Add a line'));
    await tester.pump();

    expect(field('Thing 2'), findsOneWidget);
    expect(reports.last, ['Kind', '']);
  });

  // TI-011
  testWidgets('the X removes a field and the others keep their order', (
    tester,
  ) async {
    final reports = await pump(tester, initial: ['A', 'B', 'C']);

    await tester.tap(find.byTooltip('Remove thing 2'));
    await tester.pump();

    expect(find.text('B'), findsNothing);
    expect(reports.last, ['A', 'C']);
  });

  testWidgets('typing is reported', (tester) async {
    final reports = await pump(tester);

    await tester.enterText(field('Thing 1'), 'Brave');

    expect(reports.last, ['Brave']);
  });

  // TI-018, TI-019, TI-020
  testWidgets('with a maximum, Add is disabled at it and enabled after a '
      'removal', (tester) async {
    await pump(tester, initial: ['1', '2', '3'], maxItems: 3);

    expect(addButton(tester).onPressed, isNull);
    expect(find.text('3 of 3'), findsOneWidget);

    await tester.tap(find.byTooltip('Remove thing 3'));
    await tester.pump();
    expect(addButton(tester).onPressed, isNotNull);
    expect(find.text('2 of 3'), findsOneWidget);
  });

  testWidgets('below the maximum Add adds, and never past it', (tester) async {
    await pump(tester, initial: ['1', '2'], maxItems: 3);

    await tester.tap(find.text('Add a line'));
    await tester.pump();

    expect(field('Thing 3'), findsOneWidget);
    expect(addButton(tester).onPressed, isNull);
    await tester.tap(find.text('Add a line'), warnIfMissed: false);
    await tester.pump();
    expect(field('Thing 4'), findsNothing);
  });

  testWidgets('without a maximum there is no caption and Add stays on', (
    tester,
  ) async {
    await pump(tester, initial: List.generate(12, (i) => 'Line $i'));

    expect(find.textContaining(' of '), findsNothing);
    expect(addButton(tester).onPressed, isNotNull);
  });

  // TI-023, TI-024
  testWidgets('labels and tooltips come from the parameters', (tester) async {
    await pump(tester, initial: ['A', 'B']);

    expect(field('Thing 1'), findsOneWidget);
    expect(field('Thing 2'), findsOneWidget);
    expect(find.byTooltip('Remove thing 1'), findsOneWidget);
    expect(find.byTooltip('Remove thing 2'), findsOneWidget);
  });
}
