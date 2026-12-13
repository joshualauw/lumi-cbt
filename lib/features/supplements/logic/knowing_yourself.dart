import '../../../db/app_database.dart';
import '../legacy/knowing_yourself_legacy.dart';

/// The three categories in Knowing yourself, in fixed display order.
enum KnowingYourselfCategory {
  good(
    storageKey: 'good',
    heading: 'Good',
    labelWord: 'Good',
    lowerWord: 'good',
  ),
  neutral(
    storageKey: 'neutral',
    heading: 'Neutral',
    labelWord: 'Neutral',
    lowerWord: 'neutral',
  ),
  bad(storageKey: 'bad', heading: 'Bad', labelWord: 'Bad', lowerWord: 'bad');

  const KnowingYourselfCategory({
    required this.storageKey,
    required this.heading,
    required this.labelWord,
    required this.lowerWord,
  });

  final String storageKey;
  final String heading;
  final String labelWord;
  final String lowerWord;

  String itemLabel(int number) => '$labelWord $number';
  String removeTooltip(int number) => 'Remove $lowerWord $number';

  static KnowingYourselfCategory? fromStorageKey(String key) {
    for (final category in values) {
      if (category.storageKey == key) return category;
    }
    return null;
  }
}

/// Saved entries grouped by category, preserving written order within each.
class KnowingYourselfEntries {
  const KnowingYourselfEntries({
    this.good = const [],
    this.neutral = const [],
    this.bad = const [],
  });

  final List<String> good;
  final List<String> neutral;
  final List<String> bad;

  bool get isEmpty => good.isEmpty && neutral.isEmpty && bad.isEmpty;

  List<String> forCategory(KnowingYourselfCategory category) =>
      switch (category) {
        KnowingYourselfCategory.good => good,
        KnowingYourselfCategory.neutral => neutral,
        KnowingYourselfCategory.bad => bad,
      };
}

/// Groups [items] by stored category in `details`, defaulting legacy
/// uncategorized items to Good.
KnowingYourselfEntries groupKnowingYourselfItems(List<SupplementItem> items) {
  final good = <String>[];
  final neutral = <String>[];
  final bad = <String>[];

  for (final item in items) {
    switch (resolveKnowingYourselfCategory(item.details)) {
      case KnowingYourselfCategory.good:
        good.add(item.title);
      case KnowingYourselfCategory.neutral:
        neutral.add(item.title);
      case KnowingYourselfCategory.bad:
        bad.add(item.title);
    }
  }

  return KnowingYourselfEntries(good: good, neutral: neutral, bad: bad);
}

/// Flattens edited lists into `(title, details)` pairs in fixed category
/// order, trimming outer spaces and dropping blank lines with no item cap.
List<({String title, String details})> cleanKnowingYourselfEntries({
  required List<String> good,
  required List<String> neutral,
  required List<String> bad,
}) {
  final entries = <({String title, String details})>[];
  void addAll(KnowingYourselfCategory category, List<String> lines) {
    for (final line in lines) {
      final trimmed = line.trim();
      if (trimmed.isNotEmpty) {
        entries.add((title: trimmed, details: category.storageKey));
      }
    }
  }

  addAll(KnowingYourselfCategory.good, good);
  addAll(KnowingYourselfCategory.neutral, neutral);
  addAll(KnowingYourselfCategory.bad, bad);
  return entries;
}
