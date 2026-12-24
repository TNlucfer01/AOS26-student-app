// AOS26: keeps text under a name on the phone. What each name means is up to
// the services built on it: the token, the last loaded tests, the phone's key
// and the unsent answers.

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

abstract interface class TextStore {
  Future<String?> read(String name);
  Future<void> write(String name, String text);
  Future<void> delete(String name);
}

/// The phone's secure storage (Android Keystore): it holds the login and a
/// child's name and marks.
class SecureTextStore implements TextStore {
  // If Android can no longer read it, start empty: the family logs in again
  // instead of being stuck.
  final _storage = const FlutterSecureStorage(aOptions: AndroidOptions(resetOnError: true));

  @override
  Future<String?> read(String name) => _storage.read(key: name);

  @override
  Future<void> write(String name, String text) => _storage.write(key: name, value: text);

  @override
  Future<void> delete(String name) => _storage.delete(key: name);
}
