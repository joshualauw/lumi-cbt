import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/supplements/screens/assertiveness_regulator_screen.dart';
import 'package:lumi_cbt/features/supplements/screens/coping_kit_screen.dart';
import 'package:lumi_cbt/features/supplements/screens/people_around_me_screen.dart';
import 'package:lumi_cbt/features/supplements/screens/positive_goals_screen.dart';
import 'package:lumi_cbt/features/supplements/screens/supplements_screen.dart';
import 'package:lumi_cbt/features/supplements/screens/knowing_yourself_screen.dart';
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
    expect(find.byIcon(Icons.chevron_right), findsNWidgets(5));
  });

  // SL-013, SL-014
  testWidgets('Knowing yourself is the second card, after the Coping kit', (
    tester,
  ) async {
    await openSupplements(tester);

    expect(find.byIcon(Icons.person_outline), findsOneWidget);
    expect(find.text('Knowing yourself'), findsOneWidget);
    expect(
      find.text('Things you know about yourself: good, neutral, and bad'),
      findsOneWidget,
    );
    expect(
      tester.getTopLeft(find.text('Coping kit')).dy,
      lessThan(tester.getTopLeft(find.text('Knowing yourself')).dy),
    );
  });

  // SL-016, SL-017, SL-018
  testWidgets('People around me is the third card and opens directly', (
    tester,
  ) async {
    final app = await openSupplements(tester);

    expect(find.byIcon(Icons.groups_outlined), findsOneWidget);
    expect(find.text('People around me'), findsOneWidget);
    expect(
      find.text('People in your life and how easy it feels to talk with them'),
      findsOneWidget,
    );
    expect(
      tester.getTopLeft(find.text('Knowing yourself')).dy,
      lessThan(tester.getTopLeft(find.text('People around me')).dy),
    );

    await tester.tap(find.text('People around me'));
    await app.settle();
    expect(find.byType(PeopleAroundMeScreen), findsOneWidget);
  });

  // SL-019, SL-020, SL-021
  testWidgets('Assertiveness regulator is the fourth card and opens directly', (
    tester,
  ) async {
    final app = await openSupplements(tester);

    expect(find.byIcon(Icons.tune), findsOneWidget);
    expect(find.text('Assertiveness regulator'), findsOneWidget);
    expect(
      find.text(
        'Situations where you tend to be passive, assertive, or aggressive',
      ),
      findsOneWidget,
    );
    expect(
      tester.getTopLeft(find.text('People around me')).dy,
      lessThan(tester.getTopLeft(find.text('Assertiveness regulator')).dy),
    );

    await tester.tap(find.text('Assertiveness regulator'));
    await app.settle();
    expect(find.byType(AssertivenessRegulatorScreen), findsOneWidget);
  });

  // SL-022, SL-023, SL-024
  testWidgets('Positive goals is the fifth card and opens directly', (
    tester,
  ) async {
    final app = await openSupplements(tester);

    expect(find.byIcon(Icons.flag_outlined), findsOneWidget);
    expect(find.text('Positive goals'), findsOneWidget);
    expect(
      find.text('Monthly and yearly goals you can check off'),
      findsOneWidget,
    );
    expect(
      tester.getTopLeft(find.text('Assertiveness regulator')).dy,
      lessThan(tester.getTopLeft(find.text('Positive goals')).dy),
    );

    await tester.drag(find.byType(ListView), const Offset(0, -200));
    await tester.pump();
    await tester.tap(find.text('Positive goals'));
    await app.settle();
    expect(find.byType(PositiveGoalsScreen), findsOneWidget);
  });

  // SL-005
  testWidgets('the Coping kit card opens the kit directly', (tester) async {
    final app = await openSupplements(tester);

    await tester.tap(find.text('Coping kit'));
    await app.settle();

    expect(find.byType(CopingKitScreen), findsOneWidget);
    expect(find.text('Open'), findsNothing);
    expect(find.text('You will keep'), findsNothing);
  });

  // SL-015
  testWidgets('the Knowing yourself card opens its screen directly', (
    tester,
  ) async {
    final app = await openSupplements(tester);

    await tester.tap(find.text('Knowing yourself'));
    await app.settle();

    expect(find.byType(KnowingYourselfScreen), findsOneWidget);
    expect(find.text('Open'), findsNothing);
    expect(find.text('You will keep'), findsNothing);
  });

  // SL-005, SL-015
  testWidgets('a card opens the screen even when it already has content', (
    tester,
  ) async {
    final app = await openSupplements(tester);
    await tester.runAsync(() async {
      await app.db.supplementItemsDao.addItem(
        supplement: 'things_i_like',
        title: 'Kind',
      );
      await app.db.supplementItemsDao.addItem(
        supplement: 'coping_kit',
        title: 'Box breathing',
      );
    });

    await tester.tap(find.text('Knowing yourself'));
    await app.settle();
    expect(find.byType(KnowingYourselfScreen), findsOneWidget);
    expect(find.text('Kind'), findsOneWidget);

    await tester.binding.handlePopRoute();
    await app.settle();
    await tester.tap(find.text('Coping kit'));
    await app.settle();
    expect(find.byType(CopingKitScreen), findsOneWidget);
    expect(find.text('Box breathing'), findsOneWidget);
  });

  testWidgets('back from a supplement returns to the cards', (tester) async {
    final app = await openSupplements(tester);
    await tester.tap(find.text('Coping kit'));
    await app.settle();

    await tester.binding.handlePopRoute();
    await app.settle();

    expect(find.byType(SupplementsScreen), findsOneWidget);
    expect(find.text('Coping kit'), findsOneWidget);
  });
}
