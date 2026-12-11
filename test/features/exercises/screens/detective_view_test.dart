import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/tables/thoughts.dart' show ThoughtPriority;
import 'package:lumi_cbt/features/exercises/logic/detective_answers.dart';
import 'package:lumi_cbt/features/exercises/logic/exercise_keys.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/thoughts_test_app.dart';

void main() {
  late int thoughtId;

  Future<ThoughtsTestApp> openView(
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
    app.router.go('/thoughts/$thoughtId');
    await app.settle();
    app.router.push('/exercises/detective/thought/$thoughtId');
    await app.settle();
    return app;
  }

  // DE-035
  testWidgets('app bar shows title, Info, Edit, Delete in order', (
    tester,
  ) async {
    await openView(
      tester,
      saved: const DetectiveAnswers(statement: 'I can handle it'),
    );

    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text('Detective'),
      ),
      findsOneWidget,
    );
    final info = find.byTooltip('About Detective');
    final edit = find.byTooltip('Edit Detective');
    final delete = find.byTooltip('Delete Detective');
    expect(info, findsOneWidget);
    expect(edit, findsOneWidget);
    expect(delete, findsOneWidget);
    expect(tester.getTopLeft(info).dx, lessThan(tester.getTopLeft(edit).dx));
    expect(tester.getTopLeft(edit).dx, lessThan(tester.getTopLeft(delete).dx));
  });

  // DE-036
  testWidgets('shows thought, clue lists in order, and statement read-only', (
    tester,
  ) async {
    await openView(
      tester,
      saved: const DetectiveAnswers(
        trueClues: ['I blanked once'],
        disproveClues: ['I passed before', 'I studied all week'],
        statement: 'I can get through this',
      ),
    );

    expect(find.text('Before the exam'), findsOneWidget);
    expect(find.text('I will fail'), findsOneWidget);
    expect(find.text('I blanked once'), findsOneWidget);
    expect(find.text('I passed before'), findsOneWidget);
    expect(find.text('I studied all week'), findsOneWidget);
    expect(
      tester.getTopLeft(find.text('I passed before')).dy,
      lessThan(tester.getTopLeft(find.text('I studied all week')).dy),
    );
    expect(find.text('I can get through this'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
  });

  // DE-037
  testWidgets('keeps empty clue list visible with muted None written yet', (
    tester,
  ) async {
    await openView(
      tester,
      saved: const DetectiveAnswers(
        disproveClues: ['I passed before'],
        statement: 'I can cope',
      ),
    );

    expect(find.text('Clues that make it feel true'), findsOneWidget);
    expect(find.text('None written yet'), findsOneWidget);
    expect(find.text('I passed before'), findsOneWidget);
    expect(find.text('I can cope'), findsOneWidget);
  });

  // DE-038
  testWidgets('shows muted placeholders for an empty saved record', (
    tester,
  ) async {
    await openView(tester, saved: DetectiveAnswers.empty);

    expect(find.text('None written yet'), findsNWidgets(2));
    expect(find.text('Not written yet'), findsOneWidget);
  });

  // DE-039
  testWidgets('tapping Edit opens prefilled form', (tester) async {
    final app = await openView(
      tester,
      saved: const DetectiveAnswers(
        disproveClues: ['I passed before'],
        statement: 'I can cope',
      ),
    );

    await tester.tap(find.byTooltip('Edit Detective'));
    await app.settle();

    expect(
      app.router.routerDelegate.currentConfiguration.last.matchedLocation,
      '/exercises/detective/thought/$thoughtId/edit',
    );
    expect(find.text('I passed before'), findsOneWidget);
    expect(find.text('I can cope'), findsOneWidget);
    expect(find.text('Save'), findsOneWidget);
  });

  // DE-040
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
