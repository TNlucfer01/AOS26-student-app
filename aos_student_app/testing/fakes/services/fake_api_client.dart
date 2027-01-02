// AOS26: a fake server for tests (seam 2), speaking real JSON over a fake
// http.Client, so every test runs the real ApiClient, ApiSession and every
// model's fromJson. server_examples_test.dart checks that it answers like the
// real server.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:aos_student_app/data/services/api/api_client.dart';
import 'package:aos_student_app/data/services/api/api_errors.dart';
import 'package:aos_student_app/utils/percent.dart';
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

/// The calls the app makes. A test and an exam share the last three.
enum Call {
  login,
  me,
  version,
  phone,
  messages,
  seen,
  competitions,
  tests,
  month,
  review,
  start,
  answer,
  handIn,
}

enum Fault {
  /// No internet.
  offline,

  /// A server error.
  broken,

  /// The server does it, but its answer never reaches the phone.
  lost,

  /// A refusal with a code this app doesn't know, such as a newer server's.
  newCode,
}

class Trouble {
  Fault? fault;

  /// Makes the call wait until this completes.
  Completer<void>? held;

  /// How often the app made the call, also when it failed.
  int times = 0;
}

class FakeApiClient extends ApiClient {
  FakeApiClient() : this._(_DispatchClient());

  FakeApiClient._(_DispatchClient transport)
    : super(baseUrl: 'https://fake.test', client: transport) {
    transport.handler = handle;
  }

  final List<FakeStudent> students = defaultFakeStudents();

  /// Set to make every call fail as if the phone had no internet.
  bool offline = false;

  /// The newest version of the app set on the server; none by default.
  String? newestVersion;

  final Map<Call, Trouble> _troubles = {};

  /// What is wrong with one kind of call:
  /// `api.on(Call.tests).fault = Fault.broken`.
  Trouble on(Call call) => _troubles.putIfAbsent(call, Trouble.new);

  int loginCalls = 0;

  /// The student each phone gets alerts for, by the phone's token.
  final Map<String, int> phones = {};

  /// What the server answers. The app comes here through the real ApiClient.
  Future<http.Response> handle(http.Request request) async {
    final path = request.url.pathSegments.skip(2).toList(); // after /api/student
    final call = switch ((request.method, path)) {
      ('POST', ['auth', 'login' || 'link']) => Call.login,
      ('GET', ['auth', 'me']) => Call.me,
      ('GET', ['app-version']) => Call.version,
      ('PUT', ['phone']) => Call.phone,
      ('GET', ['messages']) => Call.messages,
      ('POST', ['messages', _, 'seen']) => Call.seen,
      ('GET', ['competitions']) => Call.competitions,
      ('GET', ['tests']) => Call.tests,
      ('GET', ['month']) => Call.month,
      ('GET', ['tests', _]) => Call.review,
      ('POST', ['tests' || 'competitions', _, 'start']) => Call.start,
      ('POST', ['tests' || 'competitions', _, 'answers']) ||
      // Older apps send one at a time.
      ('PUT', ['tests', _, 'answers', _]) ||
      ('POST', ['competitions', _, 'answer']) => Call.answer,
      ('POST', ['tests', _, 'hand-in'] || ['competitions', _, 'submit']) => Call.handIn,
      _ => null,
    };
    if (call == null) {
      return _jsonError(404, 'NOT_FOUND', 'No route for ${request.method} ${request.url.path}.');
    }
    final trouble = on(call)..times += 1;
    await trouble.held?.future;
    if (offline || trouble.fault == Fault.offline) throw const SocketException('No internet');
    if (trouble.fault == Fault.newCode) {
      return _jsonError(409, 'SOMETHING_NEW', 'Not now.');
    }
    if (trouble.fault == Fault.broken) {
      return _jsonError(500, ApiErrorCodes.serverError, 'Something went wrong.');
    }
    final body = request.body.isEmpty
        ? const <String, dynamic>{}
        : jsonDecode(request.body) as Map<String, dynamic>;
    final answer = switch (path) {
      ['auth', 'login'] => _login(body),
      ['auth', 'link'] => _link(body),
      _ => _answer(call, path, body, request),
    };
    if (trouble.fault == Fault.lost) throw const SocketException('No answer');
    return answer;
  }

