import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/exercises/screens/exercises_screen.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  // AN-008
  testWidgets('Exercises placeholder shows its name and nothing else', (
    tester,
  ) async {
    await tester.pumpWidget(
      const MaterialApp(home: Scaffold(body: ExercisesScreen())),
    );

    expect(find.text('Exercises'), findsOneWidget);
    expect(
      find.descendant(
        of: find.byType(ExercisesScreen),
        matching: find.byType(Text),
      ),
      findsOneWidget,
    );
    expect(
      find.descendant(
        of: find.byType(ExercisesScreen),
        matching: find.byType(ListView),
      ),
      findsNothing,
    );
  });
}
