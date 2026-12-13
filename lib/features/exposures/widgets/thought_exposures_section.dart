import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../db/app_database.dart';
import '../../../theme/spacing.dart';
import '../../diary/logic/diary_day.dart';
import '../logic/exposure_score.dart';
import '../providers/exposure_providers.dart';
import 'score_pill.dart';
import 'windowed_dots.dart';

/// A thought's exposures on its detail screen: a title with the count, then a
/// pager of cards, oldest at the left and newest at the right, opening on the
/// newest. Dots below show where the user is. It only shows exposures;
/// changes are made in the Diary.
class ThoughtExposuresSection extends ConsumerWidget {
  const ThoughtExposuresSection({super.key, required this.thoughtId});

  final int thoughtId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    // Newest first, as the provider gives them.
    final rows =
        ref.watch(exposuresForThoughtProvider(thoughtId)).value ??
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
        if (rows.isEmpty)
          Card.outlined(
            margin: EdgeInsets.zero,
            child: Padding(
              padding: const EdgeInsets.all(Spacing.lg),
              child: Text(
                'You have not faced this thought yet. Add an exposure from '
                'the Diary.',
                style: theme.textTheme.bodyMedium?.copyWith(
                  color: colors.onSurfaceVariant,
                ),
              ),
            ),
          )
        else
          _ExposurePager(exposures: rows),
      ],
    );
  }
}

/// The cards in a horizontal scroll view that snaps to a page. The view is
/// reversed, so offset 0 is the newest at the right edge: it opens on the
/// newest, and swiping right goes to older ones. The cards sit in an
/// [IntrinsicHeight] row, so every page is as tall as the tallest card and
/// the sections below never move while swiping.
class _ExposurePager extends StatefulWidget {
  const _ExposurePager({required this.exposures});

  /// Newest first.
  final List<Exposure> exposures;

  @override
  State<_ExposurePager> createState() => _ExposurePagerState();
}

class _ExposurePagerState extends State<_ExposurePager> {
  final ScrollController _controller = ScrollController();

  /// The page shown, counted from the newest: 0 is the newest.
  int _fromNewest = 0;

  @override
  void initState() {
    super.initState();
    _controller.addListener(_onScroll);
  }

  @override
  void dispose() {
    _controller
      ..removeListener(_onScroll)
      ..dispose();
    super.dispose();
  }

  void _onScroll() {
    if (!_controller.hasClients) return;
    final width = _controller.position.viewportDimension;
    if (width <= 0) return;
    final page = (_controller.offset / width).round().clamp(
      0,
      widget.exposures.length - 1,
    );
    if (page != _fromNewest) setState(() => _fromNewest = page);
  }

  /// Shows the exposure at [index] counted from the oldest.
  void _show(int index) {
    final width = _controller.position.viewportDimension;
    final target = (widget.exposures.length - 1 - index) * width;
    if (MediaQuery.disableAnimationsOf(context)) {
      _controller.jumpTo(target);
    } else {
      _controller.animateTo(
        target,
        duration: const Duration(milliseconds: 250),
        curve: Curves.easeOut,
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    final total = widget.exposures.length;
    final current = total - 1 - _fromNewest.clamp(0, total - 1);

    return Column(
      crossAxisAlignment: CrossAxisAlignment.stretch,
      children: [
        Card.outlined(
          margin: EdgeInsets.zero,
          clipBehavior: Clip.antiAlias,
          child: LayoutBuilder(
            builder: (context, constraints) => SingleChildScrollView(
              key: const ValueKey('exposure-pager'),
              controller: _controller,
              scrollDirection: Axis.horizontal,
              reverse: true,
              physics: const PageScrollPhysics(),
              child: IntrinsicHeight(
                child: Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (var i = 0; i < total; i++)
                      SizedBox(
                        width: constraints.maxWidth,
                        // The oldest is first, so it is at the left.
                        child: _ExposureCard(
                          exposure: widget.exposures[total - 1 - i],
                          position: i + 1,
                          total: total,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
        WindowedDots(total: total, current: current, onSelected: _show),
      ],
    );
  }
}

class _ExposureCard extends ConsumerWidget {
  const _ExposureCard({
    required this.exposure,
    required this.position,
    required this.total,
  });

  final Exposure exposure;

  /// This card's place counted from the oldest, from 1.
  final int position;
  final int total;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final date = parseDayKey(exposure.day);
    if (date == null) return const SizedBox.shrink();
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final dateText = formatDayLong(date);
    final note = exposure.note;

    void open() => context.push('/exposures/${exposure.id}');

    return Semantics(
      container: true,
      button: true,
      onTap: open,
      label:
          'Exposure $position of $total, $dateText, '
          '${spokenScore(exposure.score)}'
          '${note.isEmpty ? '' : ', $note'}, opens exposure detail',
      child: InkWell(
        onTap: open,
        excludeFromSemantics: true,
        child: ConstrainedBox(
          constraints: const BoxConstraints(minHeight: 56),
          child: Padding(
            padding: const EdgeInsets.all(Spacing.lg),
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
