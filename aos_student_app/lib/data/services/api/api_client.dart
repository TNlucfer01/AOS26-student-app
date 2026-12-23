// AOS26: the HTTP client for the shared server (TNlucfer01/AOS26,
// /api/student). Every method returns a Result: the decoded answer, or an
// ApiException in the server's error format. Widget tests swap the transport
// under it with testing/fakes/services/fake_api_client.dart (seam 2).

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:http/http.dart' as http;

import '../../../domain/models/student_competition.dart';
import '../../../domain/models/message.dart';
import '../../../domain/models/newest_version.dart';
import '../../../domain/models/running_test.dart';
import '../../../domain/models/student.dart';
import '../../../domain/models/student_tests.dart';
import '../../../domain/models/test_marks.dart';
import '../../../domain/models/test_review.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';
import 'api_exception.dart';
import 'api_session.dart';
import 'model/login_response.dart';

class ApiClient {
  ApiClient({required this.baseUrl, ApiSession? session, http.Client? client})
    : session = session ?? ApiSession(),
      _client = client ?? http.Client();

  final String baseUrl;
  final ApiSession session;
  final http.Client _client;

  // The free Render server can take a while to wake up.
  static const _timeout = Duration(seconds: 60);

  // In a test it is awake, and the outbox sends the answer again.
  static const _answerTimeout = Duration(seconds: 15);

  /// POST /api/student/auth/login
  Future<Result<LoginResponse>> login({required String rollNumber, required String password}) =>
      _post('/auth/login', {
        'rollNumber': rollNumber,
        'password': password,
      }, LoginResponse.fromJson);

  /// GET /api/student/auth/me: the student for the current token.
  Future<Result<Student>> getMe() =>
      _get('/auth/me', (json) => Student.fromJson(json['student'] as Map<String, dynamic>));

  /// GET /api/student/app-version: the newest version of this app, if any.
  Future<Result<NewestVersion?>> getNewestVersion() => _get('/app-version', NewestVersion.fromJson);

  /// GET /api/student/messages: the family's messages, newest first.
  Future<Result<List<Message>>> getMessages() => _get(
    '/messages',
    (json) => [
      for (final m in json['messages'] as List) Message.fromJson(m as Map<String, dynamic>),
    ],
  );

  /// POST /api/student/messages/:id/seen: the family opened it.
  Future<Result<void>> markMessageSeen(int id) =>
      _post('/messages/$id/seen', const <String, dynamic>{}, (json) => json['ok'] as bool);

  /// PUT /api/student/phone: this phone gets the student's alerts now, and no
  /// other student's. [token] is its Firebase token.
  Future<Result<void>> registerPhone(String token) =>
      _put('/phone', {'token': token}, (json) => json['ok'] as bool, timeout: _timeout);

  /// GET /api/student/competitions: their paid competitions, the newest exam day
  /// first.
  Future<Result<List<StudentCompetition>>> getCompetitions() => _get(
    '/competitions',
    (json) => [
      for (final c in json['competitions'] as List)
        StudentCompetition.fromJson(c as Map<String, dynamic>),
    ],
  );

  /// GET /api/student/tests: Home and the Tests tab.
  Future<Result<StudentTests>> getTests() => _get('/tests', StudentTests.fromJson);

  /// GET /api/student/tests/:id: a handed-in test, question by question.
  Future<Result<TestReview>> getTestReview(int id) => _get('/tests/$id', TestReview.fromJson);

  /// POST /api/student/tests/:id/start. Again gives the same test back.
  /// [phoneKey] then holds it. Without [takeOver] it must hold it already.
  Future<Result<RunningTest>> startTest(
    int id, {
    required String phoneKey,
    required bool takeOver,
  }) =>
      _post('/tests/$id/start', {'phoneKey': phoneKey, 'takeOver': takeOver}, RunningTest.fromJson);

  /// PUT /api/student/tests/:id/answers/:questionId. No [answer] is a Skip.
  Future<Result<void>> saveAnswer({
    required String phoneKey,
    required int testId,
    required int questionId,
    required num? answer,
    required int timeTakenMs,
    required int secondsLeft,
  }) => _put(
    '/tests/$testId/answers/$questionId',
    {
      'phoneKey': phoneKey,
      'answer': answer,
      'timeTakenMs': timeTakenMs,
      'secondsLeft': secondsLeft,
    },
    // Only our server says ok. A Wi-Fi login page must not count as saved.
    (json) => json['ok'] as bool,
    timeout: _answerTimeout,
  );

