// AOS26: this phone's own random key. The server uses it to know which phone
// holds a running test (SD-11). It is kept, so that after a restart the phone
// can still send the answers it has.

import 'dart:math';

import 'package:flutter/foundation.dart';

import 'text_store.dart';

class PhoneKeyStorageService {
  PhoneKeyStorageService(this._store);

  final TextStore _store;

  static const name = 'aos26_student_phone_key';

  /// Made the first time it is asked for. If the phone can't save it, it still
  /// works until the app closes.
  late final Future<String> key = _load();

  Future<String> _load() async {
    try {
      if (await _store.read(name) case final saved?) return saved;
    } on Exception catch (error) {
      debugPrint('The phone key could not be read: $error');
    }
    final random = Random.secure();
    final made = [
      for (var i = 0; i < 16; i++) random.nextInt(256).toRadixString(16).padLeft(2, '0'),
    ].join();
    try {
      await _store.write(name, made);
    } on Exception catch (error) {
      debugPrint('The phone key could not be saved: $error');
    }
    return made;
  }
}
