import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/features/exercises/logic/detective_answers.dart';

void main() {
  DetectiveValidation check({
    List<String> trueClues = const [],
    List<String> disproveClues = const [],
    String statement = 'I have friends',
  }) => validateDetective(
    trueClues: trueClues,
    disproveClues: disproveClues,
    statement: statement,
  );

  // DE-009
  group('the statement is required', () {
    test('an empty statement fails with its message', () {
      final result = check(statement: '');

      expect(result.data, isNull);
      expect(result.statementError, detectiveStatementRequired);
    });

    test('a statement of only spaces fails', () {
      final result = check(statement: '   \n ');

      expect(result.data, isNull);
      expect(result.statementError, detectiveStatementRequired);
    });
  });

  // DE-010
  test('no clues at all is valid', () {
    final result = check();

    expect(result.statementError, isNull);
    expect(result.data!.trueClues, isEmpty);
    expect(result.data!.disproveClues, isEmpty);
    expect(result.data!.statement, 'I have friends');
  });

  // DE-011
  test('blank clues are dropped and the others kept, trimmed, in order', () {
    final result = check(
      trueClues: ['  Nobody replied ', '', '   '],
      disproveClues: ['', 'Sam texted me', ' ', 'Mia invited me'],
      statement: '  Some people like me  ',
    );

    final data = result.data!;
    expect(data.trueClues, ['Nobody replied']);
    expect(data.disproveClues, ['Sam texted me', 'Mia invited me']);
    expect(data.statement, 'Some people like me');
  });

  group('JSON', () {
    test('answers survive a round trip', () {
      const answers = DetectiveAnswers(
        trueClues: ['a', 'b'],
        disproveClues: ['c'],
        statement: 'd',
      );

      final back = DetectiveAnswers.fromJson(answers.toJson());

      expect(back.trueClues, ['a', 'b']);
      expect(back.disproveClues, ['c']);
      expect(back.statement, 'd');
    });

    test('malformed or missing JSON reads as empty', () {
      for (final source in [null, '', 'not json', '[1, 2]', '"text"']) {
        final answers = DetectiveAnswers.fromJson(source);

        expect(answers.trueClues, isEmpty, reason: '$source');
        expect(answers.disproveClues, isEmpty, reason: '$source');
        expect(answers.statement, '', reason: '$source');
      }
    });

    test('wrong types inside the JSON are ignored', () {
      final answers = DetectiveAnswers.fromJson(
        '{"trueClues": "x", "disproveClues": ["ok", 3], "statement": 7}',
      );

      expect(answers.trueClues, isEmpty);
      expect(answers.disproveClues, ['ok']);
      expect(answers.statement, '');
    });
  });
}