  http.Response _answer(
    Call call,
    List<String> path,
    Map<String, dynamic> body,
    http.Request request,
  ) {
    final token = request.headers['Authorization'];
    final student = students.where((s) => 'Bearer token-${s.id}' == token).firstOrNull;
    if (student == null) return _expired();
    final id = int.tryParse(path.elementAtOrNull(1) ?? '');
    final isExam = path.first == 'competitions';
    final paper = (isExam ? student.examPapers : student.papers)[id];
    if (_refusal(student, call, id, isExam ? null : paper) case final refusal?) return refusal;
    switch (call) {
      case Call.me:
        return _json(200, {'student': _student(student)});
      case Call.version:
        return _json(200, {
          'newest': newestVersion == null
              ? null
              : {'version': newestVersion, 'downloadUrl': 'https://fake.test/app'},
        });
      case Call.phone:
        phones[body['token'] as String] = student.id;
        return _json(200, {'ok': true});
      case Call.messages:
        return _json(200, {'messages': student.messages});
      case Call.seen:
        if (student.messages.every((m) => m['id'] != id)) {
          return _jsonError(404, 'NOT_FOUND', 'No such message.');
        }
        student.messages = [
          for (final m in student.messages) m['id'] == id ? {...m, 'seen': true} : m,
        ];
        student.opened.add(id!);
        return _json(200, {'ok': true});
      case Call.competitions:
        return _json(200, {'competitions': _competitions(student)});
      case Call.tests:
        final finished = [
          for (final test in student.toTake)
            if (_handedIn(student, test)) student.papers[test['id']]!.finished(test['id'] as int),
          ...student.finished,
        ];
        final percents = [
          for (final test in finished)
            if (test['accuracyPercent'] case final double percent) percent,
        ];
        return _json(200, {
          'student': _student(student),
          'toTake': [
            for (final test in student.toTake)
              if (!_handedIn(student, test)) {...test, ...?student.papers[test['id']]?.running},
          ],
          'finished': finished,
          'averagePercent': percents.isEmpty
              ? null
              : floorPercent(percents.reduce((a, b) => a + b) / percents.length),
          'levels': student.levels,
          'limited': student.loginPaused ? _limitedWords(student) : null,
        });
      case Call.month:
        return student.month == null
            ? _jsonError(404, 'NOT_FOUND', 'No such page.')
            : _json(200, {'month': student.month});
      case Call.login:
        throw StateError('Needs no student.');
      case Call.review || Call.start || Call.answer || Call.handIn:
        if (paper == null) {
          return isExam
              ? _jsonError(403, 'NOT_YOUR_SLOT', 'Your exam is not open now.')
              : _jsonError(404, 'NOT_FOUND', 'No such test.');
        }
        if (call == Call.review) return _json(200, paper.review(id!));
        return _sit(call, id!, paper, body, isExam: isExam, sum: path.elementAtOrNull(3));
    }
  }

  bool _handedIn(FakeStudent student, Map<String, dynamic> test) =>
      student.papers[test['id']]?.handedIn ?? false;

  /// The list follows the papers: an exam that was started or handed in.
  List<Map<String, dynamic>> _competitions(FakeStudent student) => [
    for (final exam in student.competitions)
      switch (student.examPapers[exam['id']]) {
        final paper? when paper.starts > 0 && exam['state'] == 'open' => {
          ...exam,
          'started': true,
          if (paper.handedIn) ...{'state': 'handed_in', 'fullTime': false, 'secondsToChange': null},
        },
        _ => exam,
      },
  ];

