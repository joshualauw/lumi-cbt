import 'package:material_ui/material_ui.dart';

/// The info icon button for a screen's app bar, placed left of the other
/// actions. It opens the screen's intro. [tooltip] is also its accessible
/// name.
class InfoIconButton extends StatelessWidget {
  const InfoIconButton({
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
      // A real 48 target, not Material's 40 with padding around it.
      style: IconButton.styleFrom(minimumSize: const Size(48, 48)),
      icon: const Icon(Icons.info_outline),
    );
  }
}
