import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/spacing.dart';
import '../logic/diary_reminder.dart';
import '../logic/diary_reminder_scheduler.dart';
import '../providers/diary_reminder_providers.dart';
import 'settings_tile.dart';

/// The Notification section of Settings: a small label, then the single
/// Diary reminder tile with a bell icon, clock subtitle, and Switch.
class NotificationSection extends ConsumerWidget {
  const NotificationSection({super.key});

  String _subtitle(BuildContext context, DiaryReminderSetting setting) {
    if (!setting.enabled) return 'Off';
    return MaterialLocalizations.of(context).formatTimeOfDay(
      TimeOfDay(hour: setting.hour, minute: setting.minute),
      alwaysUse24HourFormat: MediaQuery.alwaysUse24HourFormatOf(context),
    );
  }

  Future<void> _enableOrChangeTime(
    BuildContext context,
    WidgetRef ref,
    DiaryReminderSetting current,
  ) async {
    if (!current.enabled) {
      final result = await ref
          .read(diaryReminderSchedulerProvider)
          .ensurePermissions();
      if (!context.mounted) return;
      if (result != ReminderPermissionResult.granted) {
        final message = result == ReminderPermissionResult.notificationDenied
            ? 'Turn on notifications in system settings to use Diary reminder.'
            : 'Allow exact alarms in system settings to set an exact reminder time.';
        ScaffoldMessenger.of(
          context,
        ).showSnackBar(SnackBar(content: Text(message)));
        return;
      }
    }

    final picked = await showTimePicker(
      context: context,
      initialTime: TimeOfDay(hour: current.hour, minute: current.minute),
    );
    if (picked == null || !context.mounted) return;

    await saveDiaryReminder(
      ref,
      DiaryReminderSetting(
        enabled: true,
        hour: picked.hour,
        minute: picked.minute,
      ),
    );
  }

  Future<void> _toggle(
    BuildContext context,
    WidgetRef ref,
    DiaryReminderSetting current,
    bool nextEnabled,
  ) async {
    if (nextEnabled) {
      await _enableOrChangeTime(context, ref, current);
      return;
    }
    await saveDiaryReminder(ref, current.copyWith(enabled: false));
  }

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final setting =
        ref.watch(diaryReminderProvider).value ?? const DiaryReminderSetting();

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(
          'Notification',
          style: theme.textTheme.labelLarge?.copyWith(
            color: theme.colorScheme.primary,
          ),
        ),
        const SizedBox(height: Spacing.sm),
        SettingsTile(
          icon: Icons.notifications_outlined,
          title: 'Diary reminder',
          description: _subtitle(context, setting),
          onTap: () => _enableOrChangeTime(context, ref, setting),
          trailing: Switch(
            value: setting.enabled,
            onChanged: (next) => _toggle(context, ref, setting, next),
          ),
        ),
      ],
    );
  }
}
