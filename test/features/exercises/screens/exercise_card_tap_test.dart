import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/tables/thoughts.dart' show ThoughtPriority;
import 'package:lumi_cbt/features/exercises/widgets/exercise_card.dart';
import 'package:lumi_cbt/features/exercises/widgets/exercise_catalog.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/thoughts_test_app.dart';

void main() {
  Future<ThoughtsTestApp> openExercises(
    WidgetTester tester, {
    bool withThought = true,
  }) async {
    final app = await ThoughtsTestApp.pump(
      tester,
      seed: withThought
          ? (dao) async {
              await dao.createThought(
                priority: ThoughtPriority.medium,
                situation: 'Before the exam',
                anxiousThought: 'I will fail',
                rating: 7,
                now: 1000,
              );
            }
          : null,
    );
    app.router.go('/exercises');
    await app.settle();
    return app;
  }

  String location(ThoughtsTestApp app) =>
      app.router.routerDelegate.currentConfiguration.last.matchedLocation;

  // EL-003, EL-014, EL-019, EL-024
  for (final exercise in exerciseCatalog) {
    testWidgets('the ${exercise.name} card opens its thought picker', (
      tester,
    ) async {
      final app = await openExercises(tester);

      await tester.tap(find.widgetWithText(ExerciseCard, exercise.name));
      await app.settle();

      expect(location(app), exercise.pickRoute);
      // The picker, not a page in between: no Start button, and the app bar
      // names the exercise.
      expect(find.text('Start'), findsNothing);
      expect(
        find.descendant(
          of: find.byType(AppBar),
          matching: find.text(exercise.name),
        ),
        findsOneWidget,
      );
      expect(find.byType(DropdownMenu<int>), findsOneWidget);
    });
  }

  // EL-028
  testWidgets('with no saved thoughts the picker shows the form to write one', (
    tester,
  ) async {
    final app = await openExercises(tester, withThought: false);

    await tester.tap(find.widgetWithText(ExerciseCard, 'Detective'));
    await app.settle();

    expect(location(app), detectiveExercise.pickRoute);
    expect(
      find.text('Write down the thought you want to work on.'),
      findsOneWidget,
    );
    expect(find.byType(DropdownMenu<int>), findsNothing);
  });

  // EL-029
  testWidgets('going back from the picker shows the cards again', (
    tester,
  ) async {
    final app = await openExercises(tester);
    await tester.tap(find.widgetWithText(ExerciseCard, 'Detective'));
    await app.settle();
    expect(find.byType(ExerciseCard), findsNothing);

    await tester.binding.handlePopRoute();
    await app.settle();

    expect(location(app), '/exercises');
    expect(find.byType(ExerciseCard), findsNWidgets(exerciseCatalog.length));
  });
}
