// AOS26: the exam's result and its message (C-6, ticket #26), the whole app on
// the fake server.

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/actions.dart';
import '../../../testing/app.dart';
import '../../../testing/models/fake_competitions.dart';
import '../../../testing/models/fake_messages.dart';
import '../../../testing/models/fake_student.dart';

void main() {
  late FakeServices services;
  late FakeStudent anu;

  setUp(() {
    services = FakeServices();
    anu = services.api.students.first
      ..messages = [
        fakeMessage(
          7,
          'District Speed Cup results are out',
          kind: 'result',
          text:
              "Hello,\n\nThe results of District Speed Cup are out. See Anu's result in the "
              'Student app.\n\nMarkitech',
          competitionId: 4,
        ),
      ];
  });

  Future<void> openFromMessage(WidgetTester tester) async {
    await tapVisible(tester, const Key('messages'));
    await tapVisible(tester, const Key('message-7'));
    expect(find.text('Result'), findsOneWidget);
    await tapVisible(tester, const Key('message-open'));
  }

  testWidgets('the message opens the marks, time and rank in Level', (tester) async {
    // Still waiting when the app opened: the page must ask again.
    anu.competitions = [fakeCompetition(4, 'District Speed Cup', state: 'handed_in')];
    await pumpStudentApp(tester, services);
    await logInAsAnu(tester);
    anu.competitions = [
      fakeCompetition(4, 'District Speed Cup', state: 'results_out', day: '2026-12-14'),
    ];
    await openFromMessage(tester);
    for (final words in [
      'Rank 3',
      'in Level 2',
      '94/100',
      '18 min 40 sec',
      'Mon 14 December 2026',
    ]) {
      expect(find.text(words), findsOneWidget, reason: words);
    }
  });

  testWidgets('the tab shows it in one line', (tester) async {
    anu.competitions = [fakeCompetition(4, 'District Speed Cup', state: 'results_out')];
    await pumpStudentApp(tester, services);
    await logInAsAnu(tester);
    await tester.tap(find.text('Competitions'));
    await tester.pumpAndSettle();
    expect(find.text('94/100 · rank 3 in Level 2'), findsOneWidget);
  });

  testWidgets('opened without internet: it says the results may be out', (tester) async {
    anu.competitions = [fakeCompetition(4, 'District Speed Cup', state: 'handed_in')];
    await pumpStudentApp(tester, services);
    await logInAsAnu(tester);
    await tapVisible(tester, const Key('messages'));
    services.api.offline = true;
    await tapVisible(tester, const Key('message-7'));
    await tapVisible(tester, const Key('message-open'));
    expect(find.textContaining('The results may be out.'), findsOneWidget);
  });

  testWidgets('a result with something missing does not break the list', (tester) async {
    anu.competitions = [
      fakeCompetition(4, 'District Speed Cup', state: 'results_out')..['result'] = {'score': 94},
      fakeCompetition(5, 'State Open'),
    ];
    await pumpStudentApp(tester, services);
    await logInAsAnu(tester);
    await tester.tap(find.text('Competitions'));
    await tester.pumpAndSettle();
    expect(find.text('State Open'), findsOneWidget);
    await tapVisible(tester, const Key('competition-4'));
    expect(find.text('The results are out'), findsOneWidget);
  });

  testWidgets('an Absent student sees Absent, with no marks', (tester) async {
    anu.competitions = [fakeCompetition(4, 'District Speed Cup', state: 'absent')];
    await pumpStudentApp(tester, services);
    await logInAsAnu(tester);
    await openFromMessage(tester);
    expect(find.text('You missed this exam'), findsOneWidget);
    expect(find.textContaining('94'), findsNothing);
  });
}
