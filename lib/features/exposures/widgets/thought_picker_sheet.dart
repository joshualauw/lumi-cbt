import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../db/daos/exposures_dao.dart';
import '../../../db/daos/thoughts_dao.dart';
import '../../../theme/spacing.dart';
import '../../thoughts/providers/thought_providers.dart';
import '../logic/exposure_score.dart';
import '../providers/exposure_providers.dart';

/// What the thought picker returns: a thought not yet faced that day, or the
/// exposure that thought already has that day.
sealed class ThoughtPick {
  const ThoughtPick();
}

class PickedThought extends ThoughtPick {
  const PickedThought(this.thought);

  final ThoughtSummary thought;
}

class PickedExposure extends ThoughtPick {
  const PickedExposure(this.exposure);

  final ExposureOnDay exposure;
}

/// Opens the sheet that asks which thought was faced on [day]
/// (`YYYY-MM-DD`). Returns null when it is closed without a choice.
Future<ThoughtPick?> showThoughtPickerSheet(
  BuildContext context, {
  required String day,
}) {
  return showModalBottomSheet<ThoughtPick>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    constraints: BoxConstraints(
      maxHeight: MediaQuery.sizeOf(context).height * 0.7,
    ),
    builder: (_) => _ThoughtPickerSheet(day: day),
  );
}

class _ThoughtPickerSheet extends ConsumerWidget {
  const _ThoughtPickerSheet({required this.day});

  final String day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final thoughts =
        ref.watch(thoughtsProvider).value ?? const <ThoughtSummary>[];
    final onDay =
        ref.watch(exposuresForDayProvider(day)).value ??
        const <ExposureOnDay>[];
    final logged = <int, ExposureOnDay>{
      for (final e in onDay) e.exposure.thoughtId: e,
    };

    return Column(
      mainAxisSize: MainAxisSize.min,
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Padding(
          padding: const EdgeInsets.fromLTRB(
            Spacing.xl,
            Spacing.sm,
            Spacing.xl,
            Spacing.sm,
          ),
          child: Text(
            'Which thought did you face?',
            style: theme.textTheme.titleMedium,
          ),
        ),
        if (thoughts.isEmpty)
          Padding(
            padding: const EdgeInsets.fromLTRB(
              Spacing.xl,
              Spacing.xl,
              Spacing.xl,
              Spacing.xxl,
            ),
            child: Text(
              'You have no thoughts yet. Capture one in Thoughts first.',
              textAlign: TextAlign.center,
              style: theme.textTheme.bodyMedium?.copyWith(
                color: theme.colorScheme.onSurfaceVariant,
              ),
            ),
          )
        else
          Flexible(
            child: ListView(
              shrinkWrap: true,
              padding: const EdgeInsets.only(bottom: Spacing.lg),
              children: [
                for (final thought in thoughts)
                  _PickerRow(
                    thought: thought,
                    logged: logged[thought.id],
                    onTap: () => Navigator.of(context).pop(
                      logged[thought.id] == null
                          ? PickedThought(thought)
                          : PickedExposure(logged[thought.id]!),
                    ),
                  ),
              ],
            ),
          ),
      ],
    );
  }
}

class _PickerRow extends StatelessWidget {
  const _PickerRow({
    required this.thought,
    required this.logged,
    required this.onTap,
  });

  final ThoughtSummary thought;
  final ExposureOnDay? logged;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final entry = logged;
    final label =
        '${thought.situation}. ${thought.anxiousThought}.'
        '${entry == null ? '' : ' Logged ${spokenScore(entry.exposure.score)}.'}';

    return Semantics(
      container: true,
      button: true,
      label: label,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        excludeFromSemantics: true,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 64),
          child: Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: Spacing.xl,
              vertical: Spacing.sm,
            ),
            child: ExcludeSemantics(
              child: Row(
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          thought.situation,
                          style: theme.textTheme.bodySmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                        const SizedBox(height: 2),
                        Text(
                          thought.anxiousThought,
                          style: theme.textTheme.bodyLarge,
                        ),
                      ],
                    ),
                  ),
                  if (entry != null) ...[
                    const SizedBox(width: Spacing.md),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 4,
                      ),
                      decoration: BoxDecoration(
                        color: colors.secondaryContainer,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: Text(
                        'Logged ${formatScore(entry.exposure.score)}',
                        style: theme.textTheme.labelMedium?.copyWith(
                          color: colors.onSecondaryContainer,
                        ),
                      ),
                    ),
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
