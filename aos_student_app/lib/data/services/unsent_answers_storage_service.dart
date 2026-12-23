// AOS26: the answers the server doesn't have yet, kept on the phone so closing
// the app loses none (student app #10).

import 'dart:convert';

import 'package:flutter/foundation.dart';
import 'package:flutter_secure_storage/flutter_secure_storage.dart';

import '../../domain/models/running_test.dart';
import '../../domain/models/unsent_answer.dart';

/// Tests and exams have their own lists: their ids can be the same.
///
/// If the phone can't save them, they are still in memory and get sent, so no
/// method here fails.
abstract class UnsentAnswersStorageService {
  Future<List<UnsentAnswer>> read(SittingKind kind) async {
    try {
      return [
        for (final a in jsonDecode(await readText(kind) ?? '[]') as List)
          UnsentAnswer.fromJson(a as Map<String, dynamic>),
      ];
    } on Object catch (error) {
      debugPrint('Unsent answers could not be read: $error');
      return [];
    }
  }

  Future<void> write(SittingKind kind, List<UnsentAnswer> answers) async {
    try {
      await writeText(kind, jsonEncode(answers));
    } on Exception catch (error) {
      debugPrint('Unsent answers could not be saved: $error');
    }
  }

  Future<String?> readText(SittingKind kind);
  Future<void> writeText(SittingKind kind, String text);
}

/// The real store, next to the login token.
class SecureUnsentAnswersStorageService extends UnsentAnswersStorageService {
  static String _key(SittingKind kind) => switch (kind) {
    SittingKind.test => 'aos26_student_unsent_answers',
    SittingKind.exam => 'aos26_student_unsent_exam_answers',
  };
  final _storage = const FlutterSecureStorage(aOptions: AndroidOptions(resetOnError: true));

  @override
  Future<String?> readText(SittingKind kind) => _storage.read(key: _key(kind));

  @override
  Future<void> writeText(SittingKind kind, String text) =>
      _storage.write(key: _key(kind), value: text);
}
