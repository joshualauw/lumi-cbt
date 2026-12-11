import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../../../shared/navigation.dart';
import '../../../theme/spacing.dart';
import '../logic/people_around_me.dart';
import '../logic/supplement_keys.dart';
import '../providers/supplement_providers.dart';
import '../widgets/comfort_slider.dart';

/// Add or edit one person in People around me. When [personId] is null, adds a
/// new person; otherwise edits the saved entry with that id.
class PersonFormScreen extends ConsumerWidget {
  const PersonFormScreen({super.key, this.personId});

  final int? personId;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final id = personId;
    if (id == null) {
      return Scaffold(
        appBar: AppBar(title: const Text('Add person')),
        body: const _PersonForm(),
      );
    }

    return ref
        .watch(peopleAroundMeProvider)
        .when(
          data: (people) {
            PersonEntry? match;
            for (final p in people) {
              if (p.id == id) {
                match = p;
                break;
              }
            }
            if (match == null) {
              WidgetsBinding.instance.addPostFrameCallback((_) {
                if (context.mounted) {
                  popOrGo(context, '/supplements/people-around-me/open');
                }
              });
              return const Scaffold();
            }
            return Scaffold(
              appBar: AppBar(title: const Text('Edit person')),
              body: _PersonForm(key: ValueKey(id), existing: match),
            );
          },
          loading: () =>
              const Scaffold(body: Center(child: CircularProgressIndicator())),
          error: (_, _) => const Scaffold(
            body: Center(child: Text('Could not open this person.')),
          ),
        );
  }
}

class _PersonForm extends ConsumerStatefulWidget {
  const _PersonForm({super.key, this.existing});

  final PersonEntry? existing;

  @override
  ConsumerState<_PersonForm> createState() => _PersonFormState();
}

class _PersonFormState extends ConsumerState<_PersonForm> {
  late final TextEditingController _name = TextEditingController(
    text: widget.existing?.name ?? '',
  );
  late final TextEditingController _notes = TextEditingController(
    text: widget.existing?.notes ?? '',
  );
  late PersonGroup? _group = widget.existing?.group;
  late int? _comfort = widget.existing?.comfort;

  String? _nameError;
  String? _groupError;
  String? _comfortError;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    _notes.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    final cleanName = _name.text.trim();
    final nameErr = cleanName.isEmpty ? 'Name is required' : null;
    final groupErr = _group == null ? 'Pick a group' : null;
    final comfortErr = _comfort == null ? 'Pick a comfort level' : null;
    if (nameErr != null || groupErr != null || comfortErr != null) {
      setState(() {
        _nameError = nameErr;
        _groupError = groupErr;
        _comfortError = comfortErr;
      });
      return;
    }

    setState(() => _saving = true);
    final details = PersonDetails(
      group: _group!,
      comfort: _comfort!,
      notes: _notes.text.trim(),
    ).toJsonString();
    final dao = ref.read(supplementItemsDaoProvider);
    final existing = widget.existing;
    if (existing == null) {
      await dao.addItem(
        supplement: SupplementKeys.peopleAroundMe,
        title: cleanName,
        details: details,
      );
    } else {
      await dao.updateItem(existing.id, title: cleanName, details: details);
    }
    if (!mounted) return;
    popOrGo(context, '/supplements/people-around-me/open');
  }

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return SafeArea(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(Spacing.lg),
        keyboardDismissBehavior: ScrollViewKeyboardDismissBehavior.onDrag,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            TextField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              textInputAction: TextInputAction.next,
              onChanged: (_) {
                if (_nameError != null) setState(() => _nameError = null);
              },
              decoration: InputDecoration(
                labelText: 'Name',
                errorText: _nameError,
                border: const OutlineInputBorder(),
              ),
            ),
            const SizedBox(height: Spacing.xl),
            Text(
              'Group',
              style: theme.textTheme.labelLarge?.copyWith(
                color: colors.primary,
              ),
            ),
            const SizedBox(height: Spacing.sm),
            Wrap(
              spacing: Spacing.sm,
              runSpacing: Spacing.xs,
              children: [
                for (final group in PersonGroup.values)
                  ChoiceChip(
                    label: Text(group.label),
                    selected: _group == group,
                    materialTapTargetSize: MaterialTapTargetSize.padded,
                    onSelected: (_) => setState(() {
                      _group = group;
                      _groupError = null;
                    }),
                  ),
              ],
            ),
            if (_groupError != null) ...[
              const SizedBox(height: Spacing.xs),
              Text(
                _groupError!,
                style: theme.textTheme.bodySmall?.copyWith(color: colors.error),
              ),
            ],
            const SizedBox(height: Spacing.xl),
            ComfortSlider(
              value: _comfort,
              error: _comfortError,
              onChanged: (next) => setState(() {
                _comfort = next;
                _comfortError = null;
              }),
            ),
            const SizedBox(height: Spacing.xl),
            TextField(
              controller: _notes,
              minLines: 3,
              maxLines: null,
              keyboardType: TextInputType.multiline,
              textCapitalization: TextCapitalization.sentences,
              decoration: const InputDecoration(
                labelText: 'Notes (optional)',
                hintText:
                    'What feels comfortable saying or doing, or how they '
                    'support you',
                alignLabelWithHint: true,
                border: OutlineInputBorder(),
              ),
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
