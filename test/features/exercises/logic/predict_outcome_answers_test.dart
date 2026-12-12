import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/exercises/logic/predict_outcome_answers.dart';

void main() {
  PredictOutcomeAnswers clean({
    String worst = 'I freeze',
    String best = 'I enjoy it',
    String likely = 'It is awkward, then fine',
  }) => cleanPredictOutcome(worst: worst, best: best, likely: likely);

  // PO-006
  test('every text is trimmed', () {
    final a = clean(
      worst: ' I freeze\n',
      best: '\tI enjoy it',
      likely: ' ok ',
    );

    expect(a.worst, 'I freeze');
    expect(a.best, 'I enjoy it');
    expect(a.likely, 'ok');
  });

  // PO-007
  test('spaces only is saved as empty', () {
    final a = clean(worst: ' \n\t ');

    expect(a.worst, isEmpty);
    expect(a.best, 'I enjoy it');
  });

  // PO-004, PO-005
  test('answers survive a round trip through JSON', () {
    final emptyBack = PredictOutcomeAnswers.fromJson(
      clean(worst: '', best: '', likely: '').toJson(),
    );
    expect(emptyBack.worst, isEmpty);
    expect(emptyBack.best, isEmpty);
    expect(emptyBack.likely, isEmpty);

    final oneBack = PredictOutcomeAnswers.fromJson(
      clean(worst: 'I freeze', best: '', likely: '').toJson(),
    );
    expect(oneBack.worst, 'I freeze');
    expect(oneBack.best, isEmpty);
    expect(oneBack.likely, isEmpty);
  });

  test('missing, malformed or unexpected JSON reads as empty', () {
    for (final source in [null, '', 'not json', '[1, 2]', '"text"']) {
      final a = PredictOutcomeAnswers.fromJson(source);
      expect(a.worst, isEmpty, reason: '$source');
      expect(a.best, isEmpty, reason: '$source');
      expect(a.likely, isEmpty, reason: '$source');
    }
  });

  test('a wrongly typed part reads as empty and the rest is kept', () {
    final a = PredictOutcomeAnswers.fromJson('{"worst": 5, "best": "fine"}');

    expect(a.worst, isEmpty);
    expect(a.best, 'fine');
    expect(a.likely, isEmpty);
  });
}
