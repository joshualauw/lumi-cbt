import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/exercises/logic/control_check_answers.dart';
import 'package:lumi_cbt/features/exercises/logic/doneness/control_check_parts.dart';
import 'package:lumi_cbt/features/exercises/logic/doneness/doneness.dart';

Doneness _of(ControlCheckAnswers a) => controlCheckParts.evaluate(a.toJson());

void main() {
  test('the parts and their order', () {
    expect(controlCheckParts.labels, [
      'Whether it is in your control',
      'Why you think so',
      'What could help you let go of the part you cannot control',
    ]);
  });

  test('Partly: three parts apply', () {
    final d = _of(const ControlCheckAnswers(control: ControlLevel.partly));
    expect(d.total, 3);
    expect(d.done, 1);
  });

  test('In my control: let-go is not applicable and leaves the total', () {
    final d = _of(const ControlCheckAnswers(control: ControlLevel.inControl));
    expect(d.total, 2);
    expect(d.parts.last.state, PartState.notApplicable);
  });

  test('no choice yet: three parts apply and none is filled', () {
    final d = _of(ControlCheckAnswers.empty);
    expect(d.total, 3);
    expect(d.done, 0);
  });

  test('In my control with Why filled is 2 of 2 and complete', () {
    final d = _of(
      const ControlCheckAnswers(
        control: ControlLevel.inControl,
        reason: 'I can decide',
      ),
    );
    expect(d.done, 2);
    expect(d.total, 2);
    expect(d.isComplete, isTrue);
  });

  test('let-go counts when the choice is Outside and it has text', () {
    final d = _of(
      const ControlCheckAnswers(
        control: ControlLevel.outside,
        reason: 'x',
        letGo: 'breathe',
      ),
    );
    expect(d.isComplete, isTrue);
    expect(d.total, 3);
  });
}
