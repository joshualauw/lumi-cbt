import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/supplements/logic/supplement_keys.dart';
import 'package:lumi_cbt/features/supplements/screens/assertiveness_regulator_edit_screen.dart';
import 'package:lumi_cbt/features/supplements/screens/assertiveness_regulator_screen.dart';
import 'package:lumi_cbt/features/supplements/widgets/supplement_catalog.dart';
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
          SupplementKeys.assertivenessRegulator,
          entries,
          now: 1000,
        ),
      );
    }
    app.router.push(assertivenessRegulatorSupplement.openRoute);
    await app.settle();
    expect(find.byType(AssertivenessRegulatorScreen), findsOneWidget);
    return app;
  }

  // AR-001, AR-006, AR-007, AR-019, IS-028
  testWidgets('empty state shows app bar actions, message, and Start writing', (
    tester,
  ) async {
    final app = await openScreen(tester);

    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text('Assertiveness regulator'),
      ),
      findsOneWidget,
    );
    expect(find.byType(BackButton), findsOneWidget);

    final info = find.byTooltip('About Assertiveness regulator');
    final pencil = find.byTooltip('Edit assertiveness regulator');
    expect(info, findsOneWidget);
    expect(pencil, findsOneWidget);
    expect(tester.getTopLeft(info).dx, lessThan(tester.getTopLeft(pencil).dx));
    final infoButton = find.ancestor(
      of: info,
      matching: find.byType(IconButton),
    );
    final pencilButton = find.ancestor(
      of: pencil,
      matching: find.byType(IconButton),
    );
    expect(tester.getSize(infoButton).height, greaterThanOrEqualTo(48));
    expect(tester.getSize(pencilButton).height, greaterThanOrEqualTo(48));

    expect(
      find.text(
        'You have not written any yet. Map situations where you tend to be '
        'passive, assertive, or aggressive.',
      ),
      findsOneWidget,
    );
    expect(find.text("I'm more passive in situations where"), findsNothing);
    expect(find.byType(Card), findsNothing);

    final startButton = find.widgetWithText(FilledButton, 'Start writing');
    expect(startButton, findsOneWidget);
    expect(tester.getSize(startButton).height, greaterThanOrEqualTo(48));

    await tester.tap(startButton);
    await app.settle();
    expect(find.byType(AssertivenessRegulatorEditScreen), findsOneWidget);
  });

  // AR-002, AR-003, AR-004, AR-005
  testWidgets(
    'shows three sections in order, full text, muted empty, read-only',
    (tester) async {
      const longSituation =
          'Someone interrupts me while I am explaining a complex technical idea '
          'in a large meeting and I let it drop instead of finishing my point.';
      await openScreen(
        tester,
        entries: const [
          (title: 'Large group meetings', details: 'passive'),
          (title: longSituation, details: 'passive'),
          (title: 'Talking 1-on-1 with a close friend', details: 'assertive'),
        ],
      );

      final passiveTop = tester
          .getTopLeft(find.text("I'm more passive in situations where"))
          .dy;
      final assertiveTop = tester
          .getTopLeft(find.text("I'm more assertive in situations where"))
          .dy;
      final aggressiveTop = tester
          .getTopLeft(find.text("I'm more aggressive in situations where"))
          .dy;
      expect(passiveTop, lessThan(assertiveTop));
      expect(assertiveTop, lessThan(aggressiveTop));

      expect(find.byType(Card), findsNWidgets(3));
      expect(
        tester.getTopLeft(find.text('Large group meetings')).dy,
        lessThan(tester.getTopLeft(find.text(longSituation)).dy),
      );
      expect(find.text(longSituation), findsOneWidget);
      expect(find.text('None written yet'), findsOneWidget);

      await tester.tap(find.text('Large group meetings'));
      await tester.pump();
      expect(find.byType(TextField), findsNothing);
      expect(find.byType(AssertivenessRegulatorScreen), findsOneWidget);
    },
  );

  // IS-028, IS-030
  testWidgets('info icon opens intro sheet with tune icon and three lists', (
    tester,
  ) async {
    final app = await openScreen(tester);

    await tester.tap(find.byTooltip('About Assertiveness regulator'));
    await app.settle();

    expect(find.byIcon(Icons.tune), findsOneWidget);
    expect(find.text('You will keep'), findsOneWidget);
    expect(
      find.text('Situations where you tend to be passive'),
      findsOneWidget,
    );
    expect(
      find.text('Situations where you tend to be assertive'),
      findsOneWidget,
    );
    expect(
      find.text('Situations where you tend to be aggressive'),
      findsOneWidget,
    );
    expect(find.widgetWithText(FilledButton, 'I understand'), findsOneWidget);
  });
}
