/// How strongly a belief rating says the thought is believed. The card,
/// slider, and history timeline color by this.
enum BeliefBand {
  low('Comfortable'),
  medium('Manageable'),
  high('Unapproachable');

  const BeliefBand(this.label);

  final String label;
}

/// 1 to 4 (and legacy 0) is low (Comfortable), 5 to 7 medium (Manageable), and
/// 8 to 10 high (Unapproachable).
BeliefBand beliefBandOf(int rating) {
  if (rating <= 4) return BeliefBand.low;
  if (rating <= 7) return BeliefBand.medium;
  return BeliefBand.high;
}
