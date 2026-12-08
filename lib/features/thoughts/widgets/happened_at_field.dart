import 'package:material_ui/material_ui.dart';

import '../logic/thought_date.dart';

final DateTime earliestHappenedAt = DateTime(2000);

/// Date picker, then time picker; cancelling keeps the value. The picker stops at
/// today, so a future time of day is caught on save and shown in [errorText].
class HappenedAtField extends StatelessWidget {
  const HappenedAtField({
    super.key,
    required this.value,
    required this.onChanged,
    this.errorText,
    this.now = DateTime.now,
  });

  final int value;
  final ValueChanged<int> onChanged;
  final String? errorText;

  final DateTime Function() now;

  Future<void> _pick(BuildContext context) async {
    final current = DateTime.fromMillisecondsSinceEpoch(value);
    final today = now();

    final date = await showDatePicker(
      context: context,
      // The picker needs its start date inside its range.
      initialDate: current.isBefore(earliestHappenedAt)
          ? earliestHappenedAt
          : current,
      firstDate: earliestHappenedAt,
      lastDate: DateTime(today.year, today.month, today.day),
    );
    if (date == null || !context.mounted) return;

    final time = await showTimePicker(
      context: context,
      initialTime: TimeOfDay.fromDateTime(current),
    );
    if (time == null) return;

    onChanged(
      DateTime(
        date.year,
        date.month,
        date.day,
        time.hour,
        time.minute,
      ).millisecondsSinceEpoch,
    );
  }

  @override
  Widget build(BuildContext context) {
    final formatted = formatThoughtDate(value);

    return Semantics(
      button: true,
      excludeSemantics: true,
      label: 'When it happened, $formatted',
      onTap: () => _pick(context),
      child: InkWell(
        onTap: () => _pick(context),
        borderRadius: BorderRadius.circular(4),
        child: InputDecorator(
          decoration: InputDecoration(
            labelText: 'When it happened',
            border: const OutlineInputBorder(),
            errorText: errorText,
            suffixIcon: const Icon(Icons.calendar_today_outlined),
          ),
          child: Text(formatted),
        ),
      ),
    );
  }
}
