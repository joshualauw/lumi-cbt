import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:material_ui/material_ui.dart';

import '../db/database_provider.dart';

/// Shows [child] once the database is ready; a spinner while it opens and a
/// short message if it cannot be opened.
class DatabaseGate extends ConsumerWidget {
  const DatabaseGate({super.key, required this.child});

  final Widget child;

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    return ref
        .watch(databaseReadyProvider)
        .when(
          data: (_) => child,
          loading: () =>
              const Scaffold(body: Center(child: CircularProgressIndicator())),
          error: (_, _) => const Scaffold(
            body: Center(child: Text('Could not open the database.')),
          ),
        );
  }
}
