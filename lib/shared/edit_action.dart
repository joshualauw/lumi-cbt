import 'package:material_ui/material_ui.dart';

/// The pencil icon every edit uses, in app bars and in menus.
const IconData editIcon = Icons.edit_outlined;

/// The pencil icon button for a screen's app bar, placed left of the trash
/// icon. [tooltip] is also its accessible name.
class EditIconButton extends StatelessWidget {
  const EditIconButton({
    super.key,
    required this.tooltip,
    required this.onPressed,
  });

  final String tooltip;
  final VoidCallback? onPressed;

  @override
  Widget build(BuildContext context) {
    return IconButton(
      tooltip: tooltip,
      onPressed: onPressed,
      icon: const Icon(editIcon),
    );
  }
}
