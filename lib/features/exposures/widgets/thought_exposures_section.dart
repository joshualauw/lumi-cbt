import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../db/app_database.dart';
import '../../../theme/spacing.dart';
import '../../diary/logic/diary_day.dart';
import '../../diary/providers/diary_navigation.dart';
import '../logic/exposure_score.dart';
import '../providers/exposure_providers.dart';
import 'score_pill.dart';

/// The most the list of rows grows to before it scrolls inside itself, so the
/// sections below keep their place.
const double thoughtExposuresMaxHeight = 300;

/// A thought's exposures on its detail screen: a title with the count, then
/// one card of rows, newest day first, each opening its day in the Diary. It
/// only shows them; changes are made in the Diary.
class ThoughtExposuresSection extends ConsumerStatefulWidget {
  const ThoughtExposuresSection({super.key, required this.thoughtId});

  final int thoughtId;

  @override
  ConsumerState<ThoughtExposuresSection> createState() =>
      _ThoughtExposuresSectionState();
}

class _ThoughtExposuresSectionState
    extends ConsumerState<ThoughtExposuresSection> {
  final ScrollController _scroll = ScrollController();

  @override
  void dispose() {
    _scroll.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final rows =
        ref.watch(exposuresForThoughtProvider(widget.thoughtId)).value ??
        const <Exposure>[];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        const SizedBox(height: Spacing.xl),
        Row(
          children: [
            Expanded(
              child: Text('Exposures', style: theme.textTheme.titleMedium),
            ),
            if (rows.isNotEmpty)
              Text(
                '${rows.length}',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
          ],
        ),
        const SizedBox(height: Spacing.sm),
        Card.outlined(
          margin: EdgeInsets.zero,
          clipBehavior: Clip.antiAlias,
          child: rows.isEmpty
              ? Padding(
                  padding: const EdgeInsets.all(Spacing.lg),
                  child: Text(
                    'You have not faced this thought yet. Add an exposure '
                    'from the Diary.',
                    style: theme.textTheme.bodyMedium?.copyWith(
                      color: colors.onSurfaceVariant,
                    ),
                  ),
                )
              : ConstrainedBox(
                  constraints: const BoxConstraints(
                    maxHeight: thoughtExposuresMaxHeight,
                  ),
                  child: Scrollbar(
                    controller: _scroll,
                    thumbVisibility: true,
                    child: ListView.separated(
                      controller: _scroll,
                      shrinkWrap: true,
                      padding: EdgeInsets.zero,
                      itemCount: rows.length,
                      separatorBuilder: (_, _) => const Divider(height: 1),
                      itemBuilder: (context, i) =>
                          _ExposureHistoryRow(exposure: rows[i]),
                    ),
                  ),
                ),
        ),
      ],
    );
  }
}

class _ExposureHistoryRow extends ConsumerWidget {
  const _ExposureHistoryRow({required this.exposure});

  final Exposure exposure;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final date = parseDayKey(exposure.day);
    if (date == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final dateText = formatDayLong(date);
    final note = exposure.note;

    void open() => showDiaryDay(context, ref, date);

    return Semantics(
      container: true,
      button: true,
      onTap: open,
      label:
          '$dateText, ${spokenScore(exposure.score)}'
          '${note.isEmpty ? '' : ', $note'}, opens in Diary',
      child: InkWell(
        onTap: open,
        excludeFromSemantics: true,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.fromLTRB(
              Spacing.lg,
              Spacing.lg,
              Spacing.lg,
              Spacing.lg,
            ),
            child: ExcludeSemantics(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // The score and the chevron share the date's line, so the
                  // note below runs the full width of the card.
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          dateText,
                          style: theme.textTheme.titleSmall?.copyWith(
                            color: colors.onSurfaceVariant,
                          ),
                        ),
                      ),
                      const SizedBox(width: Spacing.sm),
                      ScorePill(score: exposure.score),
                      Icon(Icons.chevron_right, color: colors.onSurfaceVariant),
                    ],
                  ),
                  if (note.isNotEmpty) ...[
                    // The same gap as between a diary entry's mood and its text.
                    const SizedBox(height: Spacing.md),
                    Text(note, style: theme.textTheme.bodyLarge),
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
