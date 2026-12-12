import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../shared/info_action.dart';
import '../../../shared/intro_sheet.dart';
import '../../../theme/spacing.dart';
import '../widgets/catalog_card.dart';
import '../widgets/supplement_catalog.dart';

/// The Supplements area: one card per supplement. Tapping a card opens that
/// supplement's own screen.
class SupplementsScreen extends StatelessWidget {
  const SupplementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Supplements'),
        actions: [
          InfoIconButton(
            tooltip: 'About Supplements',
            onPressed: () => showIntroSheet(
              context,
              icon: Icons.spa_outlined,
              name: 'Supplements',
              about:
                  'Standalone CBT activities that are not tied to any single '
                  'thought.',
              sectionTitle: "What's here",
              lines: const [
                'Living records of your tools, strengths, and relationships '
                    'that you can revisit and update anytime.',
              ],
            ),
          ),
        ],
      ),
      body: ListView.separated(
        padding: const EdgeInsets.all(Spacing.lg),
        itemCount: supplementCatalog.length,
        separatorBuilder: (_, _) => const SizedBox(height: Spacing.lg),
        itemBuilder: (context, index) {
          final supplement = supplementCatalog[index];
          return CatalogCard(
            icon: supplement.icon,
            title: supplement.name,
            hint: supplement.hint,
            onTap: () => context.push(supplement.openRoute),
          );
        },
      ),
    );
  }
}
