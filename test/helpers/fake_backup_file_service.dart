import 'dart:async';
import 'dart:convert';
import 'dart:typed_data';

import 'package:lumi_cbt/features/settings/logic/backup_file_service.dart';

/// A stand-in for the file dialogs. Records what is saved, and can answer
/// "dialog closed", fail, or wait until [release] is called.
class FakeBackupFileService implements BackupFileService {
  /// What [save] answers: false means the user closed the dialog.
  bool saves = true;

  /// When set, [save] throws it.
  Object? failWith;

  /// When set, [save] waits for it before answering.
  Completer<void>? gate;

  /// What [pick] answers: null means the user closed the dialog.
  PickedBackup? picks;

  /// When set, [pick] waits for it before answering.
  Completer<void>? pickGate;

  /// When set, [pick] throws it.
  Object? failPickWith;

  final List<String> savedNames = [];
  final List<Uint8List> savedBytes = [];
  final List<String> savedMimeTypes = [];

  String get savedText => utf8.decode(savedBytes.last);

  @override
  Future<bool> save({
    required String fileName,
    required Uint8List bytes,
    String mimeType = 'application/json',
  }) async {
    await gate?.future;
    if (failWith != null) throw failWith!;
    if (!saves) return false;
    savedNames.add(fileName);
    savedBytes.add(bytes);
    savedMimeTypes.add(mimeType);
    return true;
  }

  @override
  Future<PickedBackup?> pick() async {
    await pickGate?.future;
    if (failPickWith != null) throw failPickWith!;
    return picks;
  }
}
