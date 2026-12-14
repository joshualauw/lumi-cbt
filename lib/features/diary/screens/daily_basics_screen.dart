import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../db/app_database.dart';
import '../../../shared/choice_boxes.dart';
import '../../../shared/navigation.dart';
import '../../../theme/spacing.dart';
import '../logic/daily_basics.dart';
import '../logic/diary_day.dart';
import '../providers/diary_providers.dart';
import '../widgets/sleep_tracker.dart';

/// The screen to log or edit one day's daily basics (Sleep, Movement, Eating
/// and optional notes). Invalid or future dates close the screen.
class DailyBasicsScreen extends ConsumerWidget {
  const DailyBasicsScreen({super.key, required this.day});

  final String day;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final date = parseDayKey(day);
    final now = ref.read(diaryClockProvider)();
    final today = DateTime(now.year, now.month, now.day);
    if (date == null || date.isAfter(today)) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (context.mounted) popOrGo(context, '/diary');
      });
      return const Scaffold();
    }

    return ref
        .watch(dayDailyBasicsProvider(day))
        .when(
          data: (existing) => Scaffold(
            appBar: AppBar(title: const Text('Daily basics')),
            body: _DailyBasicsForm(
              key: ValueKey(day),
              day: day,
              date: date,
              existing: existing,
            ),
          ),
          loading: () =>
              const Scaffold(body: Center(child: CircularProgressIndicator())),
          error: (_, _) => const Scaffold(
            body: Center(child: Text('Could not open daily basics.')),
          ),
        );
  }
}

class _DailyBasicsForm extends ConsumerStatefulWidget {
  const _DailyBasicsForm({
    super.key,
    required this.day,
    required this.date,
    required this.existing,
  });

  final String day;
  final DateTime date;
  final DailyBasicsLog? existing;

  @override
  ConsumerState<_DailyBasicsForm> createState() => _DailyBasicsFormState();
}

class _DailyBasicsFormState extends ConsumerState<_DailyBasicsForm> {
  late double? _sleepHours = widget.existing?.sleepHours;
  late int? _sleepStart = widget.existing?.sleepStart;
  late int? _sleepEnd = widget.existing?.sleepEnd;
  late MovementLevel? _movement = MovementLevel.fromName(
    widget.existing?.movement,
  );
  late EatingQuality? _eating = EatingQuality.fromName(widget.existing?.eating);
  late final TextEditingController _sleepNote = TextEditingController(
    text: widget.existing?.sleepNote ?? '',
  );
  late final TextEditingController _movementNote = TextEditingController(
    text: widget.existing?.movementNote ?? '',
  );
  late final TextEditingController _eatingNote = TextEditingController(
    text: widget.existing?.eatingNote ?? '',
  );
  bool _saving = false;

  @override
  void initState() {
    super.initState();
    _sleepNote.addListener(_onTextChanged);
    _movementNote.addListener(_onTextChanged);
    _eatingNote.addListener(_onTextChanged);
  }

  void _onTextChanged() => setState(() {});

  @override
  void dispose() {
    _sleepNote.dispose();
    _movementNote.dispose();
    _eatingNote.dispose();
    super.dispose();
  }

  bool get _hasAnyContent =>
      _sleepHours != null ||
      _movement != null ||
      _eating != null ||
      _sleepNote.text.trim().isNotEmpty ||
      _movementNote.text.trim().isNotEmpty ||
      _eatingNote.text.trim().isNotEmpty;

  bool get _canSave => !_saving && (widget.existing != null || _hasAnyContent);

  TimeOfDay _initialBedtime() {
    if (_sleepStart != null) {
      return TimeOfDay.fromDateTime(
        DateTime.fromMillisecondsSinceEpoch(_sleepStart!),
      );
    }
    return const TimeOfDay(hour: 23, minute: 0);
  }

  TimeOfDay _initialWakeTime() {
    if (_sleepEnd != null) {
      return TimeOfDay.fromDateTime(
        DateTime.fromMillisecondsSinceEpoch(_sleepEnd!),
      );
    }
    final now = ref.read(diaryClockProvider)();
    return TimeOfDay(hour: now.hour, minute: now.minute);
  }

