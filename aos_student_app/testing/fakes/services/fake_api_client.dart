// AOS26: a fake server for tests (seam 2). It speaks real JSON under the real
// ApiClient, so every test runs the real addresses, headers and parsing.

import 'dart:convert';
import 'dart:io';

import 'package:aos_student_app/data/services/api/api_client.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

class FakeStudent {
  FakeStudent(this.id, this.name, this.rollNumber, this.password, this.levelName);

  final int id;
  final String name;
  final String rollNumber;
  final String password;
  final String levelName;
  bool archived = false;

  Map<String, dynamic> toJson() => {
    'id': id,
    'name': name,
    'rollNumber': rollNumber,
    'level': 2,
    'levelName': levelName,
    'academyName': 'Sri Abacus Academy',
  };
}

class FakeServer {
  final students = [
    FakeStudent(1, 'Anu Kumar', 'AB10042', 'anu password', 'Level 2'),
    FakeStudent(2, 'Ravi Kumar', 'AB10043', 'ravi password', 'Level 5'),
  ];

  FakeStudent get anu => students.first;

  /// Set to make every call fail as if the phone had no internet.
  bool offline = false;
  int loginCalls = 0;

  late final http.Client client = MockClient(_handle);

  Future<http.Response> _handle(http.Request request) async {
    if (offline) throw const SocketException('No internet');
    switch ('${request.method} ${request.url.path}') {
      case 'POST /api/student/auth/login':
        loginCalls += 1;
        final body = jsonDecode(request.body) as Map<String, dynamic>;
        for (final s in students) {
          if (s.rollNumber == body['rollNumber'] && s.password == body['password']) {
            return s.archived ? _archived() : _json(200, {'token': '${s.id}', 'student': s});
          }
        }
        return _error(
          401,
          'WRONG_LOGIN',
          "That roll number and password don't match. Check them and try again.",
        );
      case 'GET /api/student/auth/me':
        final token = request.headers['Authorization']?.replaceFirst('Bearer ', '');
        for (final s in students) {
          if ('${s.id}' == token) return s.archived ? _archived() : _json(200, {'student': s});
        }
        return _error(401, 'SESSION_EXPIRED', 'Your session has ended. Please log in again.');
    }
    return _error(404, 'NOT_FOUND', 'No route for ${request.method} ${request.url.path}.');
  }

  http.Response _archived() => _error(
    403,
    'STUDENT_ARCHIVED',
    'Your academy has archived this login. Please contact your academy.',
  );

  http.Response _error(int status, String code, String message) => _json(status, {
    'error': {'code': code, 'message': message, 'field': null},
  });

  http.Response _json(int status, Map<String, dynamic> body) => http.Response(
    jsonEncode(body),
    status,
    headers: {'content-type': 'application/json; charset=utf-8'},
  );
}

/// The real client over [server], as one phone has it.
ApiClient fakeApiClient(FakeServer server) =>
    ApiClient(baseUrl: 'https://fake.test', client: server.client);
