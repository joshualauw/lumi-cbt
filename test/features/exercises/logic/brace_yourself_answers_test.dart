import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/exercises/logic/brace_yourself_answers.dart';

void main() {
  BraceYourselfAnswers clean({
    String action = 'Breathe and stay',
    String worst = 'I freeze',
    String best = 'I enjoy it',
    String likely = 'It is awkward, then fine',
  }) => cleanBraceYourself(
    action: action,
    worst: worst,
    best: best,
    likely: likely,
  );

  // BY-007
  test('every text is trimmed', () {
    final a = clean(
      action: '  Breathe and stay ',
      worst: ' I freeze\n',
      best: '\tI enjoy it',
      likely: ' ok ',
    );

    expect(a.action, 'Breathe and stay');
    expect(a.worst, 'I freeze');
    expect(a.best, 'I enjoy it');
    expect(a.likely, 'ok');
  });

  // BY-008
  test('spaces only is saved as empty', () {
    final a = clean(action: '   ', worst: ' \n\t ');

    expect(a.action, isEmpty);
    expect(a.worst, isEmpty);
    expect(a.best, 'I enjoy it');
  });

  test('answers survive a round trip through JSON', () {
    final back = BraceYourselfAnswers.fromJson(clean().toJson());

    expect(back.action, 'Breathe and stay');
    expect(back.worst, 'I freeze');
    expect(back.best, 'I enjoy it');
    expect(back.likely, 'It is awkward, then fine');
  });

  test('missing, malformed or unexpected JSON reads as empty', () {
    for (final source in [null, '', 'not json', '[1, 2]', '"text"']) {
      final a = BraceYourselfAnswers.fromJson(source);
      expect(a.action, isEmpty, reason: '$source');
      expect(a.likely, isEmpty, reason: '$source');
    }
  });

  test('a wrongly typed part reads as empty and the rest is kept', () {
    final a = BraceYourselfAnswers.fromJson('{"worst": 5, "best": "fine"}');

    expect(a.worst, isEmpty);
    expect(a.best, 'fine');
  });
}
