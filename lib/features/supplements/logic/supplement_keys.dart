/// The keys supplements are stored and found by. Never rename one: it is saved
/// with every item and written to backups.
abstract final class SupplementKeys {
  static const copingKit = 'coping_kit';
  // Stored string stays 'things_i_like' for DB and backup compatibility.
  static const knowingYourself = 'things_i_like';
  static const peopleAroundMe = 'people_around_me';
  static const assertivenessRegulator = 'assertiveness_regulator';
  static const positiveGoals = 'positive_goals';
}
