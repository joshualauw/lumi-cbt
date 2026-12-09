import 'package:material_ui/material_ui.dart';

import '../../../theme/spacing.dart';
import '../logic/mood.dart';

/// The six moods in a row, saddest to happiest, to choose one. The chosen
/// mood is filled and its name is written under the row, so it is not told
/// apart by the emoji or the fill alone. [error] replaces the name.
class MoodPicker extends StatelessWidget {
  const MoodPicker({
    super.key,
    required this.selected,
    required this.onChanged,
    this.error,
  });

  final Mood? selected;
  final ValueChanged<Mood> onChanged;
  final String? error;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            for (final mood in Mood.values)
              Semantics(
                container: true,
                button: true,
                selected: mood == selected,
                label: mood.label,
                onTap: () => onChanged(mood),
                child: SizedBox(
                  width: 48,
                  height: 48,
                  child: Material(
                    color: mood == selected
                        ? colors.secondaryContainer
                        : Colors.transparent,
                    shape: const CircleBorder(),
                    child: InkWell(
                      onTap: () => onChanged(mood),
                      customBorder: const CircleBorder(),
                      // The Semantics above carries the tap for screen readers.
                      excludeFromSemantics: true,
                      child: Center(
                        child: ExcludeSemantics(
                          child: Text(
                            mood.emoji,
                            style: const TextStyle(fontSize: 28),
                          ),
                        ),
                      ),
                    ),
                  ),
                ),
              ),
          ],
        ),
        const SizedBox(height: Spacing.sm),
        SizedBox(
          height: 20,
          child: error != null
              ? Text(
                  error!,
                  style: theme.textTheme.bodySmall?.copyWith(
                    color: colors.error,
                  ),
                )
              : selected == null
              ? null
              : Text(
                  selected!.label,
                  style: theme.textTheme.bodyMedium?.copyWith(
                    fontWeight: FontWeight.w600,
                  ),
                ),
        ),
      ],
    );
  }
}
