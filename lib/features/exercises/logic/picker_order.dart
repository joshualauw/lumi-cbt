import '../../../db/daos/thoughts_dao.dart';
import 'doneness/doneness.dart';

/// Thoughts that are not fully done first, then fully done ones. A thought
/// with no record, or with parts still empty, is not fully done. Each group
/// keeps the incoming order.
List<ThoughtSummary> orderForPicker(
  List<ThoughtSummary> thoughts,
  Map<int, Doneness> doneness,
) {
  final notDone = <ThoughtSummary>[];
  final done = <ThoughtSummary>[];
  for (final thought in thoughts) {
    ((doneness[thought.id]?.isComplete ?? false) ? done : notDone).add(thought);
  }
  return [...notDone, ...done];
}
