// AOS26: every repository on the fake services, wired as in the app, for tests
// without widgets.

import 'package:aos_student_app/config/dependencies.dart';

import 'app.dart';

Repositories fakeRepositories(FakeServices services) => Repositories(
  api: services.api,
  store: services.store,
  links: services.links,
  alerts: services.alerts,
  pressedLinks: services.loginLinks,
);
