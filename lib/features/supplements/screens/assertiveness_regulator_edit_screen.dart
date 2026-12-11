import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../shared/line_list_field.dart';
import '../../../shared/navigation.dart';
import '../../../theme/spacing.dart';
import '../logic/assertiveness_regulator.dart';
import '../logic/supplement_keys.dart';
import '../providers/supplement_providers.dart';
import '../widgets/supplement_catalog.dart';
import '../widgets/wrapping_title_app_bar.dart';

/// Separate edit screen for Assertiveness regulator: three unlimited line lists
/// and one Save button that atomically replaces all saved situations.
class AssertivenessRegulatorEditScreen extends ConsumerWidget {
  const AssertivenessRegulatorEditScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final entries = ref.watch(assertivenessRegulatorProvider);

    return Scaffold(
      appBar: wrappingTitleAppBar(
        context,
        title: assertivenessRegulatorEditTitle,
      ),
      body: entries.when(
        data: (saved) => _EditForm(initial: saved),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) =>
            const Center(child: Text('Could not open the situations.')),
      ),
    );
  }
}

class _EditForm extends ConsumerStatefulWidget {
  const _EditForm({required this.initial});

  final AssertivenessEntries initial;

  @override
  ConsumerState<_EditForm> createState() => _EditFormState();
}

class _EditFormState extends ConsumerState<_EditForm> {
  late List<String> _passive = widget.initial.passive;
  late List<String> _assertive = widget.initial.assertive;
  late List<String> _aggressive = widget.initial.aggressive;
  bool _saving = false;

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    final cleaned = cleanAssertivenessEntries(
      passive: _passive,
      assertive: _assertive,
      aggressive: _aggressive,
    );
    await ref
        .read(supplementItemsDaoProvider)
        .replaceEntries(SupplementKeys.assertivenessRegulator, cleaned);
    if (!mounted) return;
    popOrGo(context, assertivenessRegulatorSupplement.openRoute);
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
              title: AssertivenessMode.passive.heading,
              initial: widget.initial.passive,
              onChanged: (lines) => _passive = lines,
              itemLabel: AssertivenessMode.passive.itemLabel,
              removeTooltip: AssertivenessMode.passive.removeTooltip,
              addLabel: 'Add a situation',
            ),
            const SizedBox(height: Spacing.xl),
            LineListField(
              title: AssertivenessMode.assertive.heading,
              initial: widget.initial.assertive,
              onChanged: (lines) => _assertive = lines,
              itemLabel: AssertivenessMode.assertive.itemLabel,
              removeTooltip: AssertivenessMode.assertive.removeTooltip,
              addLabel: 'Add a situation',
            ),
            const SizedBox(height: Spacing.xl),
            LineListField(
              title: AssertivenessMode.aggressive.heading,
              initial: widget.initial.aggressive,
              onChanged: (lines) => _aggressive = lines,
              itemLabel: AssertivenessMode.aggressive.itemLabel,
              removeTooltip: AssertivenessMode.aggressive.removeTooltip,
              addLabel: 'Add a situation',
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
