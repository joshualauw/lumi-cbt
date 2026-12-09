import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/supplements/screens/coping_kit_screen.dart';
import 'package:lumi_cbt/features/supplements/screens/supplement_intro_screen.dart';
import 'package:lumi_cbt/features/supplements/screens/supplements_screen.dart';
import 'package:lumi_cbt/features/supplements/screens/things_i_like_screen.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/thoughts_test_app.dart';

void main() {
  Future<ThoughtsTestApp> openSupplements(WidgetTester tester) async {
    final app = await ThoughtsTestApp.pump(tester);
    app.router.go('/supplements');
    await app.settle();
    expect(find.byType(SupplementsScreen), findsOneWidget);
    return app;
  }

  Future<void> openIntro(ThoughtsTestApp app) async {
    await app.tester.tap(find.text('Coping kit'));
    await app.settle();
  }

  // SL-001
  testWidgets('the title bar reads Supplements', (tester) async {
    await openSupplements(tester);

    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text('Supplements'),
      ),
      findsOneWidget,
    );
  });

  // SL-002, SL-003
  testWidgets('the Coping kit card has its icon, name, hint and chevron', (
    tester,
  ) async {
    await openSupplements(tester);

    expect(find.byIcon(Icons.volunteer_activism_outlined), findsOneWidget);
    expect(find.text('Coping kit'), findsOneWidget);
    expect(find.text('Things that help when you feel anxious'), findsOneWidget);
    expect(find.byIcon(Icons.chevron_right), findsNWidgets(2));
  });

  // SL-013, SL-014
  testWidgets('Things I like about myself is the second card, after the '
      'Coping kit', (tester) async {
    await openSupplements(tester);

    expect(find.byIcon(Icons.favorite_border), findsOneWidget);
    expect(find.text('Things I like about myself'), findsOneWidget);
    expect(
      find.text('Up to 10 things you like about yourself'),
      findsOneWidget,
    );
    expect(
      tester.getTopLeft(find.text('Coping kit')).dy,
      lessThan(tester.getTopLeft(find.text('Things I like about myself')).dy),
    );
  });

  // SL-015, SL-016
  testWidgets('its intro says what it is, and Open shows the lines', (
    tester,
  ) async {
    final app = await openSupplements(tester);

    await tester.tap(find.text('Things I like about myself'));
    await app.settle();

    expect(find.byType(SupplementIntroScreen), findsOneWidget);
    expect(find.textContaining('up to ten things you like'), findsOneWidget);
    expect(
      find.text('Up to 10 lines, each one thing you like about yourself'),
      findsOneWidget,
    );

    await tester.tap(find.text('Open'));
    await app.settle();
    expect(find.byType(ThingsILikeScreen), findsOneWidget);
  });

  // SL-017
  testWidgets('its intro is shown again when lines are written', (
    tester,
  ) async {
    final app = await openSupplements(tester);
    await tester.runAsync(
      () => app.db.supplementItemsDao.addItem(
        supplement: 'things_i_like',
        title: 'Kind',
      ),
    );

    await tester.tap(find.text('Things I like about myself'));
    await app.settle();

    expect(find.byType(SupplementIntroScreen), findsOneWidget);
    expect(find.byType(ThingsILikeScreen), findsNothing);
  });

  // SL-005, SL-008
  testWidgets('tapping the card opens the intro with its content', (
    tester,
  ) async {
    final app = await openSupplements(tester);

    await openIntro(app);

    expect(find.byType(SupplementIntroScreen), findsOneWidget);
    expect(
      find.textContaining('personal list of things that help'),
      findsOneWidget,
    );
    expect(find.text('You will keep'), findsOneWidget);
    expect(
      find.text('Coping methods: a short name and what it is'),
      findsOneWidget,
    );
    expect(find.text('Open'), findsOneWidget);
  });

  // SL-009, SL-010
  testWidgets('Open shows the kit, and back returns to the cards', (
    tester,
  ) async {
    final app = await openSupplements(tester);
    await openIntro(app);

    await tester.tap(find.text('Open'));
    await app.settle();
    expect(find.byType(CopingKitScreen), findsOneWidget);

    await tester.binding.handlePopRoute();
    await app.settle();
    await tester.binding.handlePopRoute();
    await app.settle();
    expect(find.byType(SupplementsScreen), findsOneWidget);
    expect(find.text('Coping kit'), findsOneWidget);
  });

  // SL-011
  testWidgets('the intro is shown again when the kit already has methods', (
    tester,
  ) async {
    final app = await openSupplements(tester);
    await tester.runAsync(
      () => app.db.supplementItemsDao.addItem(
        supplement: 'coping_kit',
        title: 'Box breathing',
      ),
    );

    await openIntro(app);

    expect(find.byType(SupplementIntroScreen), findsOneWidget);
    expect(find.byType(CopingKitScreen), findsNothing);
  });
}
