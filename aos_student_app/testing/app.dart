// AOS26: builds the whole app on fake services, for widget tests.

import 'package:aos_student_app/config/dependencies.dart';
import 'package:aos_student_app/data/services/api/api_client.dart';
import 'package:aos_student_app/data/services/token_storage_service.dart';
import 'package:aos_student_app/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'fakes/services/fake_api_client.dart';
import 'fakes/services/fake_token_storage_service.dart';

/// One phone: the server it talks to and what it has saved. It outlives the
/// widgets, so a test can close the app and open it again.
class FakePhone {
  FakePhone([FakeServer? server]) : server = server ?? FakeServer();

  final FakeServer server;
  final tokens = FakeTokenStorageService();

  /// Opens the app, closing it first if it is open.
  Future<void> openApp(WidgetTester tester) async {
    await tester.pumpWidget(const SizedBox());
    await tester.pumpWidget(
      MultiProvider(
        providers: [
          Provider<ApiClient>.value(value: fakeApiClient(server)),
          Provider<TokenStorageService>.value(value: tokens),
          ...repositories(),
        ],
        child: const StudentApp(),
      ),
    );
    await tester.pumpAndSettle();
  }
}

Future<void> logIn(WidgetTester tester, String rollNumber, String password) async {
  await tester.enterText(find.byKey(const Key('login-roll-number')), rollNumber);
  await tester.enterText(find.byKey(const Key('login-password')), password);
  await tester.ensureVisible(find.byKey(const Key('login-submit')));
  await tester.tap(find.byKey(const Key('login-submit')));
  await tester.pumpAndSettle();
}

Future<void> logInAsAnu(WidgetTester tester) => logIn(tester, 'AB10042', 'anu password');
