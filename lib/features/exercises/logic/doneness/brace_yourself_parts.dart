import '../brace_yourself_answers.dart';
import 'doneness.dart';

bool _filled(String text) => text.trim().isNotEmpty;

bool _actionFilled(BraceYourselfAnswers a) => _filled(a.action);
bool _worstFilled(BraceYourselfAnswers a) => _filled(a.worst);
bool _bestFilled(BraceYourselfAnswers a) => _filled(a.best);
bool _likelyFilled(BraceYourselfAnswers a) => _filled(a.likely);

/// The parts of Brace yourself, in the order the intro sheet lists them. All
/// four always apply.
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
          key: 'worst',
          label: 'The worst that could happen',
          isFilled: _worstFilled,
        ),
        ExercisePart<BraceYourselfAnswers>(
          key: 'best',
          label: 'The best that could happen',
          isFilled: _bestFilled,
        ),
        ExercisePart<BraceYourselfAnswers>(
          key: 'likely',
          label: 'What is most likely',
          isFilled: _likelyFilled,
        ),
      ],
    );
