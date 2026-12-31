// AOS26: how the HTTP client reads answers that are not the usual ones.

import 'dart:async';
import 'dart:convert';
import 'dart:io';

import 'package:aos_student_app/data/services/api/api_client.dart';
import 'package:aos_student_app/domain/models/app_error.dart';
import 'package:aos_student_app/data/services/api/api_session.dart';
import 'package:aos_student_app/utils/result.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:http/http.dart' as http;
import 'package:http/testing.dart';

Exception failureOf(Result<Object?> result) => (result as Failure).error;

ApiClient clientFor(MockClientHandler answer, {ApiSession? session}) =>
    ApiClient(baseUrl: 'https://api.test', session: session, client: MockClient(answer));

void main() {
  test('a page that is not ours is a failure, not a crash', () async {
    for (final (status, body) in [(200, '<html>Wi-Fi login</html>'), (200, '[]'), (502, 'Bad')]) {
      final error = failureOf(await clientFor((_) async => http.Response(body, status)).getMe());
      expect(error, isA<ServerTrouble>(), reason: '$status $body');
    }
  });

  test('an error whose message is not text is a failure, not a crash', () async {
    final answer = jsonEncode({
      'error': {'code': 'BAD_REQUEST', 'message': 5},
    });
    final error = failureOf(await clientFor((_) async => http.Response(answer, 400)).getMe());
    expect('$error', contains(defaultErrorMessage));
  });

  test('a broken secure connection counts as offline', () async {
    final api = clientFor((_) async => throw const HandshakeException());
    expect(failureOf(await api.getMe()), isA<NoInternet>());
  });

  test('a late refusal for the old login does not end the new one', () async {
    var ended = 0;
    final session = ApiSession(token: 'old')..addEndedListener((_) => ended += 1);
    final answer = Completer<http.Response>();
    final api = clientFor((_) => answer.future, session: session);
    final call = api.getMe();
    session.token = 'new';
    answer.complete(
      http.Response(
        jsonEncode({
          'error': {'code': 'STUDENT_ARCHIVED', 'message': 'Archived.'},
        }),
        403,
      ),
    );
    await call;
    expect(ended, 0);
  });
}
