import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/exercises/logic/doneness/doneness.dart';
import 'package:lumi_cbt/features/exercises/logic/doneness/predict_outcome_parts.dart';
import 'package:lumi_cbt/features/exercises/logic/predict_outcome_answers.dart';

Doneness _of(PredictOutcomeAnswers a) =>
    predictOutcomeParts.evaluate(a.toJson());

void main() {
  // ED-035, ED-005
  test('the parts and their order', () {
    expect(predictOutcomeParts.labels, [
      'The worst that could happen',
      'The best that could happen',
      'What is most likely',
    ]);
  });

  // ED-036
  test('two answers filled is 2 of 3', () {
    final d = _of(const PredictOutcomeAnswers(worst: 'I freeze', best: 'Fun'));

    expect(d.done, 2);
    expect(d.total, 3);
    expect(d.isComplete, isFalse);
  });

  // ED-037
  test('all three filled is 3 of 3 and complete', () {
    final d = _of(
      const PredictOutcomeAnswers(worst: 'a', best: 'b', likely: 'c'),
    );

    expect(d.done, 3);
    expect(d.total, 3);
    expect(d.isComplete, isTrue);
  });

  // ED-038
  test('spaces only counts as missing', () {
    final d = _of(const PredictOutcomeAnswers(worst: '   ', best: 'Fun'));

    expect(d.parts[0].state, PartState.missing);
    expect(d.parts[1].state, PartState.filled);
  });

  test('every part always applies, even with nothing written', () {
    final d = _of(PredictOutcomeAnswers.empty);

    expect(d.done, 0);
    expect(d.total, 3);
    expect(d.parts.every((p) => p.state == PartState.missing), isTrue);
  });
}
