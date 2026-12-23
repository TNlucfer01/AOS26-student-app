// AOS26: a LastLoadedStorageService in memory. It keeps text like the real
// one, so tests run the real saving and reading.

import 'package:aos_student_app/data/services/last_loaded_storage_service.dart';

class FakeLastLoadedStorageService extends LastLoadedStorageService {
  String? text;

  @override
  Future<String?> readText() async => text;

  @override
  Future<void> writeText(String value) async => text = value;

  @override
  Future<void> clearText() async => text = null;
}
