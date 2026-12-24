// AOS26: the phone's storage in memory. The real services write and read their
// text through it.

import 'package:aos_student_app/data/services/last_loaded_storage_service.dart';
import 'package:aos_student_app/data/services/text_store.dart';
import 'package:aos_student_app/data/services/token_storage_service.dart';
import 'package:flutter/services.dart';

class FakeTextStore implements TextStore {
  final Map<String, String> texts = {};

  /// Set to make the phone's storage fail.
  bool broken = false;

  String? get token => texts[TokenStorageService.name];
  String? get lastLoaded => texts[LastLoadedStorageService.name];

  void _check() {
    if (broken) throw PlatformException(code: 'storage');
  }

  @override
  Future<String?> read(String name) async {
    _check();
    return texts[name];
  }

  @override
  Future<void> write(String name, String text) async {
    _check();
    texts[name] = text;
  }

  @override
  Future<void> delete(String name) async {
    _check();
    texts.remove(name);
  }
}
