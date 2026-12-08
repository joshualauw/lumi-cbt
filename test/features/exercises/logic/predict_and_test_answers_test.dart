import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/exercises/logic/predict_and_test_answers.dart';

void main() {
  PredictAndTestValidation check({
    String plan = 'Ask the teacher',
    String prediction = 'She will say no',
    bool tested = false,
    String outcome = '',
    PredictionRight? right,
  }) => validatePredictAndTest(
    plan: plan,
    prediction: prediction,
    tested: tested,
    outcome: outcome,
    right: right,
  );

  group('required texts', () {
    // PA-005
    test('an empty plan fails with its message', () {
      final result = check(plan: '');

      expect(result.data, isNull);
      expect(result.planError, predictPlanRequired);
      expect(result.predictionError, isNull);
    });

    // PA-006
    test('an empty prediction fails with its message', () {
      final result = check(prediction: '');

      expect(result.data, isNull);
      expect(result.predictionError, predictPredictionRequired);
      expect(result.planError, isNull);
    });

    // PA-007
    test('spaces only counts as empty', () {
      final result = check(plan: '   ', prediction: ' \n\t ');

      expect(result.planError, predictPlanRequired);
      expect(result.predictionError, predictPredictionRequired);
    });

    // PA-008
    test('plan and prediction alone pass, trimmed', () {
      final result = check(plan: '  Ask the teacher ', prediction: ' No ');

      expect(result.data!.plan, 'Ask the teacher');
      expect(result.data!.prediction, 'No');
      expect(result.data!.tested, isFalse);
      expect(result.data!.outcome, isEmpty);
      expect(result.data!.right, isNull);
    });
  });

  group('the I tested it switch', () {
    // PA-011
    test('tested without an outcome fails with its message', () {
      final result = check(tested: true, outcome: '   ');

      expect(result.data, isNull);
      expect(result.outcomeError, predictOutcomeRequired);
      expect(result.planError, isNull);
    });

    test('every missing field is reported together', () {
      final result = check(plan: '', prediction: '', tested: true);

      expect(result.planError, isNotNull);
      expect(result.predictionError, isNotNull);
      expect(result.outcomeError, isNotNull);
    });

    // PA-012
    test('tested with an outcome passes without an answer', () {
      final result = check(tested: true, outcome: ' It was fine ');

      expect(result.data!.tested, isTrue);
      expect(result.data!.outcome, 'It was fine');
      expect(result.data!.right, isNull);
    });

    // PA-013
    test('tested with an outcome and an answer keeps both', () {
      for (final right in PredictionRight.values) {
        final result = check(tested: true, outcome: 'ok', right: right);

        expect(result.data!.right, right);
      }
    });

    // PA-014
    test('with the switch off the outcome and the answer are dropped', () {
      final result = check(
        tested: false,
        outcome: 'It was fine',
        right: PredictionRight.partly,
      );

      expect(result.data!.tested, isFalse);
      expect(result.data!.outcome, isEmpty);
      expect(result.data!.right, isNull);
    });

    test('an outcome is not needed while the switch is off', () {
      expect(check(tested: false, outcome: '').outcomeError, isNull);
    });
  });

  group('JSON', () {
    test('round-trips every field', () {
      const answers = PredictAndTestAnswers(
        plan: 'Ask the teacher',
        prediction: 'She will say no',
        tested: true,
        outcome: 'She said yes',
        right: PredictionRight.notAsPredicted,
      );

      final back = PredictAndTestAnswers.fromJson(answers.toJson());

      expect(back.plan, 'Ask the teacher');
      expect(back.prediction, 'She will say no');
      expect(back.tested, isTrue);
      expect(back.outcome, 'She said yes');
      expect(back.right, PredictionRight.notAsPredicted);
    });

    test('missing or malformed data opens as a blank form', () {
      for (final source in [null, '', 'not json', '[]', '"x"', '{}']) {
        final answers = PredictAndTestAnswers.fromJson(source);

        expect(answers.plan, isEmpty, reason: '$source');
        expect(answers.prediction, isEmpty);
        expect(answers.tested, isFalse);
        expect(answers.outcome, isEmpty);
        expect(answers.right, isNull);
      }
    });

    test('an unknown answer or a wrong type is ignored', () {
      final answers = PredictAndTestAnswers.fromJson(
        '{"plan":5,"prediction":["x"],"tested":"yes","outcome":null,'
        '"right":"maybe"}',
      );

      expect(answers.plan, isEmpty);
      expect(answers.prediction, isEmpty);
      expect(answers.tested, isFalse);
      expect(answers.outcome, isEmpty);
      expect(answers.right, isNull);
    });
  });
}
