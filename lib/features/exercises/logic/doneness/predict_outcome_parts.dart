import '../predict_outcome_answers.dart';
import 'doneness.dart';

bool _filled(String text) => text.trim().isNotEmpty;

bool _worstFilled(PredictOutcomeAnswers a) => _filled(a.worst);
bool _bestFilled(PredictOutcomeAnswers a) => _filled(a.best);
bool _likelyFilled(PredictOutcomeAnswers a) => _filled(a.likely);

/// The parts of Predict the outcome, in the order the intro sheet lists them.
/// All three always apply.
const ExerciseParts<PredictOutcomeAnswers> predictOutcomeParts =
    ExerciseParts<PredictOutcomeAnswers>(
      parse: PredictOutcomeAnswers.fromJson,
      parts: [
        ExercisePart<PredictOutcomeAnswers>(
          key: 'worst',
          label: 'The worst that could happen',
          isFilled: _worstFilled,
        ),
        ExercisePart<PredictOutcomeAnswers>(
          key: 'best',
          label: 'The best that could happen',
          isFilled: _bestFilled,
        ),
        ExercisePart<PredictOutcomeAnswers>(
          key: 'likely',
          label: 'What is most likely',
          isFilled: _likelyFilled,
        ),
      ],
    );
