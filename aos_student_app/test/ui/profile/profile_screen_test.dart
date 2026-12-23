// AOS26: Profile (U-1, U-2, ticket #14), the whole app on the fake server.

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/actions.dart';
import '../../../testing/app.dart';
import '../../../testing/models/fake_student.dart';

void main() {
  late FakeServices services;

  setUp(() => services = FakeServices());

  Future<void> openProfile(WidgetTester tester) async {
    await pumpStudentApp(tester, services);
    await logInAsAnu(tester);
    await tapVisible(tester, const Key('profile'));
  }

  testWidgets('the child and the academy show, with nothing to type in', (tester) async {
    await openProfile(tester);
    expect(find.text('AK'), findsOneWidget);
    expect(find.text('Anu Kumar'), findsOneWidget);
    expect(find.text('AB10042 · Level 2'), findsOneWidget);
    expect(find.text('Sri Abacus Academy'), findsOneWidget);
    expect(find.text('98765 43210'), findsOneWidget);
    expect(find.byType(TextField), findsNothing);
  });

  testWidgets("Call and WhatsApp open with the academy's own numbers", (tester) async {
    await openProfile(tester);
    await tapVisible(tester, const Key('call'));
    await tapVisible(tester, const Key('whatsapp'));
    expect(services.links.opened, ['tel:+919876543210', 'https://wa.me/919000012345']);
  });

  testWidgets('when nothing opens, the number is still there to dial', (tester) async {
    services.links.opens = false;
    await openProfile(tester);
    await tapVisible(tester, const Key('whatsapp'));
    expect(find.text("That didn't open. The academy's number is 90000 12345."), findsOneWidget);
    services.links.opens = true;
    await tapVisible(tester, const Key('call'));
    expect(find.textContaining("That didn't open."), findsNothing);
  });

  testWidgets('a correction shows when the family comes back to the app', (tester) async {
    await openProfile(tester);
    services.api.students[0] = FakeStudent(
      id: 1,
      name: 'Anu Kumari',
      rollNumber: 'AB10042',
      password: 'anu password',
      level: 3,
    );
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
    await tester.pumpAndSettle();
    expect(find.text('Anu Kumari'), findsOneWidget);
    expect(find.text('AB10042 · Level 3'), findsOneWidget);
  });

  testWidgets('a failed Log out is forgotten when the question is asked again', (tester) async {
    await openProfile(tester);
    services.tokens.broken = true;
    await tapVisible(tester, const Key('logout'));
    await tapVisible(tester, const Key('logout-yes'));
    expect(find.text('Something went wrong. Please try again.'), findsOneWidget);
    await tapVisible(tester, const Key('stay-logged-in'));
    await tapVisible(tester, const Key('logout'));
    expect(find.text('Something went wrong. Please try again.'), findsNothing);
  });

  testWidgets('Log out asks first', (tester) async {
    await openProfile(tester);
    await tapVisible(tester, const Key('logout'));
    expect(find.text('Log out?'), findsOneWidget);
    await tapVisible(tester, const Key('stay-logged-in'));
    expect(find.text('Log out?'), findsNothing);

    // The phone's back button closes the question, not the page.
    await tapVisible(tester, const Key('logout'));
    await pressBack(tester);
    expect(find.text('Log out?'), findsNothing);
    expect(find.text('Profile'), findsOneWidget);
    expect(services.tokens.token, isNotNull);

    await tapVisible(tester, const Key('logout'));
    await tapVisible(tester, const Key('logout-yes'));
    expect(find.byKey(const Key('login-submit')), findsOneWidget);
    expect(services.tokens.token, isNull);
  });
}
