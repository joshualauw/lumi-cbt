import 'package:material_ui/material_ui.dart';

import '../logic/supplement_keys.dart';
import '../screens/coping_kit_screen.dart';

/// What the Supplements area, a supplement's intro page and the router need to
/// know about a supplement. A new supplement is one entry here: its routes
/// come from [slug] and its screen from [openBuilder].
class SupplementInfo {
  const SupplementInfo({
    required this.key,
    required this.slug,
    required this.name,
    required this.hint,
    required this.icon,
    required this.about,
    required this.holds,
    required this.openBuilder,
  });

  final String key;

  /// The supplement's name in paths, for example `coping-kit`.
  final String slug;
  final String name;

  /// The one-line hint on the card.
  final String hint;
  final IconData icon;

  /// What the supplement is, shown on its intro page.
  final String about;

  /// What it holds, one line each, shown on its intro page.
  final List<String> holds;

  /// Builds the supplement's own screen.
  final Widget Function() openBuilder;

  String get introRoute => '/supplements/$slug';
  String get openRoute => '$introRoute/open';
}

Widget _copingKit() => const CopingKitScreen();

/// Coping kit: the user's own list of things that help when anxious.
const SupplementInfo copingKitSupplement = SupplementInfo(
  key: SupplementKeys.copingKit,
  slug: 'coping-kit',
  name: 'Coping kit',
  hint: 'Things that help when you feel anxious',
  icon: Icons.volunteer_activism_outlined,
  about:
      'Your coping kit is a personal list of things that help when you feel '
      'anxious. Add a method when you find one, with a few words about how to '
      'do it, and come back to the list whenever you need it.',
  holds: ['Coping methods: a short name and what it is'],
  openBuilder: _copingKit,
);

/// Every supplement, in the order the app lists them.
const List<SupplementInfo> supplementCatalog = [copingKitSupplement];
