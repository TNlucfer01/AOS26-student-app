// AOS26: a fake server for tests (seam 2), speaking real JSON over a fake
// http.Client, so every test runs the real ApiClient, ApiSession and every
// model's fromJson.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:aos_student_app/data/services/api/api_client.dart';
import 'package:aos_student_app/data/services/api/api_exception.dart';
import 'package:http/http.dart' as http;

import '../../models/fake_student.dart';
import '../../models/fake_tests.dart';

http.Response _json(int status, Map<String, dynamic> body) => http.Response(
  jsonEncode(body),
  status,
  headers: {'content-type': 'application/json; charset=utf-8'},
);

http.Response _jsonError(
  int status,
  String code,
  String message, [
  Map<String, dynamic> facts = const {},
]) => _json(status, {
  'error': {'code': code, 'message': message, 'field': null, ...facts},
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

  /// The newest version of the app set on the server; none by default.
  String? newestVersion;

  /// Set to make asking for the newest version fail with a server error.
  bool newestVersionBroken = false;

  /// Set to make loading the messages fail with a server error.
  bool messagesBroken = false;

  /// Set to make loading the messages wait until it completes.
  Completer<void>? messagesHeld;

  /// Set to make loading the Competitions fail with a server error.
  bool competitionsBroken = false;

  /// Set to make loading the Competitions wait until it completes.
  Completer<void>? competitionsHeld;

  /// Set to make loading the tests fail with a server error.
  bool testsBroken = false;

  /// Set to make loading the tests wait until it completes.
  Completer<void>? testsHeld;

  /// Set to make saving an answer wait until it completes.
  Completer<void>? answersHeld;

  /// Set to make only answers and hand-ins fail as if there was no internet.
  bool savesOffline = false;

  /// Set to make handing in wait until it completes, and then time out.
  Completer<void>? handInLost;
  int loginCalls = 0;

  /// The student each phone gets alerts for, by the phone's token.
  final Map<String, int> phones = {};

  Future<http.Response> _handle(http.Request request) async {
    if (request.url.path == '/api/student/tests') await testsHeld?.future;
    if (request.url.path == '/api/student/messages') await messagesHeld?.future;
    if (request.url.path == '/api/student/competitions') await competitionsHeld?.future;
    if (request.method == 'PUT') await answersHeld?.future;
    final handIn = request.url.path.endsWith('/hand-in');
    if (handInLost case final lost? when handIn) {
      await lost.future;
      throw const SocketException('No answer');
    }
    if (savesOffline && (handIn || request.method == 'PUT')) {
      throw const SocketException('No internet');
    }
    if (offline) throw const SocketException('No internet');
    switch ('${request.method} ${request.url.path}') {
      case 'POST /api/student/auth/login':
        return _login(jsonDecode(request.body) as Map<String, dynamic>);
      case 'GET /api/student/app-version' when newestVersionBroken:
        return _jsonError(500, ApiErrorCodes.serverError, 'Something went wrong.');
      case 'GET /api/student/messages' when messagesBroken:
        return _jsonError(500, ApiErrorCodes.serverError, 'Something went wrong.');
      case 'GET /api/student/competitions' when competitionsBroken:
        return _jsonError(500, ApiErrorCodes.serverError, 'Something went wrong.');
      case 'GET /api/student/tests' when testsBroken:
        return _jsonError(500, ApiErrorCodes.serverError, 'Something went wrong.');
      case 'GET /api/student/auth/me' || 'GET /api/student/tests' || 'GET /api/student/app-version':
        final token = request.headers['Authorization'];
        final student = students.where((s) => 'Bearer token-${s.id}' == token).firstOrNull;
        if (student == null) return _expired();
        if (_stopped(student) case final refusal?) return refusal;
        if (request.url.path.endsWith('/app-version')) {
          if (student.loginPaused) return _onlyRunningTest(student);
          return _json(200, {
            'newest': newestVersion == null
                ? null
                : {'version': newestVersion, 'downloadUrl': 'https://fake.test/app'},
          });
        }
        return _json(200, {
          'student': _student(student),
          if (request.url.path.endsWith('/tests')) ...{
            'toTake': [
              for (final test in student.toTake) {...test, ...?student.papers[test['id']]?.running},
            ],
            'finished': student.finished,
            'levels': student.levels,
            'limited': student.loginPaused ? _limitedWords(student) : null,
          },
        });
      case 'PUT /api/student/phone':
        final token = request.headers['Authorization'];
        final student = students.where((s) => 'Bearer token-${s.id}' == token).firstOrNull;
        if (student == null) return _expired();
        if (_stopped(student) case final refusal?) return refusal;
        phones[(jsonDecode(request.body) as Map<String, dynamic>)['token'] as String] = student.id;
        return _json(200, {'ok': true});
      default:
        if (request.url.path.startsWith('/api/student/messages')) return _messages(request);
        if (request.url.path.startsWith('/api/student/competitions')) return _competitions(request);
        if (_paperIn(request) case (final id, final paper, final student)?) {
          if (_stopped(student, paper) case final refusal?) return refusal;
          return request.method == 'GET'
              ? _json(200, paper.review(id))
              : _takeTest(request, id, paper);
        }
        return _jsonError(404, 'NOT_FOUND', 'No route for ${request.method} ${request.url.path}.');
    }
  }

  http.Response _messages(http.Request request) {
    final token = request.headers['Authorization'];
    final student = students.where((s) => 'Bearer token-${s.id}' == token).firstOrNull;
    if (student == null) return _expired();
    if (_stopped(student) case final refusal?) return refusal;
    if (student.loginPaused) return _onlyRunningTest(student);
    if (request.method == 'GET') return _json(200, {'messages': student.messages});
    final id = int.parse(request.url.pathSegments[3]);
    if (student.messages.every((m) => m['id'] != id)) {
      return _jsonError(404, 'NOT_FOUND', 'No such message.');
    }
    student.messages = [
      for (final m in student.messages) m['id'] == id ? {...m, 'seen': true} : m,
    ];
    student.opened.add(id);
    return _json(200, {'ok': true});
  }

  http.Response _competitions(http.Request request) {
    final token = request.headers['Authorization'];
    final student = students.where((s) => 'Bearer token-${s.id}' == token).firstOrNull;
    if (student == null) return _expired();
    if (_stopped(student) case final refusal?) return refusal;
    final today = student.examToday;
    final isList = request.method == 'GET';
    if (student.loginPaused) {
      if (today == null) return _onlyRunningTest(student);
      if (!isList && request.url.pathSegments[3] != '$today') return _onlyRunningTest(student);
    }
    if (isList) {
      return _json(200, {'competitions': student.competitions});
    }
    final paper = student.examPapers[int.parse(request.url.pathSegments[3])];
    if (paper == null) return _jsonError(403, 'NOT_YOUR_SLOT', 'Your slot is not open now.');
    return _sitExam(request, paper);
  }

  /// No late answers: an exam that is handed in takes none, whatever the phone
  /// says about the time.
  http.Response _sitExam(http.Request request, FakePaper paper) {
    final over = _jsonError(409, ApiErrorCodes.examSubmitted, 'Your exam is already submitted.');
    final moved = _jsonError(409, ApiErrorCodes.testMoved, 'This exam moved to another phone.');
    final body = jsonDecode(request.body) as Map<String, dynamic>;
    final holds = paper.phoneKey == body['phoneKey'];
    switch (request.url.pathSegments[4]) {
      case 'start':
        if (paper.handedIn) return over;
        if (body['takeOver'] == false && !holds) return moved;
        paper.phoneKey = body['phoneKey'] as String;
        paper.starts += 1;
        return _json(200, paper.started(0));
      case 'answer':
        if (!holds) return moved;
        if (paper.handedIn) return over;
        final question = body['paperId'] as int;
        final before = paper.answers[question];
        if (before != null && before != body['answerGiven']) {
          return _jsonError(409, 'ALREADY_ANSWERED', 'You have already answered this one.');
        }
        if (body['answerGiven'] case final num answer) {
          paper.answers[question] = answer;
        } else {
          paper.skipped.add(question);
        }
        return _json(200, {'ok': true});
      default:
        if (!paper.handedIn && !holds) return moved;
        paper.handedIn = true;
        return _json(200, {'ok': true, 'timeUp': paper.timeUp});
    }
  }

  /// The logged-in student, and their paper that a /tests/:id/... call is about.
  (int, FakePaper, FakeStudent)? _paperIn(http.Request request) {
    final id = int.tryParse(request.url.pathSegments.elementAtOrNull(3) ?? '');
    final token = request.headers['Authorization'];
    final student = students.where((s) => 'Bearer token-${s.id}' == token).firstOrNull;
    final paper = student?.papers[id];
    return paper == null ? null : (id!, paper, student!);
  }

  http.Response _takeTest(http.Request request, int id, FakePaper paper) {
    final handedIn = _jsonError(
      409,
      ApiErrorCodes.alreadyHandedIn,
      'This test is already handed in.',
    );
    final body = jsonDecode(request.body) as Map<String, dynamic>;
    final holds = paper.phoneKey == body['phoneKey'];
    final moved = _jsonError(409, ApiErrorCodes.testMoved, 'This test moved to another phone.');
    switch (request.url.pathSegments[4]) {
      case 'start':
        if (paper.handedIn) return handedIn;
        if (body['takeOver'] == false && !holds) return moved;
        paper.phoneKey = body['phoneKey'] as String;
        paper.starts += 1;
        return _json(200, paper.started(id));
      case 'answers':
        if (!holds) return moved;
        if (paper.handedIn) return handedIn;
        final question = int.parse(request.url.pathSegments[5]);
        final answer = body['answer'] as num?;
        final before = paper.answers[question];
        if (before != null && before != answer) {
          return _jsonError(409, 'ALREADY_ANSWERED', 'You have already answered this one.');
        }
        paper.arrived.add((question, body['secondsLeft'] as int));
        if (answer == null) {
          paper.skipped.add(question);
        } else {
          paper.answers[question] = answer;
        }
        return _json(200, {'ok': true});
      default:
        if (!holds) return paper.handedIn ? _json(200, paper.marks(id)) : moved;
        paper.handedIn = true;
        paper.handedInAt = body['secondsLeft'] as int;
        return _json(200, paper.marks(id));
    }
  }

  http.Response _login(Map<String, dynamic> body) {
    loginCalls += 1;
    final student = students.where((s) => s.rollNumber == body['rollNumber']).firstOrNull;
    final right = student?.password == body['password'];
    if (student != null && !right && student.wrongTries < 5) student.wrongTries += 1;
    if (student != null && student.wrongTries >= 5) {
      return _jsonError(
        423,
        ApiErrorCodes.locked,
        'Too many wrong tries. You can try again in 15 minutes.',
        {'retryAfterSeconds': 900},
      );
    }
    if (student == null || !right) {
      return _jsonError(
        401,
        ApiErrorCodes.wrongLogin,
        "That roll number and password don't match. Check them and try again.",
      );
    }
    student.wrongTries = 0;
    if (student.archived) return _archived();
    if (student.loginPaused && student.examToday == null) return _paused();
    return _json(200, {'token': 'token-${student.id}', 'student': _student(student)});
  }

  /// What the server's student access check refuses, for a call about [paper]
  /// or none. Here a started test stays open for good; take it out of the
  /// student's papers when its time is over.
  http.Response? _stopped(FakeStudent student, [FakePaper? paper]) {
    if (student.archived) return _archived();
    if (!student.loginPaused) return null;
    if (!_insideTest(student) && student.examToday == null) return _paused();
    if (paper == null || paper.starts > 0) return null;
    return _onlyRunningTest(student);
  }

  bool _insideTest(FakeStudent student) => student.papers.values.any((p) => p.starts > 0);

  String _limitedWords(FakeStudent student) {
    const paused = "Your academy's login is paused.";
    if (student.examToday == null) return '$paused You can only finish the test you started.';
    final test = _insideTest(student) ? ' and the test you started' : '';
    return '$paused Today it opens only for your exam$test.';
  }

  http.Response _onlyRunningTest(FakeStudent student) =>
      _jsonError(403, ApiErrorCodes.onlyRunningTest, _limitedWords(student));

  http.Response _expired() =>
      _jsonError(401, ApiErrorCodes.sessionExpired, 'Your session has ended. Please log in again.');

  http.Response _paused() => _jsonError(
    403,
    ApiErrorCodes.loginPaused,
    "Your academy's login is paused. Please contact your academy.",
  );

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
    'academyPhone': '9876543210',
    'academyWhatsapp': '9000012345',
  };
}
