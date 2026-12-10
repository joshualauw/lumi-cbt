import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/supplements/screens/things_i_like_edit_screen.dart';
import 'package:lumi_cbt/features/supplements/screens/things_i_like_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/thoughts_test_app.dart';

Finder _field(String label) => find.widgetWithText(TextField, label);

void main() {
  Future<ThoughtsTestApp> openView(
    WidgetTester tester, {
    List<String> lines = const [],
  }) async {
    tester.view.physicalSize = const Size(800, 3200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final app = await ThoughtsTestApp.pump(tester);
    var now = 1000;
    for (final line in lines) {
      await tester.runAsync(
        () => app.db.supplementItemsDao.addItem(
          supplement: 'things_i_like',
          title: line,
          now: now++,
        ),
      );
    }
    app.router.push('/supplements/things-i-like/open');
    await app.settle();
    return app;
  }

  Future<ThoughtsTestApp> openEdit(
    WidgetTester tester, {
    List<String> lines = const [],
  }) async {
    final app = await openView(tester, lines: lines);
    await tester.tap(find.byTooltip('Edit things I like about me'));
    await app.settle();
    expect(find.byType(ThingsILikeEditScreen), findsOneWidget);
    return app;
  }

  Future<List<String>> stored(ThoughtsTestApp app) async {
    final items = await app.tester.runAsync(
      () => app.db.supplementItemsDao
          .watchItems('things_i_like', newestFirst: false)
          .first,
    );
    return [for (final i in items!) i.title];
  }

  Future<void> save(ThoughtsTestApp app) async {
    await app.tester.ensureVisible(find.text('Save'));
    await app.tester.tap(find.text('Save'));
    await app.settle();
  }

  TextButton addButton(WidgetTester tester) =>
      tester.widget<TextButton>(find.widgetWithText(TextButton, 'Add a line'));

  // TI-001, TI-025
  testWidgets(
    'the pencil is named Edit things I like about me and opens the edit '
    'screen',
    (tester) async {
      final app = await openView(tester, lines: ['Kind']);

      expect(find.byTooltip('Edit things I like about me'), findsOneWidget);
      await tester.tap(find.byTooltip('Edit things I like about me'));
      await app.settle();

      expect(find.byType(ThingsILikeEditScreen), findsOneWidget);
      expect(find.text('Edit things I like about me'), findsOneWidget);
      // The form heading carries the same full name.
      expect(find.text('Things I like about me'), findsOneWidget);
    },
  );

  // TI-032
  testWidgets('the edit title wraps to a second line at a large text size', (
    tester,
  ) async {
    final app = await openView(tester, lines: ['Kind']);
    await tester.tap(find.byTooltip('Edit things I like about me'));
    await app.settle();
    final title = find.descendant(
      of: find.byType(AppBar),
      matching: find.text('Edit things I like about me'),
    );

    tester.view.physicalSize = const Size(360, 800);
    tester.platformDispatcher.textScaleFactorTestValue = 1.2;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await tester.pump();

    expect(tester.takeException(), isNull);
    // Two lines of the 22 title text at 1.2 times: 2 x 28 x 1.2.
    expect(tester.getSize(title).height, greaterThan(56));
    final bar = tester.getRect(find.byType(AppBar));
    expect(bar.height, greaterThan(56));
    expect(tester.getRect(title).bottom, lessThanOrEqualTo(bar.bottom));
  });

  // TI-009, TI-023, TI-024
  testWidgets('it opens with the saved lines filled in and numbered', (
    tester,
  ) async {
    await openEdit(tester, lines: ['Kind', 'Funny']);

    expect(
      tester.widget<TextField>(_field('Thing 1')).controller!.text,
      'Kind',
    );
    expect(
      tester.widget<TextField>(_field('Thing 2')).controller!.text,
      'Funny',
    );
    expect(find.byTooltip('Remove thing 1'), findsOneWidget);
    expect(find.byTooltip('Remove thing 2'), findsOneWidget);
  });

  // TI-008
  testWidgets('Start writing opens the edit screen with one empty field', (
    tester,
  ) async {
    final app = await openView(tester);

    await tester.tap(find.text('Start writing'));
    await app.settle();

    expect(find.byType(ThingsILikeEditScreen), findsOneWidget);
    expect(_field('Thing 1'), findsOneWidget);
    expect(_field('Thing 2'), findsNothing);
  });

  testWidgets('Start writing sits on its own line below the message', (
    tester,
  ) async {
    await openView(tester);

    final message = tester.getRect(find.textContaining('You have not written'));
    final button = tester.getRect(find.text('Start writing'));
    expect(button.top, greaterThan(message.bottom));
    expect(button.center.dx, closeTo(message.center.dx, 2));
  });

  // TI-010, TI-011
  testWidgets('Add and the X work', (tester) async {
    final app = await openEdit(tester, lines: ['A', 'B', 'C']);

    await tester.tap(find.text('Add a line'));
    await tester.pump();
    expect(_field('Thing 4'), findsOneWidget);

    await tester.tap(find.byTooltip('Remove thing 2'));
    await tester.pump();
    expect(find.text('B'), findsNothing);
    await save(app);
    expect(await stored(app), ['A', 'C']);
  });

  // TI-012, TI-013, TI-014, TI-017
  testWidgets('Save shows the new lines in order, trimmed, blanks dropped', (
    tester,
  ) async {
    final app = await openEdit(tester, lines: ['Kind']);

    await tester.enterText(_field('Thing 1'), '  Very kind  ');
    await tester.tap(find.text('Add a line'));
    await tester.pump();
    await tester.tap(find.text('Add a line'));
    await tester.pump();
    await tester.enterText(_field('Thing 3'), 'Brave');
    await save(app);

    expect(find.byType(ThingsILikeScreen), findsOneWidget);
    expect(await stored(app), ['Very kind', 'Brave']);
    expect(find.text('Very kind'), findsOneWidget);
    expect(find.text('2 of 10'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('Very kind')).dy,
      lessThan(tester.getTopLeft(find.text('Brave')).dy),
    );
  });

  // TI-015
  testWidgets('an empty list saves and shows the empty message', (
    tester,
  ) async {
    final app = await openEdit(tester, lines: ['Kind']);

    await tester.tap(find.byTooltip('Remove thing 1'));
    await tester.pump();
    await save(app);

    expect(find.byType(ThingsILikeScreen), findsOneWidget);
    expect(find.textContaining('You have not written any yet'), findsOneWidget);
    expect(await stored(app), isEmpty);
  });

  // TI-016
  testWidgets('going back without saving changes nothing', (tester) async {
    final app = await openEdit(tester, lines: ['Kind']);

    await tester.enterText(_field('Thing 1'), 'Changed');
    await tester.binding.handlePopRoute();
    await app.settle();

    expect(find.byType(ThingsILikeScreen), findsOneWidget);
    expect(find.text('Kind'), findsOneWidget);
    expect(await stored(app), ['Kind']);
  });

  // TI-018, TI-019, TI-020
  testWidgets('at ten fields Add is disabled; removing one enables it; at '
      'nine it is enabled', (tester) async {
    await openEdit(tester, lines: [for (var i = 1; i <= 9; i++) 'Line $i']);
    expect(addButton(tester).onPressed, isNotNull);

    await tester.tap(find.text('Add a line'));
    await tester.pump();
    expect(_field('Thing 10'), findsOneWidget);
    expect(addButton(tester).onPressed, isNull);
    expect(find.text('10 of 10'), findsOneWidget);

    await tester.tap(find.byTooltip('Remove thing 10'));
    await tester.pump();
    expect(addButton(tester).onPressed, isNotNull);
  });

  // TI-021
  testWidgets('ten fields save as ten lines and show 10 of 10', (tester) async {
    final lines = [for (var i = 1; i <= 10; i++) 'Line $i'];
    final app = await openEdit(tester, lines: lines);

    await save(app);

    expect(await stored(app), lines);
    expect(find.text('10 of 10'), findsOneWidget);
  });

  // TI-022
  testWidgets('twelve restored lines all show, Add stays disabled and they '
      'are kept on save', (tester) async {
    final lines = [for (var i = 1; i <= 12; i++) 'Line $i'];
    final app = await openEdit(tester, lines: lines);

    expect(_field('Thing 12'), findsOneWidget);
    expect(addButton(tester).onPressed, isNull);

    await save(app);
    expect(await stored(app), lines);
  });

  // TI-026
  testWidgets('Add, Save and the X are at least 48 high', (tester) async {
    await openEdit(tester, lines: ['Kind']);

    final add = tester.getSize(find.widgetWithText(TextButton, 'Add a line'));
    final x = tester.getSize(
      find.ancestor(
        of: find.byIcon(Icons.close),
        matching: find.byType(IconButton),
      ),
    );
    final saveSize = tester.getSize(find.widgetWithText(FilledButton, 'Save'));
    expect(add.height, greaterThanOrEqualTo(48));
    expect(x.height, greaterThanOrEqualTo(48));
    expect(saveSize.height, greaterThanOrEqualTo(48));
  });
}
