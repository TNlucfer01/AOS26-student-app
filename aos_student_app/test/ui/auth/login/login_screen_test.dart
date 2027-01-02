// AOS26: logging in and out (L-1 to L-4, tickets #3 and #5), the whole app on the
// fake server (seam 2).

import 'package:aos_student_app/data/services/last_loaded_storage_service.dart';
import 'package:aos_student_app/ui/core/themes/app_theme.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../../testing/actions.dart';
import '../../../../testing/app.dart';

const _notApprovedWords =
    'Your academy has not approved this login yet. Please contact your academy.';
const _archivedWords = 'Your academy has closed this login. Please contact your academy.';
const _pausedWords = "Your academy's login is stopped for now. Please contact your academy.";

void main() {
  late FakeServices services;

  setUp(() => services = FakeServices());

  testWidgets('the right login opens Home, and the app opens on Home next time', (tester) async {
    await pumpStudentApp(tester, services);
    await logInAsAnu(tester);
    expect(find.text('Hi, Anu'), findsOneWidget);
    expect(find.text('Level 2'), findsOneWidget);
    expect(find.text('Sri Abacus Academy'), findsOneWidget);

    await reopenStudentApp(tester, services);
    expect(find.text('Hi, Anu'), findsOneWidget);
    expect(services.api.loginCalls, 1);
  });

  testWidgets('a wrong roll number and a wrong password look the same', (tester) async {
    await pumpStudentApp(tester, services);
    for (final (roll, password) in [('AB10042', 'not it'), ('AB99999', 'anu password')]) {
      await logIn(tester, roll, password);
      expect(
        find.text("That roll number and password don't match. Check them and try again."),
        findsOneWidget,
      );
      for (final box in tester.widgetList<TextField>(find.byType(TextField))) {
        expect(box.decoration!.enabledBorder!.borderSide.color, AppColors.textDanger);
        expect(box.decoration!.focusedBorder!.borderSide.color, AppColors.textDanger);
      }
    }
    expect(services.store.token, isNull);
  });

  testWidgets('5 wrong passwords grey out Log in until the wait is over', (tester) async {
    bool canLogIn() =>
        tester.widget<FilledButton>(find.byKey(const Key('login-submit'))).onPressed != null;
    const words = 'Too many wrong tries. You can try again in 15 minutes.';

    await pumpStudentApp(tester, services);
    for (var i = 1; i <= 5; i++) {
      expect(canLogIn(), isTrue);
      await logIn(tester, 'AB10042', 'guess $i');
    }
    expect(find.text(words), findsOneWidget);
    expect(canLogIn(), isFalse);

    await tester.pump(const Duration(minutes: 15));
    expect(find.text(words), findsNothing);
    expect(canLogIn(), isTrue);

    // Still locked on the server: the words come back. A brother can log in.
    await logIn(tester, 'AB10042', 'anu password');
    expect(find.text(words), findsOneWidget);
    await logIn(tester, 'AB10043', 'ravi password');
    expect(find.text('Hi, Ravi'), findsOneWidget);
  });

  group('the link in the login message (SD-25)', () {
    testWidgets('opens the closed app and logs in by itself', (tester) async {
      services.loginLinks.openedBy = 'link-1';
      await pumpStudentApp(tester, services);
      expect(find.text('Hi, Anu'), findsOneWidget);
      await reopenStudentApp(tester, services);
      expect(find.text('Hi, Anu'), findsOneWidget, reason: 'the login is saved');
    });

    testWidgets('pressed with the login page open', (tester) async {
      await pumpStudentApp(tester, services);
      await logIn(tester, 'AB10042', 'not it');
      services.loginLinks.press('link-1');
      await tester.pumpAndSettle();
      expect(find.text('Hi, Anu'), findsOneWidget);
    });

    testWidgets('an old link says so, and the family can still type', (tester) async {
      services.loginLinks.openedBy = 'an old one';
      await pumpStudentApp(tester, services);
      expect(find.textContaining('This link no longer works.'), findsOneWidget);
      await logInAsAnu(tester);
      expect(find.text('Hi, Anu'), findsOneWidget);
    });

    testWidgets('pressed while logged in: it never logs in the next child', (tester) async {
      await pumpStudentApp(tester, services);
      await logInAsAnu(tester);
      services.loginLinks.press('link-2');
      await tester.pumpAndSettle();
      expect(find.text('Hi, Anu'), findsOneWidget);
      await logOut(tester);
      expect(find.byKey(const Key('login-submit')), findsOneWidget);
    });
  });

  testWidgets('a new login from the academy logs this phone out', (tester) async {
    await pumpStudentApp(tester, services);
    await logInAsAnu(tester);
    services.api.students.removeAt(0); // the old token no longer works
    await reopenStudentApp(tester, services);
    expect(find.text('Your session has ended. Please log in again.'), findsOneWidget);
    expect(services.store.token, isNull);
  });

  testWidgets('empty boxes are checked before asking the server', (tester) async {
    await pumpStudentApp(tester, services);
    await logIn(tester, ' ', '');
    expect(find.text('Enter your roll number.'), findsOneWidget);
    expect(find.text('Enter your password.'), findsOneWidget); // both at once
    await logIn(tester, 'AB10042', '');
    expect(find.text('Enter your roll number.'), findsNothing);
    expect(find.text('Enter your password.'), findsOneWidget);
    expect(services.api.loginCalls, 0);
  });

  testWidgets('no internet at login says so', (tester) async {
    services.api.offline = true;
    await pumpStudentApp(tester, services);
    await logInAsAnu(tester);
    expect(find.textContaining("Can't reach Abacus Online."), findsOneWidget);
  });

  testWidgets('a lost password: ask the academy, with nothing to press', (tester) async {
    await pumpStudentApp(tester, services);
    expect(find.text('Forgot your password?'), findsOneWidget);
    expect(find.text('Ask your academy to send a new one.'), findsOneWidget);
    expect(find.byType(TextButton), findsNothing);
  });

  testWidgets('an Archived student is told so at login', (tester) async {
    services.api.students.first.archived = true;
    await pumpStudentApp(tester, services);
    await logInAsAnu(tester);
    expect(find.text(_archivedWords), findsOneWidget);
    expect(services.store.token, isNull);
  });

  testWidgets('a logged-in phone is told too, until the next try', (tester) async {
    await pumpStudentApp(tester, services);
    await logInAsAnu(tester);
    services.api.students.first.archived = true;
    await reopenStudentApp(tester, services);
    expect(find.text(_archivedWords), findsOneWidget);
    expect(services.store.token, isNull);

    await logIn(tester, 'AB10042', '');
    expect(find.text(_archivedWords), findsNothing);
  });

  testWidgets('waiting for approval is told at login and on a logged-in phone', (tester) async {
    final anu = services.api.students.first..waitingApproval = true;
    await pumpStudentApp(tester, services);
    await logInAsAnu(tester);
    expect(find.text(_notApprovedWords), findsOneWidget);

    anu.waitingApproval = false;
    await logInAsAnu(tester);
    expect(find.text('Hi, Anu'), findsOneWidget);
    anu.waitingApproval = true;
    await reopenStudentApp(tester, services);
    expect(find.text(_notApprovedWords), findsOneWidget);
    expect(services.store.token, isNull);
  });

  testWidgets('Login paused is told at login and on a logged-in phone', (tester) async {
    final anu = services.api.students.first..loginPaused = true;
    await pumpStudentApp(tester, services);
    await logInAsAnu(tester);
    expect(find.text(_pausedWords), findsOneWidget);

    anu.loginPaused = false;
    await logInAsAnu(tester);
    expect(find.text('Hi, Anu'), findsOneWidget);
    anu.loginPaused = true;
    await reopenStudentApp(tester, services);
    expect(find.text(_pausedWords), findsOneWidget);
    expect(services.store.token, isNull);
  });

  testWidgets('an app left open is told when the family comes back to it', (tester) async {
    await pumpStudentApp(tester, services);
    await logInAsAnu(tester);
    services.api.students.first.archived = true;
    sleepAndWake(tester);
    await tester.pumpAndSettle();
    expect(find.text(_archivedWords), findsOneWidget);
  });

  testWidgets('when the phone cannot forget the login, Log out says it failed', (tester) async {
    await pumpStudentApp(tester, services);
    await logInAsAnu(tester);
    services.store.broken = true;
    await logOut(tester);
    expect(find.text('Something went wrong. Please try again.'), findsOneWidget);
    expect(find.text('Profile'), findsOneWidget);
  });

  testWidgets('after Log out another student can log in on this phone', (tester) async {
    await pumpStudentApp(tester, services);
    await logInAsAnu(tester);
    await logOut(tester);
    expect(find.byKey(const Key('login-submit')), findsOneWidget);
    expect(services.store.token, isNull);

    await logIn(tester, 'AB10043', 'ravi password');
    expect(find.text('Hi, Ravi'), findsOneWidget);
    expect(find.text('Level 5'), findsOneWidget);
  });

  testWidgets('opened with no internet: the login is kept for Try again', (tester) async {
    await pumpStudentApp(tester, services);
    await logInAsAnu(tester);
    services.api.offline = true;
    services.store.texts.remove(LastLoadedStorageService.name); // nothing to show yet
    await reopenStudentApp(tester, services);
    expect(services.store.token, isNotNull);

    services.api.offline = false;
    await tester.tap(find.byKey(const Key('offline-retry')));
    await tester.pumpAndSettle();
    expect(find.text('Hi, Anu'), findsOneWidget);
  });

  testWidgets('login and Home fit a small phone with large text', (tester) async {
    useSmallPhone(tester);
    await pumpStudentApp(tester, services);
    await logIn(tester, 'AB10042', 'not it');
    await logInAsAnu(tester);
    expect(find.text('Hi, Anu'), findsOneWidget);
  });

  testWidgets('a screen reader says the name of each box', (tester) async {
    await pumpStudentApp(tester, services);
    for (final (key, name) in [
      ('login-roll-number', 'Roll number'),
      ('login-password', 'Password'),
    ]) {
      expect(
        tester.getSemantics(find.byKey(Key(key))),
        isSemantics(label: name, isTextField: true),
      );
    }
  });
}
