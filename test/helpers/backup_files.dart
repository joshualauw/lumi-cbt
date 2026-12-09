import 'dart:convert';
import 'dart:typed_data';

import 'package:lumi_cbt/features/settings/logic/backup_file_service.dart';

/// A valid backup file (as the app writes it now) with [thoughts] thoughts (ids 1 up), each with one
/// rating, the first also rated again and holding a Detective record.
/// With [items], the file also has that many coping methods in its
/// `supplementItems` list; without it the list is absent, as in a backup made
/// before supplements.
Map<String, Object?> backupMap({int thoughts = 12, int? items}) => {
  'app': 'lumi',
  'formatVersion': 1,
  'exportedAt': 5,
  'thoughts': [
    for (var i = 1; i <= thoughts; i++)
      {
        'id': i,
        'situation': 'Situation $i',
        'anxiousThought': 'Imported thought $i',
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
  if (items != null)
    'supplementItems': [
      for (var i = 1; i <= items; i++)
        {
          'id': i,
          'supplement': 'coping_kit',
          'title': 'Imported method $i',
          'details': 'Details $i',
          'createdAt': 2000 + i,
          'updatedAt': 2000 + i,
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

/// The same file as an older build wrote it: every thought still carries the
/// dropped `happenedAt`, and every row has a field this app does not know.
Map<String, Object?> oldBackupMap({int thoughts = 3}) {
  // A JSON round trip gives rows typed for adding fields.
  final map = jsonDecode(
    jsonEncode(backupMap(thoughts: thoughts)),
  ) as Map<String, Object?>;
  for (final key in ['thoughts', 'beliefRatings', 'exerciseRecords']) {
    for (final row in map[key]! as List<Object?>) {
      (row! as Map<String, Object?>)['futureField'] = 'ignored';
    }
  }
  for (final row in map['thoughts']! as List<Object?>) {
    final thought = row! as Map<String, Object?>;
    thought['happenedAt'] = 5;
  }
  return map;
}
