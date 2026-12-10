import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/exercises/widgets/exercise_card.dart';
import 'package:lumi_cbt/features/exercises/widgets/exercise_catalog.dart';
import 'package:material_ui/material_ui.dart';

import '../../../helpers/thoughts_test_app.dart';

void main() {
  Future<ThoughtsTestApp> openExercises(WidgetTester tester) async {
    final app = await ThoughtsTestApp.pump(tester);
    app.router.go('/exercises');
    await app.settle();
    return app;
  }

  // EL-010
  testWidgets('a title bar reads Exercises above the first card', (
    tester,
  ) async {
    await openExercises(tester);

    expect(
      find.descendant(
        of: find.byType(AppBar),
        matching: find.text('Exercises'),
      ),
      findsOneWidget,
    );
    final barBottom = tester.getBottomLeft(find.byType(AppBar)).dy;
    final cardTop = tester.getTopLeft(find.byType(ExerciseCard).first).dy;
    expect(barBottom, lessThanOrEqualTo(cardTop));
  });

  // EL-001
  testWidgets('the Exercises area shows a Detective card', (tester) async {
    await openExercises(tester);

    final card = find.widgetWithText(ExerciseCard, 'Detective');
    expect(card, findsOneWidget);
    expect(
      find.descendant(of: card, matching: find.byIcon(Icons.search)),
      findsOneWidget,
    );
    expect(
      find.descendant(of: card, matching: find.text('Detective')),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: card,
        matching: find.text(detectiveExercise.description),
      ),
      findsOneWidget,
    );
  });

  // EL-002
  testWidgets('the card shows no usage count', (tester) async {
    await openExercises(tester);

    // Only the name and the description are text on each card.
    for (final card in find.byType(ExerciseCard).evaluate()) {
      expect(
        find.descendant(
          of: find.byWidget(card.widget),
          matching: find.byType(Text),
        ),
        findsNWidgets(2),
      );
    }
    expect(find.textContaining('Used'), findsNothing);
    expect(find.textContaining('times'), findsNothing);
  });

  // EL-003
  testWidgets('tapping the card opens the Detective intro', (tester) async {
    final app = await openExercises(tester);

    await tester.tap(find.widgetWithText(ExerciseCard, 'Detective'));
    await app.settle();

    expect(
      app.router.routerDelegate.currentConfiguration.last.matchedLocation,
      '/exercises/detective',
    );
  });

  // EL-012
  testWidgets('the Exercises area shows a Control check card', (tester) async {
    await openExercises(tester);

    final card = find.widgetWithText(ExerciseCard, 'Control check');
    expect(card, findsOneWidget);
    expect(
      find.descendant(of: card, matching: find.byIcon(Icons.tune)),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: card,
        matching: find.text(controlCheckExercise.description),
      ),
      findsOneWidget,
    );
  });

  // EL-013
  testWidgets('the Control check card is above the Detective card', (
    tester,
  ) async {
    await openExercises(tester);

    final control = tester.getTopLeft(
      find.widgetWithText(ExerciseCard, 'Control check'),
    );
    final detective = tester.getTopLeft(
      find.widgetWithText(ExerciseCard, 'Detective'),
    );
    expect(control.dy, lessThan(detective.dy));
  });

  // EL-014
  testWidgets('tapping the Control check card opens its intro', (tester) async {
    final app = await openExercises(tester);

    await tester.tap(find.widgetWithText(ExerciseCard, 'Control check'));
    await app.settle();

    expect(
      app.router.routerDelegate.currentConfiguration.last.matchedLocation,
      '/exercises/control-check',
    );
  });

  // EL-017
  testWidgets('the Exercises area shows a Body feelings card', (tester) async {
    await openExercises(tester);

    final card = find.widgetWithText(ExerciseCard, 'Body feelings');
    expect(card, findsOneWidget);
    expect(
      find.descendant(of: card, matching: find.byIcon(Icons.accessibility_new)),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: card,
        matching: find.text(bodyFeelingsExercise.description),
      ),
      findsOneWidget,
    );
  });

  // EL-019
  testWidgets('tapping the Body feelings card opens its intro', (tester) async {
    final app = await openExercises(tester);

    await tester.tap(find.widgetWithText(ExerciseCard, 'Body feelings'));
    await app.settle();

    expect(
      app.router.routerDelegate.currentConfiguration.last.matchedLocation,
      '/exercises/body-feelings',
    );
  });

  // EL-022
  testWidgets('the Exercises area shows a Brace yourself card', (tester) async {
    await openExercises(tester);

    final card = find.widgetWithText(ExerciseCard, 'Brace yourself');
    expect(card, findsOneWidget);
    expect(
      find.descendant(of: card, matching: find.byIcon(Icons.shield_outlined)),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: card,
        matching: find.text(braceYourselfExercise.description),
      ),
      findsOneWidget,
    );
  });

  // EL-023
  testWidgets('the cards are in the order of the catalog, Brace yourself '
      'last', (tester) async {
    await openExercises(tester);

    double top(String name) =>
        tester.getTopLeft(find.widgetWithText(ExerciseCard, name)).dy;
    expect(top('Control check'), lessThan(top('Body feelings')));
    expect(top('Body feelings'), lessThan(top('Detective')));
    expect(top('Detective'), lessThan(top('Brace yourself')));
    expect(find.byType(ExerciseCard), findsNWidgets(4));
  });

  // EL-024

  testWidgets('tapping the Brace yourself card opens its intro', (
    tester,
  ) async {
    final app = await openExercises(tester);

    await tester.tap(find.widgetWithText(ExerciseCard, 'Brace yourself'));
    await app.settle();

    expect(
      app.router.routerDelegate.currentConfiguration.last.matchedLocation,
      '/exercises/brace-yourself',
    );
  });

  // EL-027
  testWidgets('no Predict and test card is shown', (tester) async {
    await openExercises(tester);

    expect(find.text('Predict and test'), findsNothing);
    expect(find.byIcon(Icons.science_outlined), findsNothing);
  });
}
