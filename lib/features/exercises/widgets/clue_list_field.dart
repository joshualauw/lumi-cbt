import 'package:material_ui/material_ui.dart';

import '../../../shared/line_list_field.dart';

/// Clue text fields with add and remove. Starts with one empty field when
/// [initial] is empty; reports every text, blanks included, through [onChanged].
class ClueListField extends StatelessWidget {
  const ClueListField({
    super.key,
    required this.title,
    required this.onChanged,
    this.initial = const [],
  });

  final String title;
  final List<String> initial;
  final ValueChanged<List<String>> onChanged;

  @override
  Widget build(BuildContext context) {
    return LineListField(
      title: title,
      initial: initial,
      onChanged: onChanged,
      itemLabel: (n) => '$title, clue $n',
      removeTooltip: (n) => 'Remove clue $n from $title',
      addLabel: 'Add a clue',
    );
  }
}
