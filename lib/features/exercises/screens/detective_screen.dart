import 'package:material_ui/material_ui.dart';

import '../logic/detective_answers.dart';
import '../providers/exercise_providers.dart';
import '../widgets/exercise_catalog.dart';
import '../widgets/exercise_view_scaffold.dart';
import '../widgets/exercise_view_sections.dart';

/// Read-only sections for Detective, shared by the exercise view and
/// exposure comparison screens.
List<Widget> buildDetectiveSections(DetectiveAnswers answers) => [
  ExerciseListSection(
    heading: 'Clues that make it feel true',
    items: answers.trueClues,
  ),
  ExerciseListSection(
    heading: 'Clues that disprove it',
    items: answers.disproveClues,
  ),
  ExerciseTextSection(
    heading: 'A realistic thought',
    value: answers.statement,
  ),
];

/// Read-only view of a saved Detective on one thought.
class DetectiveScreen extends StatelessWidget {
  const DetectiveScreen({super.key, required this.thoughtId});

  final int thoughtId;

  @override
  Widget build(BuildContext context) {
    return ExerciseViewScaffold<DetectiveAnswers>(
      thoughtId: thoughtId,
      exercise: detectiveExercise,
      recordProvider: detectiveRecordProvider.call,
      deleteTitle: 'Delete this Detective?',
      deleteMessage:
          'Its clues and realistic thought are deleted. The thought stays. '
          'This cannot be undone.',
      sectionsBuilder: buildDetectiveSections,
    );
  }
}
