import 'package:material_ui/material_ui.dart';

import '../theme/spacing.dart';

/// An intro page: a centered icon, what the thing is, a titled section of
/// lines (numbered or plain) and a full-width button. Used by the exercise
/// and supplement intros so they look the same.
class IntroPage extends StatelessWidget {
  const IntroPage({
    super.key,
    required this.title,
    required this.icon,
    required this.about,
    required this.sectionTitle,
    required this.lines,
    required this.actionLabel,
    required this.onAction,
    this.numbered = false,
  });

  final String title;
  final IconData icon;
  final String about;
  final String sectionTitle;
  final List<String> lines;
  final bool numbered;
  final String actionLabel;
  final VoidCallback onAction;

  @override
  Widget build(BuildContext context) {
    final theme = Theme.of(context);
    final colors = theme.colorScheme;

    return Scaffold(
      appBar: AppBar(title: Text(title)),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(Spacing.lg),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Center(
                child: CircleAvatar(
                  radius: 36,
                  backgroundColor: colors.primaryContainer,
                  foregroundColor: colors.onPrimaryContainer,
                  child: Icon(icon, size: 36),
                ),
              ),
              const SizedBox(height: Spacing.xl),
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
              const SizedBox(height: Spacing.xl),
              FilledButton(
                onPressed: onAction,
                style: FilledButton.styleFrom(
                  minimumSize: const Size.fromHeight(48),
                ),
                child: Text(actionLabel),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
