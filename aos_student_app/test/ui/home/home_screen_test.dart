// AOS26: Home (H-1, H-4 to H-7, ticket #6), the whole app on the fake server.

import 'dart:async';
import 'dart:convert';

import 'package:aos_student_app/ui/home/widgets/level_rod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/actions.dart';
import '../../../testing/app.dart';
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
    expect(find.textContaining('50 questions · 10 minutes · until '), findsOneWidget);
    expect(find.text('Holiday practice'), findsNothing); // only the first one
    // The last one with marks, not the Missed one.
    expect(find.text('Weekly 14'), findsOneWidget);
    expect(find.text('18 Dec · 8:12 taken'), findsOneWidget);
    expect(find.text('46/50'), findsOneWidget);
    expect(find.text('Level 2'), findsOneWidget);
    expect(tester.widget<LevelRod>(find.byType(LevelRod)).level, 2);
    expect(find.textContaining('Rank'), findsNothing);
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
    final saved = jsonDecode(services.lastLoaded.text!) as Map<String, dynamic>;
    saved['at'] = DateTime.now().subtract(const Duration(minutes: 10)).toUtc().toIso8601String();
    services.lastLoaded.text = jsonEncode(saved);

    // While the server is slow to answer, it already says how old this is.
    final held = services.api.testsHeld = Completer<void>();
    await reopenStudentApp(tester, services);
    expect(find.text('Getting the latest. This is from 10 minutes ago.'), findsOneWidget);
    services.api.offline = true;
    held.complete();
    await tester.pumpAndSettle();
    expect(find.text("You're offline. This is from 10 minutes ago."), findsOneWidget);
    expect(find.text('Weekly 15'), findsOneWidget);

    services.api.offline = false;
    await tester.fling(find.text('Weekly 15'), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();
    expect(find.textContaining("You're offline"), findsNothing);
  });

  testWidgets('a load that fails says so, and Try again works', (tester) async {
    giveTests();
    await pumpStudentApp(tester, services);
    await logInAsAnu(tester);
    services.api.testsBroken = true;
    await tester.fling(find.text('Weekly 15'), const Offset(0, 400), 1000);
    await tester.pumpAndSettle();
    expect(find.text("That didn't load. This is from a moment ago."), findsOneWidget);
    expect(find.text('Weekly 15'), findsOneWidget);

    services.api.testsBroken = false;
    await tapVisible(tester, const Key('load-retry'));
    expect(find.textContaining("That didn't load"), findsNothing);
  });

  testWidgets('when the first load fails, Try again loads it', (tester) async {
    giveTests();
    services.api.testsBroken = true;
    await pumpStudentApp(tester, services);
    await logInAsAnu(tester);
    expect(find.text("That didn't load"), findsOneWidget);
    expect(find.text('Something went wrong on our side. Your marks are safe.'), findsOneWidget);

    services.api.testsBroken = false;
    await tapVisible(tester, const Key('load-retry'));
    expect(find.text('Weekly 15'), findsOneWidget);
  });

  testWidgets('the next child never sees the last one', (tester) async {
    giveTests();
    await pumpStudentApp(tester, services);
    await logInAsAnu(tester);
    await logOut(tester);
    expect(services.lastLoaded.text, isNull);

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
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.inactive);
    tester.binding.handleAppLifecycleStateChanged(AppLifecycleState.resumed);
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
}
