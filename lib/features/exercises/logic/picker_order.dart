import '../../../db/daos/thoughts_dao.dart';

/// Not-done thoughts first, then done ones. Each group keeps the incoming order.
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
