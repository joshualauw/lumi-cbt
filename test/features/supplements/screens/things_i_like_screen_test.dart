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
  testWidgets('the full title and a back arrow are shown, on one line', (
    tester,
  ) async {
    await openScreen(tester, lines: ['Kind']);

    final title = find.descendant(
      of: find.byType(AppBar),
      matching: find.text('Things I like about me'),
    );
    expect(title, findsOneWidget);
    expect(find.byType(BackButton), findsOneWidget);
    // One line of the 22 title text is 28 high.
    expect(tester.getSize(title).height, lessThan(40));
    expect(tester.getSize(find.byType(AppBar)).height, 56);
  });

  // TI-030
  testWidgets('a large text size wraps the title to a second line', (
    tester,
  ) async {
    tester.platformDispatcher.textScaleFactorTestValue = 1.5;
    addTearDown(tester.platformDispatcher.clearTextScaleFactorTestValue);
    await openScreen(tester, lines: ['Kind']);
    tester.view.physicalSize = const Size(360, 800);
    await tester.pump();

    final title = find.descendant(
      of: find.byType(AppBar),
      matching: find.text('Things I like about me'),
    );
    expect(tester.takeException(), isNull);
    // Two lines of the 22 title text at 1.5 times: 2 x 28 x 1.5.
    expect(tester.getSize(title).height, greaterThan(70));
    expect(tester.getSize(find.byType(AppBar)).height, greaterThan(56));
    final bar = tester.getRect(find.byType(AppBar));
    expect(tester.getRect(title).bottom, lessThanOrEqualTo(bar.bottom));
  });

  Finder cards() => find.byType(Card);

  // TI-002, TI-004, TI-029
  testWidgets('only the written lines are shown, as cards, with the counter', (
    tester,
  ) async {
    await openScreen(tester, lines: ['Kind', 'Funny', 'Patient']);

    expect(find.text('3 of 10'), findsOneWidget);
    expect(cards(), findsNWidgets(3));
    for (final n in ['1', '2', '3']) {
      expect(find.text(n), findsOneWidget);
    }
    // Nothing is shown for lines 4 to 10: no number, circle or card.
    for (var n = 4; n <= 10; n++) {
      expect(find.text('$n'), findsNothing, reason: 'line $n');
    }
    expect(find.byType(CircleAvatar), findsNWidgets(3));
    expect(find.text('Kind'), findsOneWidget);
    expect(find.text('Patient'), findsOneWidget);
  });

  // TI-027
  testWidgets('a card is outlined, with the number in a tonal circle', (
    tester,
  ) async {
    await openScreen(tester, lines: ['Kind']);
    final colors = Theme.of(tester.element(find.byType(Scaffold))).colorScheme;

    // An outlined card draws its border through its material's shape.
    final material = tester.widget<Material>(
      find.descendant(of: cards(), matching: find.byType(Material)).first,
    );
    final shape = material.shape! as RoundedRectangleBorder;
    expect(shape.side.width, greaterThan(0));
    final circle = tester.widget<CircleAvatar>(find.byType(CircleAvatar));
    expect(circle.radius, 18);
    expect(circle.backgroundColor, colors.primaryContainer);
    expect(circle.foregroundColor, colors.onPrimaryContainer);
    expect(
      find.descendant(of: find.byType(CircleAvatar), matching: find.text('1')),
      findsOneWidget,
    );
    // The text sits to the right of the circle.
    expect(
      tester.getTopLeft(find.text('Kind')).dx,
      greaterThan(tester.getTopRight(find.byType(CircleAvatar)).dx),
    );
  });

  // TI-028
  testWidgets('the circle of line 10 holds 10 on one line', (tester) async {
    await openScreen(tester, lines: [for (var i = 1; i <= 10; i++) 'Line $i']);

    final ten = find.descendant(
      of: find.byType(CircleAvatar),
      matching: find.text('10'),
    );
    expect(ten, findsOneWidget);
    final circle = tester.getRect(
      find.ancestor(of: ten, matching: find.byType(CircleAvatar)),
    );
    expect(tester.getSize(ten).height, lessThan(24));
    expect(tester.getRect(ten).width, lessThan(circle.width));
    expect(tester.getRect(ten).left, greaterThanOrEqualTo(circle.left));
    expect(tester.getRect(ten).right, lessThanOrEqualTo(circle.right));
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
  testWidgets('a card is read only: tapping it changes nothing and shows no '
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
      'card', (tester) async {
    await openScreen(tester);

    expect(
      find.text(
        'You have not written any yet. Write the first thing you like about '
        'yourself.',
      ),
      findsOneWidget,
    );
    expect(find.text('Start writing'), findsOneWidget);
    expect(cards(), findsNothing);
    expect(find.text('1'), findsNothing);
    expect(find.textContaining(' of 10'), findsNothing);
  });

  // TI-022, TI-031
  testWidgets('twelve stored lines are twelve cards and nothing else', (
    tester,
  ) async {
    await openScreen(tester, lines: [for (var i = 1; i <= 12; i++) 'Line $i']);
    // Tall enough that every card is built.
    tester.view.physicalSize = const Size(800, 4000);
    await tester.pump();

    expect(find.text('12 of 10'), findsOneWidget);
    expect(find.text('Line 12'), findsOneWidget);
    expect(find.text('12'), findsOneWidget);
    expect(cards(), findsNWidgets(12));
    expect(find.byType(CircleAvatar), findsNWidgets(12));
  });

  // TI-033
  testWidgets('each card is read as its number and text', (tester) async {
    final handle = tester.ensureSemantics();
    await openScreen(tester, lines: ['Kind', 'Funny']);

    expect(find.bySemanticsLabel('1, Kind'), findsOneWidget);
    expect(find.bySemanticsLabel('2, Funny'), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('not written')), findsNothing);
    handle.dispose();
  });
}
