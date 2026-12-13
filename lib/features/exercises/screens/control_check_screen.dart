import 'package:material_ui/material_ui.dart';

import '../logic/control_check_answers.dart';
import '../providers/exercise_providers.dart';
import '../widgets/exercise_catalog.dart';
import '../widgets/exercise_view_scaffold.dart';
import '../widgets/exercise_view_sections.dart';

String? _controlLabel(ControlLevel? level) => switch (level) {
  ControlLevel.inControl => 'In my control',
  ControlLevel.partly => 'Partly',
  ControlLevel.outside => 'Outside my control',
  null => null,
};

/// Read-only sections for Control check, shared by the exercise view and
/// exposure comparison screens.
List<Widget> buildControlCheckSections(ControlCheckAnswers answers) => [
  ExerciseChoiceSection(
    heading: 'Is this in your control?',
    value: _controlLabel(answers.control),
  ),
  ExerciseTextSection(heading: 'Why?', value: answers.reason),
  if (answers.control == ControlLevel.partly ||
      answers.control == ControlLevel.outside)
    ExerciseTextSection(
      heading: "What could help me let go of the part I can't control?",
      value: answers.letGo,
    ),
];

/// Read-only view of a saved Control check on one thought.
class ControlCheckScreen extends StatelessWidget {
  const ControlCheckScreen({super.key, required this.thoughtId});

  final int thoughtId;

  @override
  Widget build(BuildContext context) {
    return ExerciseViewScaffold<ControlCheckAnswers>(
      thoughtId: thoughtId,
      exercise: controlCheckExercise,
      recordProvider: controlCheckRecordProvider.call,
      deleteTitle: 'Delete this Control check?',
      deleteMessage:
          'Your choice and what you wrote are deleted. The thought stays. '
          'This cannot be undone.',
      sectionsBuilder: buildControlCheckSections,
    );
  }
}
