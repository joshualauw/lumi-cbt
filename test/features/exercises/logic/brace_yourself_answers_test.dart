import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/exercises/logic/brace_yourself_answers.dart';

void main() {
  BraceYourselfAnswers clean({
    String action = 'Breathe and stay',
    List<BraceSolution> solutions = const [
      BraceSolution(
        solution: 'Dry run',
        pros: 'More confident',
        cons: 'Takes 15 minutes',
      ),
    ],
  }) => cleanBraceYourself(action: action, solutions: solutions);

  // BY-007
  test('every text is trimmed', () {
    final a = clean(
      action: '  Breathe and stay ',
      solutions: const [
        BraceSolution(
          solution: ' Dry run\n',
          pros: '\tMore confident ',
          cons: ' Takes 15 minutes ',
        ),
      ],
    );

    expect(a.action, 'Breathe and stay');
    expect(a.solutions.single.solution, 'Dry run');
    expect(a.solutions.single.pros, 'More confident');
    expect(a.solutions.single.cons, 'Takes 15 minutes');
  });

  // BY-008
  test('spaces only is saved as empty and all-blank solutions are dropped', () {
    final a = clean(
      action: '   ',
      solutions: const [
        BraceSolution(solution: '  ', pros: '\n\t', cons: ' '),
        BraceSolution(solution: 'Keep notes', pros: '  ', cons: ' '),
      ],
    );

    expect(a.action, isEmpty);
    expect(a.solutions, hasLength(1));
    expect(a.solutions.single.solution, 'Keep notes');
    expect(a.solutions.single.pros, isEmpty);
    expect(a.solutions.single.cons, isEmpty);
  });

  // BY-032
  test('a solution card with only pros filled is kept', () {
    final a = clean(
      action: '',
      solutions: const [BraceSolution(pros: 'Builds confidence')],
    );

    expect(a.solutions, hasLength(1));
    expect(a.solutions.single.solution, isEmpty);
    expect(a.solutions.single.pros, 'Builds confidence');
    expect(a.solutions.single.cons, isEmpty);
  });

  // BY-005, BY-006
  test('answers survive a round trip through JSON', () {
    final back = BraceYourselfAnswers.fromJson(clean().toJson());

    expect(back.action, 'Breathe and stay');
    expect(back.solutions, hasLength(1));
    expect(back.solutions.single.solution, 'Dry run');
    expect(back.solutions.single.pros, 'More confident');
    expect(back.solutions.single.cons, 'Takes 15 minutes');

    final emptyBack = BraceYourselfAnswers.fromJson(
      clean(action: '', solutions: const []).toJson(),
    );
    expect(emptyBack.action, isEmpty);
    expect(emptyBack.solutions, isEmpty);
  });

  test('missing, malformed or unexpected JSON reads as empty', () {
    for (final source in [null, '', 'not json', '[1, 2]', '"text"']) {
      final a = BraceYourselfAnswers.fromJson(source);
      expect(a.action, isEmpty, reason: '$source');
      expect(a.solutions, isEmpty, reason: '$source');
    }
  });

  test('a wrongly typed part reads as empty and the rest is kept', () {
    final a = BraceYourselfAnswers.fromJson(
      '{"action": 5, "solutions": ["bad", {"solution": "Try", "pros": 10}]}',
    );

    expect(a.action, isEmpty);
    expect(a.solutions, hasLength(1));
    expect(a.solutions.single.solution, 'Try');
    expect(a.solutions.single.pros, isEmpty);
  });
}