  Future<void> _pickBedtime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _initialBedtime(),
    );
    if (picked == null || !mounted) return;

    final endTime = _sleepEnd != null
        ? TimeOfDay.fromDateTime(
            DateTime.fromMillisecondsSinceEpoch(_sleepEnd!),
          )
        : null;

    if (endTime != null) {
      final window = computeSleepWindow(
        wakeDate: widget.date,
        startHour: picked.hour,
        startMinute: picked.minute,
        endHour: endTime.hour,
        endMinute: endTime.minute,
      );
      setState(() {
        _sleepStart = window.startMs;
        _sleepEnd = window.endMs;
        _sleepHours = window.hours;
      });
    } else {
      final startDt = DateTime(
        widget.date.year,
        widget.date.month,
        widget.date.day,
        picked.hour,
        picked.minute,
      );
      setState(() => _sleepStart = startDt.millisecondsSinceEpoch);
    }
  }

  Future<void> _pickWakeTime() async {
    final picked = await showTimePicker(
      context: context,
      initialTime: _initialWakeTime(),
    );
    if (picked == null || !mounted) return;

    final startTime = _sleepStart != null
        ? TimeOfDay.fromDateTime(
            DateTime.fromMillisecondsSinceEpoch(_sleepStart!),
          )
        : null;

    if (startTime != null) {
      final window = computeSleepWindow(
        wakeDate: widget.date,
        startHour: startTime.hour,
        startMinute: startTime.minute,
        endHour: picked.hour,
        endMinute: picked.minute,
      );
      setState(() {
        _sleepStart = window.startMs;
        _sleepEnd = window.endMs;
        _sleepHours = window.hours;
      });
    } else {
      final endDt = DateTime(
        widget.date.year,
        widget.date.month,
        widget.date.day,
        picked.hour,
        picked.minute,
      );
      setState(() => _sleepEnd = endDt.millisecondsSinceEpoch);
    }
  }

  void _clearSleep() {
    setState(() {
      _sleepHours = null;
      _sleepStart = null;
      _sleepEnd = null;
    });
  }

  Future<void> _save() async {
    if (!_canSave) return;
    setState(() => _saving = true);
    await ref
        .read(dailyBasicsDaoProvider)
        .saveForDay(
          day: widget.day,
          sleepHours: _sleepHours,
          sleepStart: _sleepStart,
          sleepEnd: _sleepEnd,
          sleepNote: _sleepNote.text,
          movement: _movement?.name,
          movementNote: _movementNote.text,
          eating: _eating?.name,
          eatingNote: _eatingNote.text,
        );
    if (!mounted) return;
    popOrGo(context, '/diary');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(Spacing.lg),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              formatDayLong(widget.date),
              style: theme.textTheme.titleMedium,
            ),
            const SizedBox(height: Spacing.lg),
            SleepTracker(
              sleepHours: _sleepHours,
              sleepStart: _sleepStart,
              sleepEnd: _sleepEnd,
              onPickBedtime: _pickBedtime,
              onPickWakeTime: _pickWakeTime,
              onClear: _clearSleep,
            ),
            const SizedBox(height: Spacing.md),
            _NoteField(
              controller: _sleepNote,
              label: 'Sleep note (optional)',
              hint: 'e.g. Slept late, vivid dream',
            ),
            const SizedBox(height: Spacing.xl),
            Text(
              'Movement',
              style: theme.textTheme.labelLarge?.copyWith(
                color: colors.primary,
              ),
            ),
            const SizedBox(height: Spacing.sm),
            ChoiceBoxes<MovementLevel>(
              options: const [
                ChoiceOption(MovementLevel.none, 'None'),
                ChoiceOption(MovementLevel.light, 'Light'),
                ChoiceOption(MovementLevel.active, 'Active'),
              ],
              value: _movement,
              onChanged: (next) =>
                  setState(() => _movement = _movement == next ? null : next),
            ),
            const SizedBox(height: Spacing.md),
            _NoteField(
              controller: _movementNote,
              label: 'Movement note (optional)',
              hint: 'e.g. Walk, badminton, gym',
            ),
            const SizedBox(height: Spacing.xl),
            Text(
              'Eating',
              style: theme.textTheme.labelLarge?.copyWith(
                color: colors.primary,
              ),
            ),
            const SizedBox(height: Spacing.sm),
            ChoiceBoxes<EatingQuality>(
              options: const [
                ChoiceOption(EatingQuality.bad, 'Bad'),
                ChoiceOption(EatingQuality.okay, 'Okay'),
                ChoiceOption(EatingQuality.good, 'Good'),
              ],
              value: _eating,
              onChanged: (next) =>
                  setState(() => _eating = _eating == next ? null : next),
            ),
            const SizedBox(height: Spacing.md),
            _NoteField(
              controller: _eatingNote,
              label: 'Eating note (optional)',
              hint: 'Optional note',
            ),
            const SizedBox(height: Spacing.xl),
            FilledButton(
              onPressed: _canSave ? _save : null,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}

class _NoteField extends StatelessWidget {
  const _NoteField({
    required this.controller,
    required this.label,
    required this.hint,
  });

  final TextEditingController controller;
  final String label;
  final String hint;

  @override
  Widget build(BuildContext context) {
    return TextField(
      controller: controller,
      minLines: 1,
      maxLines: 3,
      keyboardType: TextInputType.multiline,
      textCapitalization: TextCapitalization.sentences,
      decoration: InputDecoration(
        labelText: label,
        hintText: hint,
        border: const OutlineInputBorder(),
      ),
    );
  }
}
