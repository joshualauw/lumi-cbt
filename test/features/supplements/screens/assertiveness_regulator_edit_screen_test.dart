import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/supplements/logic/supplement_keys.dart';
import 'package:lumi_cbt/features/supplements/screens/assertiveness_regulator_edit_screen.dart';
import 'package:lumi_cbt/features/supplements/screens/assertiveness_regulator_screen.dart';
import 'package:lumi_cbt/features/supplements/widgets/supplement_catalog.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/thoughts_test_app.dart';

void main() {
  Future<ThoughtsTestApp> openEdit(
    WidgetTester tester, {
    List<({String title, String details})> entries = const [],
  }) async {
    tester.view.physicalSize = const Size(800, 2600);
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
    await tester.tap(find.byTooltip('Edit assertiveness regulator'));
    await app.settle();
    expect(find.byType(AssertivenessRegulatorEditScreen), findsOneWidget);
    return app;
  }

  // AR-008, AR-018, AR-019, IS-029
  testWidgets('opens prefilled, has no info icon, exposes labels and targets', (
    tester,
  ) async {
    await openEdit(
      tester,
      entries: const [
        (title: 'Large meetings', details: 'passive'),
        (title: 'Close friends', details: 'assertive'),
      ],
    );

    expect(find.text('Edit assertiveness regulator'), findsOneWidget);
    expect(find.byTooltip('About Assertiveness regulator'), findsNothing);

    expect(find.text('Passive situation 1'), findsOneWidget);
    expect(find.text('Assertive situation 1'), findsOneWidget);
    expect(find.text('Aggressive situation 1'), findsOneWidget);
    expect(find.text('Large meetings'), findsOneWidget);
    expect(find.text('Close friends'), findsOneWidget);

    final removePassive = find.byTooltip('Remove passive situation 1');
    final removeButton = find.ancestor(
      of: removePassive,
      matching: find.byType(IconButton),
    );
    final addButton = find.widgetWithText(TextButton, 'Add a situation').first;
    final saveButton = find.widgetWithText(FilledButton, 'Save');
    expect(removePassive, findsOneWidget);
    expect(tester.getSize(removeButton).height, greaterThanOrEqualTo(48));
    expect(tester.getSize(addButton).height, greaterThanOrEqualTo(48));
    expect(tester.getSize(saveButton).height, greaterThanOrEqualTo(48));
  });

  // AR-009, AR-010, AR-011, AR-012
  testWidgets('supports unlimited adds, remove, trim, drop blanks, and save', (
    tester,
  ) async {
    final app = await openEdit(
      tester,
      entries: const [(title: 'Old passive', details: 'passive')],
    );

    // Add 11 fields to passive (total 12 — no cap at 10).
    final passiveAdd = find.text('Add a situation').first;
    for (var i = 0; i < 11; i++) {
      await tester.tap(passiveAdd);
      await tester.pump();
    }
    expect(find.text('Passive situation 12'), findsOneWidget);

    // Remove the first passive field and enter trimmed + blank text.
    await tester.tap(find.byTooltip('Remove passive situation 1'));
    await tester.pump();
    await tester.enterText(
      find.widgetWithText(TextField, 'Passive situation 1'),
      '  Trimmed passive  ',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Aggressive situation 1'),
      '  Snapping when exhausted  ',
    );

    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await app.settle();

    expect(find.byType(AssertivenessRegulatorScreen), findsOneWidget);
    expect(find.text('Old passive'), findsNothing);
    expect(find.text('Trimmed passive'), findsOneWidget);
    expect(find.text('Snapping when exhausted'), findsOneWidget);
    expect(find.text('None written yet'), findsOneWidget);
  });

  // AR-013, AR-014
  testWidgets('leave without saving discards edits; saving all empty clears', (
    tester,
  ) async {
    final app = await openEdit(
      tester,
      entries: const [(title: 'Keep me', details: 'passive')],
    );

    await tester.enterText(
      find.widgetWithText(TextField, 'Passive situation 1'),
      'Changed but unsaved',
    );
    await tester.tap(find.byType(BackButton));
    await app.settle();

    expect(find.byType(AssertivenessRegulatorScreen), findsOneWidget);
    expect(find.text('Keep me'), findsOneWidget);
    expect(find.text('Changed but unsaved'), findsNothing);

    await tester.tap(find.byTooltip('Edit assertiveness regulator'));
    await app.settle();
    await tester.tap(find.byTooltip('Remove passive situation 1'));
    await tester.pump();
    await tester.tap(find.widgetWithText(FilledButton, 'Save'));
    await app.settle();

    expect(find.byType(AssertivenessRegulatorScreen), findsOneWidget);
    expect(
      find.text(
        'You have not written any yet. Map situations where you tend to be '
        'passive, assertive, or aggressive.',
      ),
      findsOneWidget,
    );
  });
}
