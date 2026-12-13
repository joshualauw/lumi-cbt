import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../db/app_database.dart';
import '../../../db/daos/thoughts_dao.dart';
import '../../../shared/navigation.dart';
import '../../../theme/spacing.dart';
import '../../diary/logic/diary_day.dart';
import '../../exercises/providers/exercise_providers.dart';
import '../../exercises/widgets/exercise_catalog.dart';
import '../../thoughts/providers/thought_providers.dart';
import '../../thoughts/widgets/thought_quote_card.dart';
import '../providers/exposure_providers.dart';
import '../widgets/score_pill.dart';

/// Combined view and direct-edit screen comparing one exposure against one
/// attempted exercise on its parent thought. Renders the exercise read-only
/// above a distinct Comparison section with the exposure summary, a "How it
/// compared" input, and a direct Save button.
class ExerciseComparisonScreen extends ConsumerStatefulWidget {
  const ExerciseComparisonScreen({
    super.key,
    required this.exposureId,
    required this.exerciseSlug,
  });

  final int exposureId;
  final String exerciseSlug;

  @override
  ConsumerState<ExerciseComparisonScreen> createState() =>
      _ExerciseComparisonScreenState();
}

class _ExerciseComparisonScreenState
    extends ConsumerState<ExerciseComparisonScreen> {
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
    final exercise = exerciseBySlug(widget.exerciseSlug);
    if (exercise == null) {
      _scheduleClose('/exposures/${widget.exposureId}');
      return const Scaffold();
    }

    ref.listen(exposureProvider(widget.exposureId), (_, next) {
      if (next.hasValue && next.value == null) _closeOnce('/diary');
    });

    final exposureAsync = ref.watch(exposureProvider(widget.exposureId));
    if (exposureAsync.hasError) {
      return const Scaffold(
        body: Center(child: Text('Could not open this comparison.')),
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

    final recordKey = (thoughtId: exposure.thoughtId, exerciseKey: exercise.key);
    final comparisonKey = (
      exposureId: exposure.id,
      exerciseKey: exercise.key,
    );

    ref.listen(thoughtProvider(exposure.thoughtId), (_, next) {
      if (next.hasValue && next.value == null) _closeOnce('/diary');
    });
    ref.listen(rawExerciseRecordProvider(recordKey), (_, next) {
      if (next.hasValue && next.value == null) {
        _closeOnce('/exposures/${exposure.id}');
      }
    });

    final thoughtAsync = ref.watch(thoughtProvider(exposure.thoughtId));
    final recordAsync = ref.watch(rawExerciseRecordProvider(recordKey));
    final comparisonAsync = ref.watch(exposureComparisonProvider(comparisonKey));

    if (thoughtAsync.hasError ||
        recordAsync.hasError ||
        comparisonAsync.hasError) {
      return const Scaffold(
        body: Center(child: Text('Could not open this comparison.')),
      );
    }
    if (!thoughtAsync.hasValue ||
        !recordAsync.hasValue ||
        !comparisonAsync.hasValue) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final thought = thoughtAsync.value;
    if (thought == null) {
      _scheduleClose('/diary');
      return const Scaffold();
    }
    final rawAnswers = recordAsync.value;
    if (rawAnswers == null) {
      _scheduleClose('/exposures/${exposure.id}');
      return const Scaffold();
    }

    return _ComparisonBody(
      key: ValueKey('compare-${exposure.id}-${exercise.key}'),
      exposure: exposure,
      date: date,
      thought: thought,
      exercise: exercise,
      rawAnswers: rawAnswers,
      initialText: comparisonAsync.value?.body ?? '',
    );
  }
}

class _ComparisonBody extends ConsumerStatefulWidget {
  const _ComparisonBody({
    super.key,
    required this.exposure,
    required this.date,
    required this.thought,
    required this.exercise,
    required this.rawAnswers,
    required this.initialText,
  });

  final Exposure exposure;
  final DateTime date;
  final ThoughtSummary thought;
  final ExerciseInfo exercise;
  final String rawAnswers;
  final String initialText;

  @override
  ConsumerState<_ComparisonBody> createState() => _ComparisonBodyState();
}

class _ComparisonBodyState extends ConsumerState<_ComparisonBody> {
  late final TextEditingController _controller = TextEditingController(
    text: widget.initialText,
  );
  bool _saving = false;

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    try {
      await ref
          .read(exposureComparisonsDaoProvider)
          .saveComparison(
            exposureId: widget.exposure.id,
            exercise: widget.exercise.key,
            text: _controller.text.trim(),
          );
      if (!mounted) return;
      popOrGo(context, '/exposures/${widget.exposure.id}');
    } catch (_) {
      if (!mounted) return;
      setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final sections = widget.exercise.readOnlySectionsBuilder(widget.rawAnswers);
    final exposure = widget.exposure;

    return Scaffold(
      appBar: AppBar(title: Text(widget.exercise.name)),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(Spacing.lg),
          keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
          children: [
            ThoughtQuoteCard(thought: widget.thought),
            for (final section in sections) ...[
              const SizedBox(height: Spacing.xl),
              section,
            ],
            const SizedBox(height: Spacing.xxl),
            Divider(color: colors.outlineVariant),
            const SizedBox(height: Spacing.xl),
            Text('Comparison', style: theme.textTheme.titleLarge),
            const SizedBox(height: Spacing.md),
            Container(
              padding: const EdgeInsets.all(Spacing.lg),
              decoration: BoxDecoration(
                color: colors.surfaceContainerLow,
                borderRadius: BorderRadius.circular(12),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          formatDayLong(widget.date),
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                      const SizedBox(width: Spacing.sm),
                      ScorePill(score: exposure.score),
                    ],
                  ),
                  if (exposure.note.isNotEmpty) ...[
                    const SizedBox(height: Spacing.sm),
                    Text(exposure.note, style: theme.textTheme.bodyLarge),
                  ],
                ],
              ),
            ),
            const SizedBox(height: Spacing.lg),
            TextField(
              controller: _controller,
              minLines: 4,
              maxLines: null,
              keyboardType: TextInputType.multiline,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'How it compared',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: Spacing.lg),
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
