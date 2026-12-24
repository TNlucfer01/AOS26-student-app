// AOS26: marks out of how many, as the app shows and says them.

/// "46/50".
String formatScore(int score, int outOf) => '$score/$outOf';

/// For a screen reader, which would read "46/50" as a date or a fraction.
String sayScore(int score, int outOf) => '$score out of $outOf';
