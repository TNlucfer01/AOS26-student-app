// AOS26: the Tests tab (T-1, T-2, ticket #6), the whole app on the fake server.

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/actions.dart';
import '../../../testing/app.dart';
import '../../../testing/fakes/services/fake_api_client.dart';
import '../../../testing/models/fake_tests.dart';

void main() {
  late FakeServices services;

  setUp(() => services = FakeServices());

  Future<void> openTests(WidgetTester tester) async {
    await pumpStudentApp(tester, services);
    await logInAsAnu(tester);
    await tester.tap(find.byIcon(Icons.assignment_outlined).last);
    await tester.pumpAndSettle();
  }

  testWidgets('tests to take, then finished ones with marks or Missed', (tester) async {
    services.api.students.first
      ..toTake = [
        fakeToTake(1, 'Weekly 15', endsIn: Duration.zero),
        fakeToTake(2, 'Holiday practice', questions: 30, minutes: 8),
      ]
      ..finished = [fakeFinished(3, 'Weekly 14'), fakeMissed(4, 'Monthly Nov')];
    await openTests(tester);
    expect(find.text('Tests to do'), findsOneWidget);
    expect(find.textContaining(RegExp(r'^Ends today, \d+:\d\d [ap]m$')), findsOneWidget);
    expect(find.text('30 sums · 8 minutes'), findsOneWidget);
    expect(find.text('Finished'), findsOneWidget);
    expect(find.text('46/50'), findsOneWidget);
    expect(find.text('30 Nov · ended'), findsOneWidget);
    expect(find.text('Missed'), findsOneWidget);
    expect(find.byIcon(Icons.chevron_right), findsOneWidget); // a Missed one opens nothing
    expect(find.textContaining('Rank'), findsNothing);
  });

  testWidgets("a test leaves the list when it ends by the server's clock", (tester) async {
    // The phone is an hour behind: by its own clock the test ends in 61 minutes.
    services.api.students.first.toTake = [
      {...fakeToTake(1, 'Weekly 15', endsIn: const Duration(minutes: 61)), 'secondsToChange': 60},
    ];
    await openTests(tester);
    expect(find.text('Weekly 15'), findsWidgets);
    services.api.students.first
      ..toTake = []
      ..finished = [fakeMissed(1, 'Weekly 15')];
    await tester.pump(const Duration(seconds: 61));
    await tester.pumpAndSettle();
    expect(find.text('Missed'), findsOneWidget);
  });

  testWidgets('a new student sees that there are no tests yet', (tester) async {
    await openTests(tester);
    expect(find.text('No tests yet'), findsOneWidget);
  });

  testWidgets('offline before anything loaded: Try again', (tester) async {
    services.api.on(Call.tests).fault = Fault.broken;
    await openTests(tester);
    expect(find.text("This page did not open"), findsOneWidget);
    services.api.offline = true;
    await tapVisible(tester, const Key('load-retry'));
    expect(find.text("No internet"), findsOneWidget);

    services.api
      ..offline = false
      ..on(Call.tests).fault = null;
    await tapVisible(tester, const Key('load-retry'));
    expect(find.text('No tests yet'), findsOneWidget);
  });

  testWidgets('fits a small phone with large text', (tester) async {
    useSmallPhone(tester);
    services.api.students.first
      ..toTake = [fakeToTake(1, 'Weekly 15 with a long name')]
      ..finished = [fakeFinished(3, 'Weekly 14 with a long name'), fakeMissed(4, 'Monthly Nov')];
    await openTests(tester);
    expect(find.text('Weekly 15 with a long name'), findsOneWidget);
  });
}
