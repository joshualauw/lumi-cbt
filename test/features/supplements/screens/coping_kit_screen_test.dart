import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/tables/thoughts.dart' show ThoughtPriority;
import 'package:lumi_cbt/features/supplements/screens/coping_kit_screen.dart';
import 'package:lumi_cbt/shared/delete_action.dart';
import 'package:lumi_cbt/shared/edit_action.dart';
import 'package:lumi_cbt/features/supplements/widgets/coping_method_card.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/thoughts_test_app.dart';

typedef SupplementItemShape = (String, String);

void main() {
  addFlowTests();
  editDeleteTests();
  Future<ThoughtsTestApp> openKit(
    WidgetTester tester, {
    Future<void> Function(ThoughtsTestApp app)? seed,
  }) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final app = await ThoughtsTestApp.pump(tester);
    if (seed != null) await seed(app);
    app.router.push('/supplements/coping-kit/open');
    await app.settle();
    expect(find.byType(CopingKitScreen), findsOneWidget);
    return app;
  }

  Future<int> add(
    ThoughtsTestApp app,
    String title, {
    String details = '',
    int? now,
  }) async => (await app.tester.runAsync(
    () => app.db.supplementItemsDao.addItem(
      supplement: 'coping_kit',
      title: title,
      details: details,
      now: now,
    ),
  ))!;

  double top(WidgetTester tester, String text) =>
      tester.getTopLeft(find.text(text)).dy;

  // CK-006
  testWidgets('the title and a back arrow are shown', (tester) async {
    await openKit(tester);

    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text('Coping kit'),
      ),
      findsOneWidget,
    );
    expect(find.byType(BackButton), findsOneWidget);
  });

  // CK-007
  testWidgets('an empty kit shows the invitation', (tester) async {
    await openKit(tester);

    expect(
      find.text(
        'Your coping kit is empty. Add things that help when you feel anxious.',
      ),
      findsOneWidget,
    );
    expect(find.byType(CopingMethodCard), findsNothing);
  });

  // CK-009
  testWidgets('the message goes when the first method is added', (
    tester,
  ) async {
    final app = await openKit(tester);

    await add(app, 'Box breathing');
    await app.settle();

    expect(find.textContaining('Your coping kit is empty'), findsNothing);
    expect(find.text('Box breathing'), findsOneWidget);
  });

  // CK-001, CK-002
  testWidgets('methods are listed newest first, the name above the details', (
    tester,
  ) async {
    final app = await openKit(
      tester,
      seed: (app) async {
        await add(app, 'Older', details: 'Older details', now: 1000);
        await add(app, 'Newer', details: 'Newer details', now: 2000);
      },
    );

    expect(top(tester, 'Newer'), lessThan(top(tester, 'Older')));
    expect(top(tester, 'Newer'), lessThan(top(tester, 'Newer details')));
    expect(find.byType(CopingMethodCard), findsNWidgets(2));
    expect(app.router, isNotNull);
  });

  // CK-003
  testWidgets('long details are shown in full, with no ellipsis', (
    tester,
  ) async {
    final lines = [for (var i = 1; i <= 14; i++) 'Step $i of the exercise']
        .join('\n');
    await openKit(
      tester,
      seed: (app) async => add(app, 'Long one', details: lines),
    );

    final text = tester.widget<Text>(find.text(lines));
    expect(text.maxLines, isNull);
    expect(text.overflow, isNull);
    // Drawn as more than ten lines, so nothing is cut off.
    expect(tester.getSize(find.text(lines)).height, greaterThan(10 * 20));
  });

  // CK-004
  testWidgets('a long name is shown in full over several lines', (
    tester,
  ) async {
    final name = List.filled(40, 'worrying').join(' ');
    await openKit(tester, seed: (app) async => add(app, name));

    final text = tester.widget<Text>(find.text(name));
    expect(text.maxLines, isNull);
    expect(text.overflow, isNull);
    expect(tester.getSize(find.text(name)).height, greaterThan(24 * 2));
  });

  // CK-005
  testWidgets('a method with no details shows its name only', (tester) async {
    await openKit(tester, seed: (app) async => add(app, 'Cold water'));

    final card = find.byType(CopingMethodCard);
    expect(
      find.descendant(of: card, matching: find.byType(Text)),
      findsOneWidget,
    );
  });

  // CK-033
  testWidgets('a card is read as its name then its details', (tester) async {
    final handle = tester.ensureSemantics();
    await openKit(
      tester,
      seed: (app) async =>
          add(app, 'Box breathing', details: 'In four, hold four'),
    );

    expect(
      find.bySemanticsLabel('Box breathing. In four, hold four'),
      findsOneWidget,
    );
    handle.dispose();
  });
}

