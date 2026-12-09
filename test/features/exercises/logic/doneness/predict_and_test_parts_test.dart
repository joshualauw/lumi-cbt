import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/exercises/logic/doneness/doneness.dart';
import 'package:lumi_cbt/features/exercises/logic/doneness/predict_and_test_parts.dart';
import 'package:lumi_cbt/features/exercises/logic/predict_and_test_answers.dart';

Doneness _of(PredictAndTestAnswers a) =>
    predictAndTestParts.evaluate(a.toJson());

void main() {
  test('the parts and their order', () {
    expect(predictAndTestParts.labels, [
      'The test you plan',
      'What you predict',
      'What happened',
      'Whether your prediction was right',
    ]);
  });

  test('plan and prediction with the switch off is 2 of 4', () {
    final d = _of(
      const PredictAndTestAnswers(plan: 'walk in', prediction: 'they laugh'),
    );
    expect(d.done, 2);
    expect(d.total, 4);
  });

  test('the result counts only while I tested it is on', () {
    const off = PredictAndTestAnswers(
      outcome: 'fine',
      right: PredictionRight.partly,
    );
    expect(_of(off).done, 0);
    final on = _of(
      const PredictAndTestAnswers(
        tested: true,
        outcome: 'fine',
        right: PredictionRight.partly,
      ),
    );
    expect(on.parts[2].state, PartState.filled);
    expect(on.parts[3].state, PartState.filled);
  });

  test('all four filled is 4 of 4 and complete', () {
    final d = _of(
      const PredictAndTestAnswers(
        plan: 'a',
        prediction: 'b',
        tested: true,
        outcome: 'c',
        right: PredictionRight.asPredicted,
      ),
    );
    expect(d.done, 4);
    expect(d.total, 4);
    expect(d.isComplete, isTrue);
  });
}
