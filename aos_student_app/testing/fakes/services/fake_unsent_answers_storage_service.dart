// AOS26: an UnsentAnswersStorageService in memory. It keeps text like the real
// one, so tests run the real saving and reading.

import 'package:aos_student_app/data/services/unsent_answers_storage_service.dart';
import 'package:aos_student_app/domain/models/running_test.dart';

class FakeUnsentAnswersStorageService extends UnsentAnswersStorageService {
  final Map<SittingKind, String?> texts = {};

  @override
  Future<String?> readText(SittingKind kind) async => texts[kind];

  @override
  Future<void> writeText(SittingKind kind, String text) async => texts[kind] = text;
}
