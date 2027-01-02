// AOS26: builds the whole app on fake services, for widget tests.

import 'package:aos_student_app/config/dependencies.dart';
import 'package:aos_student_app/data/services/api/api_client.dart';
import 'package:aos_student_app/data/services/external_link_service.dart';
import 'package:aos_student_app/data/services/login_link_service.dart';
import 'package:aos_student_app/data/services/phone_alert_service.dart';
import 'package:aos_student_app/data/services/text_store.dart';
import 'package:aos_student_app/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'actions.dart';
import 'fakes/services/fake_api_client.dart';
import 'fakes/services/fake_external_link_service.dart';
import 'fakes/services/fake_login_link_service.dart';
import 'fakes/services/fake_phone_alert_service.dart';
import 'fakes/services/fake_text_store.dart';

/// The fakes behind one test app. They outlive the widgets, so a test can
/// close and reopen the app and keep the saved token.
class FakeServices {
  final api = FakeApiClient();
  final store = FakeTextStore();
  final links = FakeExternalLinkService();
  final alerts = FakePhoneAlertService();
  final loginLinks = FakeLoginLinkService();
}

/// Opens the app on [services] and waits until it settles, on the phone of the
/// design unless the test chose another one.
Future<void> pumpStudentApp(WidgetTester tester, FakeServices services) async {
  if (tester.view.devicePixelRatio != 1) usePhone(tester, designPhone, letters: 1);
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        Provider<ApiClient>.value(value: services.api),
        Provider<TextStore>.value(value: services.store),
        Provider<ExternalLinkService>.value(value: services.links),
        Provider<PhoneAlertService>.value(value: services.alerts),
        Provider<LoginLinkService>.value(value: services.loginLinks),
        ...repositories(),
      ],
      child: const StudentApp(),
    ),
  );
  await tester.pumpAndSettle();
}

/// Closes the app (as if the phone killed it), then opens it again. The token
/// in memory is gone; only the saved one is left.
Future<void> reopenStudentApp(WidgetTester tester, FakeServices services) async {
  await tester.pumpWidget(const SizedBox());
  services.api.session.token = null;
  await pumpStudentApp(tester, services);
}
