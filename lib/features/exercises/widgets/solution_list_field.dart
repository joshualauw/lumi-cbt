import 'package:material_ui/material_ui.dart';

import '../../../theme/spacing.dart';
import '../logic/brace_yourself_answers.dart';

/// Solution cards with Solution, Pros, and Cons fields, plus add/remove.
/// Starts with one empty card when [initial] is empty and reports all cards,
/// blanks included, through [onChanged].
class SolutionListField extends StatefulWidget {
  const SolutionListField({
    super.key,
    required this.title,
    required this.onChanged,
    this.initial = const [],
  });

  final String title;
  final List<BraceSolution> initial;
  final ValueChanged<List<BraceSolution>> onChanged;

  @override
  State<SolutionListField> createState() => _SolutionListFieldState();
}

class _SolutionListFieldState extends State<SolutionListField> {
  final List<_SolutionRow> _rows = [];

  @override
  void initState() {
    super.initState();
    for (final item in widget.initial) {
      _rows.add(_SolutionRow(item));
    }
    if (_rows.isEmpty) {
      _rows.add(_SolutionRow(const BraceSolution()));
    }
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _report();
    });
  }

  @override
  void dispose() {
    for (final row in _rows) {
      row.dispose();
    }
    super.dispose();
  }

  void _report() => widget.onChanged([for (final row in _rows) row.toValue()]);

  void _add() {
    setState(() => _rows.add(_SolutionRow(const BraceSolution())));
    _report();
  }

  void _remove(_SolutionRow row) {
    setState(() => _rows.remove(row));
    row.dispose();
    _report();
  }

  Widget _field({
    required TextEditingController controller,
    required String label,
  }) => TextField(
    controller: controller,
    minLines: 2,
    maxLines: null,
    textCapitalization: TextCapitalization.sentences,
    keyboardType: TextInputType.multiline,
    onChanged: (_) => _report(),
    decoration: InputDecoration(
      labelText: label,
      alignLabelWithHint: true,
      border: const OutlineInputBorder(),
    ),
  );

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Text(widget.title, style: theme.textTheme.titleMedium),
        const SizedBox(height: Spacing.sm),
        for (var i = 0; i < _rows.length; i++) ...[
          if (i > 0) const SizedBox(height: Spacing.md),
          Card.outlined(
            key: _rows[i].key,
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(Spacing.lg),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          'Solution ${i + 1}',
                          style: theme.textTheme.titleSmall,
                        ),
                      ),
                      IconButton(
                        tooltip: 'Remove solution ${i + 1}',
                        onPressed: () => _remove(_rows[i]),
                        icon: const Icon(Icons.close),
                      ),
                    ],
                  ),
                  const SizedBox(height: Spacing.sm),
                  _field(controller: _rows[i].solution, label: 'Solution'),
                  const SizedBox(height: Spacing.md),
                  _field(controller: _rows[i].pros, label: 'Pros'),
                  const SizedBox(height: Spacing.md),
                  _field(controller: _rows[i].cons, label: 'Cons'),
                ],
              ),
            ),
          ),
        ],
        const SizedBox(height: Spacing.xs),
        Align(
          alignment: Alignment.centerLeft,
          child: TextButton.icon(
            onPressed: _add,
            icon: const Icon(Icons.add),
            label: const Text('Add a solution'),
          ),
        ),
      ],
    );
  }
}

class _SolutionRow {
  _SolutionRow(BraceSolution initial)
    : solution = TextEditingController(text: initial.solution),
      pros = TextEditingController(text: initial.pros),
      cons = TextEditingController(text: initial.cons);

  final Key key = UniqueKey();
  final TextEditingController solution;
  final TextEditingController pros;
  final TextEditingController cons;

  BraceSolution toValue() => BraceSolution(
    solution: solution.text,
    pros: pros.text,
    cons: cons.text,
  );

  void dispose() {
    solution.dispose();
    pros.dispose();
    cons.dispose();
  }
}
