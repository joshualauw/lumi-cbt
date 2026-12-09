import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/exercises/logic/control_check_answers.dart';

void main() {
  ControlCheckAnswers check({
    ControlLevel? control = ControlLevel.partly,
    String reason = '',
    String letGo = '',
  }) => cleanControlCheck(control: control, reason: reason, letGo: letGo);

  // CC-026
  test('an empty form gives no choice and no texts', () {
    final data = check(control: null);

    expect(data.control, isNull);
    expect(data.reason, isEmpty);
    expect(data.letGo, isEmpty);
  });

  // CC-027
  test('a Why text without a choice is kept', () {
    final data = check(control: null, reason: 'because', letGo: 'a walk');

    expect(data.control, isNull);
    expect(data.reason, 'because');
    expect(data.letGo, isEmpty);
  });

  // CC-006
  test('a choice with both texts empty is fine', () {
    for (final level in ControlLevel.values) {
      final data = check(control: level);

      expect(data.control, level);
      expect(data.reason, isEmpty);
      expect(data.letGo, isEmpty);
    }
  });

  // CC-007
  test('spaces only is saved as empty', () {
    final data = check(reason: '   \n ', letGo: '  ');

    expect(data.reason, isEmpty);
    expect(data.letGo, isEmpty);
  });

  test('texts are trimmed', () {
    final data = check(reason: ' I cannot decide it ', letGo: ' a walk ');

    expect(data.reason, 'I cannot decide it');
    expect(data.letGo, 'a walk');
  });

  // CC-012
  test('the let-go text is kept for Partly and Outside my control', () {
    for (final level in [ControlLevel.partly, ControlLevel.outside]) {
      expect(check(control: level, letGo: 'a walk').letGo, 'a walk');
    }
  });

  // CC-011
  test('the let-go text is dropped for In my control', () {
    final data = check(control: ControlLevel.inControl, letGo: 'a walk');

    expect(data.letGo, isEmpty);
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
