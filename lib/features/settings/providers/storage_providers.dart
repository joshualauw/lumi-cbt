import 'dart:convert';
import 'dart:typed_data';

import 'package:flutter_riverpod/flutter_riverpod.dart';

import '../../../db/daos/backup_dao.dart';
import '../../../db/database_provider.dart';
import '../logic/backup_codec.dart';
import '../logic/backup_file_service.dart';

final backupDaoProvider = Provider<BackupDao>(
  (ref) => ref.watch(databaseProvider).backupDao,
);

/// How the backup file is saved. Tests override this with a fake.
final backupFileServiceProvider = Provider<BackupFileService>(
  (ref) => const FilePickerBackupFileService(),
);

/// The current time, so the suggested file name can be tested.
final storageClockProvider = Provider<DateTime Function()>(
  (ref) => DateTime.now,
);

/// Runs the Storage actions. The state is true while one is running, which
/// disables the three tiles. Each action returns the message to show, or null
/// when there is nothing to say.
class StorageActions extends Notifier<bool> {
  @override
  bool build() => false;

  /// Saves a backup through the save dialog.
  Future<String?> export() async {
    state = true;
    try {
      final now = ref.read(storageClockProvider)();
      final snapshot = await ref.read(backupDaoProvider).readAll();
      final bytes = Uint8List.fromList(
        utf8.encode(encodeBackup(snapshot, now)),
      );
      final saved = await ref
          .read(backupFileServiceProvider)
          .save(fileName: _fileName(now), bytes: bytes);
      return saved ? 'Backup saved' : null;
    } catch (_) {
      return 'Could not save the backup';
    } finally {
      state = false;
    }
  }

  /// Picks a backup, checks it, asks through [confirm] (given the file name
  /// and the number of thoughts in it) and, only on a yes, replaces
  /// everything. Nothing changes before that.
  Future<String?> import(
    Future<bool> Function(String fileName, int thoughtCount) confirm,
  ) async {
    state = true;
    try {
      final picked = await ref.read(backupFileServiceProvider).pick();
      if (picked == null) return null;

      final DatabaseSnapshot snapshot;
      try {
        snapshot = decodeBackup(utf8.decode(picked.bytes));
      } on BackupFormatException catch (e) {
        return e.message;
      } on FormatException {
        return const BackupFormatException(BackupProblem.notLumi).message;
      }

      final count = snapshot.thoughts.length;
      if (!await confirm(picked.name, count)) return null;

      await ref.read(backupDaoProvider).replaceAll(snapshot);
      return 'Imported $count ${count == 1 ? 'thought' : 'thoughts'}';
    } catch (_) {
      return 'Could not import the backup';
    } finally {
      state = false;
    }
  }

  /// Deletes every thought, rating and exercise record, after [confirm]
  /// says yes. Nothing is removed before that.
  Future<String?> deleteEverything(Future<bool> Function() confirm) async {
    state = true;
    try {
      if (!await confirm()) return null;
      await ref.read(backupDaoProvider).deleteAll();
      return 'Everything deleted';
    } catch (_) {
      return 'Could not delete everything';
    } finally {
      state = false;
    }
  }

  static String _fileName(DateTime now) {
    String two(int n) => n.toString().padLeft(2, '0');
    return 'lumi-backup-${now.year}-${two(now.month)}-${two(now.day)}.json';
  }
}

final storageActionsProvider = NotifierProvider<StorageActions, bool>(
  StorageActions.new,
);
