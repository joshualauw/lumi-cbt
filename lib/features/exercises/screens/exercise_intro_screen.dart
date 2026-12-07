import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/spacing.dart';
import '../../thoughts/providers/thought_providers.dart';
import '../widgets/exercise_catalog.dart';

/// Shown on the intro page when no thought is saved yet.
const String needAThoughtMessage =
    'This works on a thought. Capture one first.';

/// What an exercise is and what its parts are, with Start. With no saved
/// thoughts there is nothing to work on, so it invites a first capture
/// instead.
class ExerciseIntroScreen extends ConsumerWidget {
  const ExerciseIntroScreen({super.key, required this.exercise});

  final ExerciseInfo exercise;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final thoughts = ref.watch(thoughtsProvider);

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
              for (var i = 0; i < exercise.parts.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: Spacing.sm),
                  child: Text(
                    '${i + 1}. ${exercise.parts[i]}',
                    style: theme.textTheme.bodyLarge,
                  ),
                ),
              const SizedBox(height: Spacing.xl),
              // Nothing is shown until the thoughts have loaded, so the
              // message never flashes for someone who has thoughts.
              if (thoughts.value case final list?)
                if (list.isEmpty) ...[
                  Text(
                    needAThoughtMessage,
                    style: theme.textTheme.bodyLarge?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: Spacing.lg),
                  FilledButton(
                    onPressed: () => context.push('/thoughts/new'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                    child: const Text('Capture a thought'),
                  ),
                ] else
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
