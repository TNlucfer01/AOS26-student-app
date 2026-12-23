// AOS26: where the login token is kept on the phone, until Log out.

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract class TokenStorageService {
  Future<String?> read();
  Future<void> write(String token);
  Future<void> clear();
}

/// The real store: the phone's secure storage (Android Keystore).
class SecureTokenStorageService implements TokenStorageService {
  static const _key = 'aos26_student_token';
  final _storage = const FlutterSecureStorage(
    // If Android can no longer read the saved login, start empty: the family
    // logs in again instead of being stuck.
    aOptions: AndroidOptions(resetOnError: true),
  );

  @override
  Future<String?> read() => _storage.read(key: _key);

  @override
  Future<void> write(String token) => _storage.write(key: _key, value: token);

  @override
  Future<void> clear() => _storage.delete(key: _key);
}
