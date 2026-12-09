import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../db/app_database.dart';
import '../../../shared/delete_action.dart';
import '../../../shared/edit_action.dart';
import '../../../theme/spacing.dart';
import '../logic/diary_day.dart';
import '../logic/mood.dart';
import '../providers/diary_providers.dart';

/// The selected day under the calendar: its date and its entry, or a message
/// when it has none. The trash icon deletes the entry after confirming.
class DayPanel extends ConsumerWidget {
  const DayPanel({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(diaryViewProvider).selected;
    final key = dayKey(selected);
    final entry = ref.watch(dayEntryProvider(key)).value;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final mood = entry == null ? null : Mood.fromValue(entry.mood);

    return Card.outlined(
      margin: const EdgeInsets.fromLTRB(
        Spacing.lg,
        Spacing.sm,
        Spacing.lg,
        Spacing.lg,
      ),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(Spacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Padding(
                  // Room for the icons at the top right.
                  padding: EdgeInsets.only(right: entry == null ? 0 : 96),
                  child: Text(
                    formatDayLong(selected),
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
                const SizedBox(height: Spacing.md),
                if (entry == null) ...[
                  Text(
                    'Nothing written for this day.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: Spacing.lg),
                  FilledButton.tonalIcon(
                    onPressed: () => context.push('/diary/$key/edit'),
                    icon: const Icon(Icons.add),
                    label: const Text('Add entry'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                  ),
                ] else ...[
                  Row(
                    children: [
                      Text(
                        mood?.emoji ?? '',
                        style: const TextStyle(fontSize: 28, height: 1.3),
                      ),
                      const SizedBox(width: Spacing.md),
                      Text(
                        mood?.label ?? '',
                        style: theme.textTheme.titleMedium,
                      ),
                    ],
                  ),
                  if (entry.body.isNotEmpty) ...[
                    const SizedBox(height: Spacing.md),
                    Text(entry.body, style: theme.textTheme.bodyLarge),
                  ],
                ],
              ],
            ),
          ),
          if (entry != null)
            Positioned(
              top: Spacing.xs,
              right: 0,
              child: Row(
                children: [
                  EditIconButton(
                    tooltip: 'Edit entry',
                    onPressed: () => context.push('/diary/$key/edit'),
                  ),
                  DeleteIconButton(
                    tooltip: 'Delete entry',
                    onPressed: () => _delete(context, ref, selected, entry),
                  ),
                ],
              ),
            ),
        ],
      ),
    );
  }

  Future<void> _delete(
    BuildContext context,
    WidgetRef ref,
    DateTime day,
    DiaryEntry entry,
  ) async {
    final confirmed = await confirmDelete(
      context,
      title: 'Delete this entry?',
      message:
          'The entry for ${formatDayShort(day)} will be deleted. This cannot '
          'be undone.',
    );
    if (confirmed) {
      await ref.read(diaryEntriesDaoProvider).deleteEntry(entry.day);
    }
  }
}
