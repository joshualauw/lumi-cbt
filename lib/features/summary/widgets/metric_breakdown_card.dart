import 'package:material_ui/material_ui.dart';

import '../../../theme/spacing.dart';

/// One horizontal bar row inside [MetricBreakdownCard].
class MetricBarRowData {
  const MetricBarRowData({
    required this.label,
    this.subtitle,
    required this.count,
    this.color,
  });

  final String label;
  final String? subtitle;
  final int count;

  /// Optional bar color overriding the card's primary color.
  final Color? color;
}

/// Tonal card showing a metric's monthly average and horizontal bar counts.
class MetricBreakdownCard extends StatelessWidget {
  const MetricBreakdownCard({
    super.key,
    required this.title,
    required this.color,
    required this.averageLabel,
    required this.rows,
  });

  final String title;
  final Color color;
  final String averageLabel;
  final List<MetricBarRowData> rows;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final totalLogged = rows.fold<int>(0, (sum, r) => sum + r.count);

    return Container(
      padding: const EdgeInsets.all(Spacing.lg),
      decoration: BoxDecoration(
        color: colors.surfaceContainerLow,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.stretch,
        children: [
          Row(
            children: [
              Container(
                width: 10,
                height: 10,
                decoration: BoxDecoration(color: color, shape: BoxShape.circle),
              ),
              const SizedBox(width: Spacing.sm),
              Expanded(child: Text(title, style: theme.textTheme.titleMedium)),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 4,
                ),
                decoration: BoxDecoration(
                  color: colors.surfaceContainerHighest,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Text(
                  averageLabel,
                  style: theme.textTheme.labelMedium?.copyWith(
                    color: colors.onSurfaceVariant,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: Spacing.md),
          for (var i = 0; i < rows.length; i++) ...[
            if (i > 0) const SizedBox(height: Spacing.sm),
            _HorizontalBarRow(
              data: rows[i],
              totalLogged: totalLogged,
              color: color,
            ),
          ],
        ],
      ),
    );
  }
}

class _HorizontalBarRow extends StatelessWidget {
  const _HorizontalBarRow({
    required this.data,
    required this.totalLogged,
    required this.color,
  });

  final MetricBarRowData data;
  final int totalLogged;
  final Color color;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final fraction = totalLogged > 0 ? data.count / totalLogged : 0.0;

    return Row(
      children: [
        SizedBox(
          width: 118,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(data.label, style: theme.textTheme.bodyMedium),
              if (data.subtitle != null)
                Text(
                  data.subtitle!,
                  style: theme.textTheme.labelSmall?.copyWith(
                    color: colors.onSurfaceVariant,
                  ),
                ),
            ],
          ),
        ),
        const SizedBox(width: Spacing.sm),
        Expanded(
          child: ClipRRect(
            borderRadius: BorderRadius.circular(6),
            child: SizedBox(
              height: 10,
              child: Stack(
                fit: StackFit.expand,
                children: [
                  ColoredBox(color: colors.surfaceContainerHighest),
                  if (fraction > 0)
                    FractionallySizedBox(
                      alignment: Alignment.centerLeft,
                      widthFactor: fraction,
                      child: DecoratedBox(
                        decoration: BoxDecoration(
                          color: data.color ?? color,
                          borderRadius: BorderRadius.circular(6),
                        ),
                      ),
                    ),
                ],
              ),
            ),
          ),
        ),
        const SizedBox(width: Spacing.sm),
        SizedBox(
          width: 24,
          child: Text(
            '${data.count}',
            textAlign: TextAlign.right,
            style: theme.textTheme.labelMedium?.copyWith(
              color: data.count > 0
                  ? colors.onSurface
                  : colors.onSurfaceVariant,
              fontWeight: data.count > 0 ? FontWeight.w600 : FontWeight.w400,
            ),
          ),
        ),
      ],
    );
  }
}
