// AOS26: the answers of the real server, saved as examples. The app must read
// them all, and the fake server of the other tests must answer like them.
//
// testing/server_examples.json is a copy of student-app-examples.json in the server
// repo (back/src/__tests__/), where a test checks it against the real server.

import 'dart:convert';
import 'dart:io';

import 'package:aos_student_app/data/services/api/api_errors.dart';
import 'package:aos_student_app/data/services/api/model/login_response.dart';
import 'package:aos_student_app/domain/models/app_error.dart';
import 'package:aos_student_app/domain/models/message.dart';
import 'package:aos_student_app/domain/models/month_report.dart';
import 'package:aos_student_app/domain/models/newest_version.dart';
import 'package:aos_student_app/domain/models/running_test.dart';
import 'package:aos_student_app/domain/models/student_competition.dart';
import 'package:aos_student_app/domain/models/student_tests.dart';
import 'package:aos_student_app/domain/models/test_review.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;

import '../../../../testing/fakes/services/fake_api_client.dart';
import '../../../../testing/models/fake_competitions.dart';
import '../../../../testing/models/fake_messages.dart';
import '../../../../testing/models/fake_student.dart';
import '../../../../testing/models/fake_tests.dart';

typedef _Json = Map<String, dynamic>;

/// The keys and the kinds of values. The order of a list says nothing.
String _shape(Object? value) => switch (value) {
  null => 'null',
  num() => 'number',
  final _Json map =>
    '{${[for (final key in map.keys.toList()..sort()) '$key: ${_shape(map[key])}'].join(', ')}}',
  final List<Object?> list => '${[for (final v in list) _shape(v)]..sort()}',
  _ => '${value.runtimeType}',
};

