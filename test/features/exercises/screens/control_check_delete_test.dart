import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/tables/thoughts.dart' show ThoughtPriority;
import 'package:lumi_cbt/features/exercises/logic/control_check_answers.dart';
import 'package:lumi_cbt/features/exercises/logic/exercise_keys.dart';
import 'package:lumi_cbt/features/exercises/screens/exercise_pick_screen.dart';
import 'package:lumi_cbt/shared/delete_action.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/thoughts_test_app.dart';

const _saved = ControlCheckAnswers(
  control: ControlLevel.partly,
  reason: 'Some of it is mine',
);

void main() {
  late int thoughtId;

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
          priority: ThoughtPriority.medium,
          situation: 'Before the exam',
          anxiousThought: 'I will fail',
          rating: 7,
          now: 1000,
        );
      },
    );
    await tester.runAsync(() async {
      if (withSaved) {
        await app.db.exerciseRecordsDao.saveRecord(
          thoughtId: thoughtId,
          exercise: ExerciseKeys.controlCheck,
          answers: _saved.toJson(),
          now: 2000,
        );
      }
      // A Detective on the same thought must survive a Control check delete.
      await app.db.exerciseRecordsDao.saveRecord(
        thoughtId: thoughtId,
        exercise: ExerciseKeys.detective,
        answers: '{"statement":"It could go fine"}',
        now: 2000,
      );
    });
    app.router.go('/exercises/control-check/pick');
    await app.settle();
    return app;
  }

  Future<void> chooseThought(ThoughtsTestApp app) async {
    await app.tester.tap(find.byType(DropdownMenu<int>));
    await app.settle();
    await app.tester.tap(find.text('I will fail'));
    await app.settle();
  }

  Future<String?> stored(ThoughtsTestApp app, String exercise) {
    return app.tester.runAsync<String?>(
      () => app.db.exerciseRecordsDao.watchRecord(thoughtId, exercise).first,
    );
  }

  String location(ThoughtsTestApp app) =>
      app.router.routerDelegate.currentConfiguration.last.matchedLocation;

  final deleteAction = find.byTooltip('Delete Control check');

  // CC-019
  testWidgets('Delete is shown for a thought that has a Control check', (
    tester,
  ) async {
    final app = await openPicker(tester, withSaved: true);
    await chooseThought(app);

    expect(deleteAction, findsOneWidget);
  });

  // CC-020
  testWidgets('Delete is not shown for a thought with no Control check', (
    tester,
  ) async {
    final app = await openPicker(tester, withSaved: false);
    await chooseThought(app);

    expect(find.text('Is this in your control?'), findsOneWidget);
    expect(deleteAction, findsNothing);
    expect(find.byIcon(deleteIcon), findsNothing);
  });

  // CC-021
  testWidgets('tapping Delete asks first and deletes nothing yet', (
    tester,
  ) async {
    final app = await openPicker(tester, withSaved: true);
    await chooseThought(app);

    await tester.tap(deleteAction);
    await app.settle();

    expect(find.text('Delete this Control check?'), findsOneWidget);
    expect(await stored(app, ExerciseKeys.controlCheck), isNotNull);
  });

  // CC-022, CC-024
  testWidgets('confirming deletes only the Control check and closes the form', (
    tester,
  ) async {
    final app = await openPicker(tester, withSaved: true);
    await chooseThought(app);

    await tester.tap(deleteAction);
    await app.settle();
    await tester.tap(find.text('Delete'));
    await app.settle();

    expect(await stored(app, ExerciseKeys.controlCheck), isNull);
    expect(location(app), '/exercises/control-check/pick');
    // The thought, its rating and its Detective are still there.
    expect((await app.thoughts()).single.currentRating, 7);
    expect(await app.ratingCount(), 1);
    expect(await stored(app, ExerciseKeys.detective), isNotNull);
  });

  // CC-023
  testWidgets('cancelling keeps the Control check and what was typed', (
    tester,
  ) async {
    final app = await openPicker(tester, withSaved: true);
    await chooseThought(app);
    await tester.enterText(
      find.widgetWithText(TextField, 'Reason'),
      'Something I am still typing',
    );

    await tester.tap(deleteAction);
    await app.settle();
    await tester.tap(find.text('Cancel'));
    await app.settle();

    expect(find.text('Delete this Control check?'), findsNothing);
    expect(location(app), '/exercises/control-check/thought/$thoughtId');
    expect(find.text('Something I am still typing'), findsOneWidget);
    final json = await stored(app, ExerciseKeys.controlCheck);
    expect(ControlCheckAnswers.fromJson(json).reason, 'Some of it is mine');
  });

  // CC-025
  testWidgets('afterwards the picker mark is gone and the form is empty', (
    tester,
  ) async {
    final app = await openPicker(tester, withSaved: true);
    await chooseThought(app);
    await tester.tap(deleteAction);
    await app.settle();
    await tester.tap(find.text('Delete'));
    await app.settle();

    await tester.tap(find.byType(DropdownMenu<int>));
    await app.settle();
    expect(find.text(doneMark), findsNothing);

    await tester.tap(find.text('I will fail'));
    await app.settle();
    final reason = tester.widget<TextField>(
      find.widgetWithText(TextField, 'Reason'),
    );
    expect(reason.controller!.text, isEmpty);
    expect(
      find.text("What could help me let go of the part I can't control?"),
      findsNothing,
    );
  });
}
