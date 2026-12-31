// AOS26: the answers the server doesn't have yet, kept on the phone so closing
// the app loses none (student app #10).

import 'dart:convert';

import 'package:flutter/foundation.dart';

import '../../domain/models/running_test.dart';
import '../../domain/models/unsent_answer.dart';
import 'text_store.dart';

/// Tests and exams have their own lists: their ids can be the same.
///
/// If the phone can't save them, they are still in memory and get sent, so no
/// method here fails.
class UnsentAnswersStorageService {
  UnsentAnswersStorageService(this._store);

  final TextStore _store;

  static String nameOf(SittingKind kind) => switch (kind) {
    SittingKind.test => 'aos26_student_unsent_answers',
    SittingKind.exam => 'aos26_student_unsent_exam_answers',
  };

  Future<List<UnsentAnswer>> read(SittingKind kind) async {
    try {
      final kept = jsonDecode(await _store.read(nameOf(kind)) ?? '[]') as List;
      return [for (final answer in kept) ?_readOne(answer)];
    } on Object catch (error) {
      debugPrint('Unsent answers could not be read: $error');
      return [];
    }
  }

  /// Null for one it can't read, so the others are still sent.
  static UnsentAnswer? _readOne(Object? answer) {
    try {
      return UnsentAnswer.fromJson(answer as Map<String, dynamic>);
    } on Object catch (error) {
      debugPrint('One unsent answer could not be read: $error');
      return null;
    }
  }

  Future<void> write(SittingKind kind, List<UnsentAnswer> answers) async {
    try {
      await _store.write(nameOf(kind), jsonEncode(answers));
    } on Exception catch (error) {
      debugPrint('Unsent answers could not be saved: $error');
    }
  }
}
