/// Joins belief ratings, oldest first, with arrows: "8 → 6 → 4".
String formatRatingChain(List<int> values) => values.join(' → ');

/// The values a collapsed card shows: a single rating alone, otherwise the
/// first and the latest.
List<int> collapsedRatings({
  required int first,
  required int latest,
  required int count,
}) => count <= 1 ? [latest] : [first, latest];
