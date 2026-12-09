import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/exercises/logic/doneness/doneness.dart';

class _Answers {
  const _Answers(this.a, this.b, {this.bApplies = true});

  final String a;
  final String b;
  final bool bApplies;

  factory _Answers.parse(String? source) {
    final parts = (source ?? '').split('|');
    return _Answers(
      parts.isNotEmpty ? parts[0] : '',
      parts.length > 1 ? parts[1] : '',
      bApplies: parts.length < 3 || parts[2] != 'off',
    );
  }
}

final _parts = ExerciseParts<_Answers>(
  parse: _Answers.parse,
  parts: [
    ExercisePart<_Answers>(
      key: 'a',
      label: 'Part A',
      isFilled: (x) => x.a.trim().isNotEmpty,
    ),
    ExercisePart<_Answers>(
      key: 'b',
      label: 'Part B',
      isFilled: (x) => x.b.trim().isNotEmpty,
      applies: (x) => x.bApplies,
    ),
  ],
);

void main() {
  test('nothing filled is 0 of the parts that apply', () {
    final d = _parts.evaluate('|');
    expect(d.done, 0);
    expect(d.total, 2);
    expect(d.isComplete, isFalse);
    expect([for (final p in d.missing) p.key], ['a', 'b']);
  });

  test('every part filled is complete', () {
    final d = _parts.evaluate('x|y');
    expect(d.done, 2);
    expect(d.total, 2);
    expect(d.isComplete, isTrue);
    expect(d.missing, isEmpty);
  });

  test('a part that does not apply leaves the total', () {
    final d = _parts.evaluate('x||off');
    expect(d.done, 1);
    expect(d.total, 1);
    expect(d.isComplete, isTrue);
    expect(d.parts.last.state, PartState.notApplicable);
    expect(d.missing, isEmpty);
  });

  test('labels come in order', () {
    expect(_parts.labels, ['Part A', 'Part B']);
  });

  test('a doneness with nothing that applies is never complete', () {
    expect(const Doneness([]).isComplete, isFalse);
  });
}
