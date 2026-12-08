import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/tables/thoughts.dart' show ThoughtPriority;
import 'package:lumi_cbt/features/exercises/logic/exercise_keys.dart';
import 'package:lumi_cbt/features/exercises/logic/predict_and_test_answers.dart';
import 'package:lumi_cbt/features/exercises/screens/exercise_pick_screen.dart';
import 'package:lumi_cbt/theme/app_theme.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/thoughts_test_app.dart';

const _formPath = '/exercises/predict-and-test/thought';

void main() {
  late int thoughtId;

  Future<ThoughtsTestApp> openForm(
    WidgetTester tester, {
    PredictAndTestAnswers? saved,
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
          exercise: ExerciseKeys.predictAndTest,
          answers: saved.toJson(),
          now: 2000,
        ),
      );
    }
    app.router.go('$_formPath/$thoughtId');
    await app.settle();
    return app;
  }

  Future<PredictAndTestAnswers?> stored(ThoughtsTestApp app) async {
    final json = await app.tester.runAsync(
      () => app.db.exerciseRecordsDao
          .watchRecord(thoughtId, ExerciseKeys.predictAndTest)
          .first,
    );
    return json == null ? null : PredictAndTestAnswers.fromJson(json);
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

  Future<void> toggleSwitch(WidgetTester tester) async {
    await tester.ensureVisible(find.text('I tested it'));
    await tester.tap(find.text('I tested it'));
    await tester.pump();
  }

  Future<void> tapSave(ThoughtsTestApp app) async {
    await app.tester.ensureVisible(find.text('Save'));
    await app.tester.tap(find.text('Save'));
    await app.settle();
  }

  Future<void> fillRequired(WidgetTester tester) async {
    await type(tester, 'Test plan', 'Ask the teacher');
    await type(tester, 'Prediction', 'She will say no');
  }

  bool switchOn(WidgetTester tester) =>
      tester.widget<Switch>(find.byType(Switch)).value;

  Color borderOf(WidgetTester tester, String label) {
    final box = find.ancestor(
      of: find.text(label),
      matching: find.byType(Container),
    );
    final decoration = tester.widget<Container>(box.first).decoration!;
    return ((decoration as BoxDecoration).border! as Border).top.color;
  }

  // PA-001
  testWidgets('the form shows the thought, two texts and the switch, off', (
    tester,
  ) async {
    await openForm(tester);

    expect(find.text('Before the exam'), findsOneWidget);
    expect(find.text('I will fail'), findsOneWidget);
    expect(find.text('What could you do to test this?'), findsOneWidget);
    expect(find.text('What do you think will happen?'), findsOneWidget);
    expect(field('Test plan'), findsOneWidget);
    expect(field('Prediction'), findsOneWidget);
    expect(find.text('I tested it'), findsOneWidget);
    expect(switchOn(tester), isFalse);
    expect(
      tester.getSize(find.byType(SwitchListTile)).height,
      greaterThanOrEqualTo(48),
    );
  });

  // PA-002
  testWidgets('the thought text is not in an editable field', (tester) async {
    await openForm(tester);

    for (final text in ['Before the exam', 'I will fail']) {
      expect(
        find.descendant(of: find.byType(TextField), matching: find.text(text)),
        findsNothing,
      );
    }
  });

  // PA-003
  testWidgets('a hint asks for something small and safe', (tester) async {
    await openForm(tester);

    expect(find.textContaining('small and safe'), findsOneWidget);
    expect(find.textContaining('therapist'), findsOneWidget);
  });

  // PA-004
  testWidgets('no result field is shown at first', (tester) async {
    await openForm(tester);

    expect(find.text('What actually happened?'), findsNothing);
    expect(field('What happened'), findsNothing);
    expect(find.text('Was your prediction right?'), findsNothing);
  });

  // PA-005
  testWidgets('saving without a plan writes nothing and says why', (
    tester,
  ) async {
    final app = await openForm(tester);
    await type(tester, 'Prediction', 'She will say no');

    await tapSave(app);

    expect(find.text(predictPlanRequired), findsOneWidget);
    expect(find.text(predictPredictionRequired), findsNothing);
    expect(await stored(app), isNull);
    expect(find.text('Saved'), findsNothing);

    await type(tester, 'Test plan', 'a');
    expect(find.text(predictPlanRequired), findsNothing);
  });

  // PA-006
  testWidgets('saving without a prediction writes nothing and says why', (
    tester,
  ) async {
    final app = await openForm(tester);
    await type(tester, 'Test plan', 'Ask the teacher');

    await tapSave(app);

    expect(find.text(predictPredictionRequired), findsOneWidget);
    expect(find.text(predictPlanRequired), findsNothing);
    expect(await stored(app), isNull);
  });

  // PA-007
  testWidgets('a field of only spaces counts as empty', (tester) async {
    final app = await openForm(tester);
    await type(tester, 'Test plan', '    ');
    await type(tester, 'Prediction', ' \n ');

    await tapSave(app);

    expect(find.text(predictPlanRequired), findsOneWidget);
    expect(find.text(predictPredictionRequired), findsOneWidget);
    expect(await stored(app), isNull);
  });

  // PA-008
  testWidgets('plan and prediction alone are saved, trimmed', (tester) async {
    final app = await openForm(tester);
    await type(tester, 'Test plan', '  Ask the teacher ');
    await type(tester, 'Prediction', ' She will say no  ');

    await tapSave(app);

    final saved = await stored(app);
    expect(saved!.plan, 'Ask the teacher');
    expect(saved.prediction, 'She will say no');
    expect(saved.tested, isFalse);
    expect(saved.outcome, isEmpty);
  });

  // PA-009
  testWidgets('turning the switch on shows the result field and the boxes', (
    tester,
  ) async {
    await openForm(tester);

    await toggleSwitch(tester);

    expect(switchOn(tester), isTrue);
    expect(find.text('What actually happened?'), findsOneWidget);
    expect(field('What happened'), findsOneWidget);
    expect(find.text('Was your prediction right?'), findsOneWidget);
    final primary = buildAppTheme().colorScheme.primary;
    for (final label in ['As predicted', 'Partly', 'Not as predicted']) {
      expect(find.text(label), findsOneWidget);
      expect(borderOf(tester, label), isNot(primary));
    }
  });

  // PA-010
  testWidgets('turning the switch off hides them again', (tester) async {
    await openForm(tester);
    await toggleSwitch(tester);

    await toggleSwitch(tester);

    expect(find.text('What actually happened?'), findsNothing);
    expect(find.text('Was your prediction right?'), findsNothing);
    expect(find.text('Partly'), findsNothing);
  });

  // PA-011
  testWidgets('with the switch on, saving without a result says why', (
    tester,
  ) async {
    final app = await openForm(tester);
    await fillRequired(tester);
    await toggleSwitch(tester);

    await tapSave(app);

    expect(find.text(predictOutcomeRequired), findsOneWidget);
    expect(await stored(app), isNull);

    await type(tester, 'What happened', 'She said yes');
    expect(find.text(predictOutcomeRequired), findsNothing);
  });

  // PA-012
  testWidgets('the prediction question is optional', (tester) async {
    final app = await openForm(tester);
    await fillRequired(tester);
    await toggleSwitch(tester);
    await type(tester, 'What happened', 'She said yes');

    await tapSave(app);

    final saved = await stored(app);
    expect(saved!.tested, isTrue);
    expect(saved.outcome, 'She said yes');
    expect(saved.right, isNull);
  });

  // PA-013
  testWidgets('a chosen answer is saved with the result', (tester) async {
    final app = await openForm(tester);
    await fillRequired(tester);
    await toggleSwitch(tester);
    await type(tester, 'What happened', 'It was half and half');
    await tester.ensureVisible(find.text('Partly'));
    await tester.tap(find.text('Partly'));
    await tester.pump();
    expect(borderOf(tester, 'Partly'), buildAppTheme().colorScheme.primary);

    await tapSave(app);

    final saved = await stored(app);
    expect(saved!.right, PredictionRight.partly);
    expect(saved.outcome, 'It was half and half');
  });

  // PA-014
  testWidgets('a result typed before turning the switch off is not saved', (
    tester,
  ) async {
    final app = await openForm(tester);
    await fillRequired(tester);
    await toggleSwitch(tester);
    await type(tester, 'What happened', 'She said yes');
    await tester.ensureVisible(find.text('As predicted'));
    await tester.tap(find.text('As predicted'));
    await tester.pump();
    await toggleSwitch(tester);

    await tapSave(app);

    final saved = await stored(app);
    expect(saved!.tested, isFalse);
    expect(saved.outcome, isEmpty);
    expect(saved.right, isNull);
  });

  // PA-015
  testWidgets(
    'the typed result comes back when the switch is turned on again',
    (tester) async {
      await openForm(tester);
      await toggleSwitch(tester);
      await type(tester, 'What happened', 'She said yes');
      await tester.ensureVisible(find.text('Partly'));
      await tester.tap(find.text('Partly'));
      await tester.pump();

      await toggleSwitch(tester);
      await toggleSwitch(tester);

      expect(find.text('She said yes'), findsOneWidget);
      expect(borderOf(tester, 'Partly'), buildAppTheme().colorScheme.primary);
    },
  );

  // PA-016
  testWidgets('the first save gives the thought a Predict and test', (
    tester,
  ) async {
    final app = await openForm(tester);
    expect(await stored(app), isNull);
    await fillRequired(tester);

    await tapSave(app);

    expect(await stored(app), isNotNull);
    expect(await recordCount(app), 1);
  });

  // PA-017
  testWidgets('reopening shows the saved plan and prediction, switch off', (
    tester,
  ) async {
    await openForm(
      tester,
      saved: const PredictAndTestAnswers(plan: 'Ask', prediction: 'No'),
    );

    expect(find.text('Ask'), findsOneWidget);
    expect(find.text('No'), findsOneWidget);
    expect(switchOn(tester), isFalse);
    expect(find.text('What actually happened?'), findsNothing);
  });

  // PA-017
  testWidgets('reopening shows the switch on with the result as saved', (
    tester,
  ) async {
    await openForm(
      tester,
      saved: const PredictAndTestAnswers(
        plan: 'Ask',
        prediction: 'No',
        tested: true,
        outcome: 'She said yes',
        right: PredictionRight.notAsPredicted,
      ),
    );

    expect(switchOn(tester), isTrue);
    expect(find.text('She said yes'), findsOneWidget);
    expect(
      borderOf(tester, 'Not as predicted'),
      buildAppTheme().colorScheme.primary,
    );
  });

  // PA-018
  testWidgets('the result can be added later to the same record', (
    tester,
  ) async {
    final app = await openForm(
      tester,
      saved: const PredictAndTestAnswers(plan: 'Ask', prediction: 'No'),
    );
    await toggleSwitch(tester);
    await type(tester, 'What happened', 'She said yes');

    await tapSave(app);

    final saved = await stored(app);
    expect(saved!.plan, 'Ask');
    expect(saved.tested, isTrue);
    expect(saved.outcome, 'She said yes');
    expect(await recordCount(app), 1);
  });

  // PA-019
  testWidgets('saving again changes the same record', (tester) async {
    final app = await openForm(
      tester,
      saved: const PredictAndTestAnswers(plan: 'Ask', prediction: 'No'),
    );
    await type(tester, 'Test plan', 'Email instead');

    await tapSave(app);

    final saved = await stored(app);
    expect(saved!.plan, 'Email instead');
    expect(saved.prediction, 'No');
    expect(await recordCount(app), 1);
  });

  // PA-020
  testWidgets('leaving after changes keeps the saved Predict and test', (
    tester,
  ) async {
    final app = await openForm(
      tester,
      saved: const PredictAndTestAnswers(plan: 'Ask', prediction: 'No'),
    );
    await type(tester, 'Test plan', 'Something else entirely');
    await toggleSwitch(tester);

    app.router.go('/exercises');
    await app.settle();

    final saved = await stored(app);
    expect(saved!.plan, 'Ask');
    expect(saved.tested, isFalse);
  });

  // PA-021
  testWidgets('deleting the thought deletes its Predict and test', (
    tester,
  ) async {
    final app = await openForm(
      tester,
      saved: const PredictAndTestAnswers(plan: 'Ask', prediction: 'No'),
    );

    await tester.runAsync(() => app.db.thoughtsDao.deleteThought(thoughtId));

    expect(await recordCount(app), 0);
  });

  // PA-022
  group('the picker marks the thought Done', () {
    for (final (name, answers) in [
      (
        'with only a plan and a prediction',
        const PredictAndTestAnswers(plan: 'Ask', prediction: 'No'),
      ),
      (
        'with a result',
        const PredictAndTestAnswers(
          plan: 'Ask',
          prediction: 'No',
          tested: true,
          outcome: 'Yes',
        ),
      ),
    ]) {
      testWidgets(name, (tester) async {
        final app = await openForm(tester, saved: answers);
        app.router.go('/exercises/predict-and-test/pick');
        await app.settle();

        await tester.tap(find.byType(DropdownMenu<int>));
        await app.settle();

        expect(find.text(doneMark), findsOneWidget);
      });
    }
  });

  // ES-018
  testWidgets('saving shows the saved sheet with its own message', (
    tester,
  ) async {
    final app = await openForm(tester);
    await fillRequired(tester);

    await tapSave(app);

    expect(find.text('Saved'), findsOneWidget);
    expect(find.textContaining('planned and predicted'), findsOneWidget);
    expect(find.textContaining('the clues'), findsNothing);
    expect(find.widgetWithText(FilledButton, 'Go to thought'), findsOneWidget);

    await tester.tap(find.text('Explore other exercises'));
    await app.settle();
    expect(
      app.router.routerDelegate.currentConfiguration.last.matchedLocation,
      '/exercises',
    );
  });
}
