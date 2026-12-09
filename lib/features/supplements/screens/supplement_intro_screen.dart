import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../shared/intro_page.dart';
import '../widgets/supplement_catalog.dart';

/// What a supplement is and what it holds, with Open. Always shown when the
/// user taps the supplement's card, whether or not it already has content.
class SupplementIntroScreen extends StatelessWidget {
  const SupplementIntroScreen({super.key, required this.supplement});

  final SupplementInfo supplement;

  @override
  Widget build(BuildContext context) {
    return IntroPage(
      title: supplement.name,
      icon: supplement.icon,
      about: supplement.about,
      sectionTitle: 'You will keep',
      lines: supplement.holds,
      actionLabel: 'Open',
      onAction: () => context.push(supplement.openRoute),
    );
  }
}
