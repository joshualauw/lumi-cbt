import 'package:drift/drift.dart';

import '../app_database.dart';
import '../tables/supplement_items.dart';

part 'supplement_items_dao.g.dart';

/// All reads and writes for supplement items: the entries of a list-style
/// supplement such as the Coping kit. An item belongs to a supplement by its
/// key and to no thought.
@DriftAccessor(tables: [SupplementItems])
class SupplementItemsDao extends DatabaseAccessor<AppDatabase>
    with _$SupplementItemsDaoMixin {
  SupplementItemsDao(super.attachedDatabase);

  /// The items of [supplement], newest first, or oldest first (the order
  /// they were written) with [newestFirst] false. Items added in the same
  /// millisecond keep a stable order by id.
  Stream<List<SupplementItem>> watchItems(
    String supplement, {
    bool newestFirst = true,
  }) {
    final mode = newestFirst ? OrderingMode.desc : OrderingMode.asc;
    final query = select(supplementItems)
      ..where((i) => i.supplement.equals(supplement))
      ..orderBy([
        (i) => OrderingTerm(expression: i.createdAt, mode: mode),
        (i) => OrderingTerm(expression: i.id, mode: mode),
      ]);
    return query.watch();
  }

  /// Adds an item and returns its id. [details] may be empty. [now] is for
  /// tests.
  Future<int> addItem({
    required String supplement,
    required String title,
    String details = '',
    int? now,
  }) {
    final timestamp = now ?? DateTime.now().millisecondsSinceEpoch;
    return into(supplementItems).insert(
      SupplementItemsCompanion.insert(
        supplement: supplement,
        title: title,
        details: Value(details),
        createdAt: timestamp,
        updatedAt: timestamp,
      ),
    );
  }

  /// Changes an item's title and details. The created time is not touched, so
  /// the item keeps its place in the list. [now] is for tests.
  Future<void> updateItem(
    int id, {
    required String title,
    String details = '',
    int? now,
  }) async {
    final timestamp = now ?? DateTime.now().millisecondsSinceEpoch;
    await (update(supplementItems)..where((i) => i.id.equals(id))).write(
      SupplementItemsCompanion(
        title: Value(title),
        details: Value(details),
        updatedAt: Value(timestamp),
      ),
    );
  }

  Future<void> deleteItem(int id) async {
    await (delete(supplementItems)..where((i) => i.id.equals(id))).go();
  }

  /// Replaces every item of [supplement] with [titles], written in that
  /// order, in one transaction: either all of it happens or none of it does.
  /// The items get new ids and the same created time, so a list read oldest
  /// first keeps the order of [titles]. [now] is for tests.
  Future<void> replaceItems(
    String supplement,
    List<String> titles, {
    int? now,
  }) {
    final timestamp = now ?? DateTime.now().millisecondsSinceEpoch;
    return transaction(() async {
      await (delete(
        supplementItems,
      )..where((i) => i.supplement.equals(supplement))).go();
      for (final title in titles) {
        await into(supplementItems).insert(
          SupplementItemsCompanion.insert(
            supplement: supplement,
            title: title,
            createdAt: timestamp,
            updatedAt: timestamp,
          ),
        );
      }
    });
  }

  /// Replaces every item of [supplement] with [entries] (title + details) in
  /// that order, in one transaction. [now] is for tests.
  Future<void> replaceEntries(
    String supplement,
    List<({String title, String details})> entries, {
    int? now,
  }) {
    final timestamp = now ?? DateTime.now().millisecondsSinceEpoch;
    return transaction(() async {
      await (delete(
        supplementItems,
      )..where((i) => i.supplement.equals(supplement))).go();
      for (final entry in entries) {
        await into(supplementItems).insert(
          SupplementItemsCompanion.insert(
            supplement: supplement,
            title: entry.title,
            details: Value(entry.details),
            createdAt: timestamp,
            updatedAt: timestamp,
          ),
        );
      }
    });
  }
}
