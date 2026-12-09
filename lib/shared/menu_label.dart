import 'package:material_ui/material_ui.dart';

import '../theme/spacing.dart';

/// An icon and a text for a popup menu item, such as Edit or Delete.
class MenuLabel extends StatelessWidget {
  const MenuLabel({super.key, required this.icon, required this.text});

  final IconData icon;
  final String text;

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Icon(icon),
        const SizedBox(width: Spacing.md),
        Text(text),
      ],
    );
  }
}