// ---- Add coping method (T003)
Finder get _addButton => find.byType(FloatingActionButton);
Finder _field(String label) => find.widgetWithText(TextField, label);

void addFlowTests() {
  Future<ThoughtsTestApp> openKit(WidgetTester tester) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final app = await ThoughtsTestApp.pump(tester);
    app.router.push('/supplements/coping-kit/open');
    await app.settle();
    return app;
  }

  Future<List<SupplementItemShape>> stored(ThoughtsTestApp app) async {
    final items = await app.tester.runAsync(
      () => app.db.supplementItemsDao.watchItems('coping_kit').first,
    );
    return [for (final i in items!) (i.title, i.details)];
  }

  Future<void> openDialog(ThoughtsTestApp app) async {
    await app.tester.tap(_addButton);
    await app.settle();
  }

  Future<void> save(ThoughtsTestApp app) async {
    await app.tester.tap(find.text('Save'));
    await app.settle();
  }

  group('add coping method', () {
    // CK-008, CK-010, CK-031, CK-032
    testWidgets('the button is at the bottom right and named', (tester) async {
      await openKit(tester);

      expect(_addButton, findsOneWidget);
      expect(find.byIcon(Icons.add), findsOneWidget);
      final screen = tester.view.physicalSize;
      final button = tester.getRect(_addButton);
      expect(button.right, greaterThan(screen.width / 2));
      expect(button.bottom, greaterThan(screen.height / 2));
      expect(button.width, greaterThanOrEqualTo(48));
      expect(button.height, greaterThanOrEqualTo(48));
      expect(find.byTooltip('Add coping method'), findsOneWidget);
    });

    // CK-011
    testWidgets('it opens a dialog with the two fields', (tester) async {
      final app = await openKit(tester);

      await openDialog(app);

      expect(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Add coping method'),
        ),
        findsOneWidget,
      );
      expect(_field('Coping method'), findsOneWidget);
      expect(_field('Details'), findsOneWidget);
      expect(find.text('Cancel'), findsOneWidget);
      expect(find.text('Save'), findsOneWidget);
    });

    // CK-012
    testWidgets('saving adds the method at the top with both texts', (
      tester,
    ) async {
      final app = await openKit(tester);
      await tester.runAsync(
        () => app.db.supplementItemsDao.addItem(
          supplement: 'coping_kit',
          title: 'Older',
          now: 1000,
        ),
      );
      await app.settle();

      await openDialog(app);
      await tester.enterText(_field('Coping method'), 'Box breathing');
      await tester.enterText(_field('Details'), 'In four, hold four');
      await save(app);

      expect(find.byType(AlertDialog), findsNothing);
      expect(find.text('Box breathing'), findsOneWidget);
      expect(find.text('In four, hold four'), findsOneWidget);
      expect(
        tester.getTopLeft(find.text('Box breathing')).dy,
        lessThan(tester.getTopLeft(find.text('Older')).dy),
      );
    });

    // CK-013
    testWidgets('details are optional', (tester) async {
      final app = await openKit(tester);

      await openDialog(app);
      await tester.enterText(_field('Coping method'), 'Cold water');
      await save(app);

      expect(await stored(app), [('Cold water', '')]);
    });

    // CK-014
    testWidgets('an empty name shows the message and saves nothing', (
      tester,
    ) async {
      final app = await openKit(tester);

      await openDialog(app);
      await tester.enterText(_field('Details'), 'Some details');
      await save(app);

      expect(find.text('Name your coping method'), findsOneWidget);
      expect(find.byType(AlertDialog), findsOneWidget);
      expect(await stored(app), isEmpty);
    });

    // CK-015
    testWidgets('a spaces-only name counts as empty', (tester) async {
      final app = await openKit(tester);

      await openDialog(app);
      await tester.enterText(_field('Coping method'), '     ');
      await save(app);

      expect(find.text('Name your coping method'), findsOneWidget);
      expect(await stored(app), isEmpty);
    });

    // CK-016
    testWidgets('typing in the name clears the message', (tester) async {
      final app = await openKit(tester);
      await openDialog(app);
      await save(app);
      expect(find.text('Name your coping method'), findsOneWidget);

      await tester.enterText(_field('Coping method'), 'B');
      await tester.pump();

      expect(find.text('Name your coping method'), findsNothing);
    });

    // CK-017
    testWidgets('Cancel, tapping outside and Back save nothing', (
      tester,
    ) async {
      final app = await openKit(tester);

      await openDialog(app);
      await tester.enterText(_field('Coping method'), 'Draft');
      await tester.tap(find.text('Cancel'));
      await app.settle();
      expect(find.byType(AlertDialog), findsNothing);

      await openDialog(app);
      await tester.tapAt(const Offset(5, 5));
      await app.settle();
      expect(find.byType(AlertDialog), findsNothing);

      await openDialog(app);
      await tester.binding.handlePopRoute();
      await app.settle();
      expect(find.byType(AlertDialog), findsNothing);

      expect(await stored(app), isEmpty);
    });

    // CK-018
    testWidgets('the text is saved without the spaces around it', (
      tester,
    ) async {
      final app = await openKit(tester);

      await openDialog(app);
      await tester.enterText(_field('Coping method'), '  Walk outside  ');
      await tester.enterText(_field('Details'), '  Ten minutes, no phone  ');
      await save(app);

      expect(await stored(app), [('Walk outside', 'Ten minutes, no phone')]);
    });
  });
}

