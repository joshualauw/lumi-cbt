/// The lowest and highest exposure score. 10 means it went great.
const int exposureScoreMin = 0;
const int exposureScoreMax = 10;

/// A score as shown: "9/10".
String formatScore(int score) => '$score/$exposureScoreMax';

/// A score as read aloud: "9 out of 10".
String spokenScore(int score) => '$score out of $exposureScoreMax';
