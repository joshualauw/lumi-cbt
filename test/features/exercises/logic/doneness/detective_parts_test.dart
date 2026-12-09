import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/exercises/logic/detective_answers.dart';
import 'package:lumi_cbt/features/exercises/logic/doneness/detective_parts.dart';
import 'package:lumi_cbt/features/exercises/logic/doneness/doneness.dart';

Doneness _of(DetectiveAnswers a) => detectiveParts.evaluate(a.toJson());

List<String> _states(Doneness d) => [for (final p in d.parts) p.state.name];

void main() {
  test('the parts and their order', () {
    expect(detectiveParts.labels, [
      'Clues that make it feel true',
      'Clues that disprove it',
      'A realistic thought',
    ]);
  });

  test('one clue is enough for a list', () {
    final d = _of(const DetectiveAnswers(trueClues: ['one']));
    expect(d.parts.first.state, PartState.filled);
  });

  test('an empty list is missing', () {
    final d = _of(const DetectiveAnswers(statement: 'ok'));
    expect(d.parts[1].state, PartState.missing);
  });

  test('the statement is filled when written', () {
    final d = _of(const DetectiveAnswers(statement: 'Maybe not'));
    expect(d.parts.last.state, PartState.filled);
  });

  test('spaces only count as empty', () {
    final d = _of(const DetectiveAnswers(trueClues: ['  '], statement: '   '));
    expect(d.done, 0);
  });

  test('a malformed record is 0 of 3', () {
    final d = detectiveParts.evaluate('not json');
    expect(d.done, 0);
    expect(d.total, 3);
  });

  test('some filled: 2 of 3 with the missing part named', () {
    final d = _of(const DetectiveAnswers(disproveClues: ['a'], statement: 'b'));
    expect(d.done, 2);
    expect(d.total, 3);
    expect(d.missing.single.key, 'trueClues');
  });

  test('each part has its own state, in order', () {
    final d = _of(const DetectiveAnswers(statement: 'Only this'));
    expect(_states(d), ['missing', 'missing', 'filled']);
  });
}
