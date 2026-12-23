// AOS26: a phone with Firebase, in memory. It fails as the real one does: with
// a FirebaseException, when it has no internet or no Google Play services.

import 'dart:async';

import 'package:aos_student_app/data/services/phone_alert_service.dart';
import 'package:firebase_core/firebase_core.dart';

class FakePhoneAlertService implements PhoneAlertService {
  /// The token Google knows this phone by; null after it was ended.
  String? live;
  int _made = 0;

  /// Set to make Google unreachable.
  bool broken = false;

  /// Set to make ending the token wait until it completes.
  Completer<void>? endHeld;

  int timesAsked = 0;

  /// The alerts Android shows at the top of the phone.
  int shown = 0;

  /// The message whose alert opened the closed app.
  int? openedBy;

  final _pressed = StreamController<int>.broadcast();
  final _arrived = StreamController<void>.broadcast();

  void press(int messageId) => _pressed.add(messageId);
  void arrive() => _arrived.add(null);

  void _check() {
    if (broken) throw FirebaseException(plugin: 'firebase_messaging', code: 'unknown');
  }

  @override
  Future<void> askPermission() async {
    timesAsked += 1;
    _check();
  }

  @override
  Future<String?> token() async {
    _check();
    return live ??= 'phone-${_made += 1}';
  }

  @override
  Future<void> endToken() async {
    await endHeld?.future;
    _check();
    live = null;
  }

  @override
  Future<void> clearShown() async => shown = 0;

  @override
  Stream<int> get pressed async* {
    _check();
    if (openedBy case final id?) {
      openedBy = null;
      yield id;
    }
    yield* _pressed.stream;
  }

  @override
  Stream<void> get arrived async* {
    _check();
    yield* _arrived.stream;
  }
}
