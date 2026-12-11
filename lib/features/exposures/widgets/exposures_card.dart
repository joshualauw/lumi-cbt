import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../db/daos/exposures_dao.dart';
import '../../../shared/delete_action.dart';
import '../../../shared/edit_action.dart';
import '../../../shared/menu_label.dart';
import '../../../theme/spacing.dart';
import '../../diary/logic/diary_day.dart';
import '../../diary/providers/diary_providers.dart';
import '../logic/exposure_score.dart';
import '../providers/exposure_providers.dart';
import 'exposure_dialog.dart';
import 'score_pill.dart';
import 'thought_picker_sheet.dart';

/// The selected day's exposures under the day panel: one row each, a message
/// when there are none, and a button to add one. Each row's menu edits or
/// deletes it.
class ExposuresCard extends ConsumerWidget {
  const ExposuresCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(diaryViewProvider).selected;
    final key = dayKey(selected);
    final rows =
        ref.watch(exposuresForDayProvider(key)).value ??
        const <ExposureOnDay>[];
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card.outlined(
      margin: const EdgeInsets.fromLTRB(
        Spacing.lg,
        Spacing.sm,
        Spacing.lg,
        Spacing.lg,
      ),
      child: Padding(
        padding: const EdgeInsets.all(Spacing.lg),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Expanded(
                  child: Text('Exposures', style: theme.textTheme.titleMedium),
                ),
                if (rows.isNotEmpty)
                  Text(
                    '${rows.length}',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
              ],
            ),
            if (rows.isEmpty)
              Padding(
                padding: const EdgeInsets.only(top: Spacing.md),
                child: Text(
                  'No exposures this day.',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              )
            else
              for (var i = 0; i < rows.length; i++) ...[
                if (i == 0) const SizedBox(height: Spacing.md),
                if (i > 0) const SizedBox(height: Spacing.sm),
                _ExposureRow(row: rows[i], day: selected, dayKey: key),
              ],
            const SizedBox(height: Spacing.md),
            FilledButton.tonalIcon(
              onPressed: () => _add(context, ref, key),
              icon: const Icon(Icons.add),
              label: const Text('Add exposure'),
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// The sheet, then the dialog for the thought it returns.
  Future<void> _add(BuildContext context, WidgetRef ref, String key) async {
    final pick = await showThoughtPickerSheet(context, day: key);
    if (pick == null || !context.mounted) return;
    switch (pick) {
      case PickedThought(:final thought):
        await showExposureDialog(
          context,
          thoughtId: thought.id,
          situation: thought.situation,
          anxiousThought: thought.anxiousThought,
          day: key,
        );
      case PickedExposure(:final exposure):
        await showExposureDialog(
          context,
          thoughtId: exposure.exposure.thoughtId,
          situation: exposure.situation,
          anxiousThought: exposure.anxiousThought,
          day: key,
          existing: exposure.exposure,
        );
    }
  }
}

enum _ExposureAction { edit, delete }

class _ExposureRow extends ConsumerWidget {
  const _ExposureRow({
    required this.row,
    required this.day,
    required this.dayKey,
  });

  final ExposureOnDay row;
  final DateTime day;
  final String dayKey;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final exposure = row.exposure;
    final note = exposure.note;

    // Top row: score pill on the left, 48x48 menu on the right. Below:
    // full-width situation, anxious thought, and optional note.
    return Material(
      color: colors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => context.push('/thoughts/${exposure.thoughtId}'),
        excludeFromSemantics: true,
        child: Padding(
          padding: const EdgeInsets.fromLTRB(
            Spacing.md,
            Spacing.xs,
            Spacing.xs,
            Spacing.md,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  ExcludeSemantics(child: ScorePill(score: exposure.score)),
                  const Spacer(),
                  PopupMenuButton<_ExposureAction>(
                    tooltip: 'Exposure actions',
                    icon: const Icon(Icons.more_vert),
                    iconSize: 20,
                    // A full 48 by 48 target, not just a padded tap area.
                    style: IconButton.styleFrom(
                      minimumSize: const Size(48, 48),
                    ),
                    onSelected: (action) => switch (action) {
                      _ExposureAction.edit => showExposureDialog(
                        context,
                        thoughtId: exposure.thoughtId,
                        situation: row.situation,
                        anxiousThought: row.anxiousThought,
                        day: dayKey,
                        existing: exposure,
                      ),
                      _ExposureAction.delete => _delete(context, ref),
                    },
                    itemBuilder: (context) => const [
                      PopupMenuItem(
                        value: _ExposureAction.edit,
                        child: MenuLabel(icon: editIcon, text: 'Edit'),
                      ),
                      PopupMenuItem(
                        value: _ExposureAction.delete,
                        child: MenuLabel(icon: deleteIcon, text: 'Delete'),
                      ),
                    ],
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.only(right: Spacing.sm),
                child: Semantics(
                  container: true,
                  button: true,
                  excludeSemantics: true,
                  onTap: () => context.push('/thoughts/${exposure.thoughtId}'),
                  label:
                      '${row.situation}. ${row.anxiousThought}. '
                      '${spokenScore(exposure.score)}.'
                      '${note.isEmpty ? '' : ' $note'}',
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        row.situation,
                        style: theme.textTheme.bodySmall?.copyWith(
                          color: colors.onSurfaceVariant,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        row.anxiousThought,
                        style: theme.textTheme.bodyMedium?.copyWith(
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                      if (note.isNotEmpty) ...[
                        const SizedBox(height: Spacing.sm),
                        Text(note, style: theme.textTheme.bodyLarge),
                      ],
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Future<void> _delete(BuildContext context, WidgetRef ref) async {
    final confirmed = await confirmDelete(
      context,
      title: 'Delete this exposure?',
      message:
          'The exposure for ${formatDayShort(day)} will be deleted. This '
          'cannot be undone.',
    );
    if (confirmed) {
      await ref.read(exposuresDaoProvider).deleteExposure(row.exposure.id);
    }
  }
}
