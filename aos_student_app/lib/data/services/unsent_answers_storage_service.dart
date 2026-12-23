// AOS26: the answers the server doesn't have yet, kept on the phone so closing
// the app loses none (student app #10).

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../domain/models/unsent_answer.dart';

/// If the phone can't save them, they are still in memory and get sent, so no
/// method here fails.
abstract class UnsentAnswersStorageService {
  Future<List<UnsentAnswer>> read() async {
    try {
      return [
        for (final a in jsonDecode(await readText() ?? '[]') as List)
          UnsentAnswer.fromJson(a as Map<String, dynamic>),
      ];
    } on Object catch (error) {
      debugPrint('Unsent answers could not be read: $error');
      return [];
    }
  }

  Future<void> write(List<UnsentAnswer> answers) async {
    try {
      await writeText(jsonEncode(answers));
    } on Exception catch (error) {
      debugPrint('Unsent answers could not be saved: $error');
    }
  }

  Future<String?> readText();
  Future<void> writeText(String text);
}

/// The real store, next to the login token.
class SecureUnsentAnswersStorageService extends UnsentAnswersStorageService {
  static const _key = 'aos26_student_unsent_answers';
  final _storage = const FlutterSecureStorage(aOptions: AndroidOptions(resetOnError: true));

  @override
  Future<String?> readText() => _storage.read(key: _key);

  @override
  Future<void> writeText(String text) => _storage.write(key: _key, value: text);
}
