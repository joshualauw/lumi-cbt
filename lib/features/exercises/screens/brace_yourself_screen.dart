import 'package:material_ui/material_ui.dart';

import '../logic/brace_yourself_answers.dart';
import '../providers/exercise_providers.dart';
import '../widgets/exercise_catalog.dart';
import '../widgets/exercise_view_scaffold.dart';
import '../widgets/exercise_view_sections.dart';

/// Read-only view of a saved Brace yourself on one thought.
class BraceYourselfScreen extends StatelessWidget {
  const BraceYourselfScreen({super.key, required this.thoughtId});

  final int thoughtId;

  @override
  Widget build(BuildContext context) {
    return ExerciseViewScaffold<BraceYourselfAnswers>(
      thoughtId: thoughtId,
      exercise: braceYourselfExercise,
      recordProvider: braceYourselfRecordProvider.call,
      deleteTitle: 'Delete this Brace yourself?',
      deleteMessage:
          'Your answers are deleted. The thought stays. This cannot be undone.',
      sectionsBuilder: (answers) => [
        ExerciseTextSection(
          heading:
              'What will you do if you are forced into this situation again?',
          value: answers.action,
        ),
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
      ],
    );
  }
}
