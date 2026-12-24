// AOS26: the last answer the server gave, kept on the phone so Home and Tests
// have something to show with no internet, even after the app was closed.

import 'dart:convert';

import '../../domain/models/student_tests.dart';
import 'text_store.dart';

class LastLoaded {
  const LastLoaded({required this.tests, required this.at});

  final StudentTests tests;
  final DateTime at;
}

/// The copy belongs to one login. It opens with [read] and ends with [clear];
/// a save that comes later is dropped, so it can't bring the copy back.
///
/// Losing this copy does no harm, so no method here ever fails.
class LastLoadedStorageService {
  LastLoadedStorageService(this._store);

  final TextStore _store;

  static const name = 'aos26_student_last_loaded';

  /// The login it is open for.
  String? _token;
  Future<LastLoaded?>? _copy;

  /// What was saved for the login [token], or null. Another child's copy is
  /// never given back. The phone's storage is read once.
  Future<LastLoaded?> read(String token) {
    if (_token != token) {
      _token = token;
      _copy = _read(token);
    }
    return _copy!;
  }

  Future<LastLoaded?> _read(String token) async {
    try {
      final saved = jsonDecode(await _store.read(name) ?? '{}') as Map<String, dynamic>;
      if (saved['token'] != token) return null;
      return LastLoaded(
        tests: StudentTests.fromJson(saved['tests'] as Map<String, dynamic>),
        at: DateTime.parse(saved['at'] as String),
      );
    } on Object {
      return null; // storage failed, or an older app version saved it
    }
  }

  Future<void> write(String token, LastLoaded last) async {
    if (_token != token) return;
    _copy = Future.value(last);
    await _inTurn(
      () => _store.write(
        name,
        jsonEncode({
          'token': token,
          'at': last.at.toUtc().toIso8601String(),
          'tests': last.tests.json,
        }),
      ),
    );
  }

  Future<void> clear() {
    _token = null;
    _copy = null;
    return _inTurn(() => _store.delete(name));
  }

  /// One after the other, so a slow save can't end after the clearing.
  Future<void> _inTurn(Future<void> Function() action) => _last = _last.then((_) async {
    try {
      await action();
    } on Exception {
      // Nothing to do: the next load writes a new copy.
    }
  });
  Future<void> _last = Future.value();
}
