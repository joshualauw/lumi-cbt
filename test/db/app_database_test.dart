import 'package:drift/native.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:lumi_cbt/db/app_database.dart';
import 'package:lumi_cbt/db/database_provider.dart';

void main() {
  late AppDatabase database;

  setUp(() {
    database = AppDatabase(NativeDatabase.memory());
  });

  tearDown(() async {
    await database.close();
  });

  test('opens at schema version 12 and answers a query', () async {
    expect(database.schemaVersion, 12);

    final rows = await database
        .customSelect('SELECT 1 AS one')
        .map((row) => row.read<int>('one'))
        .get();

    expect(rows, [1]);
  });

  test(
    'databaseReadyProvider completes with the database overridden',
    () async {
      final container = ProviderContainer(
        overrides: [databaseProvider.overrideWithValue(database)],
      );
      addTearDown(container.dispose);

      await container.read(databaseReadyProvider.future);

      expect(container.read(databaseReadyProvider).hasValue, isTrue);
    },
  );
}
