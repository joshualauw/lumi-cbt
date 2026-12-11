import 'dart:convert';

import '../../../db/app_database.dart';

/// Fixed relationship groups for People around me, in display order.
enum PersonGroup {
  family('Family'),
  friends('Friends'),
  work('Work'),
  community('Community'),
  others('Others');

  const PersonGroup(this.label);

  final String label;

  static PersonGroup fromName(String? value) {
    for (final group in values) {
      if (group.name == value) return group;
    }
    return PersonGroup.others;
  }
}

const int minComfortLevel = 1;
const int maxComfortLevel = 5;
const int defaultComfortLevel = 3;

bool isValidComfortLevel(int value) =>
    value >= minComfortLevel && value <= maxComfortLevel;

/// Structured fields stored as JSON in `supplement_items.details`.
class PersonDetails {
  const PersonDetails({
    required this.group,
    required this.comfort,
    this.notes = '',
  });

  final PersonGroup group;

  /// Comfort score from 1 (low / harder to connect) to 5 (high / most
  /// comfortable).
  final int comfort;
  final String notes;

  String toJsonString() => jsonEncode({
    'group': group.name,
    'comfort': comfort,
    'notes': notes,
  });

  /// Parses JSON stored in `details`, falling back to safe defaults if the
  /// stored string is malformed or out of range.
  static PersonDetails fromJsonString(String raw) {
    try {
      final decoded = jsonDecode(raw);
      if (decoded is Map<String, Object?>) {
        final groupRaw = decoded['group'];
        final comfortRaw = decoded['comfort'];
        final notesRaw = decoded['notes'];
        return PersonDetails(
          group: PersonGroup.fromName(groupRaw is String ? groupRaw : null),
          comfort: _parseComfort(comfortRaw),
          notes: notesRaw is String ? notesRaw : '',
        );
      }
    } on FormatException {
      // Fall through to safe defaults.
    }
    return const PersonDetails(
      group: PersonGroup.others,
      comfort: defaultComfortLevel,
    );
  }

  static int _parseComfort(Object? raw) {
    if (raw is int && isValidComfortLevel(raw)) return raw;
    if (raw is String) {
      return switch (raw) {
        'easy' => 5,
        'okay' => 3,
        'hard' => 1,
        _ => defaultComfortLevel,
      };
    }
    return defaultComfortLevel;
  }
}

/// One person in People around me, decoded from a [SupplementItem].
class PersonEntry {
  const PersonEntry({
    required this.id,
    required this.name,
    required this.details,
  });

  factory PersonEntry.fromItem(SupplementItem item) => PersonEntry(
    id: item.id,
    name: item.title,
    details: PersonDetails.fromJsonString(item.details),
  );

  final int id;
  final String name;
  final PersonDetails details;

  PersonGroup get group => details.group;
  int get comfort => details.comfort;
  String get notes => details.notes;
}
