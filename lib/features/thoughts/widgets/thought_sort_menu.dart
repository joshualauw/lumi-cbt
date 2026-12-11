import 'package:material_ui/material_ui.dart';

import '../../../theme/spacing.dart';
import '../logic/thought_list_query.dart';

const double _menuWidth = 224;

/// Opens the two-level sort dropdown anchored under [anchorKey], returning the
/// chosen [ThoughtSort] or null if dismissed.
Future<ThoughtSort?> showThoughtSortMenu(
  BuildContext context, {
  required GlobalKey anchorKey,
  required ThoughtSort current,
}) {
  final screen = MediaQuery.sizeOf(context);
  var top = MediaQuery.paddingOf(context).top + 64;
  var right = Spacing.lg;

  final box = anchorKey.currentContext?.findRenderObject();
  if (box is RenderBox && box.hasSize) {
    final offset = box.localToGlobal(Offset.zero);
    top = offset.dy + box.size.height + Spacing.xs;
    final fromRight = screen.width - (offset.dx + box.size.width);
    right = fromRight.clamp(Spacing.lg, screen.width - _menuWidth - Spacing.lg);
  }

  return showGeneralDialog<ThoughtSort>(
    context: context,
    barrierDismissible: true,
    barrierLabel: 'Dismiss sort menu',
    barrierColor: Colors.transparent,
    transitionDuration: Duration.zero,
    pageBuilder: (dialogContext, _, _) {
      return Stack(
        children: [
          Positioned(
            top: top,
            right: right,
            child: _SortMenuCard(current: current),
          ),
        ],
      );
    },
  );
}

class _SortMenuCard extends StatefulWidget {
  const _SortMenuCard({required this.current});

  final ThoughtSort current;

  @override
  State<_SortMenuCard> createState() => _SortMenuCardState();
}

class _SortMenuCardState extends State<_SortMenuCard> {
  ThoughtSortCategory? _expanded;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final expanded = _expanded;

    return Material(
      elevation: 3,
      color: colors.surfaceContainerLow,
      borderRadius: BorderRadius.circular(12),
      clipBehavior: Clip.antiAlias,
      child: SizedBox(
        width: _menuWidth,
        child: Padding(
          padding: const EdgeInsets.symmetric(vertical: Spacing.xs),
          child: expanded == null
              ? Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    for (final category in ThoughtSortCategory.values)
                      _CategoryRow(
                        label: category.label,
                        active: category == widget.current.category,
                        onTap: () => setState(() => _expanded = category),
                      ),
                  ],
                )
              : Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    _BackHeader(
                      label: expanded.label,
                      onTap: () => setState(() => _expanded = null),
                    ),
                    for (final option in expanded.options)
                      _OptionRow(
                        label: option.optionLabel,
                        selected: option == widget.current,
                        onTap: () => Navigator.of(context).pop(option),
                      ),
                  ],
                ),
        ),
      ),
    );
  }
}

class _CategoryRow extends StatelessWidget {
  const _CategoryRow({
    required this.label,
    required this.active,
    required this.onTap,
  });

  final String label;
  final bool active;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return InkWell(
      onTap: onTap,
      child: ConstrainedBox(
        constraints: const BoxConstraints(minHeight: 48),
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: Spacing.lg),
          child: Row(
            children: [
              Expanded(child: Text(label, style: theme.textTheme.bodyLarge)),
              Icon(
                Icons.arrow_right,
                color: active ? colors.primary : colors.onSurfaceVariant,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _BackHeader extends StatelessWidget {
  const _BackHeader({required this.label, required this.onTap});

  final String label;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Semantics(
      button: true,
      label: 'Back from $label',
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: Spacing.md),
            child: Row(
              children: [
                Icon(Icons.arrow_left, color: colors.onSurfaceVariant),
                const SizedBox(width: Spacing.xs),
                Expanded(
                  child: Text(
                    label,
                    style: theme.textTheme.titleSmall?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

class _OptionRow extends StatelessWidget {
  const _OptionRow({
    required this.label,
    required this.selected,
    required this.onTap,
  });

  final String label;
  final bool selected;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Semantics(
      button: true,
      inMutuallyExclusiveGroup: true,
      checked: selected,
      child: InkWell(
        onTap: onTap,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 48),
          child: Padding(
            padding: const EdgeInsets.symmetric(horizontal: Spacing.lg),
            child: Row(
              children: [
                Expanded(child: Text(label, style: theme.textTheme.bodyLarge)),
                Icon(
                  selected
                      ? Icons.radio_button_checked
                      : Icons.radio_button_unchecked,
                  color: selected ? colors.primary : colors.onSurfaceVariant,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
