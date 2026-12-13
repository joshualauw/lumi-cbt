import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../db/app_database.dart';
import '../../../db/daos/exposures_dao.dart';
import '../../../db/daos/thoughts_dao.dart';
import '../../../shared/navigation.dart';
import '../../../theme/spacing.dart';
import '../../diary/logic/diary_day.dart';
import '../../diary/providers/diary_providers.dart';
import '../../thoughts/providers/thought_providers.dart';
import '../../thoughts/widgets/rating_picker.dart';
import '../logic/exposure_score.dart';
import '../providers/exposure_providers.dart';

/// Dedicated screen for adding a new exposure on a Diary day or editing an
/// existing exposure. On Add, the user chooses a thought from a dropdown where
/// thoughts already faced that day appear disabled with a "Logged n/10" badge.
/// On Edit, the thought is fixed and shown read-only.
class ExposureFormScreen extends ConsumerWidget {
  const ExposureFormScreen.add({super.key, required String this.day})
    : exposureId = null;

  const ExposureFormScreen.edit({super.key, required int this.exposureId})
    : day = null;

  final String? day;
  final int? exposureId;

  bool get _isEdit => exposureId != null;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    if (_isEdit) {
      return _EditExposureLoader(exposureId: exposureId!);
    }
    return _AddExposureLoader(day: day!);
  }
}

class _AddExposureLoader extends ConsumerWidget {
  const _AddExposureLoader({required this.day});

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

    final thoughts = ref.watch(thoughtsProvider);
    final onDay = ref.watch(exposuresForDayProvider(day));
    if (thoughts.hasError || onDay.hasError) {
      return const Scaffold(
        body: Center(child: Text('Could not open Add exposure.')),
      );
    }
    if (!thoughts.hasValue || !onDay.hasValue) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final loggedByThought = <int, ExposureOnDay>{
      for (final e in onDay.value!) e.exposure.thoughtId: e,
    };

    return Scaffold(
      appBar: AppBar(title: const Text('Add exposure')),
      body: _ExposureFormBody(
        key: ValueKey('add-$day'),
        day: day,
        date: date,
        thoughts: thoughts.value!,
        loggedByThought: loggedByThought,
      ),
    );
  }
}

class _EditExposureLoader extends ConsumerStatefulWidget {
  const _EditExposureLoader({required this.exposureId});

  final int exposureId;

  @override
  ConsumerState<_EditExposureLoader> createState() =>
      _EditExposureLoaderState();
}

class _EditExposureLoaderState extends ConsumerState<_EditExposureLoader> {
  bool _closing = false;

  void _closeOnce(String fallback) {
    if (_closing || !mounted) return;
    _closing = true;
    popOrGo(context, fallback);
  }

  void _scheduleClose(String fallback) {
    if (_closing) return;
    _closing = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) popOrGo(context, fallback);
    });
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(exposureProvider(widget.exposureId), (_, next) {
      if (next.hasValue && next.value == null) {
        _closeOnce('/diary');
      }
    });

    final exposureAsync = ref.watch(exposureProvider(widget.exposureId));
    if (exposureAsync.hasError) {
      return const Scaffold(
        body: Center(child: Text('Could not open this exposure.')),
      );
    }
    if (!exposureAsync.hasValue) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final exposure = exposureAsync.value;
    if (exposure == null) {
      _scheduleClose('/diary');
      return const Scaffold();
    }

    final date = parseDayKey(exposure.day);
    if (date == null) {
      _scheduleClose('/diary');
      return const Scaffold();
    }

    ref.listen(thoughtProvider(exposure.thoughtId), (_, next) {
      if (next.hasValue && next.value == null) {
        _closeOnce('/diary');
      }
    });

    final thoughtAsync = ref.watch(thoughtProvider(exposure.thoughtId));
    if (thoughtAsync.hasError) {
      return const Scaffold(
        body: Center(child: Text('Could not open this exposure.')),
      );
    }
    if (!thoughtAsync.hasValue) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final thought = thoughtAsync.value;
    if (thought == null) {
      _scheduleClose('/diary');
      return const Scaffold();
    }

    return Scaffold(
      appBar: AppBar(title: const Text('Edit exposure')),
      body: _ExposureFormBody(
        key: ValueKey('edit-${exposure.id}'),
        day: exposure.day,
        date: date,
        existing: exposure,
        fixedThought: thought,
      ),
    );
  }
}

class _ExposureFormBody extends ConsumerStatefulWidget {
  const _ExposureFormBody({
    super.key,
    required this.day,
    required this.date,
    this.thoughts = const [],
    this.loggedByThought = const {},
    this.existing,
    this.fixedThought,
  });

  final String day;
  final DateTime date;
  final List<ThoughtSummary> thoughts;
  final Map<int, ExposureOnDay> loggedByThought;
  final Exposure? existing;
  final ThoughtSummary? fixedThought;

  @override
  ConsumerState<_ExposureFormBody> createState() => _ExposureFormBodyState();
}

class _ExposureFormBodyState extends ConsumerState<_ExposureFormBody> {
  late int? _thoughtId = widget.existing?.thoughtId;
  late int? _score = widget.existing?.score;
  late final TextEditingController _note = TextEditingController(
    text: widget.existing?.note ?? '',
  );
  bool _saving = false;

