// AOS26: a load that several pages may ask for at once: one call answers them
// all, so an older answer never replaces a newer one.

import 'result.dart';

class OneLoad {
  /// The load that is running, or null.
  Future<Result<void>>? get running => _running;
  Future<Result<void>>? _running;
  String? _token;

  /// Runs [load], or joins the one that is running for the same login.
  Future<Result<void>> run(String token, Future<Result<void>> Function(String token) load) {
    final running = _running;
    if (running != null && _token == token) return running;
    _token = token;
    late final Future<Result<void>> mine;
    mine = load(token).whenComplete(() {
      if (identical(_running, mine)) _running = null;
    });
    return _running = mine;
  }
}
