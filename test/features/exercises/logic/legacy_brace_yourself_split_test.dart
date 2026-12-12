import 'dart:convert';

import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/exercises/logic/legacy_brace_yourself_split.dart';
import 'package:lumi_cbt/features/exercises/logic/predict_outcome_answers.dart';

void main() {
  test('splits legacy record with both action and outcome fields', () {
    final result = splitLegacyBraceYourself(
      jsonEncode({
        'action': '  Take a breath ',
        'worst': ' Freeze ',
        'best': '',
        'likely': ' Fine ',
      }),
    );

    expect(result, isNotNull);
    final outcome = PredictOutcomeAnswers.fromJson(result!.predictOutcomeJson);
    expect(outcome.worst, 'Freeze');
    expect(outcome.best, isEmpty);
    expect(outcome.likely, 'Fine');

    expect(
      jsonDecode(result.braceYourselfJson!),
      {'action': 'Take a breath', 'solutions': <Object?>[]},
    );
  });

  test('legacy record with outcomes only omits brace yourself', () {
    final result = splitLegacyBraceYourself(
      jsonEncode({
        'action': '   ',
        'worst': 'Freeze',
        'best': '',
        'likely': '',
      }),
    );

    expect(result, isNotNull);
    expect(result!.predictOutcomeJson, isNotNull);
    expect(result.braceYourselfJson, isNull);
  });

  test('legacy record with action only omits predict outcome', () {
    final result = splitLegacyBraceYourself(
      jsonEncode({
        'action': 'Breathe',
        'worst': '',
        'best': '',
        'likely': '  ',
      }),
    );

    expect(result, isNotNull);
    expect(result!.predictOutcomeJson, isNull);
    expect(
      jsonDecode(result.braceYourselfJson!),
      {'action': 'Breathe', 'solutions': <Object?>[]},
    );
  });

  test('all-empty legacy record preserves empty predict outcome only', () {
    final result = splitLegacyBraceYourself(
      jsonEncode({'action': '', 'worst': '', 'best': '', 'likely': ''}),
    );

    expect(result, isNotNull);
    expect(result!.predictOutcomeJson, isNotNull);
    expect(result.braceYourselfJson, isNull);
  });

  test('returns null for new solutions shape or non-legacy JSON', () {
    expect(
      splitLegacyBraceYourself(
        jsonEncode({'action': 'Breathe', 'solutions': <Object?>[]}),
      ),
      isNull,
    );
    expect(splitLegacyBraceYourself(null), isNull);
    expect(splitLegacyBraceYourself('not json'), isNull);
    expect(splitLegacyBraceYourself('{"action": "only"}'), isNull);
  });
}
