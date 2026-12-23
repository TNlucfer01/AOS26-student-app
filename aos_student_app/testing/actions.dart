// AOS26: steps many widget tests share.

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

Future<void> logIn(WidgetTester tester, String rollNumber, String password) async {
  await tester.enterText(find.byKey(const Key('login-roll-number')), rollNumber);
  await tester.enterText(find.byKey(const Key('login-password')), password);
  await tester.ensureVisible(find.byKey(const Key('login-submit')));
  await tester.tap(find.byKey(const Key('login-submit')));
  await tester.pumpAndSettle();
}

/// Logs in as the first fake student (Anu Kumar, Level 2).
Future<void> logInAsAnu(WidgetTester tester) => logIn(tester, 'AB10042', 'anu password');