void main() {
  final examples = jsonDecode(File('testing/server_examples.json').readAsStringSync()) as _Json;

  _Json body(String name) => (examples[name] as _Json)['body'] as _Json;

  group('the app reads', () {
    for (final name in examples.keys) {
      test(name, () {
        final json = body(name);
        if (json['error'] case final _Json error) {
          expect(readError(error), switch (error['code']) {
            'TEST_MOVED' => isA<TestMoved>(),
            'WRONG_LOGIN' => isA<WrongLogin>(),
            'ALREADY_HANDED_IN' || 'SUBMITTED' => isA<TestOver>(),
            _ => isA<Refused>(),
          });
        } else if (json['token'] != null) {
          expect(LoginResponse.fromJson(json).student.name, 'Anu Kumar');
        } else if (json['month'] != null) {
          expect(MonthReport.fromJson(json).taken, 1);
        } else if (json['newest'] != null) {
          expect(NewestVersion.fromJson(json)!.version, '1.2.0');
        } else if (json['messages'] case final List<Object?> list) {
          final message = Message.fromJson(list.single! as _Json);
          expect(message.kind, MessageKind.test);
          expect(message.testId, isNotNull);
        } else if (json['toTake'] != null) {
          expect(StudentTests.fromJson(json).student.name, 'Anu Kumar');
        } else if (json['competitions'] case final List<Object?> list) {
          final exam = StudentCompetition.fromJson(list.single! as _Json);
          expect(exam.state, isNot(CompetitionState.unknown));
          expect(exam.result != null, exam.state == CompetitionState.resultsOut);
        } else if (json['rightAnswers'] != null) {
          final results = TestReview.fromJson(json).questions.map((q) => q.result);
          expect(results, [QuestionResult.right, QuestionResult.wrong]);
        } else if (json['questions'] != null) {
          expect(RunningTest.fromJson(json).questions.first.type, QuestionType.addSub);
        }
      });
    }
  });

  test('the fake server answers like them', () async {
    final api = FakeApiClient();
    final FakeStudent anu = api.students.first;
    const FakeQuestion sum = (type: 'add_sub', numbers: [77, 11], answer: 88);
    final paper = FakePaper('Weekly 15', const [sum, sum]);
    final exam = FakePaper('State Open', const [sum, sum]);
    anu
      ..toTake = [fakeToTake(1, 'Weekly 15'), fakeToTake(2, 'Weekly 14')]
      ..papers = {
        1: paper,
        2: FakePaper('Weekly 14', const [sum])..ended = true,
      }
      ..competitions = [fakeCompetition(1, 'State Open', secondsToChange: 60)];

    final real = <String, http.Response>{};
    Future<void> call(String name, String method, String path, [_Json body = const {}]) async {
      final request = http.Request(method, Uri.parse('https://fake.test/api/student/$path'))
        ..headers['Authorization'] = 'Bearer token-1';
      if (method != 'GET') request.body = jsonEncode({'phoneKey': 'phone-1', ...body});
      real[name] = await api.handle(request);
    }

    await call('test: hand in before Start', 'POST', 'tests/1/hand-in');
    await call('tests: to take', 'GET', 'tests');
    await call('test: start', 'POST', 'tests/1/start');
    await call('test: answer', 'PUT', 'tests/1/answers/1', {'answer': 88, 'secondsLeft': 500});
    await call('test: another answer', 'PUT', 'tests/1/answers/1', {
      'answer': 80,
      'secondsLeft': 500,
    });
    await call('test: answers together', 'POST', 'tests/1/answers', {
      'answers': [
        {'questionId': 1, 'answer': 88, 'secondsLeft': 500},
        {'questionId': 1, 'answer': 80, 'secondsLeft': 490},
      ],
    });
    await call('tests: running', 'GET', 'tests');
    await call('test: woke up on the old phone', 'POST', 'tests/1/start', {
      'phoneKey': 'phone-2',
      'takeOver': false,
    });
    paper.runOut(minutesLate: 2);
    await call('test: Late answer', 'PUT', 'tests/1/answers/2', {'answer': 80, 'secondsLeft': 60});
    await call('test: hand in', 'POST', 'tests/1/hand-in');
    await call('test: answer after the end', 'PUT', 'tests/1/answers/2', {'answer': 80});
    paper.answersExpectedAt = DateTime.utc(2033);
    await call('test: review before it ended', 'GET', 'tests/1');
    await call('test: start after it ended', 'POST', 'tests/2/start');

    await call('competitions: coming', 'GET', 'competitions');
    await call('exam: start before the Slot', 'POST', 'competitions/1/start');
    anu
      ..competitions = [fakeCompetition(1, 'State Open', state: 'open', secondsToChange: 60)]
      ..examPapers[1] = exam;
    await call('exam: answer before Start', 'POST', 'competitions/1/answer', {
      'paperId': 1,
      'answerGiven': 9,
    });
    await call('exam: start', 'POST', 'competitions/1/start');
    await call('exam: answer', 'POST', 'competitions/1/answer', {'paperId': 1, 'answerGiven': 9});
    await call('exam: answers together', 'POST', 'competitions/1/answers', {
      'answers': [
        {'paperId': 1, 'answerGiven': 9},
        {'paperId': 1, 'answerGiven': 8},
      ],
    });
    await call('competitions: running', 'GET', 'competitions');
    await call('exam: hand in on the old phone', 'POST', 'competitions/1/submit', {
      'phoneKey': 'phone-2',
    });
    await call('exam: hand in', 'POST', 'competitions/1/submit');
    await call('exam: start after hand-in', 'POST', 'competitions/1/start');
    anu.competitions = [fakeCompetition(1, 'State Open', state: 'results_out')];
    await call('competitions: results out', 'GET', 'competitions');
    anu
      ..toTake = [fakeToTake(1, 'Weekly 15')]
      ..finished = [fakeMissed(2, 'Weekly 14')];
    await call('tests: finished', 'GET', 'tests');
    paper.answersOpen = true;
    await call('test: review after it ended', 'GET', 'tests/1');
    anu
      ..month = {
        ...fakeMonth(taken: 1, lastMonthPercent: null),
        for (final key in ['strongest', 'weakest', 'newLevelName', 'bestYet']) key: null,
      }
      ..messages = [fakeMessage(1, 'New test', testId: 1)];
    api.newestVersion = '1.2.0';
    await call('month', 'GET', 'month');
    await call('login: wrong password', 'POST', 'auth/login', {
      'rollNumber': anu.rollNumber,
      'password': 'not-this-one',
    });
    await call('login', 'POST', 'auth/login', {
      'rollNumber': anu.rollNumber,
      'password': anu.password,
    });
    await call('login: by the link in the message', 'POST', 'auth/link', {'key': 'link-1'});
    await call('login: a link that no longer works', 'POST', 'auth/link', {'key': 'an old one'});
    await call('me', 'GET', 'auth/me');
    await call('phone: register', 'PUT', 'phone', {'token': 'a phone'});
    await call('app version', 'GET', 'app-version');
    await call('messages', 'GET', 'messages');
    await call('messages: seen', 'POST', 'messages/1/seen');

    expect(real.keys, examples.keys);
    for (final MapEntry(key: name, value: answer) in real.entries) {
      final json = jsonDecode(answer.body) as _Json;
      final example = examples[name] as _Json;
      expect(answer.statusCode, example['status'], reason: name);
      expect(_shape(json), _shape(example['body']), reason: name);
      expect(json['error'], body(name)['error'], reason: name);
    }
  });
}
