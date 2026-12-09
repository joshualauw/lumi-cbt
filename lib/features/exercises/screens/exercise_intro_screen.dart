import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/spacing.dart';
import '../widgets/exercise_catalog.dart';

/// What an exercise is and what its parts are, with Start. Start always
/// works: the picker it opens lets the user create a thought on the spot when
/// none is saved yet.
class ExerciseIntroScreen extends StatelessWidget {
  const ExerciseIntroScreen({super.key, required this.exercise});

  final ExerciseInfo exercise;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(exercise.name)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(Spacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: CircleAvatar(
                  radius: 36,
                  backgroundColor: colors.primaryContainer,
                  foregroundColor: colors.onPrimaryContainer,
                  child: Icon(exercise.icon, size: 36),
                ),
              ),
              const SizedBox(height: Spacing.xl),
              Text(exercise.about, style: theme.textTheme.bodyLarge),
              const SizedBox(height: Spacing.xl),
              Text('You will write down', style: theme.textTheme.titleMedium),
              const SizedBox(height: Spacing.sm),
              for (var i = 0; i < exercise.parts.labels.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: Spacing.sm),
                  child: Text(
                    '${i + 1}. ${exercise.parts.labels[i]}',
                    style: theme.textTheme.bodyLarge,
                  ),
                ),
              const SizedBox(height: Spacing.xl),
              FilledButton(
                onPressed: () => context.push(exercise.pickRoute),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                child: const Text('Start'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
