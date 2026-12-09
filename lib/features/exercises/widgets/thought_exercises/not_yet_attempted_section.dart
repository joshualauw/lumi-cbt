import 'package:material_ui/material_ui.dart';

import '../../../../theme/spacing.dart';
import '../exercise_catalog.dart';
import 'not_yet_attempted_row.dart';

/// The exercises a thought has no record of, collapsed under a header with
/// their count. Expansion is plain widget state, so a reopened thought
/// starts collapsed again.
class NotYetAttemptedSection extends StatefulWidget {
  const NotYetAttemptedSection({
    super.key,
    required this.exercises,
    required this.thoughtId,
  });

  final List<ExerciseInfo> exercises;
  final int thoughtId;

  @override
  State<NotYetAttemptedSection> createState() => _NotYetAttemptedSectionState();
}

class _NotYetAttemptedSectionState extends State<NotYetAttemptedSection> {
  bool _open = false;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final count = widget.exercises.length;
    final spoken =
        'Not yet attempted, $count ${count == 1 ? 'exercise' : 'exercises'}, '
        '${_open ? 'expanded' : 'collapsed'}';
    void toggle() => setState(() => _open = !_open);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: Spacing.xl),
        Semantics(
          container: true,
          button: true,
          excludeSemantics: true,
          label: spoken,
          onTap: toggle,
          child: InkWell(
            onTap: toggle,
            child: ConstrainedBox(
              constraints: const BoxConstraints(minHeight: 48),
              child: Row(
                children: [
                  Expanded(
                    child: Text(
                      'Not yet attempted ($count)',
                      style: theme.textTheme.titleMedium,
                    ),
                  ),
                  Icon(
                    _open ? Icons.expand_less : Icons.expand_more,
                    color: theme.colorScheme.onSurfaceVariant,
                  ),
                ],
              ),
            ),
          ),
        ),
        if (_open)
          for (final exercise in widget.exercises)
            NotYetAttemptedRow(exercise: exercise, thoughtId: widget.thoughtId),
      ],
    );
  }
}
