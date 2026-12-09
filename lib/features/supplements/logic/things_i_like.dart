/// The most lines Things I like can hold. The edit screen does not let the
/// user add more.
const int thingsILikeMax = 10;

/// The lines to save: each trimmed, blanks dropped, in the order given. The
/// count is not capped here, so lines restored beyond ten are never dropped
/// silently; the limit is the edit screen's, which does not add past ten.
List<String> cleanThingsILike(List<String> lines) {
  return [
    for (final line in lines)
      if (line.trim().isNotEmpty) line.trim(),
  ];
}
