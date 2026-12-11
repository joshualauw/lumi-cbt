import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/app_database.dart';
import 'package:lumi_cbt/db/tables/thoughts.dart' show ThoughtPriority;
import 'package:lumi_cbt/features/settings/logic/backup_codec.dart';
import 'package:lumi_cbt/features/supplements/logic/people_around_me.dart';
import 'package:lumi_cbt/features/supplements/logic/supplement_keys.dart';

void main() {
  test('PersonDetails encodes and decodes 1..5 comfort cleanly', () {
    const details = PersonDetails(
      group: PersonGroup.family,
      comfort: 5,
      notes: 'Good listener',
    );

    final decoded = PersonDetails.fromJsonString(details.toJsonString());
    expect(decoded.group, PersonGroup.family);
    expect(decoded.comfort, 5);
    expect(decoded.notes, 'Good listener');
  });

  test('malformed or out-of-range JSON falls back to safe defaults', () {
    final broken = PersonDetails.fromJsonString('not json');
    expect(broken.group, PersonGroup.others);
    expect(broken.comfort, defaultComfortLevel);
    expect(broken.notes, '');

    final outOfRange = PersonDetails.fromJsonString(
      '{"group":"unknown","comfort":9,"notes":123}',
    );
    expect(outOfRange.group, PersonGroup.others);
    expect(outOfRange.comfort, defaultComfortLevel);
    expect(outOfRange.notes, '');
  });

  // PA-025
  test('deleting a thought leaves People around me untouched', () async {
    final db = AppDatabase(NativeDatabase.memory());
    addTearDown(db.close);

    final thoughtId = await db.thoughtsDao.createThought(
      priority: ThoughtPriority.medium,
      situation: 'Work',
      anxiousThought: 'I will mess up',
      rating: 7,
    );
    await db.supplementItemsDao.addItem(
      supplement: SupplementKeys.peopleAroundMe,
      title: 'Mom',
      details: const PersonDetails(
        group: PersonGroup.family,
        comfort: 5,
      ).toJsonString(),
    );

    await db.thoughtsDao.deleteThought(thoughtId);

    final items = await db.supplementItemsDao
        .watchItems(SupplementKeys.peopleAroundMe)
        .first;
    expect(items, hasLength(1));
    expect(items.single.title, 'Mom');
  });

  // PA-026
  test(
    'People around me survives backup export, delete all, and import',
    () async {
      final db = AppDatabase(NativeDatabase.memory());
      addTearDown(db.close);

      await db.supplementItemsDao.addItem(
        supplement: SupplementKeys.peopleAroundMe,
        title: 'Mom',
        details: const PersonDetails(
          group: PersonGroup.family,
          comfort: 5,
          notes: 'Casual check-ins',
        ).toJsonString(),
        now: 100,
      );
      await db.supplementItemsDao.addItem(
        supplement: SupplementKeys.peopleAroundMe,
        title: 'Manager',
        details: const PersonDetails(
          group: PersonGroup.work,
          comfort: 2,
          notes: 'Status updates',
        ).toJsonString(),
        now: 200,
      );

      final encoded = encodeBackup(
        await db.backupDao.readAll(),
        DateTime(2026),
      );
      await db.backupDao.deleteAll();
      expect(
        await db.supplementItemsDao
            .watchItems(SupplementKeys.peopleAroundMe)
            .first,
        isEmpty,
      );

      await db.backupDao.replaceAll(decodeBackup(encoded));
      final restored = await db.supplementItemsDao
          .watchItems(SupplementKeys.peopleAroundMe)
          .first;
      final entries = [for (final item in restored) PersonEntry.fromItem(item)];

      expect(entries.map((e) => (e.name, e.group, e.comfort, e.notes)), [
        ('Manager', PersonGroup.work, 2, 'Status updates'),
        ('Mom', PersonGroup.family, 5, 'Casual check-ins'),
      ]);
    },
  );
}
