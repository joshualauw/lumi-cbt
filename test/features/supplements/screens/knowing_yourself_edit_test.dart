import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/supplements/screens/knowing_yourself_edit_screen.dart';
import 'package:lumi_cbt/features/supplements/screens/knowing_yourself_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/thoughts_test_app.dart';

Finder _field(String label) => find.widgetWithText(TextField, label);

void main() {
  Future<ThoughtsTestApp> openView(
    WidgetTester tester, {
    List<({String title, String details})> entries = const [],
  }) async {
    tester.view.physicalSize = const Size(800, 3200);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final app = await ThoughtsTestApp.pump(tester);
    if (entries.isNotEmpty) {
      await tester.runAsync(
        () => app.db.supplementItemsDao.replaceEntries(
          'things_i_like',
          entries,
          now: 1000,
        ),
      );
    }
    app.router.push('/supplements/knowing-yourself/open');
    await app.settle();
    return app;
  }

  Future<ThoughtsTestApp> openEdit(
    WidgetTester tester, {
    List<({String title, String details})> entries = const [],
  }) async {
    final app = await openView(tester, entries: entries);
    await tester.tap(find.byTooltip('Edit knowing yourself'));
    await app.settle();
    expect(find.byType(KnowingYourselfEditScreen), findsOneWidget);
    return app;
  }

  Future<List<({String title, String details})>> stored(
    ThoughtsTestApp app,
  ) async {
    final items = await app.tester.runAsync(
      () => app.db.supplementItemsDao
          .watchItems('things_i_like', newestFirst: false)
          .first,
    );
    return [for (final i in items!) (title: i.title, details: i.details)];
  }

  Future<void> save(ThoughtsTestApp app) async {
    await app.tester.ensureVisible(find.text('Save'));
    await app.tester.tap(find.text('Save'));
    await app.settle();
  }

  // KY-016, KY-017
  testWidgets('pencil opens Edit knowing yourself with accessible labels', (
    tester,
  ) async {
    await openEdit(
      tester,
      entries: [
        (title: 'Kind', details: 'good'),
        (title: 'Quiet', details: 'neutral'),
        (title: 'Overthinks', details: 'bad'),
      ],
    );

    expect(find.text('Edit knowing yourself'), findsOneWidget);
    expect(_field('Good 1'), findsOneWidget);
    expect(_field('Neutral 1'), findsOneWidget);
    expect(_field('Bad 1'), findsOneWidget);
    expect(find.byTooltip('Remove good 1'), findsOneWidget);
    expect(find.byTooltip('Remove neutral 1'), findsOneWidget);
    expect(find.byTooltip('Remove bad 1'), findsOneWidget);

    expect(
      tester.getSize(
        find.ancestor(
          of: find.byTooltip('Remove good 1'),
          matching: find.byType(IconButton),
        ),
      ).height,
      greaterThanOrEqualTo(48),
    );
    expect(
      tester.getSize(find.widgetWithText(FilledButton, 'Save')).height,
      greaterThanOrEqualTo(48),
    );
    for (final add in tester.widgetList<TextButton>(
      find.widgetWithText(TextButton, 'Add a line'),
    )) {
      expect(add.onPressed, isNotNull);
    }
  });

  // KY-009, KY-010
  testWidgets('opens prefilled with one blank for empty section and no cap past ten', (
    tester,
  ) async {
    await openEdit(
      tester,
      entries: [
        (title: 'Kind', details: 'good'),
        (title: 'Overthinks', details: 'bad'),
      ],
    );

    expect(_field('Good 1'), findsOneWidget);
    expect(_field('Neutral 1'), findsOneWidget);
    expect(_field('Bad 1'), findsOneWidget);

    final goodAdd = find.widgetWithText(TextButton, 'Add a line').first;
    for (var i = 2; i <= 12; i++) {
      await tester.ensureVisible(goodAdd);
      await tester.tap(goodAdd);
      await tester.pump();
    }
    expect(_field('Good 12'), findsOneWidget);
  });

  // KY-011, KY-012, KY-013
  testWidgets('adds, removes, trims, drops blanks, and saves all three sections', (
    tester,
  ) async {
    final app = await openEdit(
      tester,
      entries: [
        (title: 'Kind', details: 'good'),
        (title: 'Patient', details: 'good'),
      ],
    );

    await tester.tap(find.byTooltip('Remove good 1'));
    await tester.pump();
    await tester.enterText(_field('Neutral 1'), '  Quiet  ');
    await tester.enterText(_field('Bad 1'), '   ');
    await tester.tap(find.widgetWithText(TextButton, 'Add a line').last);
    await tester.pump();
    await tester.enterText(_field('Bad 2'), 'Overthinks');

    await save(app);

    expect(find.byType(KnowingYourselfScreen), findsOneWidget);
    expect(await stored(app), [
      (title: 'Patient', details: 'good'),
      (title: 'Quiet', details: 'neutral'),
      (title: 'Overthinks', details: 'bad'),
    ]);
  });

  // KY-014
  testWidgets('saving all empty shows empty state', (tester) async {
    final app = await openEdit(
      tester,
      entries: [(title: 'Kind', details: 'good')],
    );

    await tester.enterText(_field('Good 1'), '');
    await save(app);

    expect(find.byType(KnowingYourselfScreen), findsOneWidget);
    expect(find.text('Start writing'), findsOneWidget);
    expect(await stored(app), isEmpty);
  });

  // KY-015
  testWidgets('leaving without Save keeps saved entries unchanged', (
    tester,
  ) async {
    final app = await openEdit(
      tester,
      entries: [(title: 'Kind', details: 'good')],
    );

    await tester.enterText(_field('Good 1'), 'Changed');
    await tester.binding.handlePopRoute();
    await app.settle();

    expect(find.byType(KnowingYourselfScreen), findsOneWidget);
    expect(find.text('Kind'), findsOneWidget);
    expect(find.text('Changed'), findsNothing);
    expect(await stored(app), [(title: 'Kind', details: 'good')]);
  });
}
