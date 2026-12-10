import 'package:material_ui/material_ui.dart';

import '../../../shared/info_action.dart';
import '../../../shared/intro_sheet.dart';
import 'exercise_catalog.dart';

/// The info icon of an exercise's screens: named "About" and the exercise's
/// name, it opens the exercise's intro as a bottom sheet over the screen. The
/// sheet reads the catalog entry, so its numbered parts are the same labels
/// the doneness counts.
class ExerciseInfoButton extends StatelessWidget {
  const ExerciseInfoButton(this.exercise, {super.key});

  final ExerciseInfo exercise;

  @override
  Widget build(BuildContext context) {
    return InfoIconButton(
      tooltip: 'About ${exercise.name}',
      onPressed: () => showIntroSheet(
        context,
        icon: exercise.icon,
        name: exercise.name,
        about: exercise.about,
        sectionTitle: 'You will write down',
        lines: exercise.parts.labels,
        numbered: true,
      ),
    );
  }
}
