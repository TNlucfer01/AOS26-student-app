// AOS26: Home (H-1, H-4 to H-7, ticket #6), the whole app on the fake server.

import 'dart:async';

import 'package:aos_student_app/config/environment.dart';
import 'package:aos_student_app/ui/core/ui/level_rod.dart';
import 'package:aos_student_app/utils/dates.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/actions.dart';
import '../../../testing/app.dart';
import '../../../testing/fakes/services/fake_api_client.dart';
import '../../../testing/models/fake_competitions.dart';
import '../../../testing/models/fake_student.dart';
import '../../../testing/models/fake_tests.dart';

void main() {
  late FakeServices services;
  late FakeStudent anu;

  setUp(() {
    services = FakeServices();
    anu = services.api.students.first;
  });

  void giveTests() {
    anu.toTake = [fakeToTake(1, 'Weekly 15'), fakeToTake(2, 'Holiday practice')];
    anu.finished = [fakeMissed(3, 'Monthly Nov'), fakeFinished(4, 'Weekly 14')];
  }

  testWidgets('the next test to take, the last result and the Level', (tester) async {
    giveTests();
    await pumpStudentApp(tester, services);
    await logInAsAnu(tester);
    expect(find.text('Weekly 15'), findsOneWidget);
    expect(find.textContaining('50 sums · 10 minutes · until '), findsOneWidget);
    expect(find.text('Holiday practice'), findsNothing); // only the first one
    // The last one with marks, not the Missed one.
    expect(find.text('Weekly 14'), findsOneWidget);
    expect(find.text('18 Dec · took 8 min 12 sec'), findsOneWidget);
    expect(find.text('46/50'), findsOneWidget);
    expect(find.text('Level 2'), findsOneWidget);
    expect(tester.widget<LevelRod>(find.byType(LevelRod)).level, 2);
    expect(find.textContaining('Rank'), findsNothing);
  });

  testWidgets('the next exam: the first one to come, and pressing it opens it', (tester) async {
    giveTests();
    anu.competitions = [
      fakeCompetition(1, 'State Open', daysAhead: 28),
      fakeCompetition(2, 'Winter Cup', daysAhead: 3),
      fakeCompetition(3, 'District Cup', state: 'results_out', daysAhead: -10),
    ];
    await pumpStudentApp(tester, services);
    await logInAsAnu(tester);
    expect(find.text('Winter Cup in 3 days'), findsOneWidget);
    expect(find.textContaining('10:00 to 11:00 am'), findsOneWidget);
    expect(find.textContaining('State Open'), findsNothing);
    await tapVisible(tester, const Key('next-exam'));
    expect(find.text('Next exam'), findsNothing); // its own page now
    expect(find.text('Winter Cup'), findsWidgets);
  });

  testWidgets('no exam to come: Home says nothing about one', (tester) async {
    giveTests();
    anu.competitions = [fakeCompetition(1, 'State Open', state: 'handed_in', daysAhead: -1)];
    await pumpStudentApp(tester, services);
    await logInAsAnu(tester);
    expect(find.text('Next exam'), findsNothing);
  });

  testWidgets('a new student sees that there are no tests yet', (tester) async {
    await pumpStudentApp(tester, services);
    await logInAsAnu(tester);
    expect(find.text('No tests right now'), findsOneWidget);
    expect(find.text('Last result'), findsNothing);
  });

  testWidgets('no internet: what was last loaded and when, even after a restart', (tester) async {
    giveTests();
    await pumpStudentApp(tester, services);
    await logInAsAnu(tester);
    final later = DateTime.now().add(const Duration(minutes: 10));
    phoneNow = () => later;
    addTearDown(() => phoneNow = DateTime.now);

    // While the server is slow to answer, it already says how old this is.
    final held = services.api.on(Call.tests).held = Completer<void>();
    await reopenStudentApp(tester, services);
    expect(find.text('Getting the latest. Last updated 10 minutes ago.'), findsOneWidget);
    services.api.offline = true;
    held.complete();
    await tester.pumpAndSettle();
    expect(find.text("No internet. Last updated 10 minutes ago."), findsOneWidget);
    expect(find.text('Weekly 15'), findsOneWidget);

    services.api.offline = false;
    await pullDown(tester, find.text('Weekly 15'));
    expect(find.textContaining("No internet"), findsNothing);
  });

  testWidgets('a load that fails says so, and Try again works', (tester) async {
    giveTests();
    await pumpStudentApp(tester, services);
    await logInAsAnu(tester);
    services.api.on(Call.tests).fault = Fault.broken;
    await pullDown(tester, find.text('Weekly 15'));
    expect(find.text("This page did not update. Last updated a moment ago."), findsOneWidget);
    expect(find.text('Weekly 15'), findsOneWidget);

    services.api.on(Call.tests).fault = null;
    await tapVisible(tester, const Key('load-retry'));
    expect(find.textContaining("This page did not open"), findsNothing);
  });

  testWidgets('when the first load fails, Try again loads it', (tester) async {
    giveTests();
    services.api.on(Call.tests).fault = Fault.broken;
    await pumpStudentApp(tester, services);
    await logInAsAnu(tester);
    expect(find.text("This page did not open"), findsOneWidget);
    expect(find.text('Something went wrong on our side. Your marks are safe.'), findsOneWidget);

    services.api.on(Call.tests).fault = null;
    await tapVisible(tester, const Key('load-retry'));
    expect(find.text('Weekly 15'), findsOneWidget);
  });

  testWidgets('the next child never sees the last one', (tester) async {
    giveTests();
    await pumpStudentApp(tester, services);
    await logInAsAnu(tester);
    await logOut(tester);
    expect(services.store.lastLoaded, isNull);

    await logIn(tester, 'AB10043', 'ravi password');
    expect(find.text('Weekly 15'), findsNothing);
    expect(find.text('No tests right now'), findsOneWidget);
  });

  testWidgets('a new Level shows without logging in again', (tester) async {
    await pumpStudentApp(tester, services);
    await logInAsAnu(tester);
    services.api.students[0] = FakeStudent(
      id: anu.id,
      name: anu.name,
      rollNumber: anu.rollNumber,
      password: anu.password,
      level: 3,
    );
    sleepAndWake(tester);
    await tester.pumpAndSettle();
    expect(find.text('Level 3'), findsOneWidget);
  });

  testWidgets('a running test ends on Home: the marks take its place', (tester) async {
    anu.toTake = [
      {...fakeToTake(1, 'Weekly 15'), 'secondsLeft': 0, 'nextQuestion': 18},
    ];
    await pumpStudentApp(tester, services);
    await logInAsAnu(tester);
    expect(find.text('0:00 left'), findsOneWidget);
    anu
      ..toTake = []
      ..finished = [fakeFinished(1, 'Weekly 15', score: 17)];
    await tester.pump(const Duration(seconds: 1));
    await tester.pumpAndSettle();
    expect(find.text('0:00 left'), findsNothing);
    expect(find.text('17/50'), findsOneWidget);
  });

  group('a new version', () {
    const message = 'A new version is ready';

    Future<void> comeBack(WidgetTester tester) async {
      sleepAndWake(tester);
      await settle(tester);
    }

    testWidgets('an older app says so, and opens the download page', (tester) async {
      services.api.newestVersion = '99.0.0';
      await pumpStudentApp(tester, services);
      await logInAsAnu(tester);
      expect(find.text(message), findsOneWidget);
      await tapVisible(tester, const Key('download-new-version'));
      expect(services.links.opened, ['https://fake.test/app']);

      services.links.opens = false;
      await tapVisible(tester, const Key('download-new-version'));
      expect(find.textContaining('go to https://fake.test/app'), findsOneWidget);
    });

    testWidgets('the newest app says nothing, until a release comes out', (tester) async {
      services.api.newestVersion = Environment.appVersion;
      await pumpStudentApp(tester, services);
      await logInAsAnu(tester);
      expect(find.text(message), findsNothing);
      services.api.newestVersion = '99.0.0';
      await comeBack(tester);
      expect(find.text(message), findsOneWidget);
    });

    testWidgets('never while a test runs, also not on Home', (tester) async {
      anu
        ..toTake = [fakeToTake(1, 'Weekly 15')]
        ..papers[1] = FakePaper('Weekly 15', [
          (type: 'add_sub', numbers: [45, 12, -8, 23], answer: 72),
        ]);
      await pumpStudentApp(tester, services);
      await logInAsAnu(tester);
      await startTest(tester, 1);
      services.api.newestVersion = '99.0.0';
      await comeBack(tester);
      expect(find.byKey(const Key('sum')), findsOneWidget);
      expect(find.text(message), findsNothing);
      await leaveTest(tester);
      expect(find.byKey(const Key('continue-test-1')), findsOneWidget);
      expect(find.text(message), findsNothing);

      anu.toTake = [];
      await comeBack(tester);
      expect(find.text(message), findsOneWidget);
    });

    testWidgets('when the check fails, the app works as usual', (tester) async {
      giveTests();
      services.api.on(Call.version).fault = Fault.broken;
      await pumpStudentApp(tester, services);
      await logInAsAnu(tester);
      expect(find.text('Weekly 15'), findsOneWidget);
      expect(find.text(message), findsNothing);
      expect(find.textContaining('went wrong'), findsNothing);

      // Pulling down asks again.
      services.api
        ..on(Call.version).fault = null
        ..newestVersion = '99.0.0';
      await pullDown(tester, find.text('Weekly 15'));
      expect(find.text(message), findsOneWidget);
    });
  });

  testWidgets('a test that ends while Home is open goes away by itself', (tester) async {
    anu.toTake = [fakeToTake(1, 'Weekly 15', endsIn: const Duration(seconds: 60))];
    await pumpStudentApp(tester, services);
    await logInAsAnu(tester);
    expect(find.byKey(const Key('open-test-1')), findsOneWidget);
    anu
      ..toTake = []
      ..finished = [fakeMissed(1, 'Weekly 15')];
    await tester.pump(const Duration(seconds: 62));
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('open-test-1')), findsNothing);
  });

  testWidgets('a screen reader hears marks and time in words', (tester) async {
    giveTests();
    await pumpStudentApp(tester, services);
    await logInAsAnu(tester);
    expect(find.bySemanticsLabel(RegExp('46 out of 50')), findsOneWidget);
    expect(find.bySemanticsLabel(RegExp('took 8 minutes 12 seconds')), findsOneWidget);
  });
}
