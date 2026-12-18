import 'package:material_ui/material_ui.dart';

import '../../../theme/spacing.dart';

/// One tile in Settings, an action or a choice: a plain list tile with an
/// icon, a title and a muted description in the same styles as the title and
/// hint of the Exercises and Supplements cards. Disabled when [onTap] is null.
/// A [destructive] tile uses the error colour throughout.
class SettingsTile extends StatelessWidget {
  const SettingsTile({
    super.key,
    required this.icon,
    required this.title,
    required this.description,
    required this.onTap,
    this.destructive = false,
    this.trailing,
  });

  final IconData icon;
  final String title;
  final String description;
  final VoidCallback? onTap;
  final bool destructive;
  final Widget? trailing;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final titleColor = destructive ? colors.error : colors.onSurface;
    final descriptionColor = destructive
        ? colors.error
        : colors.onSurfaceVariant;

    return Semantics(
      container: true,
      button: true,
      enabled: onTap != null,
      excludeSemantics: true,
      label: '$title, $description',
      onTap: onTap,
      child: Opacity(
        opacity: onTap == null ? 0.38 : 1,
        child: InkWell(
          onTap: onTap,
          child: ConstrainedBox(
            constraints: const BoxConstraints(minHeight: 72),
            child: Padding(
              padding: const EdgeInsets.symmetric(vertical: Spacing.md),
              child: Row(
                children: [
                  Icon(icon, color: destructive ? colors.error : null),
                  const SizedBox(width: Spacing.lg),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          title,
                          style: theme.textTheme.titleMedium?.copyWith(
                            color: titleColor,
                          ),
                        ),
                        const SizedBox(height: Spacing.xs),
                        Text(
                          description,
                          style: theme.textTheme.bodyMedium?.copyWith(
                            color: descriptionColor,
                          ),
                        ),
                      ],
                    ),
                  ),
                  if (trailing != null) ...[
                    const SizedBox(width: Spacing.md),
                    trailing!,
                  ],
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
