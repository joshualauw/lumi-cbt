import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../theme/spacing.dart';
import '../logic/thought_date.dart';
import '../providers/thought_providers.dart';

/// Opens the belief rating history of a thought in a bottom sheet. It closes
/// by tapping outside, swiping down or going back, and stays live while open.
Future<void> showRatingHistorySheet(
  BuildContext context, {
  required int thoughtId,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    useSafeArea: true,
    showDragHandle: true,
    builder: (_) => RatingHistorySheet(thoughtId: thoughtId),
  );
}

/// A vertical timeline of every belief rating, latest on top. Each rating is
/// a plain circle, with the date and time it was given beside it; upward arrows join consecutive circles from the older to the newer.
class RatingHistorySheet extends ConsumerWidget {
  const RatingHistorySheet({super.key, required this.thoughtId});

  final int thoughtId;

  static const double _circleSize = 48;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final theme = Theme.of(context);
    final ratings = ref.watch(ratingHistoryProvider(thoughtId));

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(
          Spacing.lg,
          0,
          Spacing.lg,
          Spacing.lg,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text('Belief rating history', style: theme.textTheme.titleLarge),
            const SizedBox(height: Spacing.lg),
            ...ratings.when(
              data: (list) => [
                for (var i = 0; i < list.length; i++) ...[
                  if (i > 0) const _Connector(),
                  _RatingRow(value: list[i].value, givenAt: list[i].createdAt),
                ],
              ],
              loading: () => const [Center(child: CircularProgressIndicator())],
              error: (_, _) => const [Text('Could not load the ratings.')],
            ),
          ],
        ),
      ),
    );
  }
}

class _RatingRow extends StatelessWidget {
  const _RatingRow({required this.value, required this.givenAt});

  final int value;
  final int givenAt;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;
    final date = formatThoughtDate(givenAt);

    return Semantics(
      container: true,
      excludeSemantics: true,
      label: 'Belief rating $value, $date',
      child: Row(
        children: [
          Container(
            width: RatingHistorySheet._circleSize,
            height: RatingHistorySheet._circleSize,
            alignment: Alignment.center,
            // Plain on purpose: the circle is not colored by the rating.
            decoration: BoxDecoration(
              color: colors.surface,
              shape: BoxShape.circle,
              border: Border.all(color: colors.outline, width: 1.5),
            ),
            child: Text('$value', style: theme.textTheme.titleMedium),
          ),
          const SizedBox(width: Spacing.lg),
          Text(date, style: theme.textTheme.bodyLarge),
        ],
      ),
    );
  }
}

/// An upward arrow under the newer circle, pointing from the older rating
/// below to the newer one above. Decorative: each row says its own value.
class _Connector extends StatelessWidget {
  const _Connector();

  @override
  Widget build(BuildContext context) {
    return ExcludeSemantics(
      child: Align(
        alignment: Alignment.centerLeft,
        child: SizedBox(
          width: RatingHistorySheet._circleSize,
          height: Spacing.xl,
          child: Icon(
            Icons.arrow_upward,
            size: 20,
            color: Theme.of(context).colorScheme.onSurfaceVariant,
          ),
        ),
      ),
    );
  }
}
