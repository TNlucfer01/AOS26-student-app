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
      return [
        for (final a in jsonDecode(await _store.read(nameOf(kind)) ?? '[]') as List)
          UnsentAnswer.fromJson(a as Map<String, dynamic>),
      ];
    } on Object catch (error) {
      debugPrint('Unsent answers could not be read: $error');
      return [];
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
