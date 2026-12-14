import 'dart:typed_data';

import 'package:file_picker/file_picker.dart';

/// A file the user chose to import: its name and contents.
class PickedBackup {
  const PickedBackup({required this.name, required this.bytes});

  final String name;
  final Uint8List bytes;
}

/// Saves and opens backup files through Android's own dialogs. A small seam
/// so tests can stand in for the plugin, which cannot run in them.
abstract class BackupFileService {
  /// Offers [fileName] in the save dialog and writes [bytes] where the user
  /// chooses. Returns false when the user closed the dialog without choosing.
  Future<bool> save({
    required String fileName,
    required Uint8List bytes,
    String mimeType = 'application/json',
  });

  /// Opens the file dialog for a JSON file and returns what the user chose,
  /// or null when the user closed the dialog without choosing.
  Future<PickedBackup?> pick();
}

/// The real service, backed by `file_picker`.
class FilePickerBackupFileService implements BackupFileService {
  const FilePickerBackupFileService();

  @override
  Future<bool> save({
    required String fileName,
    required Uint8List bytes,
    String mimeType = 'application/json',
  }) async {
    final saved = await FilePicker.saveFile(
      fileName: fileName,
      bytes: bytes,
      mimeType: mimeType,
    );
    return saved != null;
  }

  @override
  Future<PickedBackup?> pick() async {
    final file = await FilePicker.pickFile(
      type: FileType.custom,
      allowedExtensions: const ['json'],
    );
    if (file == null) return null;
    return PickedBackup(name: file.name, bytes: await file.readAsBytes());
  }
}
