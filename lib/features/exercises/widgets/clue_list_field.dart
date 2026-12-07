import 'package:material_ui/material_ui.dart';

import '../../../theme/spacing.dart';

/// A list of clues the user writes one by one: a text field per clue, a
/// remove button on each and an add button below. Starts with one empty
/// field when there are no [initial] clues. Reports the current texts, blank
/// ones included, through [onChanged] after every edit, add and remove.
class ClueListField extends StatefulWidget {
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
  State<ClueListField> createState() => _ClueListFieldState();
}

class _ClueListFieldState extends State<ClueListField> {
  final List<_ClueRow> _rows = [];

  @override
  void initState() {
    super.initState();
    for (final clue in widget.initial) {
      _rows.add(_ClueRow(clue));
    }
    if (_rows.isEmpty) _rows.add(_ClueRow(''));
    // Tell the parent what it starts with, so a form that never edits this
    // list still knows the saved clues.
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _report();
    });
  }

  @override
  void dispose() {
    for (final row in _rows) {
      row.controller.dispose();
    }
    super.dispose();
  }

  void _report() =>
      widget.onChanged([for (final row in _rows) row.controller.text]);

  void _add() {
    setState(() => _rows.add(_ClueRow('')));
    _report();
  }

  void _remove(_ClueRow row) {
    setState(() => _rows.remove(row));
    row.controller.dispose();
    _report();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(widget.title, style: theme.textTheme.titleMedium),
        const SizedBox(height: Spacing.sm),
        for (var i = 0; i < _rows.length; i++)
          Padding(
            key: _rows[i].key,
            padding: const EdgeInsets.only(bottom: Spacing.sm),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: TextField(
                    controller: _rows[i].controller,
                    minLines: 1,
                    maxLines: null,
                    textCapitalization: TextCapitalization.sentences,
                    keyboardType: TextInputType.multiline,
                    onChanged: (_) => _report(),
                    decoration: InputDecoration(
                      labelText: '${widget.title}, clue ${i + 1}',
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: 'Remove clue ${i + 1} from ${widget.title}',
                  onPressed: () => _remove(_rows[i]),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: _add,
            icon: const Icon(Icons.add),
            label: const Text('Add a clue'),
          ),
        ),
      ],
    );
  }
}

class _ClueRow {
  _ClueRow(String text) : controller = TextEditingController(text: text);

  final Key key = UniqueKey();
  final TextEditingController controller;
}
