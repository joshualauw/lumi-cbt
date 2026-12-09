import 'package:drift/native.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/app_database.dart';
import 'package:lumi_cbt/db/tables/thoughts.dart' show ThoughtPriority;

void main() {
  late AppDatabase db;

  setUp(() => db = AppDatabase(NativeDatabase.memory()));
  tearDown(() => db.close());

  Future<int> add(String title, {int? now, String? kit, String details = ''}) =>
      db.supplementItemsDao.addItem(
        supplement: kit ?? 'coping_kit',
        title: title,
        details: details,
        now: now,
      );

  Future<List<String>> titles({String kit = 'coping_kit'}) async {
    final items = await db.supplementItemsDao.watchItems(kit).first;
    return [for (final i in items) i.title];
  }

  // CK-001
  test('items are listed newest first, ties by id', () async {
    await add('first', now: 1000);
    await add('last', now: 3000);
    await add('middle', now: 2000);
    await add('tie a', now: 4000);
    await add('tie b', now: 4000);

    expect(await titles(), ['tie b', 'tie a', 'last', 'middle', 'first']);
  });

  test('another supplement is not mixed in', () async {
    await add('mine', now: 1000);
    await add('theirs', now: 2000, kit: 'other');

    expect(await titles(), ['mine']);
    expect(await titles(kit: 'other'), ['theirs']);
  });

  test('details default to empty text', () async {
    await db.supplementItemsDao.addItem(supplement: 'coping_kit', title: 't');

    final item =
        (await db.supplementItemsDao.watchItems('coping_kit').first).single;
    expect(item.details, '');
  });

  // CK-022
  test(
    'an update changes title, details and updatedAt, not the place',
    () async {
      final older = await add('older', now: 1000, details: 'old details');
      await add('newer', now: 2000);

      await db.supplementItemsDao.updateItem(
        older,
        title: 'renamed',
        details: 'new details',
        now: 9000,
      );

      final items = await db.supplementItemsDao.watchItems('coping_kit').first;
      expect([for (final i in items) i.title], ['newer', 'renamed']);
      final edited = items.last;
      expect(edited.details, 'new details');
      expect(edited.createdAt, 1000);
      expect(edited.updatedAt, 9000);
    },
  );

  test('a delete removes one item', () async {
    final keep = await add('keep', now: 1000);
    final drop = await add('drop', now: 2000);

    await db.supplementItemsDao.deleteItem(drop);

    final items = await db.supplementItemsDao.watchItems('coping_kit').first;
    expect(items.map((i) => i.id), [keep]);
  });

  // CK-030
  test('deleting a thought leaves the items alone', () async {
    final thought = await db.thoughtsDao.createThought(
      priority: ThoughtPriority.low,
      situation: 's',
      anxiousThought: 't',
      rating: 3,
    );
    await add('kept');

    await db.thoughtsDao.deleteThought(thought);

    expect(await titles(), ['kept']);
  });
}
