import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/supplements/logic/people_around_me.dart';
import 'package:lumi_cbt/features/supplements/logic/supplement_keys.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/thoughts_test_app.dart';

void main() {
  Future<ThoughtsTestApp> openPeople(
    WidgetTester tester, {
    Future<void> Function(ThoughtsTestApp app)? seed,
  }) async {
    final app = await ThoughtsTestApp.pump(tester);
    if (seed != null) {
      await tester.runAsync(() => seed(app));
    }
    app.router.go('/supplements/people-around-me/open');
    await app.settle();
    return app;
  }

  Future<void> addSeed(
    ThoughtsTestApp app, {
    required String name,
    required PersonGroup group,
    required int comfort,
    String notes = '',
    required int now,
  }) => app.db.supplementItemsDao.addItem(
    supplement: SupplementKeys.peopleAroundMe,
    title: name,
    details: PersonDetails(
      group: group,
      comfort: comfort,
      notes: notes,
    ).toJsonString(),
    now: now,
  );

  Future<void> chooseComfort(WidgetTester tester, int score) async {
    final rect = tester.getRect(find.byType(Slider));
    final fraction =
        (score - minComfortLevel) / (maxComfortLevel - minComfortLevel);
    await tester.tapAt(
      Offset(rect.left + 20 + (rect.width - 40) * fraction, rect.center.dy),
    );
    await tester.pump();
  }

  // PA-001, PA-006
  testWidgets('shows title, info button, empty message, and Add person FAB', (
    tester,
  ) async {
    await openPeople(tester);

    expect(find.text('People around me'), findsOneWidget);
    expect(
      find.text(
        'No one added yet. Add people in your life and how easy it feels to '
        'talk with them.',
      ),
      findsOneWidget,
    );
    expect(find.byTooltip('Add person'), findsOneWidget);
    expect(find.byTooltip('About People around me'), findsOneWidget);
  });

  // PA-002, PA-003, PA-004, PA-005
  testWidgets(
    'groups people in fixed order with n/5 badges and no word labels',
    (tester) async {
      await openPeople(
        tester,
        seed: (app) async {
          await addSeed(
            app,
            name: 'Manager',
            group: PersonGroup.work,
            comfort: 2,
            notes: 'Status updates only',
            now: 100,
          );
          await addSeed(
            app,
            name: 'Dad',
            group: PersonGroup.family,
            comfort: 3,
            now: 200,
          );
          await addSeed(
            app,
            name: 'Mom',
            group: PersonGroup.family,
            comfort: 5,
            notes: 'Good listener',
            now: 300,
          );
          await addSeed(
            app,
            name: 'Barista',
            group: PersonGroup.others,
            comfort: 4,
            now: 400,
          );
        },
      );

      expect(find.text('Family'), findsOneWidget);
      expect(find.text('Work'), findsOneWidget);
      expect(find.text('Others'), findsOneWidget);
      expect(find.text('Friends'), findsNothing);
      expect(find.text('Community'), findsNothing);

      final familyY = tester.getTopLeft(find.text('Family')).dy;
      final momY = tester.getTopLeft(find.text('Mom')).dy;
      final dadY = tester.getTopLeft(find.text('Dad')).dy;
      final workY = tester.getTopLeft(find.text('Work')).dy;
      final othersY = tester.getTopLeft(find.text('Others')).dy;

      expect(familyY, lessThan(momY));
      expect(momY, lessThan(dadY));
      expect(dadY, lessThan(workY));
      expect(workY, lessThan(othersY));

      expect(find.text('5/5'), findsOneWidget);
      expect(find.text('3/5'), findsOneWidget);
      expect(find.text('2/5'), findsOneWidget);
      expect(find.text('4/5'), findsOneWidget);
      expect(find.text('Easy'), findsNothing);
      expect(find.text('Okay'), findsNothing);
      expect(find.text('Hard'), findsNothing);
      expect(find.text('Good listener'), findsOneWidget);
      expect(find.text('Status updates only'), findsOneWidget);

      // Note sits cleanly under the name+score row without the 48dp menu-row gap.
      final nameNoteGap =
          tester.getTopLeft(find.text('Good listener')).dy -
          tester.getBottomLeft(find.text('Mom')).dy;
      expect(nameNoteGap, lessThan(16));
    },
  );

  // PA-007, PA-008, PA-009, PA-010, PA-011, PA-012, PA-013, PA-014, PA-015
  testWidgets(
    'add form uses 1-5 Comfort level slider (Low to High) and validates',
    (tester) async {
      final app = await openPeople(tester);

      await tester.tap(find.byTooltip('Add person'));
      await app.settle();
      expect(find.text('Add person'), findsOneWidget);
      expect(find.text('Comfort level'), findsOneWidget);
      expect(find.text('Not set'), findsOneWidget);
      expect(find.text('Low'), findsOneWidget);
      expect(find.text('High'), findsOneWidget);

      await tester.scrollUntilVisible(
        find.text('Save'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Save'));
      await tester.pump();

      expect(find.text('Name is required'), findsOneWidget);
      expect(find.text('Pick a group'), findsOneWidget);
      expect(find.text('Pick a comfort level'), findsOneWidget);

      // Back without saving leaves empty (PA-015).
      await tester.tap(find.byType(BackButton));
      await app.settle();
      expect(find.textContaining('No one added yet'), findsOneWidget);

      // Add a real person with spaces to trim (PA-009, PA-014).
      await tester.tap(find.byTooltip('Add person'));
      await app.settle();
      await tester.enterText(find.widgetWithText(TextField, 'Name'), '  Mom  ');
      await tester.tap(find.text('Family'));
      await chooseComfort(tester, 5);
      expect(find.text('5/5'), findsOneWidget);

      await tester.enterText(
        find.widgetWithText(TextField, 'Notes (optional)'),
        '  Good listener  ',
      );
      await tester.scrollUntilVisible(
        find.text('Save'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Save'));
      await app.settle();

      expect(find.textContaining('No one added yet'), findsNothing);
      expect(find.text('Family'), findsOneWidget);
      expect(find.text('Mom'), findsOneWidget);
      expect(find.text('5/5'), findsOneWidget);
      expect(find.text('Good listener'), findsOneWidget);
    },
  );

  // PA-016, PA-017, PA-018, PA-019, PA-020
  testWidgets(
    'editing updates comfort score, notes, and moves person across groups',
    (tester) async {
      final app = await openPeople(
        tester,
        seed: (app) => addSeed(
          app,
          name: 'Alex',
          group: PersonGroup.work,
          comfort: 2,
          notes: 'Initial note',
          now: 100,
        ),
      );

      await tester.tap(find.byTooltip('Person actions'));
      await app.settle();
      expect(find.text('Edit'), findsOneWidget);
      expect(find.text('Delete'), findsOneWidget);

      await tester.tap(find.text('Edit'));
      await app.settle();
      expect(find.text('Edit person'), findsOneWidget);
      expect(find.text('Alex'), findsOneWidget);
      expect(find.text('2/5'), findsOneWidget);
      expect(find.text('Initial note'), findsOneWidget);

      await tester.tap(find.text('Friends'));
      await chooseComfort(tester, 4);
      await tester.enterText(
        find.widgetWithText(TextField, 'Notes (optional)'),
        'Easier after lunch chat',
      );
      await tester.scrollUntilVisible(
        find.text('Save'),
        200,
        scrollable: find.byType(Scrollable).first,
      );
      await tester.tap(find.text('Save'));
      await app.settle();

      expect(find.text('Work'), findsNothing);
      expect(find.text('Friends'), findsOneWidget);
      expect(find.text('4/5'), findsOneWidget);
      expect(find.text('Easier after lunch chat'), findsOneWidget);
    },
  );

  // PA-021, PA-022, PA-023, PA-024
  testWidgets(
    'delete asks first, cancels safely, and empties on last confirm',
    (tester) async {
      final app = await openPeople(
        tester,
        seed: (app) => addSeed(
          app,
          name: 'Mom',
          group: PersonGroup.family,
          comfort: 5,
          now: 100,
        ),
      );

      await tester.tap(find.byTooltip('Person actions'));
      await app.settle();
      await tester.tap(find.text('Delete'));
      await app.settle();

      expect(find.text('Delete person?'), findsOneWidget);
      expect(
        find.text('“Mom” will be deleted. This cannot be undone.'),
        findsOneWidget,
      );

      await tester.tap(find.text('Cancel'));
      await app.settle();
      expect(find.text('Mom'), findsOneWidget);

      await tester.tap(find.byTooltip('Person actions'));
      await app.settle();
      await tester.tap(find.text('Delete'));
      await app.settle();
      await tester.tap(find.text('Delete'));
      await app.settle();

      expect(find.textContaining('No one added yet'), findsOneWidget);
    },
  );

  // PA-027, PA-028
  testWidgets('interactive controls meet 48dp touch targets and semantics', (
    tester,
  ) async {
    final handle = tester.ensureSemantics();
    final app = await openPeople(
      tester,
      seed: (app) => addSeed(
        app,
        name: 'Mom',
        group: PersonGroup.family,
        comfort: 5,
        now: 100,
      ),
    );

    expect(
      tester.getSize(find.byTooltip('Add person')).height,
      greaterThanOrEqualTo(48),
    );
    expect(
      tester.getSize(find.byTooltip('Person actions')).height,
      greaterThanOrEqualTo(48),
    );

    await tester.tap(find.byTooltip('Add person'));
    await app.settle();
    expect(
      tester.getSemantics(find.byType(Slider)).label,
      contains('Comfort level'),
    );

    await tester.scrollUntilVisible(
      find.text('Save'),
      200,
      scrollable: find.byType(Scrollable).first,
    );
    expect(
      tester.getSize(find.widgetWithText(FilledButton, 'Save')).height,
      greaterThanOrEqualTo(48),
    );
    handle.dispose();
  });
}
