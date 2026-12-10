import 'package:material_ui/material_ui.dart';

import '../theme/spacing.dart';

/// Opens an intro as a modal bottom sheet over the current screen: the icon
/// in a tonal circle, the [name] as the title, what it is, a titled section
/// of [lines] (numbered or plain) and an I understand button. Swiping down,
/// tapping outside and going back close it, and it scrolls when it is taller
/// than the screen. It changes nothing on the screen underneath.
Future<void> showIntroSheet(
  BuildContext context, {
  required IconData icon,
  required String name,
  required String about,
  required String sectionTitle,
  required List<String> lines,
  bool numbered = false,
}) {
  return showModalBottomSheet<void>(
    context: context,
    isScrollControlled: true,
    showDragHandle: true,
    useSafeArea: true,
    builder: (sheetContext) => _IntroSheetContent(
      icon: icon,
      name: name,
      about: about,
      sectionTitle: sectionTitle,
      lines: lines,
      numbered: numbered,
    ),
  );
}

class _IntroSheetContent extends StatelessWidget {
  const _IntroSheetContent({
    required this.icon,
    required this.name,
    required this.about,
    required this.sectionTitle,
    required this.lines,
    required this.numbered,
  });

  final IconData icon;
  final String name;
  final String about;
  final String sectionTitle;
  final List<String> lines;
  final bool numbered;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Semantics(
      scopesRoute: true,
      explicitChildNodes: true,
      namesRoute: true,
      label: name,
      child: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(
            Spacing.lg,
            0,
            Spacing.lg,
            Spacing.lg,
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: CircleAvatar(
                  radius: 28,
                  backgroundColor: colors.primaryContainer,
                  foregroundColor: colors.onPrimaryContainer,
                  child: Icon(icon, size: 28),
                ),
              ),
              const SizedBox(height: Spacing.md),
              Text(
                name,
                textAlign: TextAlign.center,
                style: theme.textTheme.titleLarge,
              ),
              const SizedBox(height: Spacing.lg),
              Text(about, style: theme.textTheme.bodyLarge),
              const SizedBox(height: Spacing.xl),
              Text(sectionTitle, style: theme.textTheme.titleMedium),
              const SizedBox(height: Spacing.sm),
              for (var i = 0; i < lines.length; i++)
                Padding(
                  padding: const EdgeInsets.only(bottom: Spacing.sm),
                  child: Text(
                    numbered ? '${i + 1}. ${lines[i]}' : lines[i],
                    style: theme.textTheme.bodyLarge,
                  ),
                ),
              const SizedBox(height: Spacing.lg),
              FilledButton(
                onPressed: () => Navigator.of(context).pop(),
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                child: const Text('I understand'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
