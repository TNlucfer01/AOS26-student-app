// AOS26: Home. For now it shows who is logged in; tests and results come with
// ticket #6, and Log out moves to Profile with #14.

import 'package:flutter/foundation.dart';

import '../../../data/repositories/auth/auth_repository.dart';
import '../../../domain/models/student.dart';
import '../../../utils/command.dart';

class HomeViewModel extends ChangeNotifier {
  HomeViewModel({required AuthRepository authRepository})
    : _auth = authRepository,
      student = authRepository.student! {
    logout = Command0<void>(_auth.logout);
  }

  final AuthRepository _auth;

  /// Read once: this view model lives only while this student is logged in.
  final Student student;

  late final Command0<void> logout;

  @override
  void dispose() {
    logout.dispose();
    super.dispose();
  }
}
