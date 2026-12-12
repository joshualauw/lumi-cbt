import '../brace_yourself_answers.dart';
import 'doneness.dart';

bool _actionFilled(BraceYourselfAnswers a) => a.action.trim().isNotEmpty;

bool _solutionsFilled(BraceYourselfAnswers a) =>
    a.solutions.any((s) => s.hasText);

/// The parts of Brace yourself, in the order the intro sheet lists them. Both
/// always apply.
const ExerciseParts<BraceYourselfAnswers> braceYourselfParts =
    ExerciseParts<BraceYourselfAnswers>(
      parse: BraceYourselfAnswers.fromJson,
      parts: [
        ExercisePart<BraceYourselfAnswers>(
          key: 'action',
          label: 'What you will do',
          isFilled: _actionFilled,
        ),
        ExercisePart<BraceYourselfAnswers>(
          key: 'solutions',
          label: 'Possible solutions',
          isFilled: _solutionsFilled,
        ),
      ],
    );
