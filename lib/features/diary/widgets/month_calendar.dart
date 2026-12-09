import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../db/app_database.dart';
import '../../../theme/spacing.dart';
import '../logic/diary_day.dart';
import '../logic/month_grid.dart';
import '../logic/mood.dart';
import '../providers/diary_providers.dart';
import 'day_cell.dart';

/// One month as a grid, Monday first, with the month header: its title, a
/// Today button and the Previous and Next month buttons.
class MonthCalendar extends ConsumerWidget {
  const MonthCalendar({super.key});

  /// A full 48 by 48 target, not just a padded tap area.
  static final _monthButton = IconButton.styleFrom(
    minimumSize: const Size(48, 48),
  );

  static const _weekdayLetters = ['M', 'T', 'W', 'T', 'F', 'S', 'S'];

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final view = ref.watch(diaryViewProvider);
    final controller = ref.read(diaryViewProvider.notifier);
    final now = ref.watch(diaryClockProvider)();
    final today = DateTime(now.year, now.month, now.day);
    final entries =
        ref
            .watch(monthEntriesProvider((year: view.year, month: view.month)))
            .value ??
        const {};
    final onCurrentMonth = view.year == today.year && view.month == today.month;
    final away = !onCurrentMonth || view.selected != today;
    final theme = Theme.of(context);

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: Spacing.sm),
      child: Column(
        children: [
          Padding(
            padding: const EdgeInsets.only(left: Spacing.sm),
            child: Row(
              children: [
                Expanded(
                  child: Text(
                    '${monthName(view.month)} ${view.year}',
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                if (away)
                  TextButton(
                    onPressed: controller.goToToday,
                    child: const Text('Today'),
                  ),
                IconButton(
                  style: _monthButton,
                  tooltip: 'Previous month',
                  onPressed: controller.previousMonth,
                  icon: const Icon(Icons.chevron_left),
                ),
                IconButton(
                  style: _monthButton,
                  tooltip: 'Next month',
                  onPressed: onCurrentMonth ? null : controller.nextMonth,
                  icon: const Icon(Icons.chevron_right),
                ),
              ],
            ),
          ),
          Row(
            children: [
              for (final letter in _weekdayLetters)
                Expanded(
                  child: SizedBox(
                    height: 24,
                    child: Center(
                      child: Text(
                        letter,
                        style: theme.textTheme.labelSmall?.copyWith(
                          color: theme.colorScheme.onSurfaceVariant,
                        ),
                      ),
                    ),
                  ),
                ),
            ],
          ),
          for (final week in monthWeeks(view.year, view.month))
            Row(
              children: [
                for (final day in week)
                  Expanded(
                    child: day == null
                        ? const SizedBox(height: DayCell.height)
                        : _cell(
                            DateTime(view.year, view.month, day),
                            entries,
                            today,
                            view.selected,
                            controller,
                          ),
                  ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _cell(
    DateTime date,
    Map<String, DiaryEntry> entries,
    DateTime today,
    DateTime selected,
    DiaryViewController controller,
  ) {
    final entry = entries[dayKey(date)];
    return DayCell(
      date: date,
      mood: entry == null ? null : Mood.fromValue(entry.mood),
      isToday: date == today,
      isSelected: date == selected,
      isFuture: date.isAfter(today),
      onTap: () => controller.selectDay(date),
    );
  }
}