  /// POST /api/student/tests/:id/hand-in. Again gives the same marks back.
  Future<Result<TestMarks>> handIn(int id, {required String phoneKey, required int secondsLeft}) =>
      _post('/tests/$id/hand-in', {
        'phoneKey': phoneKey,
        'secondsLeft': secondsLeft,
      }, (json) => TestMarks.fromJson(json['marks'] as Map<String, dynamic>));

  /// POST /api/student/competitions/:id/start, like [startTest].
  Future<Result<RunningTest>> startExam(
    int id, {
    required String phoneKey,
    required bool takeOver,
  }) => _post('/competitions/$id/start', {
    'phoneKey': phoneKey,
    'takeOver': takeOver,
  }, RunningTest.fromJson);

  /// POST /api/student/competitions/:id/answer, like [saveAnswer]. It counts by
  /// when it arrives (SD-6), so the time left isn't sent.
  Future<Result<void>> saveExamAnswer({
    required String phoneKey,
    required int competitionId,
    required int questionId,
    required num? answer,
    required int timeTakenMs,
  }) => _post(
    '/competitions/$competitionId/answer',
    {
      'phoneKey': phoneKey,
      'paperId': questionId,
      'answerGiven': answer,
      'timeTakenMs': timeTakenMs,
    },
    (json) => json['ok'] as bool,
    timeout: _answerTimeout,
  );

  /// POST /api/student/competitions/:id/submit. True when the time ran out, so
  /// it was handed in for the student.
  Future<Result<bool>> handInExam(int id, {required String phoneKey}) =>
      _post('/competitions/$id/submit', {'phoneKey': phoneKey}, (json) => json['timeUp'] as bool);

  // ---------------------------------------------------------------------------

  Uri _uri(String path) => Uri.parse('$baseUrl/api/student$path');

  Map<String, String> _headers(String? token) => {
    'Content-Type': 'application/json',
    'Accept': 'application/json',
    if (token != null) 'Authorization': 'Bearer $token',
  };

  Future<Result<T>> _get<T>(String path, T Function(Map<String, dynamic>) parse) =>
      _send((headers) => _client.get(_uri(path), headers: headers), parse);

  Future<Result<T>> _post<T>(
    String path,
    Object body,
    T Function(Map<String, dynamic>) parse, {
    Duration timeout = _timeout,
  }) => _send(
    (headers) => _client.post(_uri(path), headers: headers, body: jsonEncode(body)),
    parse,
    timeout: timeout,
  );

  Future<Result<T>> _put<T>(
    String path,
    Object body,
    T Function(Map<String, dynamic>) parse, {
    required Duration timeout,
  }) => _send(
    (headers) => _client.put(_uri(path), headers: headers, body: jsonEncode(body)),
    parse,
    timeout: timeout,
  );

  Future<Result<T>> _send<T>(
    Future<http.Response> Function(Map<String, String> headers) request,
    T Function(Map<String, dynamic>) parse, {
    Duration timeout = _timeout,
  }) async {
    final token = session.token;
    final http.Response res;
    try {
      res = await request(_headers(token)).timeout(timeout);
    } on IOException {
      return const Result.failure(ApiException.offline());
    } on TimeoutException {
      return const Result.failure(ApiException.offline());
    } on http.ClientException {
      return const Result.failure(ApiException.offline());
    }

    // Not our JSON (a hotel Wi-Fi login page, a proxy error) reads as empty.
    Map<String, dynamic> body;
    try {
      body = jsonDecode(res.body) as Map<String, dynamic>;
    } on Object {
      body = const {};
    }

    if (res.statusCode >= 200 && res.statusCode < 300) {
      try {
        return Result.ok(parse(body));
      } on Object {
        return Result.failure(
          ApiException(
            status: res.statusCode,
            code: ApiErrorCodes.badAnswer,
            message: 'Abacus Online sent an answer the app could not read.',
          ),
        );
      }
    }

    final error = body['error'] is Map<String, dynamic>
        ? body['error'] as Map<String, dynamic>
        : const <String, dynamic>{};
    final exception = ApiException(
      status: res.statusCode,
      code: error['code'] as String? ?? ApiErrorCodes.serverError,
      message: error['message'] as String? ?? defaultErrorMessage,
      field: error['field'] as String?,
      retryAfter: switch (error['retryAfterSeconds']) {
        final num seconds => Duration(seconds: seconds.ceil()),
        _ => null,
      },
    );
    // Only for the token that was refused: a late answer for the child who
    // logged out must not log out the one who has logged in since.
    if (exception.endsLogin && token != null && token == session.token) {
      session.notifyEnded(exception);
    }
    return Result.failure(exception);
  }
}
