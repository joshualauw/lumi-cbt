import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/exercises/logic/detective_answers.dart';
import 'package:lumi_cbt/features/exercises/logic/exercise_keys.dart';
import 'package:lumi_cbt/features/exercises/screens/detective_pick_screen.dart';
import 'package:lumi_cbt/shared/delete_action.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/thoughts_test_app.dart';

const _saved = DetectiveAnswers(
  disproveClues: ['I passed the last one'],
  statement: 'It could go fine',
);

void main() {
  late int thoughtId;

  /// Seeds one thought, optionally with a saved Detective, and opens the app
  /// on the picker.
  Future<ThoughtsTestApp> openPicker(
    WidgetTester tester, {
    required bool withSaved,
  }) async {
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    final app = await ThoughtsTestApp.pump(
      tester,
      seed: (dao) async {
        thoughtId = await dao.createThought(
          situation: 'Before the exam',
          anxiousThought: 'I will fail',
          rating: 7,
          now: 1000,
        );
      },
    );
    if (withSaved) {
      await tester.runAsync(
        () => app.db.exerciseRecordsDao.saveRecord(
          thoughtId: thoughtId,
          exercise: ExerciseKeys.detective,
          answers: _saved.toJson(),
          now: 2000,
        ),
      );
    }
    app.router.go('/exercises/detective/pick');
    await app.settle();
    return app;
  }

  /// Chooses the thought in the picker, which opens its form.
  Future<void> chooseThought(ThoughtsTestApp app) async {
    await app.tester.tap(find.byType(DropdownMenu<int>));
    await app.settle();
    await app.tester.tap(find.text('I will fail'));
    await app.settle();
  }

  Future<String?> storedAnswers(ThoughtsTestApp app) async {
    return app.tester.runAsync<String?>(
      () => app.db.exerciseRecordsDao
          .watchRecord(thoughtId, ExerciseKeys.detective)
          .first,
    );
  }

  String location(ThoughtsTestApp app) =>
      app.router.routerDelegate.currentConfiguration.last.matchedLocation;

  final deleteAction = find.byTooltip('Delete Detective');

  // DE-021
  testWidgets('Delete is shown for a thought that has a Detective', (
    tester,
  ) async {
    final app = await openPicker(tester, withSaved: true);
    await chooseThought(app);

    expect(deleteAction, findsOneWidget);
  });

  // DE-022
  testWidgets('Delete is not shown for a thought with no Detective', (
    tester,
  ) async {
    final app = await openPicker(tester, withSaved: false);
    await chooseThought(app);

    expect(find.text('Realistic thought'), findsWidgets);
    expect(deleteAction, findsNothing);
  });

  // DA-001
  testWidgets('the trash icon is the shared one, at the top right', (
    tester,
  ) async {
    final app = await openPicker(tester, withSaved: true);
    await chooseThought(app);

    final icon = find.descendant(
      of: find.byType(AppBar),
      matching: find.byIcon(deleteIcon),
    );
    expect(icon, findsOneWidget);
    final bar = tester.getRect(find.byType(AppBar));
    final spot = tester.getCenter(icon);
    expect(bar.contains(spot), isTrue);
    expect(spot.dx, greaterThan(bar.center.dx));
  });

  // DA-003
  testWidgets('no trash icon for a thought with no Detective', (tester) async {
    final app = await openPicker(tester, withSaved: false);
    await chooseThought(app);

    expect(find.byIcon(deleteIcon), findsNothing);
  });

  // DE-023
  testWidgets('tapping Delete asks first and deletes nothing yet', (
    tester,
  ) async {
    final app = await openPicker(tester, withSaved: true);
    await chooseThought(app);

    await tester.tap(deleteAction);
    await app.settle();

    expect(find.text('Delete this Detective?'), findsOneWidget);
    expect(await storedAnswers(app), isNotNull);
  });

  // DE-024
  testWidgets('confirming deletes the Detective and closes the form', (
    tester,
  ) async {
    final app = await openPicker(tester, withSaved: true);
    await chooseThought(app);

    await tester.tap(deleteAction);
    await app.settle();
    await tester.tap(find.text('Delete'));
    await app.settle();

    expect(await storedAnswers(app), isNull);
    expect(location(app), '/exercises/detective/pick');
    expect(find.text('Delete this Detective?'), findsNothing);
  });

  // DE-025
  testWidgets('cancelling keeps the Detective and what was typed', (
    tester,
  ) async {
    final app = await openPicker(tester, withSaved: true);
    await chooseThought(app);
    await tester.enterText(
      find.widgetWithText(TextField, 'Realistic thought'),
      'Something I am still typing',
    );

    await tester.tap(deleteAction);
    await app.settle();
    await tester.tap(find.text('Cancel'));
    await app.settle();

    expect(find.text('Delete this Detective?'), findsNothing);
    expect(location(app), '/exercises/detective/thought/$thoughtId');
    expect(find.text('Something I am still typing'), findsOneWidget);
    expect(
      DetectiveAnswers.fromJson(await storedAnswers(app)).statement,
      'It could go fine',
    );
  });

  // DE-027, DE-028
  testWidgets('afterwards the picker mark is gone and the form is empty', (
    tester,
  ) async {
    final app = await openPicker(tester, withSaved: true);
    await chooseThought(app);
    await tester.tap(deleteAction);
    await app.settle();
    await tester.tap(find.text('Delete'));
    await app.settle();

    // Back on the picker: no "Detective done" mark on the thought.
    await tester.tap(find.byType(DropdownMenu<int>));
    await app.settle();
    expect(find.text(detectiveDoneMark), findsNothing);

    // Choosing it again opens an empty form.
    await tester.tap(find.text('I will fail'));
    await app.settle();
    final statement = tester.widget<TextField>(
      find.widgetWithText(TextField, 'Realistic thought'),
    );
    expect(statement.controller!.text, isEmpty);
    expect(find.text('I passed the last one'), findsNothing);
    expect(deleteAction, findsNothing);
  });
}
