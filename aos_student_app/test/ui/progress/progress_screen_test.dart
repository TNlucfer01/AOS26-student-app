// AOS26: the Progress tab (P-1, P-2, P-4, ticket #21), the whole app on the
// fake server.

import 'dart:async';

import 'package:aos_student_app/ui/core/ui/level_rod.dart';
import 'package:aos_student_app/ui/progress/widgets/line_graph.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../../../testing/actions.dart';
import '../../../testing/app.dart';
import '../../../testing/fakes/services/fake_api_client.dart';
import '../../../testing/models/fake_student.dart';
import '../../../testing/models/fake_tests.dart';

void main() {
  late FakeServices services;
  late FakeStudent anu;

  setUp(() {
    services = FakeServices();
    anu = services.api.students.first;
  });

  /// The drawn tests, newest first, with an older one and a Missed one.
  void giveMarks() => anu.finished = [
    fakeFinished(14, 'Weekly 14', score: 46, day: '2026-12-18', seconds: 492),
    fakeMissed(20, 'Monthly Nov'),
    fakeFinished(13, 'Weekly 13', score: 44, day: '2026-12-11', seconds: 510),
    fakeFinished(12, 'Weekly 12', score: 41, day: '2026-12-04', seconds: 520),
    fakeFinished(11, 'Weekly 11', score: 42, day: '2026-11-27', seconds: 545),
    fakeFinished(10, 'Weekly 10', score: 40, day: '2026-11-20', seconds: 560),
    fakeFinished(9, 'Weekly 9', score: 39, day: '2026-11-13', seconds: 590),
    fakeFinished(8, 'Weekly 8', score: 50, day: '2026-11-06', seconds: 300, level: 1),
  ];

  Future<void> openProgress(WidgetTester tester) async {
    await pumpStudentApp(tester, services);
    await logInAsAnu(tester);
    await tester.tap(find.text('Progress'));
    await tester.pumpAndSettle();
  }

  List<LineGraph> graphs(WidgetTester tester) =>
      tester.widgetList<LineGraph>(find.byType(LineGraph)).toList();

  testWidgets('the graphs cover the last 6 finished tests, oldest first', (tester) async {
    giveMarks();
    await openProgress(tester);
    final [right, time, speed] = graphs(tester);
    expect(right.values, [78, 80, 84, 82, 88, 92]);
    expect(time.values, [590, 560, 545, 520, 510, 492]);
    for (final minutes in ['8 min', '9 min', '10 min']) {
      expect(find.text(minutes), findsOneWidget); // "9:00" reads as a time of day
    }
    expect(find.text('92%'), findsOneWidget);
    expect(find.text('in Weekly 14, up from 78%'), findsOneWidget);
    expect(find.text('8 min 12 sec'), findsOneWidget);
    expect(find.text('in Weekly 14, down from 9 min 50 sec'), findsOneWidget);
    expect(speed.values, [118, 112, 109, 104, 102, 98]); // tenths of a second
    expect(find.text('in Weekly 14, faster than 11.8 sec'), findsOneWidget);
    expect(find.text('The last 6 tests, Weekly 9 to Weekly 14'), findsOneWidget);
    expect(find.byKey(const Key('this-month')), findsNothing); // an older server
  });

  testWidgets('one test, all right and under a minute: still a graph', (tester) async {
    anu.finished = [fakeFinished(1, 'First test', score: 50, seconds: 45)];
    await openProgress(tester);
    expect(graphs(tester).map((g) => g.values), [
      [100],
      [45],
      [9],
    ]);
    expect(find.text('in First test'), findsNWidgets(3));
    expect(find.text('The graph grows with your next tests.'), findsOneWidget);
  });

  testWidgets('This month: what a parent wants to know, in words', (tester) async {
    giveMarks();
    anu.month = fakeMonth();
    await openProgress(tester);
    expect(find.text('December 2026'), findsOneWidget);
    expect(find.text('4 tests taken'), findsOneWidget);
    expect(find.text('1 missed'), findsOneWidget);
    expect(find.text('88% average'), findsOneWidget);
    expect(find.text('Up from 80% last month'), findsOneWidget);
    expect(find.text('Strongest: Add/sub'), findsOneWidget);
    expect(find.text('To practise: Divide'), findsOneWidget);
    expect(find.text('Moved up to Level 2'), findsOneWidget);
    expect(find.text('94% in Weekly 14'), findsOneWidget);

    // It loads again with the tests.
    anu.month = fakeMonth(taken: 5, missed: 0, lastMonthPercent: null);
    await pullDown(tester, find.text('December 2026'));
    expect(find.text('5 tests taken'), findsOneWidget);
    expect(find.text('None missed'), findsOneWidget);
    expect(find.text('No tests the month before'), findsOneWidget);

    // A paused login can't open it.
    anu
      ..loginPaused = true
      ..examToday = 1;
    await pullDown(tester, find.text('December 2026'));
    expect(find.byKey(const Key('this-month')), findsNothing);
  });

  testWidgets('a month without tests has no card', (tester) async {
    giveMarks();
    anu.month = fakeMonth(taken: 0, missed: 0);
    await openProgress(tester);
    expect(find.byKey(const Key('this-month')), findsNothing);
    expect(find.text('92%'), findsOneWidget);
  });

  testWidgets('Marks: how many tests, the average, the best, and every test', (tester) async {
    giveMarks();
    anu.papers = {8: FakePaper('Weekly 8', [])};
    await openProgress(tester);
    await tester.tap(find.text('Marks'));
    await tester.pumpAndSettle();
    expect(find.text('7'), findsOneWidget);
    expect(find.text('86.2%'), findsOneWidget); // (92+88+82+84+80+78+100) / 7 = 86.28
    expect(find.text('best'), findsOneWidget);
    expect(find.text('50/50'), findsNWidgets(2)); // the best, and in its row
    expect(find.text('18 Dec · Level 2 · 8 min 12 sec'), findsOneWidget);
    expect(find.text('Monthly Nov'), findsNothing); // Missed: no marks
    await tapVisible(tester, const Key('finished-test-8'));
    expect(find.byKey(const Key('every-question')), findsOneWidget);
  });

  testWidgets('Levels: every change with its date, and the Level now stands out', (tester) async {
    anu.levels = [
      fakeLevel(2, '2026-11-05'),
      fakeLevel(1, '2026-08-10'),
      fakeLevel(0, '2026-06-02'),
    ];
    await openProgress(tester);
    await tester.tap(find.text('Levels'));
    await tester.pumpAndSettle();
    expect(find.byType(LevelRod), findsOneWidget);
    expect(find.text('Since 5 Nov 2026'), findsOneWidget);
    expect(find.text('From 10 Aug 2026'), findsOneWidget);
    expect(find.text('Joined 2 Jun 2026'), findsOneWidget);
    expect(find.text('You are here'), findsOneWidget);
    expect(find.text('Your academy decides when you move up.'), findsOneWidget);
  });

  testWidgets('Levels: one the student moved down from is not done', (tester) async {
    anu.levels = [
      fakeLevel(2, '2026-11-05'),
      fakeLevel(3, '2026-08-10'),
      fakeLevel(1, '2026-06-02'),
    ];
    await openProgress(tester);
    await tester.tap(find.text('Levels'));
    await tester.pumpAndSettle();
    expect(find.text('From 10 Aug 2026'), findsOneWidget);
    expect(find.byIcon(Icons.check), findsOneWidget); // only Level 1
  });

  testWidgets('Levels: never changed, and no tests yet', (tester) async {
    anu.levels = [fakeLevel(2, '2026-06-02')];
    await openProgress(tester);
    await tester.tap(find.text('Levels'));
    await tester.pumpAndSettle();
    expect(find.text('Joined 2 Jun 2026'), findsOneWidget);
    expect(find.text('You are here'), findsOneWidget);
    expect(find.text('Nothing to show yet'), findsNothing);
  });

  testWidgets('a screen reader hears which part is chosen', (tester) async {
    giveMarks();
    await openProgress(tester);
    expect(
      tester.getSemantics(find.widgetWithText(TextButton, 'My graph')),
      isSemantics(label: 'My graph', isButton: true, isSelected: true),
    );
    expect(
      tester.getSemantics(find.widgetWithText(TextButton, 'Marks')),
      isSemantics(label: 'Marks', isButton: true, isSelected: false),
    );
  });

  testWidgets('no tests yet', (tester) async {
    anu.finished = [fakeMissed(20, 'Monthly Nov')];
    await openProgress(tester);
    expect(find.text('Nothing to show yet'), findsOneWidget);
    await tester.tap(find.text('Marks'));
    await tester.pumpAndSettle();
    expect(find.text('Nothing to show yet'), findsOneWidget);
  });

  testWidgets('loading, could not load, and no internet', (tester) async {
    final held = services.api.on(Call.tests).held = Completer<void>();
    services.api.on(Call.tests).fault = Fault.broken;
    await openProgress(tester);
    expect(find.bySemanticsLabel('Loading'), findsOneWidget);
    held.complete();
    await tester.pumpAndSettle();
    expect(find.text("This page did not open"), findsOneWidget);
    services.api
      ..on(Call.tests).fault = null
      ..offline = true;
    await tapVisible(tester, const Key('load-retry'));
    expect(find.text("No internet"), findsOneWidget);
    services.api.offline = false;
    giveMarks();
    await tapVisible(tester, const Key('load-retry'));
    expect(find.text('92%'), findsOneWidget);
  });
}
