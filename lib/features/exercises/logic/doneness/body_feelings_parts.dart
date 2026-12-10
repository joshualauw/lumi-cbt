import '../body_feelings_answers.dart';
import 'doneness.dart';

bool _placesFilled(BodyFeelingsAnswers a) => a.places.isNotEmpty;

bool _feelFilled(BodyFeelingsAnswers a) =>
    a.places.any((p) => p.text.trim().isNotEmpty);

bool _strengthFilled(BodyFeelingsAnswers a) => a.strength != null;

/// The parts of Body feelings, in the order the intro sheet lists them.
const ExerciseParts<BodyFeelingsAnswers> bodyFeelingsParts =
    ExerciseParts<BodyFeelingsAnswers>(
      parse: BodyFeelingsAnswers.fromJson,
      parts: [
        ExercisePart<BodyFeelingsAnswers>(
          key: 'places',
          label: 'Where you feel it',
          isFilled: _placesFilled,
        ),
        ExercisePart<BodyFeelingsAnswers>(
          key: 'feel',
          label: 'What it feels like',
          isFilled: _feelFilled,
        ),
        ExercisePart<BodyFeelingsAnswers>(
          key: 'strength',
          label: 'How strong it is',
          isFilled: _strengthFilled,
        ),
      ],
    );
