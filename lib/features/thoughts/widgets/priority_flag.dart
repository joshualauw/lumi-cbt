import 'package:material_ui/material_ui.dart';

import '../../../db/tables/thoughts.dart' show ThoughtPriority;
import '../../../theme/priority_colors.dart';

/// A small flag showing a thought's priority by color only. It is decorative:
/// the card's own label carries the meaning for screen readers.
class PriorityFlag extends StatelessWidget {
  const PriorityFlag({super.key, required this.priority});

  final ThoughtPriority priority;

  /// The words a screen reader says for [priority].
  static String spoken(ThoughtPriority priority) => switch (priority) {
    ThoughtPriority.low => 'Priority low',
    ThoughtPriority.medium => 'Priority medium',
    ThoughtPriority.high => 'Priority high',
  };

  static Color colorOf(ThoughtPriority priority) => switch (priority) {
    ThoughtPriority.low => priorityLowColor,
    ThoughtPriority.medium => priorityMediumColor,
    ThoughtPriority.high => priorityHighColor,
  };

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Icon(Icons.flag, size: 20, color: colorOf(priority)),
    );
  }
}
