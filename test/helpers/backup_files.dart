import 'dart:convert';
import 'dart:typed_data';

import 'package:lumi_cbt/features/settings/logic/backup_file_service.dart';

/// A valid backup file with [thoughts] thoughts (ids 1 up), each with one
/// rating, the first also rated again and holding a Detective record.
Map<String, Object?> backupMap({int thoughts = 12}) => {
  'app': 'lumi',
  'formatVersion': 1,
  'exportedAt': 5,
  'thoughts': [
    for (var i = 1; i <= thoughts; i++)
      {
        'id': i,
        'situation': 'Situation $i',
        'anxiousThought': 'Imported thought $i',
        'happenedAt': 1000 + i,
        'priority': 'medium',
        'createdAt': 1000 + i,
        'updatedAt': 1000 + i,
      },
  ],
  'beliefRatings': [
    for (var i = 1; i <= thoughts; i++)
      {'id': i, 'thoughtId': i, 'value': 7, 'createdAt': 1000 + i},
    if (thoughts > 0)
      {'id': thoughts + 1, 'thoughtId': 1, 'value': 4, 'createdAt': 5000},
  ],
  'exerciseRecords': [
    if (thoughts > 0)
      {
        'id': 1,
        'thoughtId': 1,
        'exercise': 'detective',
        'answers': '{"statement":"Some people like me"}',
        'createdAt': 10,
        'updatedAt': 10,
      },
  ],
};

PickedBackup pickedFile(
  Object? content, {
  String name = 'lumi-backup-2026-12-09.json',
}) => PickedBackup(
  name: name,
  bytes: Uint8List.fromList(
    utf8.encode(content is String ? content : jsonEncode(content)),
  ),
);
