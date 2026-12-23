// AOS26: builds the whole app on fake services, for widget tests.

import 'package:aos_student_app/config/dependencies.dart';
import 'package:aos_student_app/data/services/api/api_client.dart';
import 'package:aos_student_app/data/services/external_link_service.dart';
import 'package:aos_student_app/data/services/last_loaded_storage_service.dart';
import 'package:aos_student_app/data/services/phone_alert_service.dart';
import 'package:aos_student_app/data/services/phone_key_storage_service.dart';
import 'package:aos_student_app/data/services/token_storage_service.dart';
import 'package:aos_student_app/data/services/unsent_answers_storage_service.dart';
import 'package:aos_student_app/main.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';
import 'package:provider/provider.dart';

import 'fakes/services/fake_api_client.dart';
import 'fakes/services/fake_external_link_service.dart';
import 'fakes/services/fake_last_loaded_storage_service.dart';
import 'fakes/services/fake_phone_alert_service.dart';
import 'fakes/services/fake_phone_key_storage_service.dart';
import 'fakes/services/fake_token_storage_service.dart';
import 'fakes/services/fake_unsent_answers_storage_service.dart';

/// The fakes behind one test app. They outlive the widgets, so a test can
/// close and reopen the app and keep the saved token.
class FakeServices {
  final api = FakeApiClient();
  final tokens = FakeTokenStorageService();
  final lastLoaded = FakeLastLoadedStorageService();
  final unsent = FakeUnsentAnswersStorageService();
  final phoneKey = FakePhoneKeyStorageService();
  final links = FakeExternalLinkService();
  final alerts = FakePhoneAlertService();
}

/// Opens the app on [services] and waits until it settles.
Future<void> pumpStudentApp(WidgetTester tester, FakeServices services) async {
  await tester.pumpWidget(
    MultiProvider(
      providers: [
        Provider<ApiClient>.value(value: services.api),
        Provider<TokenStorageService>.value(value: services.tokens),
        Provider<LastLoadedStorageService>.value(value: services.lastLoaded),
        Provider<UnsentAnswersStorageService>.value(value: services.unsent),
        Provider<PhoneKeyStorageService>.value(value: services.phoneKey),
        Provider<ExternalLinkService>.value(value: services.links),
        Provider<PhoneAlertService>.value(value: services.alerts),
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
