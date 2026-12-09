import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/exercises/logic/predict_and_test_answers.dart';

void main() {
  PredictAndTestAnswers check({
    String plan = 'Ask the teacher',
    String prediction = 'She will say no',
    bool tested = false,
    String outcome = '',
    PredictionRight? right,
  }) => cleanPredictAndTest(
    plan: plan,
    prediction: prediction,
    tested: tested,
    outcome: outcome,
    right: right,
  );

  group('nothing is required', () {
    // PA-030
    test('an empty form gives empty answers with the switch off', () {
      final data = check(plan: '', prediction: '');

      expect(data.plan, isEmpty);
      expect(data.prediction, isEmpty);
      expect(data.tested, isFalse);
    });

    // PA-031
    test('one part alone is kept', () {
      final data = check(prediction: '');

      expect(data.plan, 'Ask the teacher');
      expect(data.prediction, isEmpty);
    });

    // PA-032
    test('spaces only is saved as empty', () {
      final data = check(plan: '   ', prediction: ' \n\t ');

      expect(data.plan, isEmpty);
      expect(data.prediction, isEmpty);
    });

    // PA-008
    test('plan and prediction alone are fine, trimmed', () {
      final data = check(plan: '  Ask the teacher ', prediction: ' No ');

      expect(data.plan, 'Ask the teacher');
      expect(data.prediction, 'No');
      expect(data.tested, isFalse);
      expect(data.outcome, isEmpty);
      expect(data.right, isNull);
    });
  });

  group('the I tested it switch', () {
    // PA-033
    test('tested without an outcome is kept as tested with no result', () {
      final data = check(tested: true, outcome: '   ');

      expect(data.tested, isTrue);
      expect(data.outcome, isEmpty);
    });

    // PA-012
    test('tested with an outcome passes without an answer', () {
      final data = check(tested: true, outcome: ' It was fine ');

      expect(data.tested, isTrue);
      expect(data.outcome, 'It was fine');
      expect(data.right, isNull);
    });

    // PA-013
    test('tested with an outcome and an answer keeps both', () {
      for (final right in PredictionRight.values) {
        final data = check(tested: true, outcome: 'ok', right: right);

        expect(data.right, right);
      }
    });

    // PA-014
    test('with the switch off the outcome and the answer are dropped', () {
      final data = check(
        tested: false,
        outcome: 'It was fine',
        right: PredictionRight.partly,
      );

      expect(data.tested, isFalse);
      expect(data.outcome, isEmpty);
      expect(data.right, isNull);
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
