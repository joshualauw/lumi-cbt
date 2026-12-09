import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../db/app_database.dart';
import '../../../shared/navigation.dart';
import '../../../theme/spacing.dart';
import '../logic/diary_day.dart';
import '../logic/mood.dart';
import '../providers/diary_providers.dart';
import '../widgets/mood_picker.dart';

/// The screen to add or edit one day's entry. A day that is not a real date
/// or is after today closes the screen. It starts from the saved entry, read
/// once, so a later change cannot reset what is typed.
class DiaryEntryScreen extends ConsumerWidget {
  const DiaryEntryScreen({super.key, required this.day});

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
        .watch(dayEntryProvider(day))
        .when(
          data: (entry) => Scaffold(
            appBar: AppBar(
              title: Text(entry == null ? 'Add entry' : 'Edit entry'),
            ),
            body: _EntryForm(
              key: ValueKey(day),
              day: day,
              date: date,
              entry: entry,
            ),
          ),
          loading: () =>
              const Scaffold(body: Center(child: CircularProgressIndicator())),
          error: (_, _) => const Scaffold(
            body: Center(child: Text('Could not open this entry.')),
          ),
        );
  }
}

class _EntryForm extends ConsumerStatefulWidget {
  const _EntryForm({
    super.key,
    required this.day,
    required this.date,
    required this.entry,
  });

  final String day;
  final DateTime date;
  final DiaryEntry? entry;

  @override
  ConsumerState<_EntryForm> createState() => _EntryFormState();
}

class _EntryFormState extends ConsumerState<_EntryForm> {
  late Mood? _mood = widget.entry == null
      ? null
      : Mood.fromValue(widget.entry!.mood);
  late final TextEditingController _text = TextEditingController(
    text: widget.entry?.body ?? '',
  );
  String? _moodError;
  bool _saving = false;

  @override
  void dispose() {
    _text.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    final error = validateMood(_mood);
    if (error != null) {
      setState(() => _moodError = error);
      return;
    }
    setState(() => _saving = true);
    await ref
        .read(diaryEntriesDaoProvider)
        .saveEntry(
          day: widget.day,
          mood: _mood!.value,
          text: _text.text.trim(),
        );
    if (!mounted) return;
    popOrGo(context, '/diary');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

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
            Text(
              'Mood',
              style: theme.textTheme.labelLarge?.copyWith(
                color: theme.colorScheme.primary,
              ),
            ),
            const SizedBox(height: Spacing.sm),
            MoodPicker(
              selected: _mood,
              error: _moodError,
              onChanged: (mood) => setState(() {
                _mood = mood;
                _moodError = null;
              }),
            ),
            const SizedBox(height: Spacing.lg),
            TextField(
              controller: _text,
              minLines: 5,
              maxLines: null,
              keyboardType: TextInputType.multiline,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'What happened',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: Spacing.xl),
            FilledButton(
              onPressed: _saving ? null : _save,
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
