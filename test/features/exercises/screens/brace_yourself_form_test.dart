import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/tables/thoughts.dart' show ThoughtPriority;
import 'package:lumi_cbt/features/exercises/logic/brace_yourself_answers.dart';
import 'package:lumi_cbt/features/exercises/logic/exercise_keys.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/thoughts_test_app.dart';

const _formPath = '/exercises/brace-yourself/thought';

void main() {
  late int thoughtId;

  Future<ThoughtsTestApp> openForm(
    WidgetTester tester, {
    BraceYourselfAnswers? saved,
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
          exercise: ExerciseKeys.braceYourself,
          answers: saved.toJson(),
          now: 2000,
        ),
      );
    }
    app.router.go('$_formPath/$thoughtId/edit');
    await app.settle();
    return app;
  }

  Future<BraceYourselfAnswers?> stored(ThoughtsTestApp app) async {
    final json = await app.tester.runAsync(
      () => app.db.exerciseRecordsDao
          .watchRecord(thoughtId, ExerciseKeys.braceYourself)
          .first,
    );
    return json == null ? null : BraceYourselfAnswers.fromJson(json);
  }

  Future<int> recordCount(ThoughtsTestApp app) async {
    final rows = await app.tester.runAsync(
      () => app.db.select(app.db.exerciseRecords).get(),
    );
    return rows!.length;
  }

  Finder field(String label, [int index = 0]) =>
      find.widgetWithText(TextField, label).at(index);

  Future<void> type(
    WidgetTester tester,
    String label,
    String text, {
    int index = 0,
  }) async {
    final target = field(label, index);
    await tester.ensureVisible(target);
    await tester.enterText(target, text);
    await tester.pump();
  }

  Future<void> tapSave(ThoughtsTestApp app) async {
    await app.tester.ensureVisible(find.text('Save'));
    await app.tester.tap(find.text('Save'));
    await app.settle();
  }

  // BY-001
  testWidgets(
    'the form shows the thought, action question, and one solution card',
    (tester) async {
      await openForm(tester);

      expect(find.text('Before the exam'), findsOneWidget);
      expect(find.text('I will fail'), findsOneWidget);
      final actionQuestion =
          'What will you do if you are forced into this situation again?';
      expect(find.text(actionQuestion), findsOneWidget);
      expect(find.text('Possible solutions'), findsOneWidget);
      expect(find.text('Solution 1'), findsOneWidget);
      expect(find.text('Add a solution'), findsOneWidget);

      expect(
        tester.getTopLeft(find.text(actionQuestion)).dy,
        greaterThan(tester.getTopLeft(find.text('I will fail')).dy),
      );
      expect(
        tester.getTopLeft(find.text('Possible solutions')).dy,
        greaterThan(tester.getTopLeft(find.text(actionQuestion)).dy),
      );
      for (final label in ['Action', 'Solution', 'Pros', 'Cons']) {
        final box = tester.widget<TextField>(field(label));
        expect(box.controller!.text, isEmpty, reason: label);
      }
    },
  );

  // BY-002
  testWidgets('the thought text is not in an editable field', (tester) async {
    await openForm(tester);

    for (final text in ['Before the exam', 'I will fail']) {
      expect(
        find.descendant(of: find.byType(TextField), matching: find.text(text)),
        findsNothing,
      );
    }
  });

  // BY-003
  testWidgets('a hint under the action question suggests something small', (
    tester,
  ) async {
    await openForm(tester);

    final hint = find.text('Something small you could do or tell yourself.');
    expect(hint, findsOneWidget);
    expect(
      tester.getTopLeft(hint).dy,
      greaterThan(
        tester
            .getTopLeft(
              find.text(
                'What will you do if you are forced into this situation again?',
              ),
            )
            .dy,
      ),
    );
    expect(
      tester.getTopLeft(hint).dy,
      lessThan(tester.getTopLeft(find.text('Possible solutions')).dy),
    );
  });

  // BY-004
  testWidgets('no outcome questions, switch or choice boxes', (tester) async {
    await openForm(tester);

    expect(
      find.text('What is the worst thing that could happen?'),
      findsNothing,
    );
    expect(find.text('What is the best thing that could happen?'), findsNothing);
    expect(find.text('What is most likely to happen?'), findsNothing);
    expect(find.byType(Switch), findsNothing);
    expect(find.text('Partly'), findsNothing);
    expect(find.byType(TextField), findsNWidgets(4));
  });

  // BY-030, BY-031
  testWidgets('user can add and remove solution cards', (tester) async {
    await openForm(tester);

    await tester.tap(find.text('Add a solution'));
    await tester.pump();
    expect(find.text('Solution 1'), findsOneWidget);
    expect(find.text('Solution 2'), findsOneWidget);
    expect(find.byType(TextField), findsNWidgets(7));

    await type(tester, 'Solution', 'Second option', index: 1);
    await tester.tap(find.byTooltip('Remove solution 1'));
    await tester.pump();

    expect(find.text('Solution 1'), findsOneWidget);
    expect(find.text('Solution 2'), findsNothing);
    expect(find.text('Second option'), findsOneWidget);
  });

  // BY-005
  testWidgets('saving an empty form creates an empty Brace yourself', (
    tester,
  ) async {
    final app = await openForm(tester);

    await tapSave(app);

    final saved = await stored(app);
    expect(saved, isNotNull);
    expect(saved!.action, isEmpty);
    expect(saved.solutions, isEmpty);
    expect(
      app.router.routerDelegate.currentConfiguration.last.matchedLocation,
      '$_formPath/$thoughtId',
    );
    expect(find.text('Not written yet'), findsOneWidget);
    expect(find.text('None written yet'), findsOneWidget);
  });

  // BY-006
  testWidgets('action alone is saved with no solutions', (tester) async {
    final app = await openForm(tester);
    await type(tester, 'Action', '  Breathe and stay  ');

    await tapSave(app);

    final saved = await stored(app);
    expect(saved!.action, 'Breathe and stay');
    expect(saved.solutions, isEmpty);
  });

  // BY-009
  testWidgets('the first save gives the thought a Brace yourself', (
    tester,
  ) async {
    final app = await openForm(tester);
    expect(await stored(app), isNull);
    await type(tester, 'Action', 'Breathe and stay');

    await tapSave(app);

    expect(await stored(app), isNotNull);
    expect(await recordCount(app), 1);
  });

  // BY-010
  testWidgets('reopening shows saved action and solution cards', (
    tester,
  ) async {
    await openForm(
      tester,
      saved: const BraceYourselfAnswers(
        action: 'Breathe',
        solutions: [
          BraceSolution(
            solution: 'Dry run',
            pros: 'Feels calmer',
            cons: 'Takes time',
          ),
        ],
      ),
    );

    for (final text in ['Breathe', 'Dry run', 'Feels calmer', 'Takes time']) {
      expect(find.text(text), findsOneWidget);
    }
  });

  // BY-011
  testWidgets('saving again changes the same record', (tester) async {
    final app = await openForm(
      tester,
      saved: const BraceYourselfAnswers(
        action: 'Breathe',
        solutions: [BraceSolution(solution: 'Dry run')],
      ),
    );
    await type(tester, 'Action', 'Leave early');

    await tapSave(app);

    final saved = await stored(app);
    expect(saved!.action, 'Leave early');
    expect(saved.solutions.single.solution, 'Dry run');
    expect(await recordCount(app), 1);
  });

  // BY-012
  testWidgets('leaving after changes keeps the saved Brace yourself', (
    tester,
  ) async {
    final app = await openForm(
      tester,
      saved: const BraceYourselfAnswers(action: 'Breathe'),
    );
    await type(tester, 'Action', 'Something else entirely');

    app.router.go('/thoughts/$thoughtId');
    await app.settle();

    expect((await stored(app))!.action, 'Breathe');
  });

  // BY-013
  testWidgets('deleting the thought deletes its Brace yourself', (
    tester,
  ) async {
    final app = await openForm(
      tester,
      saved: const BraceYourselfAnswers(action: 'Breathe'),
    );

    await tester.runAsync(() => app.db.thoughtsDao.deleteThought(thoughtId));

    expect(await recordCount(app), 0);
  });

  // BY-028
  testWidgets(
    'first save from Not yet attempted opens view and Back returns to detail',
    (tester) async {
      final app = await openForm(tester);
      app.router.go('/thoughts/$thoughtId');
      await app.settle();
      await tester.tap(find.textContaining('Not yet attempted'));
      await app.settle();
      await tester.tap(find.text('Brace yourself'));
      await app.settle();

      await type(tester, 'Action', 'Breathe');
      await tapSave(app);

      expect(
        app.router.routerDelegate.currentConfiguration.last.matchedLocation,
        '$_formPath/$thoughtId',
      );
      expect(find.text('Breathe'), findsOneWidget);
      expect(find.text('Save'), findsNothing);

      app.router.pop();
      await app.settle();
      expect(
        app.router.routerDelegate.currentConfiguration.last.matchedLocation,
        '/thoughts/$thoughtId',
      );
    },
  );

  // BY-029
  testWidgets('saving an edit from view returns to view with updated answer', (
    tester,
  ) async {
    final app = await openForm(
      tester,
      saved: const BraceYourselfAnswers(action: 'Old action'),
    );
    app.router.go('/thoughts/$thoughtId');
    await app.settle();
    await tester.tap(find.text('Brace yourself'));
    await app.settle();
    await tester.tap(find.byTooltip('Edit Brace yourself'));
    await app.settle();

    await type(tester, 'Action', 'New action');
    await tapSave(app);

    expect(
      app.router.routerDelegate.currentConfiguration.last.matchedLocation,
      '$_formPath/$thoughtId',
    );
    expect(find.text('New action'), findsOneWidget);
    expect(find.text('Save'), findsNothing);
  });
}
