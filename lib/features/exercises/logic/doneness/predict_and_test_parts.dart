import '../predict_and_test_answers.dart';
import 'doneness.dart';

bool _planFilled(PredictAndTestAnswers a) => a.plan.trim().isNotEmpty;
bool _predictionFilled(PredictAndTestAnswers a) =>
    a.prediction.trim().isNotEmpty;

// The result is only kept while "I tested it" is on.
bool _outcomeFilled(PredictAndTestAnswers a) =>
    a.tested && a.outcome.trim().isNotEmpty;
bool _rightFilled(PredictAndTestAnswers a) => a.tested && a.right != null;

/// The parts of Predict and test, in the order the intro page lists them.
const ExerciseParts<PredictAndTestAnswers> predictAndTestParts =
    ExerciseParts<PredictAndTestAnswers>(
      parse: PredictAndTestAnswers.fromJson,
      parts: [
        ExercisePart<PredictAndTestAnswers>(
          key: 'plan',
          label: 'The test you plan',
          isFilled: _planFilled,
        ),
        ExercisePart<PredictAndTestAnswers>(
          key: 'prediction',
          label: 'What you predict',
          isFilled: _predictionFilled,
        ),
        ExercisePart<PredictAndTestAnswers>(
          key: 'outcome',
          label: 'What happened',
          isFilled: _outcomeFilled,
        ),
        ExercisePart<PredictAndTestAnswers>(
          key: 'right',
          label: 'Whether your prediction was right',
          isFilled: _rightFilled,
        ),
      ],
    );
