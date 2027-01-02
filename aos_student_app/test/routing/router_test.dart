// AOS26: every name in Routes opens a page, and nothing else does.

import 'package:aos_student_app/routing/router.dart';
import 'package:aos_student_app/routing/routes.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

void main() {
  test('every page opened by name is in the table', () {
    for (final name in [
      Routes.profile,
      Routes.messages,
      Routes.levels,
      Routes.message(12),
      Routes.pressedMessage(12),
      Routes.competition(7),
      Routes.sitExam(7),
      Routes.takeTest(9),
      Routes.marks(9),
      Routes.everyQuestion(9),
      Routes.notRight(9),
    ]) {
      expect(onGenerateRoute(RouteSettings(name: name)), isNotNull, reason: name);
    }
  });

  test('another way to write an id opens nothing', () {
    for (final name in [null, '/', '/tests/0', '/tests/05', '/tests/0x5', '/tests/%35', '/tests']) {
      expect(onGenerateRoute(RouteSettings(name: name)), isNull, reason: name);
    }
    expect(Routes.match('/tests/:id/marks', '/tests/9/marks'), 9);
  });
}