// ---- Edit and delete (T004)
void editDeleteTests() {
  Future<ThoughtsTestApp> openKit(
    WidgetTester tester,
    List<(String, String, int)> methods,
  ) async {
    tester.view.physicalSize = const Size(800, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);
    final app = await ThoughtsTestApp.pump(tester);
    for (final (title, details, now) in methods) {
      await tester.runAsync(
        () => app.db.supplementItemsDao.addItem(
          supplement: 'coping_kit',
          title: title,
          details: details,
          now: now,
        ),
      );
    }
    app.router.push('/supplements/coping-kit/open');
    await app.settle();
    return app;
  }

  Future<List<(String, String)>> stored(ThoughtsTestApp app) async {
    final items = await app.tester.runAsync(
      () => app.db.supplementItemsDao.watchItems('coping_kit').first,
    );
    return [for (final i in items!) (i.title, i.details)];
  }

  Finder menuButton([int index = 0]) =>
      find.byTooltip('Coping method actions').at(index);

  Future<void> chooseFromMenu(
    ThoughtsTestApp app,
    String item, [
    int card = 0,
  ]) async {
    await app.tester.tap(menuButton(card));
    await app.settle();
    await app.tester.tap(find.text(item));
    await app.settle();
  }

  group('edit and delete', () {
    // CK-019, CK-025
    testWidgets('the menu has Edit and Delete with the trash icon', (
      tester,
    ) async {
      final app = await openKit(tester, [('Box breathing', 'In four', 1000)]);

      await tester.tap(menuButton());
      await app.settle();

      expect(find.text('Edit'), findsOneWidget);
      expect(find.text('Delete'), findsOneWidget);
      expect(find.byIcon(editIcon), findsOneWidget);
      expect(find.byIcon(deleteIcon), findsOneWidget);
    });

    // CK-031, CK-032
    testWidgets('the menu button is at least 48 by 48 and named', (
      tester,
    ) async {
      await openKit(tester, [('Box breathing', '', 1000)]);

      final size = tester.getSize(
        find.ancestor(
          of: find.byIcon(Icons.more_vert),
          matching: find.byType(IconButton),
        ),
      );
      expect(size.width, greaterThanOrEqualTo(48));
      expect(size.height, greaterThanOrEqualTo(48));
      expect(menuButton(), findsOneWidget);
    });

    // CK-020
    testWidgets('Edit opens the dialog with the name and details filled in', (
      tester,
    ) async {
      final app = await openKit(tester, [('Box breathing', 'In four', 1000)]);

      await chooseFromMenu(app, 'Edit');

      expect(
        find.descendant(
          of: find.byType(AlertDialog),
          matching: find.text('Edit coping method'),
        ),
        findsOneWidget,
      );
      expect(
        tester.widget<TextField>(_field('Coping method')).controller!.text,
        'Box breathing',
      );
      expect(
        tester.widget<TextField>(_field('Details')).controller!.text,
        'In four',
      );
    });

    // CK-021
    testWidgets('saving a changed detail updates the card', (tester) async {
      final app = await openKit(tester, [('Box breathing', 'In four', 1000)]);

      await chooseFromMenu(app, 'Edit');
      await tester.enterText(_field('Details'), 'In four, hold four');
      await tester.tap(find.text('Save'));
      await app.settle();

      expect(find.text('In four, hold four'), findsOneWidget);
      expect(find.text('In four'), findsNothing);
      expect(find.text('Box breathing'), findsOneWidget);
      expect(await stored(app), [('Box breathing', 'In four, hold four')]);
    });

    // CK-022
    testWidgets('an edited older method keeps its place', (tester) async {
      final app = await openKit(tester, [
        ('Older', 'old', 1000),
        ('Newer', 'new', 2000),
      ]);

      // The older method is the second card.
      await chooseFromMenu(app, 'Edit', 1);
      await tester.enterText(_field('Coping method'), 'Older, renamed');
      await tester.tap(find.text('Save'));
      await app.settle();

      expect(
        tester.getTopLeft(find.text('Newer')).dy,
        lessThan(tester.getTopLeft(find.text('Older, renamed')).dy),
      );
    });

    // CK-023
    testWidgets('clearing the name shows the message and changes nothing', (
      tester,
    ) async {
      final app = await openKit(tester, [('Box breathing', 'In four', 1000)]);

      await chooseFromMenu(app, 'Edit');
      await tester.enterText(_field('Coping method'), '');
      await tester.tap(find.text('Save'));
      await app.settle();

      expect(find.text('Name your coping method'), findsOneWidget);
      expect(await stored(app), [('Box breathing', 'In four')]);
    });

    // CK-024
    testWidgets('cancelling an edit leaves the method as it was', (
      tester,
    ) async {
      final app = await openKit(tester, [('Box breathing', 'In four', 1000)]);

      await chooseFromMenu(app, 'Edit');
      await tester.enterText(_field('Coping method'), 'Changed');
      await tester.tap(find.text('Cancel'));
      await app.settle();

      expect(find.text('Box breathing'), findsOneWidget);
      expect(await stored(app), [('Box breathing', 'In four')]);
    });

    // CK-026
    testWidgets('Delete asks first, naming the method', (tester) async {
      final app = await openKit(tester, [('Box breathing', 'In four', 1000)]);

      await chooseFromMenu(app, 'Delete');

      expect(find.text('Delete coping method?'), findsOneWidget);
      expect(
        find.text('“Box breathing” will be deleted. This cannot be undone.'),
        findsOneWidget,
      );
      expect(find.text('Cancel'), findsOneWidget);
      expect(find.text('Delete'), findsOneWidget);
      expect(await stored(app), [('Box breathing', 'In four')]);
    });

    // CK-027
    testWidgets('cancelling the confirmation keeps the method', (tester) async {
      final app = await openKit(tester, [('Box breathing', 'In four', 1000)]);

      await chooseFromMenu(app, 'Delete');
      await tester.tap(find.text('Cancel'));
      await app.settle();

      expect(find.text('Box breathing'), findsOneWidget);
      expect(await stored(app), [('Box breathing', 'In four')]);
    });

    // CK-028, CK-029
    testWidgets('confirming removes it, and the last one shows the empty '
        'message', (tester) async {
      final app = await openKit(tester, [
        ('Keep', '', 1000),
        ('Drop', '', 2000),
      ]);

      await chooseFromMenu(app, 'Delete');
      await tester.tap(find.widgetWithText(TextButton, 'Delete'));
      await app.settle();
      expect(find.text('Drop'), findsNothing);
      expect(find.text('Keep'), findsOneWidget);

      await chooseFromMenu(app, 'Delete');
      await tester.tap(find.widgetWithText(TextButton, 'Delete'));
      await app.settle();
      expect(find.textContaining('Your coping kit is empty'), findsOneWidget);
      expect(await stored(app), isEmpty);
    });

    // CK-030
    testWidgets('deleting a thought leaves the kit alone', (tester) async {
      final app = await openKit(tester, [('Box breathing', 'In four', 1000)]);
      final thought = await tester.runAsync(
        () => app.db.thoughtsDao.createThought(
          priority: ThoughtPriority.low,
          situation: 's',
          anxiousThought: 't',
          rating: 3,
        ),
      );

      await tester.runAsync(() => app.db.thoughtsDao.deleteThought(thought!));
      await app.settle();

      expect(find.text('Box breathing'), findsOneWidget);
      expect(await stored(app), [('Box breathing', 'In four')]);
    });
  });
}
