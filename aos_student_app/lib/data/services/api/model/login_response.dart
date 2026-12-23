// AOS26: the answer to POST /api/student/auth/login.

import '../../../../domain/models/student.dart';

class LoginResponse {
  const LoginResponse({required this.token, required this.student});

  /// Kept on the phone until Log out; it has no end date.
  final String token;
  final Student student;

  factory LoginResponse.fromJson(Map<String, dynamic> json) => LoginResponse(
    token: json['token'] as String,
    student: Student.fromJson(json['student'] as Map<String, dynamic>),
  );
}
