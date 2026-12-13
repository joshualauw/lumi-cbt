import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/exercises/widgets/exercise_catalog.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('exerciseBySlug resolves every catalog exercise and null for unknown', () {
    for (final info in exerciseCatalog) {
      expect(exerciseBySlug(info.slug), info);
    }
    expect(exerciseBySlug('does-not-exist'), isNull);
  });

  // EC-007, EC-008
  testWidgets('readOnlySectionsBuilder renders every exercise type', (
    tester,
  ) async {
    final samples = <ExerciseInfo, (String, String)>{
      controlCheckExercise: (
        jsonEncode({
          'control': 'partly',
          'reason': 'I can prep my notes',
          'letGo': 'Cannot control others',
        }),
        'I can prep my notes',
      ),
      bodyFeelingsExercise: (
        jsonEncode({
          'places': [
            {'place': 'chest', 'text': 'Tightness'},
          ],
          'strength': 'medium',
        }),
        'Tightness',
      ),
      detectiveExercise: (
        jsonEncode({
          'trueClues': ['Felt nervous once'],
          'disproveClues': ['Prepared three bullets'],
          'statement': 'It will likely be fine',
        }),
        'It will likely be fine',
      ),
      predictOutcomeExercise: (
        jsonEncode({
          'worst': 'Stumble badly',
          'best': 'Smooth talk',
          'likely': 'Brief pause then fine',
        }),
        'Brief pause then fine',
      ),
      braceYourselfExercise: (
        jsonEncode({
          'action': 'Take a slow breath',
          'solutions': [
            {'solution': 'Use notes', 'pros': 'Clear', 'cons': 'Brief glance'},
          ],
        }),
        'Take a slow breath',
      ),
    };

    for (final entry in samples.entries) {
      final (rawJson, expectedText) = entry.value;
      await tester.pumpWidget(
        MaterialApp(
          home: Scaffold(
            body: ListView(
              children: entry.key.readOnlySectionsBuilder(rawJson),
            ),
          ),
        ),
      );
      expect(find.text(expectedText), findsOneWidget);
    }
  });
}
