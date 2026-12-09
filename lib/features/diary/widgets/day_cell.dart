import 'package:material_ui/material_ui.dart';

import '../../../theme/spacing.dart';
import '../logic/diary_day.dart';
import '../logic/mood.dart';

/// Turns everything it draws grey.
const ColorFilter _greyscale = ColorFilter.matrix(<double>[
  0.2126, 0.7152, 0.0722, 0, 0, //
  0.2126, 0.7152, 0.0722, 0, 0, //
  0.2126, 0.7152, 0.0722, 0, 0, //
  0, 0, 0, 1, 0, //
]);

/// The emoji of a day with no entry: colourless and faint, so it cannot be
/// read as one of the six moods.
class MoodPlaceholder extends StatelessWidget {
  const MoodPlaceholder({super.key});

  @override
  Widget build(BuildContext context) {
    return const ExcludeSemantics(
      child: ColorFiltered(
        colorFilter: _greyscale,
        child: Opacity(
          opacity: 0.3,
          child: Text('😶', style: TextStyle(fontSize: 20, height: 1.2)),
        ),
      ),
    );
  }
}

/// One day of the month grid: its number over its mood, or over the
/// placeholder when it has no entry. A day after today is muted, shows no
/// placeholder and cannot be tapped.
class DayCell extends StatelessWidget {
  const DayCell({
    super.key,
    required this.date,
    required this.mood,
    required this.isToday,
    required this.isSelected,
    required this.isFuture,
    required this.onTap,
  });

  final DateTime date;
  final Mood? mood;
  final bool isToday;
  final bool isSelected;
  final bool isFuture;
  final VoidCallback onTap;

  static const double height = 56;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final label = '${formatDayShort(date)}, ${mood?.label ?? 'no entry'}';

    final number = Text(
      '${date.day}',
      style: theme.textTheme.bodyMedium?.copyWith(
        color: isFuture ? colors.onSurface.withValues(alpha: 0.38) : null,
      ),
    );

    return SizedBox(
      height: height,
      child: Padding(
        padding: const EdgeInsets.all(2),
        child: Semantics(
          container: true,
          button: true,
          selected: isSelected,
          enabled: !isFuture,
          label: label,
          onTap: isFuture ? null : onTap,
          child: Material(
            color: isSelected ? colors.secondaryContainer : Colors.transparent,
            shape: RoundedRectangleBorder(
              borderRadius: BorderRadius.circular(Spacing.md),
              side: isToday
                  ? BorderSide(color: colors.primary, width: 1.5)
                  : BorderSide.none,
            ),
            child: InkWell(
              onTap: isFuture ? null : onTap,
              customBorder: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(Spacing.md),
              ),
              // The Semantics above carries the tap for screen readers.
              excludeFromSemantics: true,
              child: Padding(
                padding: const EdgeInsets.only(top: Spacing.xs),
                child: Column(
                  children: [
                    ExcludeSemantics(child: number),
                    if (mood != null)
                      ExcludeSemantics(
                        child: Text(
                          mood!.emoji,
                          style: const TextStyle(fontSize: 20, height: 1.2),
                        ),
                      )
                    else if (!isFuture)
                      const MoodPlaceholder(),
                  ],
                ),
              ),
            ),
          ),
        ),
      ),
    );
  }
}
