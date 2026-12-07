String _two(int value) => value.toString().padLeft(2, '0');

/// Capture date and time as `DD/MM/YYYY HH:mm`, for example "06/12/2026 14:30".
/// 24-hour clock, in the device's local time, the same on every device.
String formatThoughtDate(int timestamp) {
  final date = DateTime.fromMillisecondsSinceEpoch(timestamp);
  return '${_two(date.day)}/${_two(date.month)}/${date.year} '
      '${_two(date.hour)}:${_two(date.minute)}';
}
