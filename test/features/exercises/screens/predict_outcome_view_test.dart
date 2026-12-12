import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/tables/thoughts.dart' show ThoughtPriority;
import 'package:lumi_cbt/features/exercises/logic/exercise_keys.dart';
import 'package:lumi_cbt/features/exercises/logic/predict_outcome_answers.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/thoughts_test_app.dart';

void main() {
  late int thoughtId;

  Future<ThoughtsTestApp> openView(
    WidgetTester tester, {
    PredictOutcomeAnswers? saved,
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
    if (saved != null) {
      await tester.runAsync(
        () => app.db.exerciseRecordsDao.saveRecord(
          thoughtId: thoughtId,
          exercise: ExerciseKeys.predictOutcome,
          answers: saved.toJson(),
          now: 2000,
        ),
      );
    }
    app.router.go('/thoughts/$thoughtId');
    await app.settle();
    app.router.push('/exercises/predict-the-outcome/thought/$thoughtId');
    await app.settle();
    return app;
  }

  // PO-008
  testWidgets('app bar shows title, Info, Edit, Delete in order', (
    tester,
  ) async {
    await openView(
      tester,
      saved: const PredictOutcomeAnswers(worst: 'I freeze'),
    );

    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text('Predict the outcome'),
      ),
      findsOneWidget,
    );
    final info = find.byTooltip('About Predict the outcome');
    final edit = find.byTooltip('Edit Predict the outcome');
    final delete = find.byTooltip('Delete Predict the outcome');
    expect(info, findsOneWidget);
    expect(edit, findsOneWidget);
    expect(delete, findsOneWidget);
    expect(tester.getTopLeft(info).dx, lessThan(tester.getTopLeft(edit).dx));
    expect(tester.getTopLeft(edit).dx, lessThan(tester.getTopLeft(delete).dx));
  });

  // PO-009
  testWidgets('shows thought and all three answers in order read-only', (
    tester,
  ) async {
    await openView(
      tester,
      saved: const PredictOutcomeAnswers(
        worst: 'I freeze briefly',
        best: 'It feels easy',
        likely: 'A bit tense then fine',
      ),
    );

    expect(find.text('Before the exam'), findsOneWidget);
    expect(find.text('I will fail'), findsOneWidget);
    final answers = [
      'I freeze briefly',
      'It feels easy',
      'A bit tense then fine',
    ];
    var prev = 0.0;
    for (final text in answers) {
      expect(find.text(text), findsOneWidget);
      final top = tester.getTopLeft(find.text(text)).dy;
      expect(top, greaterThan(prev));
      prev = top;
    }
    expect(find.byType(TextField), findsNothing);
  });

  // PO-010
  testWidgets('keeps unanswered questions visible with muted Not written yet', (
    tester,
  ) async {
    await openView(
      tester,
      saved: const PredictOutcomeAnswers(worst: 'I freeze briefly'),
    );

    expect(find.text('I freeze briefly'), findsOneWidget);
    expect(find.text('Not written yet'), findsNWidgets(2));
  });

  // PO-011
  testWidgets('shows muted Not written yet for all three on empty record', (
    tester,
  ) async {
    await openView(tester, saved: PredictOutcomeAnswers.empty);

    expect(find.text('Not written yet'), findsNWidgets(3));
  });

  // PO-012
  testWidgets('tapping Edit opens prefilled form', (tester) async {
    final app = await openView(
      tester,
      saved: const PredictOutcomeAnswers(
        worst: 'I freeze',
        likely: 'It goes fine',
      ),
    );

    await tester.tap(find.byTooltip('Edit Predict the outcome'));
    await app.settle();

    expect(
      app.router.routerDelegate.currentConfiguration.last.matchedLocation,
      '/exercises/predict-the-outcome/thought/$thoughtId/edit',
    );
    expect(find.text('I freeze'), findsOneWidget);
    expect(find.text('It goes fine'), findsOneWidget);
    expect(find.text('Save'), findsOneWidget);
  });

  // PO-013
  testWidgets('missing record closes view back to thought detail', (
    tester,
  ) async {
    final app = await openView(tester, saved: null);

    expect(
      app.router.routerDelegate.currentConfiguration.last.matchedLocation,
      '/thoughts/$thoughtId',
    );
  });
}
