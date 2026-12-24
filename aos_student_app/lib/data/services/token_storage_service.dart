// AOS26: where the login token is kept on the phone, until Log out.

import 'text_store.dart';

class TokenStorageService {
  TokenStorageService(this._store);

  final TextStore _store;

  /// Never change it: every family would have to log in again.
  static const name = 'aos26_student_token';

  Future<String?> read() => _store.read(name);
  Future<void> write(String token) => _store.write(name, token);
  Future<void> clear() => _store.delete(name);
}
