import 'package:material_ui/material_ui.dart';

import '../logic/predict_outcome_answers.dart';
import '../providers/exercise_providers.dart';
import '../widgets/exercise_catalog.dart';
import '../widgets/exercise_view_scaffold.dart';
import '../widgets/exercise_view_sections.dart';

/// Read-only sections for Predict the outcome, shared by the exercise view and
/// exposure comparison screens.
List<Widget> buildPredictOutcomeSections(PredictOutcomeAnswers answers) => [
  ExerciseTextSection(
    heading: 'What is the worst thing that could happen?',
    value: answers.worst,
  ),
  ExerciseTextSection(
    heading: 'What is the best thing that could happen?',
    value: answers.best,
  ),
  ExerciseTextSection(
    heading: 'What is most likely to happen?',
    value: answers.likely,
  ),
];

/// Read-only view of a saved Predict the outcome on one thought.
class PredictOutcomeScreen extends StatelessWidget {
  const PredictOutcomeScreen({super.key, required this.thoughtId});

  final int thoughtId;

  @override
  Widget build(BuildContext context) {
    return ExerciseViewScaffold<PredictOutcomeAnswers>(
      thoughtId: thoughtId,
      exercise: predictOutcomeExercise,
      recordProvider: predictOutcomeRecordProvider.call,
      deleteTitle: 'Delete this Predict the outcome?',
      deleteMessage:
          'Your answers are deleted. The thought stays. This cannot be undone.',
      sectionsBuilder: buildPredictOutcomeSections,
    );
  }
}
