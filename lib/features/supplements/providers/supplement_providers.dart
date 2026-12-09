import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../db/app_database.dart';
import '../../../db/daos/supplement_items_dao.dart';
import '../../../db/database_provider.dart';
import '../logic/supplement_keys.dart';

final supplementItemsDaoProvider = Provider<SupplementItemsDao>(
  (ref) => ref.watch(databaseProvider).supplementItemsDao,
);

/// The Coping kit's methods, newest first.
final copingMethodsProvider = StreamProvider<List<SupplementItem>>(
  (ref) => ref
      .watch(supplementItemsDaoProvider)
      .watchItems(SupplementKeys.copingKit),
);
