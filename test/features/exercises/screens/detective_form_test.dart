import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/exercises/logic/detective_answers.dart';
import 'package:lumi_cbt/features/exercises/logic/exercise_keys.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/thoughts_test_app.dart';

import 'package:lumi_cbt/db/tables/thoughts.dart' show ThoughtPriority;

const _trueTitle = 'Clues that make it feel true';
const _disproveTitle = 'Clues that disprove it';
const _statementLabel = 'Realistic thought';

void main() {
  late int thoughtId;

  Future<ThoughtsTestApp> openForm(
    WidgetTester tester, {
    DetectiveAnswers? saved,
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
          exercise: ExerciseKeys.detective,
          answers: saved.toJson(),
          now: 2000,
        ),
      );
    }
    app.router.go('/exercises/detective/thought/$thoughtId/edit');
    await app.settle();
    return app;
  }

  Future<DetectiveAnswers?> stored(ThoughtsTestApp app) async {
    final json = await app.tester.runAsync(
      () => app.db.exerciseRecordsDao
          .watchRecord(thoughtId, ExerciseKeys.detective)
          .first,
    );
    return json == null ? null : DetectiveAnswers.fromJson(json);
  }

  Future<int> recordCount(ThoughtsTestApp app) async {
    final rows = await app.tester.runAsync(
      () => app.db.select(app.db.exerciseRecords).get(),
    );
    return rows!.length;
  }

  Finder field(String label) => find.widgetWithText(TextField, label);

  Future<void> tapSave(ThoughtsTestApp app) async {
    await app.tester.ensureVisible(find.text('Save'));
    await app.tester.tap(find.text('Save'));
    await app.settle();
  }

  // DE-005
  testWidgets('the form shows the thought and all three parts', (tester) async {
    await openForm(tester);

    expect(find.text('Before the exam'), findsOneWidget);
    expect(find.text('I will fail'), findsOneWidget);
    expect(find.text(_trueTitle), findsOneWidget);
    expect(find.text(_disproveTitle), findsOneWidget);
    expect(find.text('A realistic thought'), findsOneWidget);
    expect(field(_statementLabel), findsOneWidget);
  });

  // DE-006
  testWidgets('the thought text is not in an editable field', (tester) async {
    await openForm(tester);

    for (final text in ['Before the exam', 'I will fail']) {
      expect(
        find.descendant(of: find.byType(TextField), matching: find.text(text)),
        findsNothing,
      );
    }
  });

  // DE-007, DE-008
  testWidgets('a clue can be added to and removed from each list', (
    tester,
  ) async {
    await openForm(tester);
    expect(find.byType(TextField), findsNWidgets(3));

    await tester.tap(find.text('Add a clue').first);
    await tester.pump();
    expect(find.byType(TextField), findsNWidgets(4));
    expect(field('$_trueTitle, clue 2'), findsOneWidget);

    await tester.tap(find.text('Add a clue').last);
    await tester.pump();
    expect(find.byType(TextField), findsNWidgets(5));
    expect(field('$_disproveTitle, clue 2'), findsOneWidget);

    await tester.tap(find.byTooltip('Remove clue 2 from $_trueTitle'));
    await tester.pump();
    await tester.tap(find.byTooltip('Remove clue 2 from $_disproveTitle'));
    await tester.pump();
    expect(find.byType(TextField), findsNWidgets(3));
  });

  // DE-029
  testWidgets('saving an empty form creates an empty Detective', (
    tester,
  ) async {
    final app = await openForm(tester);

    await tapSave(app);

    final saved = await stored(app);
    expect(saved, isNotNull);
    expect(saved!.statement, isEmpty);
    expect(saved.trueClues, isEmpty);
    expect(saved.disproveClues, isEmpty);
    expect(
      app.router.routerDelegate.currentConfiguration.last.matchedLocation,
      '/exercises/detective/thought/$thoughtId',
    );
    expect(find.text('None written yet'), findsNWidgets(2));
    expect(find.text('Not written yet'), findsOneWidget);
  });

  // DE-030
  testWidgets('clues without a statement are saved', (tester) async {
    final app = await openForm(tester);
    await tester.enterText(field('$_trueTitle, clue 1'), 'No one replied');

    await tapSave(app);

    final saved = await stored(app);
    expect(saved!.trueClues, ['No one replied']);
    expect(saved.statement, isEmpty);
  });

  // DE-031
  testWidgets('a statement of only spaces is saved as empty', (tester) async {
    final app = await openForm(tester);
    await tester.enterText(field(_statementLabel), '   ');

    await tapSave(app);

    expect((await stored(app))!.statement, isEmpty);
  });

  // DE-010, DE-012
  testWidgets('saving with only a statement creates the Detective', (
    tester,
  ) async {
    final app = await openForm(tester);
    await tester.enterText(field(_statementLabel), 'I have passed before');

    await tapSave(app);

    final saved = await stored(app);
    expect(saved, isNotNull);
    expect(saved!.statement, 'I have passed before');
    expect(saved.trueClues, isEmpty);
    expect(saved.disproveClues, isEmpty);
    expect(await recordCount(app), 1);
  });

  // DE-011
  testWidgets('a blank clue is not stored', (tester) async {
    final app = await openForm(tester);
    await tester.enterText(field('$_disproveTitle, clue 1'), 'I passed before');
    await tester.tap(find.text('Add a clue').last);
    await tester.pump();
    await tester.enterText(field(_statementLabel), 'It could go fine');

    await tapSave(app);

    final saved = await stored(app);
    expect(saved!.disproveClues, ['I passed before']);
  });

  // DE-013
  testWidgets('reopening shows the saved clues and statement', (tester) async {
    await openForm(
      tester,
      saved: const DetectiveAnswers(
        trueClues: ['I blanked last time'],
        disproveClues: ['I passed before', 'I studied'],
        statement: 'It could go fine',
      ),
    );

    expect(find.text('I blanked last time'), findsOneWidget);
    expect(find.text('I passed before'), findsOneWidget);
    expect(find.text('I studied'), findsOneWidget);
    expect(find.text('It could go fine'), findsOneWidget);
  });

  // DE-014
  testWidgets('saving again changes the same record', (tester) async {
    final app = await openForm(
      tester,
      saved: const DetectiveAnswers(
        disproveClues: ['I passed before'],
        statement: 'It could go fine',
      ),
    );
    await tester.enterText(field(_statementLabel), 'I can handle it');
    await tester.enterText(field('$_trueTitle, clue 1'), 'I blanked last time');

    await tapSave(app);

    final saved = await stored(app);
    expect(saved!.statement, 'I can handle it');
    expect(saved.trueClues, ['I blanked last time']);
    expect(saved.disproveClues, ['I passed before']);
    expect(await recordCount(app), 1);
  });

  // DE-015
  testWidgets('leaving after typing leaves the saved Detective alone', (
    tester,
  ) async {
    final app = await openForm(
      tester,
      saved: const DetectiveAnswers(statement: 'It could go fine'),
    );
    await tester.enterText(field(_statementLabel), 'Something else entirely');

    app.router.go('/thoughts/$thoughtId');
    await app.settle();

    final saved = await stored(app);
    expect(saved!.statement, 'It could go fine');
  });

  // DE-041
  testWidgets(
    'first save from Not yet attempted opens view and Back returns to detail',
    (tester) async {
      final app = await openForm(tester);
      app.router.go('/thoughts/$thoughtId');
      await app.settle();
      await tester.tap(find.textContaining('Not yet attempted'));
      await app.settle();
      await tester.tap(find.text('Detective'));
      await app.settle();

      await tester.enterText(
        field('$_disproveTitle, clue 1'),
        'I passed before',
      );
      await tester.enterText(field(_statementLabel), 'I can cope');
      await tapSave(app);

      expect(
        app.router.routerDelegate.currentConfiguration.last.matchedLocation,
        '/exercises/detective/thought/$thoughtId',
      );
      expect(find.text('I passed before'), findsOneWidget);
      expect(find.text('I can cope'), findsOneWidget);
      expect(find.text('Save'), findsNothing);

      app.router.pop();
      await app.settle();
      expect(
        app.router.routerDelegate.currentConfiguration.last.matchedLocation,
        '/thoughts/$thoughtId',
      );
    },
  );

  // DE-042
  testWidgets('saving an edit from view returns to view with updated answer', (
    tester,
  ) async {
    final app = await openForm(
      tester,
      saved: const DetectiveAnswers(statement: 'Old thought'),
    );
    app.router.go('/thoughts/$thoughtId');
    await app.settle();
    await tester.tap(find.text('Detective'));
    await app.settle();
    await tester.tap(find.byTooltip('Edit Detective'));
    await app.settle();

    await tester.enterText(field(_statementLabel), 'Updated thought');
    await tapSave(app);

    expect(
      app.router.routerDelegate.currentConfiguration.last.matchedLocation,
      '/exercises/detective/thought/$thoughtId',
    );
    expect(find.text('Updated thought'), findsOneWidget);
    expect(find.text('Save'), findsNothing);
  });
}
