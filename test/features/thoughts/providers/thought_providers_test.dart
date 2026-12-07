import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/app_database.dart';
import 'package:lumi_cbt/db/daos/thoughts_dao.dart';
import 'package:lumi_cbt/db/database_provider.dart';
import 'package:lumi_cbt/features/thoughts/providers/thought_providers.dart';

void main() {
  late AppDatabase db;
  late ProviderContainer container;

  setUp(() {
    db = AppDatabase(NativeDatabase.memory());
    container = ProviderContainer(
      overrides: [databaseProvider.overrideWithValue(db)],
    );
  });

  tearDown(() async {
    container.dispose();
    await db.close();
  });

  // TC-001, TC-012
  test('the list updates after a capture and after a delete', () async {
    final lists = <List<ThoughtSummary>>[];
    container.listen(thoughtsProvider, (_, next) {
      final value = next.value;
      if (value != null) lists.add(value);
    }, fireImmediately: true);

    expect(await container.read(thoughtsProvider.future), isEmpty);

    final id = await db.thoughtsDao.createThought(
      situation: 's',
      anxiousThought: 't',
      rating: 4,
    );
    await pumpEventQueue();
    expect(lists.last.map((t) => t.id), [id]);

    await db.thoughtsDao.deleteThought(id);
    await pumpEventQueue();
    expect(lists.last, isEmpty);
  });

  test('a single thought turns null once it is deleted', () async {
    final id = await db.thoughtsDao.createThought(
      situation: 's',
      anxiousThought: 't',
      rating: 4,
    );
    final seen = <ThoughtSummary?>[];
    container.listen(thoughtProvider(id), (_, next) {
      if (next.hasValue) seen.add(next.value);
    }, fireImmediately: true);

    expect((await container.read(thoughtProvider(id).future))?.id, id);

    await db.thoughtsDao.deleteThought(id);
    await pumpEventQueue();

    expect(seen.last, isNull);
  });
}
