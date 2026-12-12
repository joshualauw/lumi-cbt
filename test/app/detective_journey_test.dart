import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/tables/thoughts.dart' show ThoughtPriority;
import 'package:lumi_cbt/features/exercises/logic/detective_answers.dart';
import 'package:lumi_cbt/features/exercises/logic/exercise_keys.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/thoughts_test_app.dart';

void main() {
  // TD-057, TD-058, TD-061, TD-080, DE-041
  testWidgets('Thoughts, thought detail, Detective edit, save, view, Back', (
    tester,
  ) async {
    tester.view.physicalSize = const Size(1000, 2400);
    tester.view.devicePixelRatio = 1;
    addTearDown(tester.view.reset);

    late int thoughtId;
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

    // Thoughts tab -> tap thought -> expand Not yet attempted -> tap Detective.
    await tester.tap(
      find.descendant(
        of: find.byType(NavigationBar),
        matching: find.text('Thoughts'),
      ),
    );
    await app.settle();
    await tester.tap(find.text('I will fail'));
    await app.settle();
    await tester.tap(find.text('Not yet attempted (5)'));
    await app.settle();
    await tester.tap(find.text('Detective'));
    await app.settle();
    expect(
      app.router.routerDelegate.currentConfiguration.last.matchedLocation,
      '/exercises/detective/thought/$thoughtId/edit',
    );

    // Write a clue and the realistic thought, then save.
    await tester.enterText(
      find.widgetWithText(TextField, 'Clues that disprove it, clue 1'),
      'I passed the last one',
    );
    await tester.enterText(
      find.widgetWithText(TextField, 'Realistic thought'),
      'I have passed before, so I can cope',
    );
    await tester.ensureVisible(find.text('Save'));
    await tester.tap(find.text('Save'));
    await app.settle();

    // Lands straight on Detective view screen (no SavedSheet).
    expect(
      app.router.routerDelegate.currentConfiguration.last.matchedLocation,
      '/exercises/detective/thought/$thoughtId',
    );
    expect(find.text('I passed the last one'), findsOneWidget);
    expect(find.text('I have passed before, so I can cope'), findsOneWidget);
    expect(find.text('Save'), findsNothing);

    // Back from view returns to thought detail with the new Detective card.
    app.router.pop();
    await app.settle();
    expect(
      app.router.routerDelegate.currentConfiguration.last.matchedLocation,
      '/thoughts/$thoughtId',
    );
    expect(find.text('2/3 done'), findsOneWidget);

    // The Detective was stored for that thought.
    final json = await tester.runAsync(
      () => app.db.exerciseRecordsDao
          .watchRecord(thoughtId, ExerciseKeys.detective)
          .first,
    );
    final saved = DetectiveAnswers.fromJson(json);
    expect(saved.disproveClues, ['I passed the last one']);
    expect(saved.statement, 'I have passed before, so I can cope');
  });
}
