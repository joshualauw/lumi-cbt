import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/supplements/screens/knowing_yourself_edit_screen.dart';
import 'package:lumi_cbt/features/supplements/screens/knowing_yourself_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/thoughts_test_app.dart';

void main() {
  Future<ThoughtsTestApp> openScreen(
    WidgetTester tester, {
    List<({String title, String details})> entries = const [],
  }) async {
    tester.view.physicalSize = const Size(800, 2400);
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
    expect(find.byType(KnowingYourselfScreen), findsOneWidget);
    return app;
  }

  double top(WidgetTester tester, String text) =>
      tester.getTopLeft(find.text(text)).dy;

  // KY-001
  testWidgets('the title, back arrow, info icon, and pencil are shown', (
    tester,
  ) async {
    await openScreen(tester, entries: [(title: 'Kind', details: 'good')]);

    final title = find.descendant(
      of: find.byType(AppBar),
      matching: find.text('Knowing yourself'),
    );
    expect(title, findsOneWidget);
    expect(find.byType(BackButton), findsOneWidget);
    expect(find.byTooltip('About Knowing yourself'), findsOneWidget);
    expect(find.byTooltip('Edit knowing yourself'), findsOneWidget);
    expect(tester.getSize(title).height, lessThan(40));
    expect(tester.getSize(find.byType(AppBar)).height, 56);
  });

  // KY-001
  testWidgets('a large text size wraps the title to a second line', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await openScreen(tester, entries: [(title: 'Kind', details: 'good')]);
    tester.view.physicalSize = const Size(360, 800);
    await tester.pump();

    final title = find.descendant(
      of: find.byType(AppBar),
      matching: find.text('Knowing yourself'),
    );
    expect(tester.takeException(), isNull);
    expect(tester.getSize(title).height, greaterThan(40));
    final bar = tester.getRect(find.byType(AppBar));
    expect(tester.getRect(title).bottom, lessThanOrEqualTo(bar.bottom));
  });

  // KY-002, KY-003, KY-004
  testWidgets(
    'sections appear in Good, Neutral, Bad order with plain cards and muted empty sections',
    (tester) async {
      const longLine =
          'Kind to friends even when I am feeling tired and stretched thin '
          'across a long week of work and family commitments';
      await openScreen(
        tester,
        entries: [
          (title: 'Overthinks', details: 'bad'),
          (title: longLine, details: 'good'),
          (title: 'Patient', details: 'good'),
        ],
      );

      expect(find.text('Good'), findsOneWidget);
      expect(find.text('Neutral'), findsOneWidget);
      expect(find.text('Bad'), findsOneWidget);
      expect(find.text('None written yet'), findsOneWidget);
      expect(find.byType(CircleAvatar), findsNothing);
      expect(find.textContaining('of 10'), findsNothing);
      expect(find.byType(Card), findsNWidgets(3));
      expect(find.text(longLine), findsOneWidget);
      expect(tester.takeException(), isNull);

      expect(top(tester, 'Good'), lessThan(top(tester, longLine)));
      expect(top(tester, longLine), lessThan(top(tester, 'Patient')));
      expect(top(tester, 'Patient'), lessThan(top(tester, 'Neutral')));
      expect(
        top(tester, 'Neutral'),
        lessThan(top(tester, 'None written yet')),
      );
      expect(top(tester, 'None written yet'), lessThan(top(tester, 'Bad')));
      expect(top(tester, 'Bad'), lessThan(top(tester, 'Overthinks')));
    },
  );

  // KY-005
  testWidgets('tapping a saved card does nothing', (tester) async {
    await openScreen(tester, entries: [(title: 'Kind', details: 'good')]);

    await tester.tap(find.text('Kind'));
    await tester.pump();

    expect(find.byType(TextField), findsNothing);
    expect(find.byType(KnowingYourselfScreen), findsOneWidget);
  });

  // KY-006
  testWidgets('legacy items without a category appear under Good in order', (
    tester,
  ) async {
    await openScreen(
      tester,
      entries: [
        (title: 'Legacy first', details: ''),
        (title: 'Legacy second', details: ''),
      ],
    );

    expect(top(tester, 'Good'), lessThan(top(tester, 'Legacy first')));
    expect(
      top(tester, 'Legacy first'),
      lessThan(top(tester, 'Legacy second')),
    );
    expect(top(tester, 'Legacy second'), lessThan(top(tester, 'Neutral')));
    expect(find.text('None written yet'), findsNWidgets(2));
  });

  // KY-007, KY-008, KY-017
  testWidgets('empty state invites starting and opens edit screen', (
    tester,
  ) async {
    final app = await openScreen(tester);

    expect(
      find.text(
        'You have not written any yet. Write down what you know about '
        'yourself — good, neutral, and bad.',
      ),
      findsOneWidget,
    );
    expect(find.text('Good'), findsNothing);
    expect(find.text('Neutral'), findsNothing);
    expect(find.text('Bad'), findsNothing);
    final start = find.widgetWithText(FilledButton, 'Start writing');
    expect(start, findsOneWidget);
    expect(tester.getSize(start).height, greaterThanOrEqualTo(48));

    await tester.tap(start);
    await app.settle();
    expect(find.byType(KnowingYourselfEditScreen), findsOneWidget);
  });
}
