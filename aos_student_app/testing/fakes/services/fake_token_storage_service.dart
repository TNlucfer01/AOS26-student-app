// AOS26: a TokenStorageService in memory, standing in for secure storage.

import 'package:aos_student_app/data/services/token_storage_service.dart';
import 'package:flutter/services.dart';

class FakeTokenStorageService implements TokenStorageService {
  String? token;

  /// Set to make the phone's storage fail.
  bool broken = false;

  void _check() {
    if (broken) throw PlatformException(code: 'storage');
  }

  @override
  Future<String?> read() async {
    _check();
    return token;
  }

  @override
  Future<void> write(String value) async {
    _check();
    token = value;
  }

  @override
  Future<void> clear() async {
    _check();
    token = null;
  }
}
