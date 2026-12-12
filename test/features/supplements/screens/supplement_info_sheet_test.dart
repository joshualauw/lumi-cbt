import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/supplements/widgets/supplement_catalog.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/thoughts_test_app.dart';

void main() {
  Future<ThoughtsTestApp> open(
    WidgetTester tester,
    String route, {
    List<String> lines = const [],
    Size size = const Size(800, 2400),
  }) async {
    tester.view.physicalSize = size;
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
    app.router.go(route);
    await app.settle();
    return app;
  }

  Finder info(String name) => find.byTooltip('About $name');

  final kitRoute = copingKitSupplement.openRoute;
  final likeRoute = thingsILikeSupplement.openRoute;

  // IS-004
  testWidgets('the Coping kit has the info icon', (tester) async {
    await open(tester, kitRoute);

    expect(info('Coping kit'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.byIcon(Icons.info_outline),
      ),
      findsOneWidget,
    );
    expect(tester.getSize(info('Coping kit')).height, greaterThanOrEqualTo(48));
  });

  // IS-005
  testWidgets('Things I like about me has the icon left of the pencil', (
    tester,
  ) async {
    await open(tester, likeRoute, lines: ['Kind']);

    final pencil = find.byTooltip(thingsILikeEditTitle);
    expect(info('Things I like about me'), findsOneWidget);
    expect(pencil, findsOneWidget);
    expect(
      tester.getCenter(info('Things I like about me')).dx,
      lessThan(tester.getCenter(pencil).dx),
    );
  });

  // IS-005, IS-006
  testWidgets('the icon is still there with nothing written', (tester) async {
    await open(tester, likeRoute);

    expect(find.text('Start writing'), findsOneWidget);
    expect(info('Things I like about me'), findsOneWidget);
  });

  // IS-016
  testWidgets('the Coping kit sheet says what it holds', (tester) async {
    await open(tester, kitRoute);

    await tester.tap(info('Coping kit'));
    await tester.pumpAndSettle();

    expect(find.byType(BottomSheet), findsOneWidget);
    expect(find.text(copingKitSupplement.about), findsOneWidget);
    expect(find.text('You will keep'), findsOneWidget);
    expect(
      find.text('Coping methods: a short name and what it is'),
      findsOneWidget,
    );
    // Plain lines, not numbered.
    expect(find.textContaining('1. '), findsNothing);
    expect(find.text('I understand'), findsOneWidget);
  });

  // IS-017
  testWidgets('the Things I like about me sheet is titled and says what it '
      'holds', (tester) async {
    await open(tester, likeRoute, lines: ['Kind']);

    await tester.tap(info('Things I like about me'));
    await tester.pumpAndSettle();

    final sheetTitle = find.descendant(
      of: find.byType(BottomSheet),
      matching: find.text('Things I like about me'),
    );
    expect(sheetTitle, findsOneWidget);
    expect(find.textContaining('up to ten things you like'), findsOneWidget);
    expect(
      find.text('Up to 10 lines, each one thing you like about yourself'),
      findsOneWidget,
    );
  });

  // IS-018
  testWidgets('both supplement sheets use the same layout and I understand '
      'closes them', (tester) async {
    final app = await open(tester, kitRoute);
    await tester.tap(info('Coping kit'));
    await tester.pumpAndSettle();
    final names = ['Coping kit'];
    final tops = [
      for (final t in [names.first, 'You will keep', 'I understand'])
        tester
            .getTopLeft(
              find.descendant(
                of: find.byType(BottomSheet),
                matching: find.text(t),
              ),
            )
            .dy,
    ];
    expect(tops, orderedEquals([...tops]..sort()));

    await tester.tap(find.text('I understand'));
    await tester.pumpAndSettle();
    expect(find.byType(BottomSheet), findsNothing);
    expect(
      app.router.routerDelegate.currentConfiguration.last.matchedLocation,
      kitRoute,
    );
  });

  // IS-008
  testWidgets('the Things I like about me edit screen has no info icon', (
    tester,
  ) async {
    await open(tester, thingsILikeSupplement.editRoute, lines: ['Kind']);

    expect(find.byIcon(Icons.info_outline), findsNothing);
  });

  // IS-008
  testWidgets('a Coping kit dialog has no info icon', (tester) async {
    final app = await open(tester, kitRoute);

    await tester.tap(find.byType(FloatingActionButton));
    await app.settle();

    expect(
      find.byType(AlertDialog).evaluate().isNotEmpty ||
          find.byType(Dialog).evaluate().isNotEmpty,
      isTrue,
    );
    expect(
      find.descendant(
        of: find.byType(Dialog),
        matching: find.byIcon(Icons.info_outline),
      ),
      findsNothing,
    );
  });

  // IS-005
  testWidgets('the title takes two lines beside the two icons, nothing cut '
      'off', (tester) async {
    await open(tester, likeRoute, lines: ['Kind'], size: const Size(360, 800));

    final title = find.descendant(
      of: find.byType(AppBar),
      matching: find.text('Things I like about me'),
    );
    final bar = tester.getRect(find.byType(AppBar));
    expect(tester.takeException(), isNull);
    expect(bar.height, 56);
    expect(tester.getSize(title).height, greaterThan(40));
    expect(tester.getRect(title).bottom, lessThanOrEqualTo(bar.bottom));
    expect(
      tester.getRect(title).right,
      lessThanOrEqualTo(tester.getRect(info('Things I like about me')).left),
    );
  });

  // IS-034
  testWidgets(
    'Supplements list app bar shows About Supplements with 48dp target',
    (tester) async {
      await open(tester, '/supplements');

      expect(info('Supplements'), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.byIcon(Icons.info_outline),
        ),
        findsOneWidget,
      );
      expect(
        tester.getSize(info('Supplements')).height,
        greaterThanOrEqualTo(48),
      );
    },
  );

  // IS-037
  testWidgets(
    'tapping About Supplements opens the Supplements intro sheet with a '
    'single generic sentence and closes it',
    (tester) async {
      await open(tester, '/supplements');

      await tester.tap(info('Supplements'));
      await tester.pumpAndSettle();

      expect(find.byType(BottomSheet), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.byIcon(Icons.spa_outlined),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.text('Supplements'),
        ),
        findsOneWidget,
      );
      expect(find.text("What's here"), findsOneWidget);
      expect(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.textContaining('Living records of your tools'),
        ),
        findsOneWidget,
      );
      expect(
        find.descendant(
          of: find.byType(BottomSheet),
          matching: find.text('Coping kit'),
        ),
        findsNothing,
      );
      expect(find.text('I understand'), findsOneWidget);

      await tester.tap(find.text('I understand'));
      await tester.pumpAndSettle();

      expect(find.byType(BottomSheet), findsNothing);
    },
  );
}
