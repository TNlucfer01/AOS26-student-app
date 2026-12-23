// AOS26: a fake server for tests (seam 2), speaking real JSON over a fake
// http.Client, so every test runs the real ApiClient, ApiSession and every
// model's fromJson.

import 'dart:convert';
import 'dart:io';

import 'package:aos_student_app/data/services/api/api_client.dart';
import 'package:aos_student_app/data/services/api/api_exception.dart';
import 'package:http/http.dart' as http;

import '../../models/fake_student.dart';

http.Response _json(int status, Map<String, dynamic> body) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

http.Response _jsonError(int status, String code, String message) => _json(status, {
  'error': {'code': code, 'message': message, 'field': null},
});

class _DispatchClient extends http.BaseClient {
  late final Future<http.Response> Function(http.Request request) handler;

  @override
  Future<http.StreamedResponse> send(http.BaseRequest request) async {
    final res = await handler(request as http.Request);
    return http.StreamedResponse(
      Stream.value(res.bodyBytes),
      res.statusCode,
      headers: res.headers,
      request: request,
    );
  }
}

class FakeApiClient extends ApiClient {
  FakeApiClient() : this._(_DispatchClient());

  FakeApiClient._(_DispatchClient transport)
    : super(baseUrl: 'https://fake.test', client: transport) {
    transport.handler = _handle;
  }

  final List<FakeStudent> students = defaultFakeStudents();

  /// Set to make every call fail as if the phone had no internet.
  bool offline = false;
  int loginCalls = 0;

  Future<http.Response> _handle(http.Request request) async {
    if (offline) throw const SocketException('No internet');
    switch ('${request.method} ${request.url.path}') {
      case 'POST /api/student/auth/login':
        return _login(jsonDecode(request.body) as Map<String, dynamic>);
      case 'GET /api/student/auth/me':
        final token = request.headers['Authorization'];
        final student = students.where((s) => 'Bearer token-${s.id}' == token).firstOrNull;
        if (student == null) {
          return _jsonError(
            401,
            ApiErrorCodes.sessionExpired,
            'Your session has ended. Please log in again.',
          );
        }
        return student.archived ? _archived() : _json(200, {'student': _student(student)});
      default:
        return _jsonError(404, 'NOT_FOUND', 'No route for ${request.method} ${request.url.path}.');
    }
  }

  http.Response _login(Map<String, dynamic> body) {
    loginCalls += 1;
    final student = students
        .where((s) => s.rollNumber == body['rollNumber'] && s.password == body['password'])
        .firstOrNull;
    if (student == null) {
      return _jsonError(
        401,
        ApiErrorCodes.wrongLogin,
        "That roll number and password don't match. Check them and try again.",
      );
    }
    if (student.archived) return _archived();
    return _json(200, {'token': 'token-${student.id}', 'student': _student(student)});
  }

  http.Response _archived() => _jsonError(
    403,
    ApiErrorCodes.studentArchived,
    'Your academy has archived this login. Please contact your academy.',
  );

  Map<String, dynamic> _student(FakeStudent s) => {
    'id': s.id,
    'name': s.name,
    'rollNumber': s.rollNumber,
    'level': s.level,
    'levelName': 'Level ${s.level}',
    'academyName': 'Sri Abacus Academy',
  };
}
