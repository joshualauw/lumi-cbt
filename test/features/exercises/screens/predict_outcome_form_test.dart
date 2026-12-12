import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/tables/thoughts.dart' show ThoughtPriority;
import 'package:lumi_cbt/features/exercises/logic/exercise_keys.dart';
import 'package:lumi_cbt/features/exercises/logic/predict_outcome_answers.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/thoughts_test_app.dart';

const _formPath = '/exercises/predict-the-outcome/thought';

void main() {
  late int thoughtId;

  Future<ThoughtsTestApp> openForm(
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
    app.router.go('$_formPath/$thoughtId/edit');
    await app.settle();
    return app;
  }

  Future<PredictOutcomeAnswers?> stored(ThoughtsTestApp app) async {
    final json = await app.tester.runAsync(
      () => app.db.exerciseRecordsDao
          .watchRecord(thoughtId, ExerciseKeys.predictOutcome)
          .first,
    );
    return json == null ? null : PredictOutcomeAnswers.fromJson(json);
  }

  Future<int> recordCount(ThoughtsTestApp app) async {
    final rows = await app.tester.runAsync(
      () => app.db.select(app.db.exerciseRecords).get(),
    );
    return rows!.length;
  }

  Finder field(String label) => find.widgetWithText(TextField, label);

  Future<void> type(WidgetTester tester, String label, String text) async {
    await tester.ensureVisible(field(label));
    await tester.enterText(field(label), text);
    await tester.pump();
  }

  Future<void> tapSave(ThoughtsTestApp app) async {
    await app.tester.ensureVisible(find.text('Save'));
    await app.tester.tap(find.text('Save'));
    await app.settle();
  }

  const questions = [
    'What is the worst thing that could happen?',
    'What is the best thing that could happen?',
    'What is most likely to happen?',
  ];

  // PO-001
  testWidgets('the form shows the thought, then three questions with fields', (
    tester,
  ) async {
    await openForm(tester);

    expect(find.text('Before the exam'), findsOneWidget);
    expect(find.text('I will fail'), findsOneWidget);
    var previousTop = tester.getTopLeft(find.text('I will fail')).dy;
    for (final q in questions) {
      expect(find.text(q), findsOneWidget);
      final top = tester.getTopLeft(find.text(q)).dy;
      expect(top, greaterThan(previousTop), reason: q);
      previousTop = top;
    }
    for (final label in ['Worst', 'Best', 'Most likely']) {
      final box = tester.widget<TextField>(field(label));
      expect(box.controller!.text, isEmpty, reason: label);
    }
  });

  // PO-002
  testWidgets('the thought text is not in an editable field', (tester) async {
    await openForm(tester);

    for (final text in ['Before the exam', 'I will fail']) {
      expect(
        find.descendant(of: find.byType(TextField), matching: find.text(text)),
        findsNothing,
      );
    }
  });

  // PO-003
  testWidgets('no action question, switch or choice boxes', (tester) async {
    await openForm(tester);

    expect(find.textContaining('forced into this situation'), findsNothing);
    expect(find.byType(Switch), findsNothing);
    expect(find.text('Partly'), findsNothing);
    expect(find.byType(TextField), findsNWidgets(3));
  });

  // PO-004
  testWidgets('saving an empty form creates an empty Predict the outcome', (
    tester,
  ) async {
    final app = await openForm(tester);

    await tapSave(app);

    final saved = await stored(app);
    expect(saved, isNotNull);
    expect(saved!.worst, isEmpty);
    expect(saved.best, isEmpty);
    expect(saved.likely, isEmpty);
    expect(
      app.router.routerDelegate.currentConfiguration.last.matchedLocation,
      '$_formPath/$thoughtId',
    );
    expect(find.text('Not written yet'), findsNWidgets(3));
  });

  // PO-005
  testWidgets('one part alone is saved with the others empty', (tester) async {
    final app = await openForm(tester);
    await type(tester, 'Worst', '  I freeze  ');

    await tapSave(app);

    final saved = await stored(app);
    expect(saved!.worst, 'I freeze');
    expect(saved.best, isEmpty);
    expect(saved.likely, isEmpty);
  });

  // PO-014
  testWidgets('the first save gives the thought a Predict the outcome', (
    tester,
  ) async {
    final app = await openForm(tester);
    expect(await stored(app), isNull);
    await type(tester, 'Worst', 'I freeze');

    await tapSave(app);

    expect(await stored(app), isNotNull);
    expect(await recordCount(app), 1);
  });

  // PO-015
  testWidgets('reopening shows the three saved answers', (tester) async {
    await openForm(
      tester,
      saved: const PredictOutcomeAnswers(
        worst: 'I freeze',
        best: 'It is fun',
        likely: 'Awkward then fine',
      ),
    );

    for (final text in ['I freeze', 'It is fun', 'Awkward then fine']) {
      expect(find.text(text), findsOneWidget);
    }
  });

  // PO-016
  testWidgets('saving again changes the same record', (tester) async {
    final app = await openForm(
      tester,
      saved: const PredictOutcomeAnswers(worst: 'I freeze', best: 'Fun'),
    );
    await type(tester, 'Worst', 'I pause briefly');

    await tapSave(app);

    final saved = await stored(app);
    expect(saved!.worst, 'I pause briefly');
    expect(saved.best, 'Fun');
    expect(await recordCount(app), 1);
  });

  // PO-017
  testWidgets('leaving after changes keeps the saved Predict the outcome', (
    tester,
  ) async {
    final app = await openForm(
      tester,
      saved: const PredictOutcomeAnswers(worst: 'I freeze'),
    );
    await type(tester, 'Worst', 'Something else entirely');

    app.router.go('/thoughts/$thoughtId');
    await app.settle();

    expect((await stored(app))!.worst, 'I freeze');
  });

  // PO-018
  testWidgets('deleting the thought deletes its Predict the outcome', (
    tester,
  ) async {
    final app = await openForm(
      tester,
      saved: const PredictOutcomeAnswers(worst: 'I freeze'),
    );

    await tester.runAsync(() => app.db.thoughtsDao.deleteThought(thoughtId));

    expect(await recordCount(app), 0);
  });

  // PO-019
  testWidgets(
    'first save from Not yet attempted opens view and Back returns to detail',
    (tester) async {
      final app = await openForm(tester);
      app.router.go('/thoughts/$thoughtId');
      await app.settle();
      await tester.tap(find.textContaining('Not yet attempted'));
      await app.settle();
      await tester.tap(find.text('Predict the outcome'));
      await app.settle();

      await type(tester, 'Likely'.replaceFirst('Likely', 'Most likely'), 'Fine');
      await tapSave(app);

      expect(
        app.router.routerDelegate.currentConfiguration.last.matchedLocation,
        '$_formPath/$thoughtId',
      );
      expect(find.text('Fine'), findsOneWidget);
      expect(find.text('Save'), findsNothing);

      app.router.pop();
      await app.settle();
      expect(
        app.router.routerDelegate.currentConfiguration.last.matchedLocation,
        '/thoughts/$thoughtId',
      );
    },
  );

  // PO-020
  testWidgets('saving an edit from view returns to view with updated answer', (
    tester,
  ) async {
    final app = await openForm(
      tester,
      saved: const PredictOutcomeAnswers(worst: 'Old worst'),
    );
    app.router.go('/thoughts/$thoughtId');
    await app.settle();
    await tester.tap(find.text('Predict the outcome'));
    await app.settle();
    await tester.tap(find.byTooltip('Edit Predict the outcome'));
    await app.settle();

    await type(tester, 'Worst', 'New worst');
    await tapSave(app);

    expect(
      app.router.routerDelegate.currentConfiguration.last.matchedLocation,
      '$_formPath/$thoughtId',
    );
    expect(find.text('New worst'), findsOneWidget);
    expect(find.text('Save'), findsNothing);
  });
}
