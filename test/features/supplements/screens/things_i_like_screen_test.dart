import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/supplements/screens/things_i_like_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/thoughts_test_app.dart';

void main() {
  Future<ThoughtsTestApp> openScreen(
    WidgetTester tester, {
    List<String> lines = const [],
  }) async {
    tester.view.physicalSize = const Size(800, 2400);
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
    expect(find.byType(ThingsILikeScreen), findsOneWidget);
    return app;
  }

  double top(WidgetTester tester, String text) =>
      tester.getTopLeft(find.text(text)).dy;

  // TI-001
  testWidgets('the title and a back arrow are shown', (tester) async {
    await openScreen(tester, lines: ['Kind']);

    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text('Things I like'),
      ),
      findsOneWidget,
    );
    expect(find.byType(BackButton), findsOneWidget);
  });

  // TI-002, TI-004
  testWidgets('ten numbered rows: written ones filled, the rest only their '
      'numbers, with the counter', (tester) async {
    await openScreen(tester, lines: ['Kind', 'Funny', 'Patient']);

    expect(find.text('3 of 10'), findsOneWidget);
    for (var n = 1; n <= 10; n++) {
      expect(find.text('$n'), findsOneWidget, reason: 'row $n');
    }
    expect(find.text('Kind'), findsOneWidget);
    expect(find.text('Patient'), findsOneWidget);
    // Unwritten rows show an empty text next to their number.
    final empty = find.byWidgetPredicate(
      (w) => w is Text && w.data == '' && w.style?.fontSize != null,
    );
    expect(empty, findsNWidgets(7));
  });

  // TI-003
  testWidgets('the lines are in the order they were written', (tester) async {
    await openScreen(tester, lines: ['Kind', 'Funny', 'Patient']);

    expect(top(tester, 'Kind'), lessThan(top(tester, 'Funny')));
    expect(top(tester, 'Funny'), lessThan(top(tester, 'Patient')));
    expect(top(tester, '1'), lessThan(top(tester, '2')));
  });

  // TI-005
  testWidgets('a long line is shown in full, with no ellipsis', (tester) async {
    final long = List.filled(30, 'generous').join(' ');
    await openScreen(tester, lines: [long]);

    final text = tester.widget<Text>(find.text(long));
    expect(text.maxLines, isNull);
    expect(text.overflow, isNull);
    expect(tester.getSize(find.text(long)).height, greaterThan(24 * 3));
  });

  // TI-006
  testWidgets('a row is read only: tapping it changes nothing and shows no '
      'field', (tester) async {
    await openScreen(tester, lines: ['Kind']);

    await tester.tap(find.text('Kind'));
    await tester.pump();

    expect(find.byType(TextField), findsNothing);
    expect(find.text('Kind'), findsOneWidget);
    expect(find.byType(ThingsILikeScreen), findsOneWidget);
  });

  // TI-007
  testWidgets('with nothing written it invites a first line and shows no '
      'numbers', (tester) async {
    await openScreen(tester);

    expect(
      find.text(
        'You have not written any yet. Write the first thing you like about '
        'yourself.',
      ),
      findsOneWidget,
    );
    expect(find.text('1'), findsNothing);
    expect(find.textContaining(' of 10'), findsNothing);
  });

  // TI-022
  testWidgets('twelve stored lines are all shown', (tester) async {
    await openScreen(tester, lines: [for (var i = 1; i <= 12; i++) 'Line $i']);

    expect(find.text('12 of 10'), findsOneWidget);
    expect(find.text('Line 12'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
  });

  testWidgets('each row is read as its number and text', (tester) async {
    final handle = tester.ensureSemantics();
    await openScreen(tester, lines: ['Kind']);

    expect(find.bySemanticsLabel('1, Kind'), findsOneWidget);
    expect(find.bySemanticsLabel('2, not written'), findsOneWidget);
    handle.dispose();
  });
}
