// AOS26: the Competitions tab, the page before an exam and the card on Home
// (H-3, C-1, C-2, C-7, C-8, ticket #23), the whole app on the fake server.

import 'dart:async';

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/actions.dart';
import '../../../testing/app.dart';
import '../../../testing/fakes/services/fake_api_client.dart';
import '../../../testing/models/fake_competitions.dart';
import '../../../testing/models/fake_messages.dart';
import '../../../testing/models/fake_student.dart';

void main() {
  late FakeServices services;
  late FakeStudent anu;

  setUp(() {
    services = FakeServices();
    anu = services.api.students.first;
  });

  Future<void> openCompetitions(WidgetTester tester) async {
    await pumpStudentApp(tester, services);
    await logInAsAnu(tester);
    await tester.tap(find.text('Competitions'));
    await tester.pumpAndSettle();
  }

  testWidgets('coming up and finished, each with its Slot and where it is', (tester) async {
    anu.competitions = [
      fakeCompetition(1, 'State Open 2099'),
      fakeCompetition(2, 'City Cup', daysAhead: 1, hour: 11),
      fakeCompetition(3, 'Winter Sprint', state: 'handed_in', daysAhead: -5),
      fakeCompetition(4, 'District Speed Cup', state: 'results_out', daysAhead: -10),
      fakeCompetition(5, 'Diwali Mental Maths', state: 'absent', daysAhead: -40),
    ];
    await openCompetitions(tester);
    expect(find.text('Exam time: 10:00 to 11:00 am'), findsOneWidget);
    expect(find.text('Exam time: 11:00 am to 12:00 pm'), findsOneWidget);
    expect(find.text('In 28 days'), findsOneWidget);
    expect(find.text('Tomorrow'), findsOneWidget);
    // The soonest first.
    expect(
      tester.getTopLeft(find.text('City Cup')).dy,
      lessThan(tester.getTopLeft(find.text('State Open 2099')).dy),
    );
    await tester.scrollUntilVisible(find.text('Absent'), 200);
    for (final words in ['Finished', 'Waiting for results', 'Results out', 'You missed the exam']) {
      expect(find.text(words, skipOffstage: false), findsOneWidget);
    }
  });

  testWidgets('before the exam: day, Slot, questions, minutes and by when to start', (
    tester,
  ) async {
    anu.competitions = [fakeCompetition(1, 'State Open 2099', day: '2099-01-20')];
    await openCompetitions(tester);
    await tapVisible(tester, const Key('competition-1'));
    expect(find.text('Tue 20 January 2099'), findsOneWidget);
    expect(find.text('10:00 to 11:00 am'), findsOneWidget);
    expect(find.text('100 sums · 30 minutes'), findsOneWidget);
    expect(find.text('For Level 2'), findsOneWidget);
    expect(
      find.text('Start by 10:30 am to get the full 30 minutes. The exam stops at 11:00 am.'),
      findsOneWidget,
    );
    final button = tester.widget<FilledButton>(find.byType(FilledButton));
    expect(button.onPressed, isNull);
    expect(find.text('Opens 20 Jan, 10:00 am'), findsOneWidget);
  });

  testWidgets('when the Slot opens, the page and Home change by themselves', (tester) async {
    anu.competitions = [
      fakeCompetition(1, 'State Open 2099', day: '2099-01-20', secondsToChange: 60),
    ];
    await openCompetitions(tester);
    await tapVisible(tester, const Key('competition-1'));
    expect(find.textContaining('Opens 20 Jan'), findsOneWidget);
    anu.competitions = [
      fakeCompetition(
        1,
        'State Open 2099',
        day: '2099-01-20',
        state: 'open',
        secondsToChange: 3600,
      ),
    ];
    // Without internet at that moment, it says so and asks again soon.
    services.api.offline = true;
    await tester.pump(const Duration(seconds: 61));
    await tester.pump();
    expect(find.textContaining('The exam times may have changed.'), findsOneWidget);
    services.api.offline = false;
    await tester.pump(const Duration(seconds: 31));
    await tester.pumpAndSettle();
    expect(find.textContaining('Opens 20 Jan'), findsNothing);
    expect(find.text('Your exam is open'), findsOneWidget);
    await pressBack(tester);
    await tester.pumpAndSettle();
    expect(find.text('Open now'), findsOneWidget);

    await tester.tap(find.text('Home'));
    await tester.pumpAndSettle();
    expect(
      find.text('Your exam is open until 11:00 am. Start by 10:30 am to get the full 30 minutes.'),
      findsOneWidget,
    );
    expect(find.text('No tests right now'), findsNothing);
    await tapVisible(tester, const Key('go-to-exam'));
    expect(find.text('How it works'), findsOneWidget);
    expect(find.textContaining('Start by'), findsOneWidget);

    // Too late for the full time, and a second exam opened.
    anu.competitions = [
      fakeCompetition(1, 'State Open 2099', day: '2099-01-20', state: 'open', fullTime: false),
      fakeCompetition(2, 'City Cup', day: '2099-01-20', state: 'open'),
    ];
    await pullDown(tester, find.text('How it works'));
    expect(find.textContaining('Start by'), findsNothing);
    expect(find.text('Your exam is open until 11:00 am. Then it stops.'), findsOneWidget);
    await pressBack(tester);
    await tester.pumpAndSettle();
    expect(find.byKey(const Key('go-to-exam')), findsNWidgets(2));
  });

  testWidgets('results the app cannot read: they are out, not still to come', (tester) async {
    anu.competitions = [
      {...fakeCompetition(1, 'Diwali Mental Maths', state: 'results_out'), 'result': <String>[]},
    ];
    await openCompetitions(tester);
    expect(find.text('Submitted'), findsNothing);
    await tapVisible(tester, const Key('competition-1'));
    expect(find.text('The results are out'), findsOneWidget);
    expect(find.textContaining('when the results are out'), findsNothing);
  });

  testWidgets('a missed Slot says Absent', (tester) async {
    anu.competitions = [
      fakeCompetition(1, 'Diwali Mental Maths', state: 'absent', day: '2025-11-02', hour: 16),
    ];
    await openCompetitions(tester);
    await tapVisible(tester, const Key('competition-1'));
    expect(find.text('You missed this exam'), findsOneWidget);
    expect(find.textContaining('Your exam was on 2 Nov, 4:00 to 5:00 pm.'), findsOneWidget);
  });

  testWidgets('a message about an exam opens it, unless the entry is gone', (tester) async {
    anu
      ..competitions = [fakeCompetition(7, 'State Open 2099')]
      ..messages = [
        fakeMessage(1, 'State Open: exam details', kind: 'competition', competitionId: 7),
        fakeMessage(2, 'City Cup: exam details', kind: 'competition'),
      ];
    await pumpStudentApp(tester, services);
    await logInAsAnu(tester);
    await tapVisible(tester, const Key('messages'));
    await tapVisible(tester, const Key('message-2'));
    expect(find.byKey(const Key('message-open')), findsNothing);
    await pressBack(tester);
    await tapVisible(tester, const Key('message-1'));
    await tester.tap(find.text('See the exam'));
    await tester.pumpAndSettle();
    expect(find.text('Good to know'), findsOneWidget);
  });

  testWidgets('a message about an exam that is newer than the list, offline', (tester) async {
    anu.messages = [
      fakeMessage(1, 'State Open: exam details', kind: 'competition', competitionId: 7),
    ];
    await pumpStudentApp(tester, services);
    await logInAsAnu(tester);
    await tapVisible(tester, const Key('messages'));
    await tapVisible(tester, const Key('message-1'));
    anu.competitions = [fakeCompetition(7, 'State Open 2099')];
    services.api.offline = true;
    await tester.tap(find.text('See the exam'));
    await tester.pumpAndSettle();
    expect(find.textContaining("You aren't in this competition"), findsNothing);
    services.api.offline = false;
    await tapVisible(tester, const Key('load-retry'));
    expect(find.text('Good to know'), findsOneWidget);
  });

  testWidgets('a Competition taken back while its page is open', (tester) async {
    anu.competitions = [fakeCompetition(1, 'State Open 2099', secondsToChange: 60)];
    await openCompetitions(tester);
    await tapVisible(tester, const Key('competition-1'));
    anu.competitions = [];
    await tester.pump(const Duration(seconds: 61));
    await tester.pumpAndSettle();
    expect(find.text("You aren't in this competition any more"), findsOneWidget);
  });

  testWidgets('none yet, loading, no internet and could not load', (tester) async {
    final held = services.api.on(Call.competitions).held = Completer<void>();
    services.api.on(Call.competitions).fault = Fault.broken;
    await openCompetitions(tester);
    expect(find.bySemanticsLabel('Loading'), findsOneWidget);
    held.complete();
    await tester.pumpAndSettle();
    expect(find.text("This page did not open"), findsOneWidget);
    services.api
      ..on(Call.competitions).fault = null
      ..offline = true;
    await tapVisible(tester, const Key('load-retry'));
    expect(find.text("No internet"), findsOneWidget);
    services.api.offline = false;
    await tapVisible(tester, const Key('load-retry'));
    expect(find.text('No competitions yet'), findsOneWidget);
    // Pulling down without internet keeps the list and says it may be old.
    services.api.offline = true;
    await pullDown(tester, find.text('No competitions yet'));
    expect(find.textContaining('The exam times may have changed.'), findsOneWidget);
  });
}
