import '../detective_answers.dart';
import 'doneness.dart';

bool _hasText(String text) => text.trim().isNotEmpty;

bool _anyText(List<String> clues) => clues.any(_hasText);

bool _trueFilled(DetectiveAnswers a) => _anyText(a.trueClues);
bool _disproveFilled(DetectiveAnswers a) => _anyText(a.disproveClues);
bool _statementFilled(DetectiveAnswers a) => _hasText(a.statement);

/// The parts of Detective, in the order the intro sheet lists them.
const ExerciseParts<DetectiveAnswers> detectiveParts =
    ExerciseParts<DetectiveAnswers>(
      parse: DetectiveAnswers.fromJson,
      parts: [
        ExercisePart<DetectiveAnswers>(
          key: 'trueClues',
          label: 'Clues that make it feel true',
          isFilled: _trueFilled,
        ),
        ExercisePart<DetectiveAnswers>(
          key: 'disproveClues',
          label: 'Clues that disprove it',
          isFilled: _disproveFilled,
        ),
        ExercisePart<DetectiveAnswers>(
          key: 'statement',
          label: 'A realistic thought',
          isFilled: _statementFilled,
        ),
      ],
    );
