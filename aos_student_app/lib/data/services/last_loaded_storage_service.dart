// AOS26: the last answer the server gave, kept on the phone so Home and Tests
// have something to show with no internet, even after the app was closed.

import 'dart:convert';

import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../domain/models/student_tests.dart';

class LastLoaded {
  const LastLoaded({required this.tests, required this.at});

  final StudentTests tests;
  final DateTime at;
}

/// Losing this copy does no harm, so no method here ever fails.
abstract class LastLoadedStorageService {
  /// What was saved for the login [token], or null. Another child's copy is
  /// never given back.
  Future<LastLoaded?> read(String token) async {
    try {
      final saved = jsonDecode(await readText() ?? '{}') as Map<String, dynamic>;
      if (saved['token'] != token) return null;
      return LastLoaded(
        tests: StudentTests.fromJson(saved['tests'] as Map<String, dynamic>),
        at: DateTime.parse(saved['at'] as String),
      );
    } on Object {
      return null; // storage failed, or an older app version saved it
    }
  }

  Future<void> write(String token, LastLoaded last) => _quietly(
    () => writeText(
      jsonEncode({
        'token': token,
        'at': last.at.toUtc().toIso8601String(),
        'tests': last.tests.json,
      }),
    ),
  );

  Future<void> clear() => _quietly(clearText);

  Future<void> _quietly(Future<void> Function() action) async {
    try {
      await action();
    } on Exception {
      // Nothing to do: the next load writes a new copy.
    }
  }

  Future<String?> readText();
  Future<void> writeText(String text);
  Future<void> clearText();
}

/// The real store. Secure storage, because it holds a child's name and marks.
class SecureLastLoadedStorageService extends LastLoadedStorageService {
  static const _key = 'aos26_student_last_loaded';
  final _storage = const FlutterSecureStorage(aOptions: AndroidOptions(resetOnError: true));

  @override
  Future<String?> readText() => _storage.read(key: _key);

  @override
  Future<void> writeText(String text) => _storage.write(key: _key, value: text);

  @override
  Future<void> clearText() => _storage.delete(key: _key);
}
