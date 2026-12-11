import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../db/app_database.dart';
import '../../../shared/delete_action.dart';
import '../../../shared/edit_action.dart';
import '../../../theme/spacing.dart';
import '../logic/daily_basics.dart';
import '../logic/diary_day.dart';
import '../providers/diary_providers.dart';

/// The selected day's daily basics under the day panel: Sleep, Movement, and
/// Eating with optional notes, or a message and button when nothing is logged.
class DailyBasicsCard extends ConsumerWidget {
  const DailyBasicsCard({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final selected = ref.watch(diaryViewProvider).selected;
    final key = dayKey(selected);
    final log = ref.watch(dayDailyBasicsProvider(key)).value;
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Card.outlined(
      margin: const EdgeInsets.fromLTRB(Spacing.lg, Spacing.sm, Spacing.lg, 0),
      child: Stack(
        children: [
          Padding(
            padding: const EdgeInsets.all(Spacing.lg),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.stretch,
              children: [
                Padding(
                  padding: EdgeInsets.only(right: log == null ? 0 : 96),
                  child: Text(
                    'Daily basics',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                const SizedBox(height: Spacing.md),
                if (log == null) ...[
                  Text(
                    'Nothing logged for this day.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                  const SizedBox(height: Spacing.md),
                  FilledButton.tonalIcon(
                    onPressed: () => context.push('/diary/$key/basics'),
                    icon: const Icon(Icons.add),
                    label: const Text('Log daily basics'),
                    style: FilledButton.styleFrom(
                      minimumSize: const Size.fromHeight(48),
                    ),
                  ),
                ] else ...[
                  _BasicRow(
                    label: 'Sleep',
                    value: log.sleepHours == null
                        ? null
                        : formatSleepHours(log.sleepHours!),
                    note: log.sleepNote,
                  ),
                  const SizedBox(height: Spacing.sm),
                  _BasicRow(
                    label: 'Movement',
                    value: MovementLevel.fromName(log.movement)?.label,
                    note: log.movementNote,
                  ),
                  const SizedBox(height: Spacing.sm),
                  _BasicRow(
                    label: 'Eating',
                    value: EatingQuality.fromName(log.eating)?.label,
                    note: log.eatingNote,
                  ),
                ],
              ],
            ),
          ),
          if (log != null)
            Positioned(
              top: Spacing.xs,
              right: 0,
              child: Row(
                children: [
                  EditIconButton(
                    tooltip: 'Edit daily basics',
                    onPressed: () => context.push('/diary/$key/basics'),
                  ),
                  DeleteIconButton(
                    tooltip: 'Delete daily basics',
                    onPressed: () => _delete(context, ref, selected, log),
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
    DailyBasicsLog log,
  ) async {
    final confirmed = await confirmDelete(
      context,
      title: 'Delete daily basics?',
      message:
          'The daily basics for ${formatDayShort(day)} will be deleted. This '
          'cannot be undone.',
    );
    if (confirmed) {
      await ref.read(dailyBasicsDaoProvider).deleteForDay(log.day);
    }
  }
}

class _BasicRow extends StatelessWidget {
  const _BasicRow({
    required this.label,
    required this.value,
    required this.note,
  });

  final String label;
  final String? value;
  final String note;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final hasValue = value != null;

    return Container(
      padding: const EdgeInsets.all(Spacing.md),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  label,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: hasValue
                        ? colors.onSurface
                        : colors.onSurfaceVariant,
                    fontWeight: hasValue ? FontWeight.w500 : FontWeight.w400,
                  ),
                ),
              ),
              if (hasValue)
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: Spacing.md,
                    vertical: Spacing.xs,
                  ),
                  decoration: BoxDecoration(
                    color: colors.secondaryContainer,
                    borderRadius: BorderRadius.circular(999),
                  ),
                  child: Text(
                    value!,
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colors.onSecondaryContainer,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                )
              else
                Text(
                  'Not logged',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
            ],
          ),
          if (note.isNotEmpty) ...[
            const SizedBox(height: Spacing.xs),
            Text(note, style: theme.textTheme.bodyMedium),
          ],
        ],
      ),
    );
  }
}
