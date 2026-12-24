// AOS26: the one rule for a word of the server that this app doesn't know.
// Families install new versions by hand, so an old app meets newer servers.

/// The meaning of the server's [word]. A new one becomes [unknown], which the
/// page names ("Update the app"): it never fails the rest of the list, and is
/// never taken for something else.
T readWord<T>(Map<String, T> words, Object? word, {required T unknown}) => words[word] ?? unknown;

/// What a page says in place of something it can't show.
const updateTheApp = 'Update the app to see this.';