  bool get _isEdit => widget.existing != null;

  @override
  void dispose() {
    _note.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    final thoughtId = _thoughtId;
    final score = _score;
    if (thoughtId == null || score == null || _saving) return;
    setState(() => _saving = true);
    try {
      await ref
          .read(exposuresDaoProvider)
          .saveExposure(
            thoughtId: thoughtId,
            day: widget.day,
            score: score,
            note: _note.text.trim(),
          );
      if (!mounted) return;
      popOrGo(
        context,
        _isEdit ? '/exposures/${widget.existing!.id}' : '/diary',
      );
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final canSave = _thoughtId != null && _score != null && !_saving;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(Spacing.lg),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(formatDayLong(widget.date), style: theme.textTheme.titleMedium),
            const SizedBox(height: Spacing.lg),
            if (_isEdit)
              _ReadOnlyThoughtCard(thought: widget.fixedThought!)
            else if (widget.thoughts.isEmpty)
              Card.outlined(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(Spacing.lg),
                  child: Text(
                    'You have no thoughts yet. Capture one in Thoughts first.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
              )
            else
              _ThoughtDropdown(
                thoughts: widget.thoughts,
                loggedByThought: widget.loggedByThought,
                selectedThoughtId: _thoughtId,
                onChanged: (id) => setState(() => _thoughtId = id),
              ),
            const SizedBox(height: Spacing.xl),
            RatingPicker(
              value: _score,
              onChanged: (next) => setState(() => _score = next),
              lowLabel: '0 = badly',
              highLabel: '10 = great',
              semanticLabel: 'Score',
              unsetHint: 'Move the slider to choose a score',
            ),
            const SizedBox(height: Spacing.lg),
            TextField(
              controller: _note,
              minLines: 3,
              maxLines: null,
              keyboardType: TextInputType.multiline,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Note (optional)',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: Spacing.xl),
            FilledButton(
              onPressed: canSave ? _save : null,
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

class _ReadOnlyThoughtCard extends StatelessWidget {
  const _ReadOnlyThoughtCard({required this.thought});

  final ThoughtSummary thought;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Container(
      padding: const EdgeInsets.all(Spacing.lg),
      decoration: BoxDecoration(
        color: colors.surfaceContainerHighest,
        borderRadius: BorderRadius.circular(12),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            thought.situation,
            style: theme.textTheme.bodyMedium?.copyWith(
              color: colors.onSurfaceVariant,
            ),
          ),
          const SizedBox(height: Spacing.xs),
          Text(thought.anxiousThought, style: theme.textTheme.bodyLarge),
        ],
      ),
    );
  }
}

class _ThoughtDropdown extends StatelessWidget {
  const _ThoughtDropdown({
    required this.thoughts,
    required this.loggedByThought,
    required this.selectedThoughtId,
    required this.onChanged,
  });

  final List<ThoughtSummary> thoughts;
  final Map<int, ExposureOnDay> loggedByThought;
  final int? selectedThoughtId;
  final ValueChanged<int?> onChanged;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    // Clear selection if that thought became logged on this day.
    final validSelection =
        selectedThoughtId != null &&
            !loggedByThought.containsKey(selectedThoughtId) &&
            thoughts.any((t) => t.id == selectedThoughtId)
        ? selectedThoughtId
        : null;

    return DropdownButtonFormField<int>(
      key: const ValueKey('exposure-thought-dropdown'),
      initialValue: validSelection,
      isExpanded: true,
      itemHeight: null,
      hint: const Text('Choose a thought'),
      decoration: const InputDecoration(
        labelText: 'Thought',
        border: OutlineInputBorder(),
      ),
      selectedItemBuilder: (context) => [
        for (final t in thoughts)
          Align(
            alignment: Alignment.centerLeft,
            child: Text(
              t.anxiousThought,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
      ],
      items: [
        for (final t in thoughts)
          _buildItem(context, theme, colors, t, loggedByThought[t.id]),
      ],
      onChanged: onChanged,
    );
  }

  DropdownMenuItem<int> _buildItem(
    BuildContext context,
    ThemeData theme,
    ColorScheme colors,
    ThoughtSummary thought,
    ExposureOnDay? logged,
  ) {
    final disabled = logged != null;
    final fg = disabled ? colors.onSurfaceVariant : colors.onSurface;

    return DropdownMenuItem<int>(
      value: thought.id,
      enabled: !disabled,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: Spacing.sm),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Text(
                      thought.situation,
                      style: theme.textTheme.bodySmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    const SizedBox(height: 2),
                    Text(
                      thought.anxiousThought,
                      style: theme.textTheme.bodyMedium?.copyWith(color: fg),
                    ),
                  ],
                ),
              ),
              if (logged != null) ...[
                const SizedBox(width: Spacing.md),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 4,
                  ),
                  decoration: BoxDecoration(
                    color: colors.secondaryContainer,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    'Logged ${formatScore(logged.exposure.score)}',
                    style: theme.textTheme.labelMedium?.copyWith(
                      color: colors.onSecondaryContainer,
                    ),
                  ),
                ),
              ],
            ],
          ),
        ),
      ),
    );
  }
}
