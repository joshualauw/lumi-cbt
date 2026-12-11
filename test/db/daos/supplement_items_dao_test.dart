import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/app_database.dart';
import 'package:lumi_cbt/db/tables/thoughts.dart';
import 'package:lumi_cbt/features/supplements/logic/assertiveness_regulator.dart';
import 'package:lumi_cbt/features/supplements/logic/supplement_keys.dart';

void main() {
  late AppDatabase db;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() => db.close());

  test(
    'replaceEntries stores ordered title/details pairs and replaces cleanly',
    () async {
      await db.supplementItemsDao.replaceEntries(
        SupplementKeys.assertivenessRegulator,
        const [
          (title: 'First passive', details: 'passive'),
          (title: 'Second passive', details: 'passive'),
          (title: 'One-on-one', details: 'assertive'),
        ],
        now: 1000,
      );

      final saved = await db.supplementItemsDao
          .watchItems(SupplementKeys.assertivenessRegulator, newestFirst: false)
          .first;
      final grouped = groupAssertivenessItems(saved);
      expect(grouped.passive, ['First passive', 'Second passive']);
      expect(grouped.assertive, ['One-on-one']);
      expect(grouped.aggressive, isEmpty);

      await db.supplementItemsDao.replaceEntries(
        SupplementKeys.assertivenessRegulator,
        const [],
        now: 2000,
      );
      final cleared = await db.supplementItemsDao
          .watchItems(SupplementKeys.assertivenessRegulator, newestFirst: false)
          .first;
      expect(cleared, isEmpty);
    },
  );

  test(
    'deleting a thought leaves Assertiveness regulator entries intact',
    () async {
      final thoughtId = await db.thoughtsDao.createThought(
        situation: 'Team sync',
        anxiousThought: 'I will freeze',
        rating: 7,
        priority: ThoughtPriority.medium,
        now: 1000,
      );
      await db.supplementItemsDao.replaceEntries(
        SupplementKeys.assertivenessRegulator,
        const [(title: 'Large meetings', details: 'passive')],
        now: 1000,
      );

      await db.thoughtsDao.deleteThought(thoughtId);

      final items = await db.supplementItemsDao
          .watchItems(SupplementKeys.assertivenessRegulator, newestFirst: false)
          .first;
      expect(items.map((e) => (e.title, e.details)), [
        ('Large meetings', 'passive'),
      ]);
    },
  );

  test(
    'survives Backup snapshot round trip and is cleared by deleteAll',
    () async {
      await db.supplementItemsDao.replaceEntries(
        SupplementKeys.assertivenessRegulator,
        const [
          (title: 'Authority figures', details: 'passive'),
          (title: 'Close friends', details: 'assertive'),
          (title: 'Late-night arguments', details: 'aggressive'),
        ],
        now: 1000,
      );

      final snapshot = await db.backupDao.readAll();
      await db.backupDao.deleteAll();

      final afterDelete = await db.supplementItemsDao
          .watchItems(SupplementKeys.assertivenessRegulator, newestFirst: false)
          .first;
      expect(afterDelete, isEmpty);

      await db.backupDao.replaceAll(snapshot);

      final restored = await db.supplementItemsDao
          .watchItems(SupplementKeys.assertivenessRegulator, newestFirst: false)
          .first;
      final grouped = groupAssertivenessItems(restored);
      expect(grouped.passive, ['Authority figures']);
      expect(grouped.assertive, ['Close friends']);
      expect(grouped.aggressive, ['Late-night arguments']);
    },
  );
}
