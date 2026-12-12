import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/exercises/logic/brace_yourself_answers.dart';
import 'package:lumi_cbt/features/exercises/logic/doneness/brace_yourself_parts.dart';
import 'package:lumi_cbt/features/exercises/logic/doneness/doneness.dart';

Doneness _of(BraceYourselfAnswers a) => braceYourselfParts.evaluate(a.toJson());

void main() {
  // ED-004
  test('the parts and their order', () {
    expect(braceYourselfParts.labels, [
      'What you will do',
      'Possible solutions',
    ]);
  });

  // ED-032
  test('only action filled is 1 of 2', () {
    final d = _of(const BraceYourselfAnswers(action: 'Breathe'));

    expect(d.done, 1);
    expect(d.total, 2);
    expect(d.isComplete, isFalse);
  });

  // ED-033
  test('action and at least one solution filled is 2 of 2 and complete', () {
    final d = _of(
      const BraceYourselfAnswers(
        action: 'Breathe',
        solutions: [BraceSolution(solution: 'Prepare notes')],
      ),
    );

    expect(d.done, 2);
    expect(d.total, 2);
    expect(d.isComplete, isTrue);
  });

  // ED-034
  test('spaces only in solution, pros, and cons counts as missing', () {
    final d = _of(
      const BraceYourselfAnswers(
        action: 'Breathe',
        solutions: [BraceSolution(solution: '   ', pros: ' \n ', cons: '\t')],
      ),
    );

    expect(d.parts[0].state, PartState.filled);
    expect(d.parts[1].state, PartState.missing);
  });

  test('both parts always apply, even with nothing written', () {
    final d = _of(BraceYourselfAnswers.empty);

    expect(d.done, 0);
    expect(d.total, 2);
    expect(d.parts.every((p) => p.state == PartState.missing), isTrue);
  });
}
