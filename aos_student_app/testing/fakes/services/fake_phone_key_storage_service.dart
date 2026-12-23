// AOS26: a PhoneKeyStorageService in memory.

import 'package:aos_student_app/data/services/phone_key_storage_service.dart';

class FakePhoneKeyStorageService extends PhoneKeyStorageService {
  String? text;

  @override
  Future<String?> readText() async => text;

  @override
  Future<void> writeText(String value) async => text = value;
}
