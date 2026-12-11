import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../db/daos/thoughts_dao.dart';
import '../../../shared/delete_action.dart';
import '../../../shared/navigation.dart';
import '../../thoughts/providers/thought_providers.dart';
import '../providers/exercise_providers.dart';

/// Loads one thought and its saved record for an exercise's form, so each
/// form only draws itself. It leaves for Thoughts when the thought is gone,
/// shows a spinner while loading and a message on an error, and builds the
/// form once from what is saved ([record] is null when there is none), so
/// later updates, for example right after saving, do not reset what the user
/// is typing.
class ExerciseFormLoader<T> extends ConsumerWidget {
  const ExerciseFormLoader({
    super.key,
    required this.thoughtId,
    required this.exerciseName,
    required this.recordProvider,
    required this.builder,
  });

  final int thoughtId;

  /// The exercise's name, for the error message.
  final String exerciseName;

  final StreamProvider<T?> Function(int thoughtId) recordProvider;
  final Widget Function(ThoughtSummary thought, T? record) builder;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    ref.listen(thoughtProvider(thoughtId), (_, next) {
      if (next.hasValue && next.value == null) {
        popOrGo(context, '/thoughts');
      }
    });

    final thought = ref.watch(thoughtProvider(thoughtId));
    final record = ref.watch(recordProvider(thoughtId));

    if (thought.hasError || record.hasError) {
      return Scaffold(
        body: Center(child: Text('Could not open this $exerciseName.')),
      );
    }
    if (!thought.hasValue || !record.hasValue) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }
    final summary = thought.value;
    if (summary == null) return const Scaffold();

    return KeyedSubtree(
      key: ValueKey(thoughtId),
      child: builder(summary, record.value),
    );
  }
}

/// Asks first, then deletes only this thought's record of the exercise with
/// [exerciseKey]. Cancelling changes nothing. Returns whether it deleted.
Future<bool> confirmAndDeleteExerciseRecord(
  BuildContext context,
  WidgetRef ref, {
  required int thoughtId,
  required String exerciseKey,
  required String title,
  required String message,
}) async {
  final confirmed = await confirmDelete(
    context,
    title: title,
    message: message,
  );
  if (!confirmed || !context.mounted) return false;

  await ref
      .read(exerciseRecordsDaoProvider)
      .deleteRecord(thoughtId, exerciseKey);
  return true;
}

/// Leaves an exercise edit screen after saving: pops back to the view screen
/// when editing an existing record, or replaces edit with view on first save.
void leaveAfterExerciseSave(
  BuildContext context, {
  required bool hadRecord,
  required String viewRoute,
}) {
  if (hadRecord && context.canPop()) {
    context.pop();
  } else {
    context.pushReplacement(viewRoute);
  }
}
