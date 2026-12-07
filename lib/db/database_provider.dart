import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'app_database.dart';

/// The app's database. Closed when the provider scope is disposed.
/// Tests override this with an in-memory database.
final databaseProvider = Provider<AppDatabase>((ref) {
  final database = AppDatabase.open();
  ref.onDispose(database.close);
  return database;
});

/// Completes once the database has opened and its schema is set up.
/// The app waits on this at startup.
final databaseReadyProvider = FutureProvider<void>(retry: (_, _) => null, (
  ref,
) async {
  final database = ref.watch(databaseProvider);
  await database.customSelect('SELECT 1').get();
});
