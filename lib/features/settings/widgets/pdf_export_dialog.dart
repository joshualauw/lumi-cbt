import 'package:material_ui/material_ui.dart';

import '../../../theme/spacing.dart';
import '../logic/pdf_report_model.dart';

/// User's confirmed choice from the Export as PDF dialog. A null [range]
/// means All time.
class PdfExportRequest {
  const PdfExportRequest({this.range});

  final PdfDateRange? range;
}

/// Opens the Export as PDF dialog (All time by default, or Custom range with
/// start and end date pickers). Returns null when cancelled or dismissed.
Future<PdfExportRequest?> showPdfExportDialog(
  BuildContext context, {
  DateTime? now,
}) {
  final today = _dateOnly(now ?? DateTime.now());
  return showDialog<PdfExportRequest>(
    context: context,
    builder: (dialogContext) => _PdfExportDialog(today: today),
  );
}

class _PdfExportDialog extends StatefulWidget {
  const _PdfExportDialog({required this.today});

  final DateTime today;

  @override
  State<_PdfExportDialog> createState() => _PdfExportDialogState();
}

class _PdfExportDialogState extends State<_PdfExportDialog> {
  bool _customRange = false;
  late DateTime _startDate;
  late DateTime _endDate;

  @override
  void initState() {
    super.initState();
    _endDate = widget.today;
    _startDate = _dateOnly(widget.today.subtract(const Duration(days: 30)));
  }

  Future<void> _pickStartDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _startDate,
      firstDate: DateTime(2000),
      lastDate: _endDate,
    );
    if (picked != null && mounted) {
      setState(() => _startDate = _dateOnly(picked));
    }
  }

  Future<void> _pickEndDate() async {
    final picked = await showDatePicker(
      context: context,
      initialDate: _endDate,
      firstDate: _startDate,
      lastDate: widget.today,
    );
    if (picked != null && mounted) {
      setState(() => _endDate = _dateOnly(picked));
    }
  }

  bool get _isValid => !_customRange || !_startDate.isAfter(_endDate);

  void _submit() {
    if (!_isValid) return;
    final request = _customRange
        ? PdfExportRequest(
            range: PdfDateRange(start: _startDate, end: _endDate),
          )
        : const PdfExportRequest();
    Navigator.of(context).pop(request);
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    return AlertDialog(
      title: const Text('Export as PDF'),
      contentPadding: const EdgeInsets.fromLTRB(0, Spacing.md, 0, Spacing.sm),
      content: Column(
        mainAxisSize: MainAxisSize.min,
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          ListTile(
            minTileHeight: 48,
            selected: !_customRange,
            leading: Icon(
              !_customRange
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
            ),
            title: const Text('All time'),
            onTap: () => setState(() => _customRange = false),
          ),
          ListTile(
            minTileHeight: 48,
            selected: _customRange,
            leading: Icon(
              _customRange
                  ? Icons.radio_button_checked
                  : Icons.radio_button_unchecked,
            ),
            title: const Text('Custom range'),
            onTap: () => setState(() => _customRange = true),
          ),
          if (_customRange)
            Padding(
              padding: const EdgeInsets.fromLTRB(
                Spacing.xl,
                Spacing.xs,
                Spacing.xl,
                0,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  _DateFieldRow(
                    label: 'Start date',
                    value: _formatPickerDate(_startDate),
                    theme: theme,
                    onTap: _pickStartDate,
                  ),
                  const SizedBox(height: Spacing.sm),
                  _DateFieldRow(
                    label: 'End date',
                    value: _formatPickerDate(_endDate),
                    theme: theme,
                    onTap: _pickEndDate,
                  ),
                ],
              ),
            ),
        ],
      ),
      actions: [
        TextButton(
          style: TextButton.styleFrom(minimumSize: const Size(64, 48)),
          onPressed: () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          style: FilledButton.styleFrom(minimumSize: const Size(64, 48)),
          onPressed: _isValid ? _submit : null,
          child: const Text('Export PDF'),
        ),
      ],
    );
  }
}

class _DateFieldRow extends StatelessWidget {
  const _DateFieldRow({
    required this.label,
    required this.value,
    required this.theme,
    required this.onTap,
  });

  final String label;
  final String value;
  final ThemeData theme;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final colors = theme.colorScheme;
    return Semantics(
      container: true,
      button: true,
      label: '$label, $value',
      excludeSemantics: true,
      onTap: onTap,
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          constraints: const BoxConstraints(minHeight: 48),
          padding: const EdgeInsets.symmetric(
            horizontal: Spacing.md,
            vertical: Spacing.sm,
          ),
          decoration: BoxDecoration(
            border: Border.all(color: colors.outlineVariant),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Row(
            children: [
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      label,
                      style: theme.textTheme.labelSmall?.copyWith(
                        color: colors.onSurfaceVariant,
                      ),
                    ),
                    Text(value, style: theme.textTheme.bodyLarge),
                  ],
                ),
              ),
              Icon(
                Icons.calendar_today_outlined,
                size: 20,
                color: colors.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

const _months = [
  'Jan',
  'Feb',
  'Mar',
  'Apr',
  'May',
  'Jun',
  'Jul',
  'Aug',
  'Sep',
  'Oct',
  'Nov',
  'Dec',
];

DateTime _dateOnly(DateTime d) => DateTime(d.year, d.month, d.day);

String _formatPickerDate(DateTime d) =>
    '${d.day} ${_months[d.month - 1]} ${d.year}';
