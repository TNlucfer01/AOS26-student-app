// AOS26: an UnsentAnswersStorageService in memory. It keeps text like the real
// one, so tests run the real saving and reading.

import 'package:aos_student_app/data/services/unsent_answers_storage_service.dart';

class FakeUnsentAnswersStorageService extends UnsentAnswersStorageService {
  String? text;

  @override
  Future<String?> readText() async => text;

  @override
  Future<void> writeText(String value) async => text = value;
}