  /// The rules of a paper, as in assessment.attempt.js and
  /// competition.attempt.js on the server. An exam says it in other words, and gives no marks.
  http.Response _sit(
    Call call,
    int id,
    FakePaper paper,
    Map<String, dynamic> body, {
    required bool isExam,
    required String? sum,
  }) {
    final over = isExam
        ? _jsonError(409, ApiErrorCodes.examSubmitted, 'Your exam is already submitted.')
        : _jsonError(409, ApiErrorCodes.alreadyHandedIn, 'This test is already submitted.');
    final moved = _jsonError(
      409,
      ApiErrorCodes.testMoved,
      'This ${isExam ? 'exam' : 'test'} was opened on another phone.',
    );
    final holds = paper.phoneKey == body['phoneKey'];
    if (call == Call.start) {
      if (paper.handedIn) return over;
      if (paper.ended && paper.starts == 0) {
        return _jsonError(409, 'TEST_ENDED', 'This test has ended.');
      }
      if (body['takeOver'] == false && !holds) return moved;
      paper.phoneKey = body['phoneKey'] as String;
      paper.starts += 1;
      return _json(200, paper.started(id, isExam: isExam));
    }
    if (paper.starts == 0) {
      return _jsonError(
        409,
        'NOT_STARTED',
        isExam ? 'You have not started this exam.' : 'Start the test first.',
      );
    }
    if (call == Call.answer) {
      if (!holds) return moved;
      if (isExam && paper.handedIn) return over;
      http.Response save(Map<String, dynamic> one, int question) {
        final secondsLeft = one['secondsLeft'] as int?;
        if (paper.handedIn && !paper.lateButInTime(secondsLeft)) return over;
        final answer = one[isExam ? 'answerGiven' : 'answer'] as num?;
        final before = paper.answers[question];
        if (before != null && before != answer) {
          return _jsonError(409, 'ALREADY_ANSWERED', 'You have already answered this one.');
        }
        if (!isExam) paper.arrived.add((question, secondsLeft!));
        if (answer == null) {
          paper.skipped.add(question);
        } else {
          paper.answers[question] = answer;
        }
        return _json(200, {'ok': true});
      }

      final several = body['answers'] as List?;
      if (several == null) return save(body, isExam ? body['paperId'] as int : int.parse(sum!));
      if (several.isEmpty || several.length > 100) {
        return _jsonError(400, 'INVALID', 'Send 1 to 100 answers.', {'field': 'answers'});
      }
      return _json(200, {
        'results': [
          for (final one in several.cast<Map<String, dynamic>>())
            switch (jsonDecode(save(one, one[isExam ? 'paperId' : 'questionId'] as int).body)) {
              {'error': {'code': final code, 'message': final message}} => {
                'ok': false,
                'error': {'code': code, 'message': message},
              },
              _ => {'ok': true},
            },
        ],
      });
    }
    final secondsLeft = body['secondsLeft'] as int?;
    final inTime = !isExam && paper.lateButInTime(secondsLeft);
    if (!paper.handedIn && !holds) return moved;
    if (!paper.handedIn || (holds && inTime)) {
      paper
        ..handedIn = true
        ..handedInAt = secondsLeft
        ..timeUp = secondsLeft == 0;
    }
    return _json(
      200,
      isExam
          ? {
              'ok': true,
              'status': paper.timeUp ? 'auto_submitted' : 'submitted',
              'timeUp': paper.timeUp,
            }
          : paper.marks(id),
    );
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
    return _open(student);
  }

  /// The link in the login message of student 1 holds the key 'link-1'.
  http.Response _link(Map<String, dynamic> body) {
    final student = students.where((s) => 'link-${s.id}' == body['key']).firstOrNull;
    if (student != null) return _open(student);
    return _jsonError(
      401,
      'LOGIN_LINK_ENDED',
      'This link no longer works. Log in with the roll number and password in your newest login message.',
    );
  }

  http.Response _open(FakeStudent student) {
    if (student.archived) return _archived();
    if (student.waitingApproval) return _notApproved();
    if (student.loginPaused && student.examToday == null) return _paused();
    return _json(200, {'token': 'token-${student.id}', 'student': _student(student)});
  }

  /// What the server's student access check refuses, for a call about [test]
  /// or none. Here a started test stays open for good; take it out of the
  /// student's papers when its time is over.
  http.Response? _refusal(FakeStudent student, Call call, int? id, FakePaper? test) {
    if (student.archived) return _archived();
    if (student.waitingApproval) return _notApproved();
    if (!student.loginPaused) return null;
    final examToday = student.examToday;
    if (!_insideTest(student) && examToday == null) return _paused();
    final open = switch (call) {
      Call.login || Call.me || Call.phone || Call.tests => true,
      Call.version || Call.messages || Call.seen || Call.month => false,
      Call.competitions => examToday != null,
      Call.review ||
      Call.start ||
      Call.answer ||
      Call.handIn => test != null ? test.starts > 0 : examToday != null && id == examToday,
    };
    return open ? null : _onlyRunningTest(student);
  }

  bool _insideTest(FakeStudent student) => student.papers.values.any((p) => p.starts > 0);

  String _limitedWords(FakeStudent student) {
    const paused = "Your academy's login is stopped for now.";
    if (student.examToday == null) return '$paused You can only finish the test you started.';
    final test = _insideTest(student) ? ' and finish the test you started' : '';
    return '$paused Today you can only take your exam$test.';
  }

  http.Response _onlyRunningTest(FakeStudent student) =>
      _jsonError(403, ApiErrorCodes.onlyRunningTest, _limitedWords(student));

  http.Response _expired() =>
      _jsonError(401, ApiErrorCodes.sessionExpired, 'Your session has ended. Please log in again.');

  http.Response _paused() => _jsonError(
    403,
    ApiErrorCodes.loginPaused,
    "Your academy's login is stopped for now. Please contact your academy.",
  );

  http.Response _notApproved() => _jsonError(
    403,
    ApiErrorCodes.notApproved,
    'Your academy has not approved this login yet. Please contact your academy.',
  );

  http.Response _archived() => _jsonError(
    403,
    ApiErrorCodes.studentArchived,
    'Your academy has closed this login. Please contact your academy.',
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
