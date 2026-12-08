import 'package:material_ui/material_ui.dart';

import '../../../db/tables/thoughts.dart' show ThoughtPriority;
import '../../../shared/choice_boxes.dart';

/// Three equal boxes, Low, Medium and High, side by side. With no [value]
/// none is chosen. The chosen box gets a primary-color border and text.
class PriorityPicker extends StatelessWidget {
  const PriorityPicker({
    super.key,
    required this.value,
    required this.onChanged,
  });

  final ThoughtPriority? value;
  final ValueChanged<ThoughtPriority> onChanged;

  static String label(ThoughtPriority priority) => switch (priority) {
    ThoughtPriority.low => 'Low',
    ThoughtPriority.medium => 'Medium',
    ThoughtPriority.high => 'High',
  };

  @override
  Widget build(BuildContext context) {
    return ChoiceBoxes<ThoughtPriority>(
      options: [
        for (final priority in ThoughtPriority.values)
          ChoiceOption(priority, label(priority)),
      ],
      value: value,
      onChanged: onChanged,
    );
  }
}
