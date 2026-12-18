/// Five-step bucket for a 0–10 Exposure score, ordered lowest to highest.
enum ExposureBucket {
  veryRough('Very rough', '0–2'),
  rough('Rough', '3–4'),
  mixed('Mixed', '5–6'),
  good('Good', '7–8'),
  great('Great', '9–10');

  const ExposureBucket(this.label, this.rangeHint);

  final String label;
  final String rangeHint;

  /// Classifies an Exposure [score] (0–10) into one of the five buckets.
  static ExposureBucket fromScore(int score) {
    if (score <= 2) return ExposureBucket.veryRough;
    if (score <= 4) return ExposureBucket.rough;
    if (score <= 6) return ExposureBucket.mixed;
    if (score <= 8) return ExposureBucket.good;
    return ExposureBucket.great;
  }
}
