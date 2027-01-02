// AOS26: families keep an old app for years. A word it doesn't know, from a
// newer server, says "update" in one place and breaks nothing else.

import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../testing/actions.dart';
import '../../testing/app.dart';
import '../../testing/models/fake_competitions.dart';
import '../../testing/models/fake_student.dart';
import '../../testing/models/fake_tests.dart';

const _update = 'Update the app to see this.';

void main() {
  late FakeServices services;
  late FakeStudent anu;

  setUp(() {
    services = FakeServices();
    anu = services.api.students.first;
  });

  Future<void> open(WidgetTester tester, [String? tab]) async {
    await pumpStudentApp(tester, services);
    await logInAsAnu(tester);
    if (tab == null) return;
    await tester.tap(find.text(tab));
    await tester.pumpAndSettle();
  }

  testWidgets('a new state of a Competition: the others still show', (tester) async {
    anu.competitions = [
      fakeCompetition(1, 'State Open 2099'),
      fakeCompetition(2, 'City Cup', state: 'moved_online'),
    ];
    await open(tester, 'Competitions');
    expect(find.text('State Open 2099'), findsOneWidget);
    expect(find.text(_update), findsOneWidget);
    await tapVisible(tester, const Key('competition-2'));
    expect(find.text(_update), findsOneWidget);
  });

  testWidgets('a new kind of sum is not drawn as another one', (tester) async {
    anu
      ..toTake = [fakeToTake(9, 'Weekly 15')]
      ..papers[9] = FakePaper('Weekly 15', [
        (type: 'square_root', numbers: [81], answer: 9),
      ]);
    await open(tester);
    await startTest(tester, 9);
    expect(find.text(_update), findsOneWidget);
    await press(tester, 'skip');
    await press(tester, 'hand-in');
    await press(tester, 'hand-in-yes');
    await tester.pumpAndSettle();
    await tapVisible(tester, const Key('every-question'));
    expect(find.text(_update), findsOneWidget);
  });

  testWidgets('no Level history', (tester) async {
    anu.levels = [];
    await open(tester, 'Progress');
    await tester.tap(find.text('Levels'));
    await tester.pumpAndSettle();
    expect(find.text('No levels yet'), findsOneWidget);
  });
}
