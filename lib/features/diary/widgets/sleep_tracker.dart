import 'package:material_ui/material_ui.dart';

import '../../../theme/spacing.dart';
import '../logic/daily_basics.dart';

/// Sleep section for Daily basics allowing manual **Bedtime** and **Wake up**
/// time selection (crossing midnight automatically) and clearing the logged
/// sleep.
class SleepTracker extends StatelessWidget {
  const SleepTracker({
    super.key,
    required this.sleepHours,
    required this.sleepStart,
    required this.sleepEnd,
    required this.onPickBedtime,
    required this.onPickWakeTime,
    required this.onClear,
  });

  final double? sleepHours;
  final int? sleepStart;
  final int? sleepEnd;
  final VoidCallback onPickBedtime;
  final VoidCallback onPickWakeTime;
  final VoidCallback onClear;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final isSet = sleepHours != null;

    final bedtimeText = sleepStart != null
        ? formatClockTime(sleepStart!)
        : 'Set time';
    final wakeTimeText = sleepEnd != null
        ? formatClockTime(sleepEnd!)
        : 'Set time';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Row(
          children: [
            Expanded(
              child: Text(
                'Sleep',
                style: theme.textTheme.labelLarge?.copyWith(
                  color: colors.primary,
                ),
              ),
            ),
            if (isSet) ...[
              Text(
                formatSleepHours(sleepHours!),
                style: theme.textTheme.titleSmall?.copyWith(
                  fontWeight: FontWeight.w600,
                ),
              ),
              const SizedBox(width: Spacing.xs),
              TextButton(
                onPressed: onClear,
                style: TextButton.styleFrom(minimumSize: const Size(48, 48)),
                child: const Text('Clear'),
              ),
            ] else
              Padding(
                padding: const EdgeInsets.symmetric(vertical: Spacing.sm),
                child: Text(
                  'Not set',
                  style: theme.textTheme.bodyMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: Spacing.xs),
        Row(
          children: [
            Expanded(
              child: _TimePickerTile(
                label: 'Bedtime',
                value: bedtimeText,
                onTap: onPickBedtime,
              ),
            ),
            const SizedBox(width: Spacing.sm),
            Expanded(
              child: _TimePickerTile(
                label: 'Wake up',
                value: wakeTimeText,
                onTap: onPickWakeTime,
              ),
            ),
          ],
        ),
      ],
    );
  }
}

class _TimePickerTile extends StatelessWidget {
  const _TimePickerTile({
    required this.label,
    required this.value,
    required this.onTap,
  });

  final String label;
  final String value;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    return Semantics(
      button: true,
      label: '$label: $value',
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(
            horizontal: Spacing.md,
            vertical: Spacing.sm,
          ),
          decoration: BoxDecoration(
            color: colors.surfaceContainerLow,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: colors.outlineVariant),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisSize: MainAxisSize.min,
            children: [
              Text(
                label,
                style: theme.textTheme.labelSmall?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
              const SizedBox(height: 2),
              Text(value, style: theme.textTheme.bodyMedium),
            ],
          ),
        ),
      ),
    );
  }
}
