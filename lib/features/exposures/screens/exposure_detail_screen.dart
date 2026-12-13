import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../shared/delete_action.dart';
import '../../../shared/edit_action.dart';
import '../../../shared/navigation.dart';
import '../../../theme/spacing.dart';
import '../../diary/logic/diary_day.dart';
import '../../thoughts/providers/thought_providers.dart';
import '../../thoughts/widgets/thought_quote_card.dart';
import '../providers/exposure_providers.dart';
import '../widgets/delete_exposure.dart';
import '../widgets/exposure_comparisons_section.dart';
import '../widgets/score_pill.dart';

/// Read-only detail screen for one exposure, showing its date, score, parent
/// thought card, optional note, and actions to edit or delete it.
class ExposureDetailScreen extends ConsumerStatefulWidget {
  const ExposureDetailScreen({super.key, required this.exposureId});

  final int exposureId;

  @override
  ConsumerState<ExposureDetailScreen> createState() =>
      _ExposureDetailScreenState();
}

class _ExposureDetailScreenState extends ConsumerState<ExposureDetailScreen> {
  bool _closing = false;
  bool _deleting = false;

  void _closeOnce() {
    if (_closing || !mounted) return;
    _closing = true;
    popOrGo(context, '/diary');
  }

  void _scheduleClose() {
    if (_closing) return;
    _closing = true;
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) popOrGo(context, '/diary');
    });
  }

  Future<void> _delete(DateTime date) async {
    if (_deleting) return;
    setState(() => _deleting = true);
    await confirmAndDeleteExposure(
      context,
      ref,
      exposureId: widget.exposureId,
      day: date,
    );
    if (mounted) setState(() => _deleting = false);
  }

  @override
  Widget build(BuildContext context) {
    ref.listen(exposureProvider(widget.exposureId), (_, next) {
      if (next.hasValue && next.value == null) _closeOnce();
    });

    final exposureAsync = ref.watch(exposureProvider(widget.exposureId));
    if (exposureAsync.hasError) {
      return const Scaffold(
        body: Center(child: Text('Could not open this exposure.')),
      );
    }
    if (!exposureAsync.hasValue) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final exposure = exposureAsync.value;
    if (exposure == null) {
      _scheduleClose();
      return const Scaffold();
    }

    final date = parseDayKey(exposure.day);
    if (date == null) {
      _scheduleClose();
      return const Scaffold();
    }

    ref.listen(thoughtProvider(exposure.thoughtId), (_, next) {
      if (next.hasValue && next.value == null) _closeOnce();
    });

    final thoughtAsync = ref.watch(thoughtProvider(exposure.thoughtId));
    if (thoughtAsync.hasError) {
      return const Scaffold(
        body: Center(child: Text('Could not open this exposure.')),
      );
    }
    if (!thoughtAsync.hasValue) {
      return const Scaffold(body: Center(child: CircularProgressIndicator()));
    }

    final thought = thoughtAsync.value;
    if (thought == null) {
      _scheduleClose();
      return const Scaffold();
    }

    final theme = Theme.of(context);

    return Scaffold(
      appBar: AppBar(
        title: const Text('Exposure'),
        actions: [
          EditIconButton(
            tooltip: 'Edit exposure',
            onPressed: () => context.push('/exposures/${exposure.id}/edit'),
          ),
          DeleteIconButton(
            tooltip: 'Delete exposure',
            onPressed: _deleting ? null : () => _delete(date),
          ),
        ],
      ),
      body: SafeArea(
        child: ListView(
          padding: const EdgeInsets.all(Spacing.lg),
          children: [
            Row(
              children: [
                Expanded(
                  child: Text(
                    formatDayLong(date),
                    style: theme.textTheme.titleMedium,
                  ),
                ),
                const SizedBox(width: Spacing.sm),
                ScorePill(score: exposure.score),
              ],
            ),
            const SizedBox(height: Spacing.lg),
            ThoughtQuoteCard(thought: thought),
            if (exposure.note.isNotEmpty) ...[
              const SizedBox(height: Spacing.xl),
              Text('Note', style: theme.textTheme.titleMedium),
              const SizedBox(height: Spacing.sm),
              Card.outlined(
                margin: EdgeInsets.zero,
                child: Padding(
                  padding: const EdgeInsets.all(Spacing.lg),
                  child: Text(exposure.note, style: theme.textTheme.bodyLarge),
                ),
              ),
            ],
            ExposureComparisonsSection(
              exposureId: exposure.id,
              thoughtId: exposure.thoughtId,
            ),
          ],
        ),
      ),
    );
  }
}
