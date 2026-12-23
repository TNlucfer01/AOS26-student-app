// AOS26: small text helpers.

/// The first letters of the first two words of [name], as capitals.
String initialsOf(String name) => name
    .trim()
    .split(RegExp(r'\s+'))
    .where((word) => word.isNotEmpty)
    .take(2)
    .map((word) => word[0].toUpperCase())
    .join();
