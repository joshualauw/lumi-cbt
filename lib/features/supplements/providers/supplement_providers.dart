import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../db/app_database.dart';
import '../../../db/daos/supplement_items_dao.dart';
import '../../../db/database_provider.dart';
import '../logic/assertiveness_regulator.dart';
import '../logic/people_around_me.dart';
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

/// The Things I like lines, in the order they were written.
final thingsILikeProvider = StreamProvider<List<SupplementItem>>(
  (ref) => ref
      .watch(supplementItemsDaoProvider)
      .watchItems(SupplementKeys.thingsILike, newestFirst: false),
);

/// People around me entries, newest first within each group.
final peopleAroundMeProvider = StreamProvider<List<PersonEntry>>(
  (ref) => ref
      .watch(supplementItemsDaoProvider)
      .watchItems(SupplementKeys.peopleAroundMe)
      .map((items) => [for (final item in items) PersonEntry.fromItem(item)]),
);

/// Assertiveness regulator situations grouped by mode, in written order.
final assertivenessRegulatorProvider = StreamProvider<AssertivenessEntries>(
  (ref) => ref
      .watch(supplementItemsDaoProvider)
      .watchItems(SupplementKeys.assertivenessRegulator, newestFirst: false)
      .map(groupAssertivenessItems),
);
