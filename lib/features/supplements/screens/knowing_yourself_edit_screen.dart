import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../shared/line_list_field.dart';
import '../../../shared/navigation.dart';
import '../../../theme/spacing.dart';
import '../logic/supplement_keys.dart';
import '../logic/knowing_yourself.dart';
import '../providers/supplement_providers.dart';
import '../widgets/supplement_catalog.dart';
import '../widgets/wrapping_title_app_bar.dart';

/// Separate edit screen for Knowing yourself: three unlimited line lists
/// (Good, Neutral, Bad) and one Save button that atomically replaces all saved
/// entries.
class KnowingYourselfEditScreen extends ConsumerWidget {
  const KnowingYourselfEditScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entries = ref.watch(knowingYourselfProvider);

    return Scaffold(
      appBar: wrappingTitleAppBar(context, title: knowingYourselfEditTitle),
      body: entries.when(
        data: (saved) => _EditForm(initial: saved),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => const Center(child: Text('Could not open the lines.')),
      ),
    );
  }
}

class _EditForm extends ConsumerStatefulWidget {
  const _EditForm({required this.initial});

  final KnowingYourselfEntries initial;

  @override
  ConsumerState<_EditForm> createState() => _EditFormState();
}

class _EditFormState extends ConsumerState<_EditForm> {
  late List<String> _good = widget.initial.good;
  late List<String> _neutral = widget.initial.neutral;
  late List<String> _bad = widget.initial.bad;
  bool _saving = false;

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    final cleaned = cleanKnowingYourselfEntries(
      good: _good,
      neutral: _neutral,
      bad: _bad,
    );
    await ref
        .read(supplementItemsDaoProvider)
        .replaceEntries(SupplementKeys.knowingYourself, cleaned);
    if (!mounted) return;
    popOrGo(context, knowingYourselfSupplement.openRoute);
  }

  @override
  Widget build(BuildContext context) {
    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(Spacing.lg),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            LineListField(
              title: KnowingYourselfCategory.good.heading,
              initial: widget.initial.good,
              onChanged: (lines) => _good = lines,
              itemLabel: KnowingYourselfCategory.good.itemLabel,
              removeTooltip: KnowingYourselfCategory.good.removeTooltip,
              addLabel: 'Add a line',
            ),
            const SizedBox(height: Spacing.xl),
            LineListField(
              title: KnowingYourselfCategory.neutral.heading,
              initial: widget.initial.neutral,
              onChanged: (lines) => _neutral = lines,
              itemLabel: KnowingYourselfCategory.neutral.itemLabel,
              removeTooltip: KnowingYourselfCategory.neutral.removeTooltip,
              addLabel: 'Add a line',
            ),
            const SizedBox(height: Spacing.xl),
            LineListField(
              title: KnowingYourselfCategory.bad.heading,
              initial: widget.initial.bad,
              onChanged: (lines) => _bad = lines,
              itemLabel: KnowingYourselfCategory.bad.itemLabel,
              removeTooltip: KnowingYourselfCategory.bad.removeTooltip,
              addLabel: 'Add a line',
            ),
            const SizedBox(height: Spacing.xl),
            FilledButton(
              onPressed: _saving ? null : _save,
              style: FilledButton.styleFrom(
                minimumSize: const Size.fromHeight(48),
              ),
              child: const Text('Save'),
            ),
          ],
        ),
      ),
    );
  }
}
