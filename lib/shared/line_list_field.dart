import 'package:material_ui/material_ui.dart';

import '../theme/spacing.dart';

/// A list of text fields, one per line, with remove and add. Starts with one
/// empty field when [initial] is empty and reports every text, blanks
/// included, through [onChanged]. With [maxItems] the add button is disabled
/// once that many fields exist and an "n of max" caption shows. Wording comes
/// from the caller, so exercises and supplements can use it.
class LineListField extends StatefulWidget {
  const LineListField({
    super.key,
    required this.title,
    required this.onChanged,
    required this.itemLabel,
    required this.removeTooltip,
    required this.addLabel,
    this.initial = const [],
    this.maxItems,
  });

  final String title;
  final List<String> initial;
  final ValueChanged<List<String>> onChanged;

  /// The accessible label of the field numbered [number] (from 1).
  final String Function(int number) itemLabel;

  /// The tooltip, and accessible name, of the remove button of field [number].
  final String Function(int number) removeTooltip;

  /// The text of the add button.
  final String addLabel;

  /// The most fields allowed, or null for no limit.
  final int? maxItems;

  @override
  State<LineListField> createState() => _LineListFieldState();
}

class _LineListFieldState extends State<LineListField> {
  final List<_LineRow> _rows = [];

  bool get _atMax =>
      widget.maxItems != null && _rows.length >= widget.maxItems!;

  @override
  void initState() {
    super.initState();
    for (final line in widget.initial) {
      _rows.add(_LineRow(line));
    }
    if (_rows.isEmpty) _rows.add(_LineRow(''));
    // Tell the parent what it starts with, so a form that never edits this
    // list still knows the saved lines.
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
    if (_atMax) return;
    setState(() => _rows.add(_LineRow('')));
    _report();
  }

  void _remove(_LineRow row) {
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
                      labelText: widget.itemLabel(i + 1),
                      border: const OutlineInputBorder(),
                    ),
                  ),
                ),
                IconButton(
                  tooltip: widget.removeTooltip(i + 1),
                  onPressed: () => _remove(_rows[i]),
                  icon: const Icon(Icons.close),
                ),
              ],
            ),
          ),
        Row(
          children: [
            TextButton.icon(
              onPressed: _atMax ? null : _add,
              icon: const Icon(Icons.add),
              label: Text(widget.addLabel),
            ),
            const Spacer(),
            if (widget.maxItems != null)
              Text(
                '${_rows.length} of ${widget.maxItems}',
                style: theme.textTheme.bodySmall?.copyWith(
                  color: theme.colorScheme.onSurfaceVariant,
                ),
              ),
          ],
        ),
      ],
    );
  }
}

class _LineRow {
  _LineRow(String text) : controller = TextEditingController(text: text);

  final Key key = UniqueKey();
  final TextEditingController controller;
}
