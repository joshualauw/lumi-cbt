/// How strongly a belief rating says the thought is believed. The card and
/// the history timeline both color by this.
enum BeliefBand { low, medium, high }

/// 0 to 3 is low, 4 to 6 medium and 7 to 10 high. A value outside 0 to 10
/// falls into the nearest band instead of failing.
BeliefBand beliefBandOf(int rating) {
  if (rating <= 3) return BeliefBand.low;
  if (rating <= 6) return BeliefBand.medium;
  return BeliefBand.high;
}
