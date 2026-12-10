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
      'The worst that could happen',
      'The best that could happen',
      'What is most likely',
    ]);
  });

  // ED-032
  test('two answers filled is 2 of 4', () {
    final d = _of(const BraceYourselfAnswers(worst: 'I freeze', best: 'Fun'));

    expect(d.done, 2);
    expect(d.total, 4);
    expect(d.isComplete, isFalse);
  });

  // ED-033
  test('all four filled is 4 of 4 and complete', () {
    final d = _of(
      const BraceYourselfAnswers(
        action: 'a',
        worst: 'b',
        best: 'c',
        likely: 'd',
      ),
    );

    expect(d.done, 4);
    expect(d.total, 4);
    expect(d.isComplete, isTrue);
  });

  // ED-034
  test('spaces only counts as missing', () {
    final d = _of(const BraceYourselfAnswers(worst: '   ', best: 'Fun'));

    expect(d.parts[1].state, PartState.missing);
    expect(d.parts[2].state, PartState.filled);
  });

  test('every part always applies, even with nothing written', () {
    final d = _of(BraceYourselfAnswers.empty);

    expect(d.done, 0);
    expect(d.total, 4);
    expect(d.parts.every((p) => p.state == PartState.missing), isTrue);
  });
}
