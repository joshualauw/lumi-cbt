import '../../../db/daos/thoughts_dao.dart';

/// Orders the thoughts for an exercise's picker: those that do not have the
/// exercise yet first, then those that do. Each group keeps the order it came
/// in, so a list that is newest first stays newest first inside both groups.
/// Whether a thought is done outranks how new it is.
List<ThoughtSummary> orderForPicker(
  List<ThoughtSummary> thoughts,
  Set<int> doneIds,
) {
  final notDone = <ThoughtSummary>[];
  final done = <ThoughtSummary>[];
  for (final thought in thoughts) {
    (doneIds.contains(thought.id) ? done : notDone).add(thought);
  }
  return [...notDone, ...done];
}
