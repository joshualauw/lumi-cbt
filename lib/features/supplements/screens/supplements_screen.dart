import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../../shared/catalog_card.dart';
import '../../../theme/spacing.dart';
import '../widgets/supplement_catalog.dart';

/// The Supplements area: one card per supplement. Tapping a card opens that
/// supplement's intro page.
class SupplementsScreen extends StatelessWidget {
  const SupplementsScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Supplements')),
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
            onTap: () => context.push(supplement.introRoute),
          );
        },
      ),
    );
  }
}
