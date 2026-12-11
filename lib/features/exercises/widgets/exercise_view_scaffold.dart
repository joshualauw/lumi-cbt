import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../shared/delete_action.dart';
import '../../../shared/edit_action.dart';
import '../../../shared/navigation.dart';
import '../../../theme/spacing.dart';
import '../../thoughts/providers/thought_providers.dart';
import '../../thoughts/widgets/thought_quote_card.dart';
import 'exercise_catalog.dart';
import 'exercise_form_loader.dart';
import 'exercise_info_button.dart';

/// Shared read-only view scaffold for every exercise: loads the thought and
/// saved record reactively, closes when either is missing, and renders the
/// `[Info, Edit, Delete]` app bar above `ThoughtQuoteCard` and the exercise's
/// read-only sections.
class ExerciseViewScaffold<T> extends ConsumerStatefulWidget {
  const ExerciseViewScaffold({
    super.key,
    required this.thoughtId,
    required this.exercise,
    required this.recordProvider,
    required this.deleteTitle,
    required this.deleteMessage,
    required this.sectionsBuilder,
  });

  final int thoughtId;
  final ExerciseInfo exercise;
  final StreamProvider<T?> Function(int thoughtId) recordProvider;
  final String deleteTitle;
  final String deleteMessage;
  final List<Widget> Function(T record) sectionsBuilder;

  @override
  ConsumerState<ExerciseViewScaffold<T>> createState() =>
      _ExerciseViewScaffoldState<T>();
}

class _ExerciseViewScaffoldState<T>
    extends ConsumerState<ExerciseViewScaffold<T>> {
  bool _closing = false;
  bool _deleting = false;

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

  Future<void> _delete() async {
    if (_deleting) return;
    setState(() => _deleting = true);
    await confirmAndDeleteExerciseRecord(
      context,
      ref,
      thoughtId: widget.thoughtId,
      exerciseKey: widget.exercise.key,
      title: widget.deleteTitle,
      message: widget.deleteMessage,
    );
    if (mounted) setState(() => _deleting = false);
  }

  @override
  Widget build(BuildContext context) {
    final thoughtId = widget.thoughtId;

    ref.listen(thoughtProvider(thoughtId), (_, next) {
      if (next.hasValue && next.value == null) {
        _closeOnce('/thoughts');
      }
    });
    ref.listen(widget.recordProvider(thoughtId), (_, next) {
      if (next.hasValue &&
          next.value == null &&
          ref.read(thoughtProvider(thoughtId)).value != null) {
        _closeOnce('/thoughts/$thoughtId');
      }
    });

    final thought = ref.watch(thoughtProvider(thoughtId));
    final record = ref.watch(widget.recordProvider(thoughtId));

    if (thought.hasError || record.hasError) {
      return Scaffold(
        body: Center(
          child: Text('Could not open this ${widget.exercise.name}.'),
        ),
      );
    }
    if (!thought.hasValue || !record.hasValue) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final summary = thought.value;
    if (summary == null) {
      _scheduleClose('/thoughts');
      return const Scaffold();
    }
    final saved = record.value;
    if (saved == null) {
      _scheduleClose('/thoughts/$thoughtId');
      return const Scaffold();
    }

    final exercise = widget.exercise;
    final sections = widget.sectionsBuilder(saved);

    return Scaffold(
      appBar: AppBar(
        title: Text(exercise.name),
        actions: [
          ExerciseInfoButton(exercise),
          EditIconButton(
            tooltip: 'Edit ${exercise.name}',
            onPressed: () => context.push(exercise.editRoute(thoughtId)),
          ),
          DeleteIconButton(
            tooltip: 'Delete ${exercise.name}',
            onPressed: _deleting ? null : _delete,
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(Spacing.lg),
          children: [
            ThoughtQuoteCard(thought: summary),
            for (final section in sections) ...[
              const SizedBox(height: Spacing.xl),
              section,
            ],
          ],
        ),
      ),
    );
  }
}
