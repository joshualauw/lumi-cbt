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
    final cardTop = tester.getTopLeft(find.byType(ExerciseCard)).dy;
    expect(barBottom, lessThanOrEqualTo(cardTop));
  });

  // EL-001
  testWidgets('the Exercises area shows a Detective card', (tester) async {
    await openExercises(tester);

    final card = find.byType(ExerciseCard);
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

    // Only the name and the description are text on the card.
    expect(
      find.descendant(
        of: find.byType(ExerciseCard),
        matching: find.byType(Text),
      ),
      findsNWidgets(2),
    );
    expect(find.textContaining('Used'), findsNothing);
    expect(find.textContaining('times'), findsNothing);
  });

  // EL-003
  testWidgets('tapping the card opens the Detective intro', (tester) async {
    final app = await openExercises(tester);

    await tester.tap(find.byType(ExerciseCard));
    await app.settle();

    expect(
      app.router.routerDelegate.currentConfiguration.last.matchedLocation,
      '/exercises/detective',
    );
  });
}
