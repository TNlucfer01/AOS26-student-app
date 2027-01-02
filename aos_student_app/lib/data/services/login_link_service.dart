// AOS26: the link of a login message that opens the app (SD-25). The website's
// page hands it over as aos26student://login?key=... (AndroidManifest.xml).

import 'dart:async';

import 'package:flutter/services.dart';

abstract class LoginLinkService {
  /// The keys of pressed links, also the one that opened the app. Each comes once.
  Stream<String> get pressed;
}

class AndroidLoginLinkService implements LoginLinkService {
  static const _channel = MethodChannel('aos26/login'); // MainActivity.kt

  @override
  Stream<String> get pressed {
    late final StreamController<String> keys;
    Future<void> take() async {
      try {
        if (await _channel.invokeMethod<String>('takeKey') case final key?) keys.add(key);
      } on Exception catch (e) {
        keys.addError(e);
      }
    }

    keys = StreamController(
      onListen: () {
        // Android says that a link was pressed while the app was open.
        _channel.setMethodCallHandler((_) => take());
        take();
      },
      onCancel: () => _channel.setMethodCallHandler(null),
    );
    return keys.stream;
  }
}
