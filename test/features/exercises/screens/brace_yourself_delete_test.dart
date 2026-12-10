import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/tables/thoughts.dart' show ThoughtPriority;
import 'package:lumi_cbt/features/exercises/logic/brace_yourself_answers.dart';
import 'package:lumi_cbt/features/exercises/logic/exercise_keys.dart';
import 'package:lumi_cbt/shared/delete_action.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/doneness_finders.dart';
import '../../../helpers/thoughts_test_app.dart';

const _saved = BraceYourselfAnswers(action: 'Breathe', worst: 'I freeze');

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
          exercise: ExerciseKeys.braceYourself,
          answers: _saved.toJson(),
          now: 2000,
        );
      }
      // Other data on the same thought must survive a Brace yourself delete.
      await app.db.exerciseRecordsDao.saveRecord(
        thoughtId: thoughtId,
        exercise: ExerciseKeys.detective,
        answers: '{"statement":"It could go fine"}',
        now: 2000,
      );
      await app.db.exposuresDao.saveExposure(
        thoughtId: thoughtId,
        day: '2026-12-08',
        score: 6,
      );
    });
    app.router.go('/exercises/brace-yourself/pick');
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

  final deleteAction = find.byTooltip('Delete Brace yourself');

  // BY-015
  testWidgets('Delete is shown for a thought that has a Brace yourself', (
    tester,
  ) async {
    final app = await openPicker(tester, withSaved: true);
    await chooseThought(app);

    expect(deleteAction, findsOneWidget);
  });

  // BY-016
  testWidgets('Delete is not shown for a thought with no Brace yourself', (
    tester,
  ) async {
    final app = await openPicker(tester, withSaved: false);
    await chooseThought(app);

    expect(find.text('What is the worst thing that could happen?'), findsOne);
    expect(deleteAction, findsNothing);
    expect(find.byIcon(deleteIcon), findsNothing);
  });

  // BY-017
  testWidgets('tapping Delete asks first and deletes nothing yet', (
    tester,
  ) async {
    final app = await openPicker(tester, withSaved: true);
    await chooseThought(app);

    await tester.tap(deleteAction);
    await app.settle();

    expect(find.text('Delete this Brace yourself?'), findsOneWidget);
    expect(
      find.text(
        'Your answers are deleted. The thought stays. This cannot be undone.',
      ),
      findsOneWidget,
    );
    expect(await stored(app, ExerciseKeys.braceYourself), isNotNull);
  });

  // BY-018, BY-020
  testWidgets(
    'confirming deletes only the Brace yourself and closes the form',
    (tester) async {
      final app = await openPicker(tester, withSaved: true);
      await chooseThought(app);

      await tester.tap(deleteAction);
      await app.settle();
      await tester.tap(find.text('Delete'));
      await app.settle();

      expect(await stored(app, ExerciseKeys.braceYourself), isNull);
      expect(location(app), '/exercises/brace-yourself/pick');
      // The thought, its rating, its exposure and its Detective stay.
      expect((await app.thoughts()).single.currentRating, 7);
      expect(await app.ratingCount(), 1);
      expect(await stored(app, ExerciseKeys.detective), isNotNull);
      final exposures = await tester.runAsync(
        () => app.db.select(app.db.exposures).get(),
      );
      expect(exposures, hasLength(1));
    },
  );

  // BY-019
  testWidgets('cancelling keeps the Brace yourself and what was typed', (
    tester,
  ) async {
    final app = await openPicker(tester, withSaved: true);
    await chooseThought(app);
    await tester.enterText(
      find.widgetWithText(TextField, 'Action'),
      'Something I am still typing',
    );

    await tester.tap(deleteAction);
    await app.settle();
    await tester.tap(find.text('Cancel'));
    await app.settle();

    expect(find.text('Delete this Brace yourself?'), findsNothing);
    expect(location(app), '/exercises/brace-yourself/thought/$thoughtId');
    expect(find.text('Something I am still typing'), findsOneWidget);
    final json = await stored(app, ExerciseKeys.braceYourself);
    expect(BraceYourselfAnswers.fromJson(json).action, 'Breathe');
  });

  // BY-021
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
    expect(anyDonenessLabel, findsNothing);

    await tester.tap(find.text('I will fail'));
    await app.settle();
    for (final label in ['Action', 'Worst', 'Best', 'Most likely']) {
      final box = tester.widget<TextField>(
        find.widgetWithText(TextField, label),
      );
      expect(box.controller!.text, isEmpty, reason: label);
    }
  });
}
