// AOS26: one thing looked for in a loaded list: here, gone, or not known yet.

import 'freshness.dart';

sealed class Found<T> {
  const Found();
}

class Here<T> extends Found<T> {
  const Here(this.value);

  final T value;
}

/// The newest list doesn't have it.
class Gone<T> extends Found<T> {
  const Gone();
}

/// Not in the list, but the list isn't the newest.
class NotKnownYet<T> extends Found<T> {
  const NotKnownYet(this.freshness);

  /// Why not: still loading, offline, ...
  final Freshness freshness;
}
