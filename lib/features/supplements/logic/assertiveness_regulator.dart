import '../../../db/app_database.dart';

/// The three communication modes in Assertiveness regulator, in fixed display order.
enum AssertivenessMode {
  passive(
    storageKey: 'passive',
    heading: "I'm more passive in situations where",
    labelWord: 'Passive',
    lowerWord: 'passive',
  ),
  assertive(
    storageKey: 'assertive',
    heading: "I'm more assertive in situations where",
    labelWord: 'Assertive',
    lowerWord: 'assertive',
  ),
  aggressive(
    storageKey: 'aggressive',
    heading: "I'm more aggressive in situations where",
    labelWord: 'Aggressive',
    lowerWord: 'aggressive',
  );

  const AssertivenessMode({
    required this.storageKey,
    required this.heading,
    required this.labelWord,
    required this.lowerWord,
  });

  final String storageKey;
  final String heading;
  final String labelWord;
  final String lowerWord;

  String itemLabel(int number) => '$labelWord situation $number';
  String removeTooltip(int number) => 'Remove $lowerWord situation $number';

  static AssertivenessMode? fromStorageKey(String key) {
    for (final mode in values) {
      if (mode.storageKey == key) return mode;
    }
    return null;
  }
}

/// Saved situations grouped by mode, preserving written order within each mode.
class AssertivenessEntries {
  const AssertivenessEntries({
    this.passive = const [],
    this.assertive = const [],
    this.aggressive = const [],
  });

  final List<String> passive;
  final List<String> assertive;
  final List<String> aggressive;

  bool get isEmpty =>
      passive.isEmpty && assertive.isEmpty && aggressive.isEmpty;

  List<String> forMode(AssertivenessMode mode) => switch (mode) {
    AssertivenessMode.passive => passive,
    AssertivenessMode.assertive => assertive,
    AssertivenessMode.aggressive => aggressive,
  };
}

/// Groups [items] by their stored mode in `details`, ignoring unrecognized modes.
AssertivenessEntries groupAssertivenessItems(List<SupplementItem> items) {
  final passive = <String>[];
  final assertive = <String>[];
  final aggressive = <String>[];

  for (final item in items) {
    switch (AssertivenessMode.fromStorageKey(item.details)) {
      case AssertivenessMode.passive:
        passive.add(item.title);
      case AssertivenessMode.assertive:
        assertive.add(item.title);
      case AssertivenessMode.aggressive:
        aggressive.add(item.title);
      case null:
        break;
    }
  }

  return AssertivenessEntries(
    passive: passive,
    assertive: assertive,
    aggressive: aggressive,
  );
}

/// Flattens edited lists into `(title, details)` pairs in fixed mode order,
/// trimming outer spaces and dropping blank lines with no item cap.
List<({String title, String details})> cleanAssertivenessEntries({
  required List<String> passive,
  required List<String> assertive,
  required List<String> aggressive,
}) {
  final result = <({String title, String details})>[];
  void addMode(AssertivenessMode mode, List<String> lines) {
    for (final line in lines) {
      final trimmed = line.trim();
      if (trimmed.isNotEmpty) {
        result.add((title: trimmed, details: mode.storageKey));
      }
    }
  }

  addMode(AssertivenessMode.passive, passive);
  addMode(AssertivenessMode.assertive, assertive);
  addMode(AssertivenessMode.aggressive, aggressive);
  return result;
}
