import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../shared/line_list_field.dart';
import '../../../shared/navigation.dart';
import '../../../theme/spacing.dart';
import '../logic/supplement_keys.dart';
import '../logic/things_i_like.dart';
import '../providers/supplement_providers.dart';
import '../widgets/supplement_catalog.dart';
import '../widgets/wrapping_title_app_bar.dart';

/// The separate edit screen of Things I like about me: one numbered field per line, an
/// X to remove it, Add up to ten, and Save. It starts from the saved lines,
/// read once, so a later change cannot reset what is typed. Leaving without
/// Save changes nothing.
class ThingsILikeEditScreen extends ConsumerWidget {
  const ThingsILikeEditScreen({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final items = ref.watch(thingsILikeProvider);

    return Scaffold(
      appBar: wrappingTitleAppBar(context, title: thingsILikeEditTitle),
      body: items.when(
        data: (saved) => _EditForm(initial: [for (final i in saved) i.title]),
        loading: () => const Center(child: CircularProgressIndicator()),
        error: (_, _) => const Center(child: Text('Could not open the lines.')),
      ),
    );
  }
}

class _EditForm extends ConsumerStatefulWidget {
  const _EditForm({required this.initial});

  final List<String> initial;

  @override
  ConsumerState<_EditForm> createState() => _EditFormState();
}

class _EditFormState extends ConsumerState<_EditForm> {
  late List<String> _lines = widget.initial;
  bool _saving = false;

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    await ref
        .read(supplementItemsDaoProvider)
        .replaceItems(SupplementKeys.thingsILike, cleanThingsILike(_lines));
    if (!mounted) return;
    popOrGo(context, thingsILikeSupplement.openRoute);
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
              title: thingsILikeSupplement.name,
              initial: widget.initial,
              maxItems: thingsILikeMax,
              onChanged: (lines) => _lines = lines,
              itemLabel: (n) => 'Thing $n',
              removeTooltip: (n) => 'Remove thing $n',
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
