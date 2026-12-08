import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/exercises/logic/detective_answers.dart';
import 'package:lumi_cbt/features/exercises/logic/exercise_keys.dart';
import 'package:lumi_cbt/features/exercises/widgets/exercise_card.dart';
import 'package:material_ui/material_ui.dart';

import '../helpers/thoughts_test_app.dart';

import 'package:lumi_cbt/db/tables/thoughts.dart' show ThoughtPriority;

void main() {
  // EL-003, EL-005, DE-004, ES-001, ES-022
  testWidgets(
    'Exercises, Detective, Start, choose a thought, save, dismiss, Thoughts',
    (tester) async {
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

      // Exercises tab, Detective card, intro, Start.
      await tester.tap(
        find.descendant(
          of: find.byType(NavigationBar),
          matching: find.text('Exercises'),
        ),
      );
      await app.settle();
      await tester.tap(find.widgetWithText(ExerciseCard, 'Detective'));
      await app.settle();
      await tester.tap(find.text('Start'));
      await app.settle();

      // Choose the thought from the dropdown.
      await tester.tap(find.byType(DropdownMenu<int>));
      await app.settle();
      await tester.tap(find.text('I will fail'));
      await app.settle();
      expect(
        app.router.routerDelegate.currentConfiguration.last.matchedLocation,
        '/exercises/detective/thought/$thoughtId',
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
      expect(find.text('Saved'), findsOneWidget);

      // Dismiss the sheet: the Exercises list opens.
      await tester.tapAt(const Offset(500, 20));
      await app.settle();
      expect(find.text('Saved'), findsNothing);
      expect(
        app.router.routerDelegate.currentConfiguration.last.matchedLocation,
        '/exercises',
      );
      expect(find.byType(ExerciseCard), findsWidgets);

      // The Detective was stored for that thought.
      final json = await tester.runAsync(
        () => app.db.exerciseRecordsDao
            .watchRecord(thoughtId, ExerciseKeys.detective)
            .first,
      );
      final saved = DetectiveAnswers.fromJson(json);
      expect(saved.disproveClues, ['I passed the last one']);
      expect(saved.statement, 'I have passed before, so I can cope');
    },
  );
}
