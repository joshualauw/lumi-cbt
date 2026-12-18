/// App-settings key for the device-local Diary reminder preference.
const String diaryReminderKey = 'diary_reminder';

/// Device-local Diary reminder preference: enabled flag and clock time.
class DiaryReminderSetting {
  const DiaryReminderSetting({
    this.enabled = false,
    this.hour = 20,
    this.minute = 0,
  });

  final bool enabled;
  final int hour;
  final int minute;

  DiaryReminderSetting copyWith({bool? enabled, int? hour, int? minute}) =>
      DiaryReminderSetting(
        enabled: enabled ?? this.enabled,
        hour: hour ?? this.hour,
        minute: minute ?? this.minute,
      );

  /// Encodes as `<0|1>:<HH>:<MM>` for `app_settings`.
  String encode() {
    final flag = enabled ? '1' : '0';
    final hh = hour.toString().padLeft(2, '0');
    final mm = minute.toString().padLeft(2, '0');
    return '$flag:$hh:$mm';
  }

  /// Decodes from `app_settings`; falls back to default (off at 20:00) on
  /// null or malformed values.
  factory DiaryReminderSetting.decode(String? raw) {
    if (raw == null) return const DiaryReminderSetting();
    final parts = raw.split(':');
    if (parts.length != 3) return const DiaryReminderSetting();
    final flag = parts[0];
    if (flag != '0' && flag != '1') return const DiaryReminderSetting();
    final hour = int.tryParse(parts[1]);
    final minute = int.tryParse(parts[2]);
    if (hour == null ||
        minute == null ||
        hour < 0 ||
        hour > 23 ||
        minute < 0 ||
        minute > 59) {
      return const DiaryReminderSetting();
    }
    return DiaryReminderSetting(
      enabled: flag == '1',
      hour: hour,
      minute: minute,
    );
  }

  @override
  bool operator ==(Object other) =>
      other is DiaryReminderSetting &&
      other.enabled == enabled &&
      other.hour == hour &&
      other.minute == minute;

  @override
  int get hashCode => Object.hash(enabled, hour, minute);
}
