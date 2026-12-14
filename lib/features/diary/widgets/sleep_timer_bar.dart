import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/spacing.dart';
import '../logic/daily_basics.dart';
import '../logic/diary_day.dart';
import '../providers/diary_providers.dart';

/// Live sleep timer at the top of Diary:
/// - Idle: **Start sleep** button.
/// - Active: `Sleeping since HH:mm` with **Wake up** and **Cancel** buttons.
class SleepTimerBar extends ConsumerWidget {
  const SleepTimerBar({super.key});

  Future<void> _startSleep(WidgetRef ref) async {
    final nowMs = ref.read(diaryClockProvider)().millisecondsSinceEpoch;
    await saveSleepTimerStartedAt(ref, nowMs);
  }

  Future<void> _cancelSleep(WidgetRef ref) async {
    await clearSleepTimerStartedAt(ref);
  }

  Future<void> _wakeUp(WidgetRef ref, int startMs) async {
    final now = ref.read(diaryClockProvider)();
    var endMs = now.millisecondsSinceEpoch;
    if (endMs <= startMs) {
      endMs = startMs + const Duration(minutes: 1).inMilliseconds;
    }
    final rawHours = (endMs - startMs) / Duration.millisecondsPerHour;
    final hours = rawHours > maxSleepHours ? maxSleepHours : rawHours;

    final todayKey = dayKey(now);
    final dao = ref.read(dailyBasicsDaoProvider);
    final existing = await dao.watchDay(todayKey).first;

    await clearSleepTimerStartedAt(ref);
    await dao.saveForDay(
      day: todayKey,
      sleepHours: hours,
      sleepStart: startMs,
      sleepEnd: endMs,
      sleepNote: existing?.sleepNote ?? '',
      movement: existing?.movement,
      movementNote: existing?.movementNote ?? '',
      eating: existing?.eating,
      eatingNote: existing?.eatingNote ?? '',
      now: endMs,
    );
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final activeStartMs = ref.watch(sleepTimerStartedAtProvider).value;
    final isSleeping = activeStartMs != null;

    return Card.outlined(
      margin: const EdgeInsets.fromLTRB(Spacing.lg, Spacing.sm, Spacing.lg, 0),
      child: Padding(
        padding: const EdgeInsets.all(Spacing.md),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Row(
              children: [
                Icon(Icons.bedtime_outlined, size: 18, color: colors.primary),
                const SizedBox(width: Spacing.sm),
                Expanded(
                  child: Text(
                    'Sleep timer',
                    style: theme.textTheme.titleSmall,
                  ),
                ),
                if (isSleeping)
                  Text(
                    'Sleeping since ${formatClockTime(activeStartMs)}',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colors.primary,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
              ],
            ),
            const SizedBox(height: Spacing.sm),
            if (!isSleeping)
              FilledButton.tonalIcon(
                onPressed: () => _startSleep(ref),
                icon: const Icon(Icons.bedtime_outlined),
                label: const Text('Start sleep'),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
              )
            else
              Row(
                children: [
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: () => _wakeUp(ref, activeStartMs),
                      icon: const Icon(Icons.wb_sunny_outlined),
                      label: const Text('Wake up'),
                      style: FilledButton.styleFrom(
                        minimumSize: const Size.fromHeight(48),
                      ),
                    ),
                  ),
                  const SizedBox(width: Spacing.sm),
                  OutlinedButton(
                    onPressed: () => _cancelSleep(ref),
                    style: OutlinedButton.styleFrom(
                      minimumSize: const Size(48, 48),
                    ),
                    child: const Text('Cancel'),
                  ),
                ],
              ),
          ],
        ),
      ),
    );
  }
}
