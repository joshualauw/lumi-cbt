import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../db/app_database.dart';
import '../../../theme/spacing.dart';
import '../../exercises/providers/exercise_providers.dart';
import '../../exercises/widgets/exercise_catalog.dart';
import '../providers/exposure_providers.dart';

/// Lists the parent thought's attempted exercises on Exposure detail so the user
/// can see which ones have been compared and open each comparison screen.
class ExposureComparisonsSection extends ConsumerWidget {
  const ExposureComparisonsSection({
    super.key,
    required this.exposureId,
    required this.thoughtId,
  });

  final int exposureId;
  final int thoughtId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    final allExercises =
        ref.watch(thoughtExercisesProvider(thoughtId)).value ??
        const <ThoughtExercise>[];
    final attempted = [
      for (final e in allExercises)
        if (e.doneness != null) e.exercise,
    ];
    final comparisons =
        ref.watch(exposureComparisonsProvider(exposureId)).value ??
        const <String, ExposureComparison>{};

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: Spacing.xl),
        Text('Exercise comparisons', style: theme.textTheme.titleMedium),
        const SizedBox(height: Spacing.sm),
        if (attempted.isEmpty)
          Card.outlined(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(Spacing.lg),
              child: Text(
                'No exercises attempted on this thought yet.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),
          )
        else
          for (var i = 0; i < attempted.length; i++) ...[
            if (i > 0) const SizedBox(height: Spacing.sm),
            _ComparisonRow(
              exposureId: exposureId,
              exercise: attempted[i],
              comparison: comparisons[attempted[i].key],
            ),
          ],
      ],
    );
  }
}

class _ComparisonRow extends StatelessWidget {
  const _ComparisonRow({
    required this.exposureId,
    required this.exercise,
    required this.comparison,
  });

  final int exposureId;
  final ExerciseInfo exercise;
  final ExposureComparison? comparison;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final body = comparison?.body ?? '';
    final compared = body.isNotEmpty;

    void open() => context.push('/exposures/$exposureId/compare/${exercise.slug}');

    final semanticLabel = compared
        ? '${exercise.name}, Compared, $body'
        : '${exercise.name}, Not compared';

    return Semantics(
      container: true,
      button: true,
      excludeSemantics: true,
      onTap: open,
      label: semanticLabel,
      child: Card.outlined(
        margin: EdgeInsets.zero,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: open,
          excludeFromSemantics: true,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 56),
            child: Padding(
              padding: const EdgeInsets.all(Spacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(exercise.icon, color: colors.primary),
                      const SizedBox(width: Spacing.md),
                      Expanded(
                        child: Text(
                          exercise.name,
                          style: theme.textTheme.titleSmall,
                        ),
                      ),
                      const SizedBox(width: Spacing.sm),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 10,
                          vertical: 4,
                        ),
                        decoration: BoxDecoration(
                          color: compared
                              ? colors.primaryContainer
                              : colors.surfaceContainerHighest,
                          borderRadius: BorderRadius.circular(12),
                        ),
                        child: Text(
                          compared ? 'Compared' : 'Not compared',
                          style: theme.textTheme.labelMedium?.copyWith(
                            color: compared
                                ? colors.onPrimaryContainer
                                : colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                      const SizedBox(width: Spacing.xs),
                      Icon(Icons.chevron_right, color: colors.onSurfaceVariant),
                    ],
                  ),
                  if (compared) ...[
                    const SizedBox(height: Spacing.sm),
                    Text(body, style: theme.textTheme.bodyMedium),
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
