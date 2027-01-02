// AOS26: login links pressed on a pretend phone.

import 'dart:async';

import 'package:aos_student_app/data/services/login_link_service.dart';

class FakeLoginLinkService implements LoginLinkService {
  /// The link that opened the closed app.
  String? openedBy;

  final _pressed = StreamController<String>.broadcast();

  void press(String key) => _pressed.add(key);

  @override
  Stream<String> get pressed async* {
    if (openedBy case final key?) {
      openedBy = null;
      yield key;
    }
    yield* _pressed.stream;
  }
}
