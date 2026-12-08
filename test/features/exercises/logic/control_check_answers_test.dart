import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/exercises/logic/control_check_answers.dart';

void main() {
  ControlCheckValidation check({
    ControlLevel? control = ControlLevel.partly,
    String reason = '',
    String letGo = '',
  }) => validateControlCheck(control: control, reason: reason, letGo: letGo);

  // CC-005
  test('no choice fails with its message', () {
    final result = check(control: null, reason: 'because');

    expect(result.data, isNull);
    expect(result.choiceError, controlCheckChoiceRequired);
  });

  // CC-006
  test('a choice with both texts empty is valid', () {
    for (final level in ControlLevel.values) {
      final result = check(control: level);

      expect(result.choiceError, isNull);
      expect(result.data!.control, level);
      expect(result.data!.reason, isEmpty);
      expect(result.data!.letGo, isEmpty);
    }
  });

  // CC-007
  test('spaces only is saved as empty', () {
    final result = check(reason: '   \n ', letGo: '  ');

    expect(result.data!.reason, isEmpty);
    expect(result.data!.letGo, isEmpty);
  });

  test('texts are trimmed', () {
    final result = check(reason: ' I cannot decide it ', letGo: ' a walk ');

    expect(result.data!.reason, 'I cannot decide it');
    expect(result.data!.letGo, 'a walk');
  });

  // CC-012
  test('the let-go text is kept for Partly and Outside my control', () {
    for (final level in [ControlLevel.partly, ControlLevel.outside]) {
      expect(check(control: level, letGo: 'a walk').data!.letGo, 'a walk');
    }
  });

  // CC-011
  test('the let-go text is dropped for In my control', () {
    final result = check(control: ControlLevel.inControl, letGo: 'a walk');

    expect(result.data!.letGo, isEmpty);
  });

  group('JSON', () {
    test('round-trips every field', () {
      const answers = ControlCheckAnswers(
        control: ControlLevel.outside,
        reason: 'It is the weather',
        letGo: 'Tea and a book',
      );

      final back = ControlCheckAnswers.fromJson(answers.toJson());

      expect(back.control, ControlLevel.outside);
      expect(back.reason, 'It is the weather');
      expect(back.letGo, 'Tea and a book');
    });

    test('missing or malformed data opens as a blank form', () {
      for (final source in [null, '', 'not json', '[]', '"x"', '{}']) {
        final answers = ControlCheckAnswers.fromJson(source);

        expect(answers.control, isNull, reason: '$source');
        expect(answers.reason, isEmpty);
        expect(answers.letGo, isEmpty);
      }
    });

    test('an unknown choice or a wrong type is ignored', () {
      final answers = ControlCheckAnswers.fromJson(
        '{"control":"maybe","reason":5,"letGo":["x"]}',
      );

      expect(answers.control, isNull);
      expect(answers.reason, isEmpty);
      expect(answers.letGo, isEmpty);
    });
  });
}
