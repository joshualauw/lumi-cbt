import 'package:material_ui/material_ui.dart';

import '../../../shared/info_action.dart';
import '../../../shared/intro_sheet.dart';
import 'supplement_catalog.dart';

/// The info icon of a supplement's screens: named "About" and the
/// supplement's name, it opens the supplement's intro as a bottom sheet over
/// the screen, saying what it is and what it holds.
class SupplementInfoButton extends StatelessWidget {
  const SupplementInfoButton(this.supplement, {super.key});

  final SupplementInfo supplement;

  @override
  Widget build(BuildContext context) {
    return InfoIconButton(
      tooltip: 'About ${supplement.name}',
      onPressed: () => showIntroSheet(
        context,
        icon: supplement.icon,
        name: supplement.name,
        about: supplement.about,
        sectionTitle: 'You will keep',
        lines: supplement.holds,
      ),
    );
  }
}
