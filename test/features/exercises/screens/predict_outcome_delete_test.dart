import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/tables/thoughts.dart' show ThoughtPriority;
import 'package:lumi_cbt/features/exercises/logic/exercise_keys.dart';
import 'package:lumi_cbt/features/exercises/logic/predict_outcome_answers.dart';
import 'package:lumi_cbt/shared/delete_action.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/thoughts_test_app.dart';

const _saved = PredictOutcomeAnswers(worst: 'I freeze', likely: 'It goes fine');

void main() {
  late int thoughtId;

  Future<ThoughtsTestApp> openForm(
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
          exercise: ExerciseKeys.predictOutcome,
          answers: _saved.toJson(),
          now: 2000,
        );
      }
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
    app.router.go('/thoughts/$thoughtId');
    await app.settle();
    if (!withSaved) {
      await tester.tap(find.textContaining('Not yet attempted'));
      await app.settle();
    }
    await tester.tap(find.text('Predict the outcome'));
    await app.settle();
    return app;
  }

  Future<String?> stored(ThoughtsTestApp app, String exercise) {
    return app.tester.runAsync<String?>(
      () => app.db.exerciseRecordsDao.watchRecord(thoughtId, exercise).first,
    );
  }

  String location(ThoughtsTestApp app) =>
      app.router.routerDelegate.currentConfiguration.last.matchedLocation;

  final deleteAction = find.byTooltip('Delete Predict the outcome');

  // PO-021
  testWidgets('Delete is shown for a thought that has a Predict the outcome', (
    tester,
  ) async {
    await openForm(tester, withSaved: true);

    expect(deleteAction, findsOneWidget);
  });

  // PO-022
  testWidgets('Delete is not shown on the edit screen', (tester) async {
    await openForm(tester, withSaved: false);

    expect(find.text('What is the worst thing that could happen?'), findsOne);
    expect(deleteAction, findsNothing);
    expect(find.byIcon(deleteIcon), findsNothing);
  });

  // PO-022
  testWidgets(
    'Delete is not shown on the edit screen even with a saved record',
    (tester) async {
      final app = await openForm(tester, withSaved: true);
      await tester.tap(find.byTooltip('Edit Predict the outcome'));
      await app.settle();

      expect(deleteAction, findsNothing);
      expect(find.byIcon(deleteIcon), findsNothing);
    },
  );

  // PO-023
  testWidgets('tapping Delete asks first and deletes nothing yet', (
    tester,
  ) async {
    final app = await openForm(tester, withSaved: true);

    await tester.tap(deleteAction);
    await app.settle();

    expect(find.text('Delete this Predict the outcome?'), findsOneWidget);
    expect(
      find.text(
        'Your answers are deleted. The thought stays. This cannot be undone.',
      ),
      findsOneWidget,
    );
    expect(await stored(app, ExerciseKeys.predictOutcome), isNotNull);
  });

  // PO-024, PO-026
  testWidgets(
    'confirming deletes only the Predict the outcome and closes the form',
    (tester) async {
      final app = await openForm(tester, withSaved: true);

      await tester.tap(deleteAction);
      await app.settle();
      await tester.tap(find.text('Delete'));
      await app.settle();

      expect(await stored(app, ExerciseKeys.predictOutcome), isNull);
      expect(location(app), '/thoughts/$thoughtId');
      expect((await app.thoughts()).single.currentRating, 7);
      expect(await app.ratingCount(), 1);
      expect(await stored(app, ExerciseKeys.detective), isNotNull);
      final exposures = await tester.runAsync(
        () => app.db.select(app.db.exposures).get(),
      );
      expect(exposures, hasLength(1));
    },
  );

  // PO-025
  testWidgets('cancelling keeps the Predict the outcome and stays on view', (
    tester,
  ) async {
    final app = await openForm(tester, withSaved: true);

    await tester.tap(deleteAction);
    await app.settle();
    await tester.tap(find.text('Cancel'));
    await app.settle();

    expect(find.text('Delete this Predict the outcome?'), findsNothing);
    expect(location(app), '/exercises/predict-the-outcome/thought/$thoughtId');
    expect(find.text('I freeze'), findsOneWidget);
    final json = await stored(app, ExerciseKeys.predictOutcome);
    expect(PredictOutcomeAnswers.fromJson(json).worst, 'I freeze');
  });

  // PO-027
  testWidgets('reopening after delete shows an empty form', (tester) async {
    final app = await openForm(tester, withSaved: true);
    await tester.tap(deleteAction);
    await app.settle();
    await tester.tap(find.text('Delete'));
    await app.settle();

    await tester.tap(find.textContaining('Not yet attempted'));
    await app.settle();
    await tester.tap(find.text('Predict the outcome'));
    await app.settle();
    for (final label in ['Worst', 'Best', 'Most likely']) {
      final box = tester.widget<TextField>(
        find.widgetWithText(TextField, label),
      );
      expect(box.controller!.text, isEmpty, reason: label);
    }
  });
}
