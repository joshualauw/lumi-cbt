import 'package:material_ui/material_ui.dart';

import '../../../shared/catalog_card.dart';
import 'exercise_catalog.dart';

/// One exercise in the Exercises area: an icon in a tonal circle, its name and
/// a one-line description. Tapping it opens the exercise.
class ExerciseCard extends StatelessWidget {
  const ExerciseCard({super.key, required this.exercise, required this.onTap});

  final ExerciseInfo exercise;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return CatalogCard(
      icon: exercise.icon,
      title: exercise.name,
      hint: exercise.description,
      onTap: onTap,
    );
  }
}
