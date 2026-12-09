/// How a day felt, on a six-step scale from 0 (lowest) to 5. Shown as an emoji
/// and a name, never as a number.
enum Mood {
  awful('😞', 'Awful'),
  bad('🙁', 'Bad'),
  meh('😐', 'Meh'),
  okay('🙂', 'Okay'),
  good('😊', 'Good'),
  great('😄', 'Great');

  const Mood(this.emoji, this.label);

  final String emoji;
  final String label;

  /// The stored value, 0 to 5.
  int get value => index;

  /// The mood stored as [value], or null when it is not 0 to 5.
  static Mood? fromValue(int value) =>
      value >= 0 && value < Mood.values.length ? Mood.values[value] : null;
}

/// The error shown under the mood picker when none is chosen, or null.
String? validateMood(Mood? mood) => mood == null ? 'Pick a mood' : null;
