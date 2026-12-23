// AOS26: draws the app's screens as pictures, to compare with the design
// (screen codes like L-1), and again on a small phone with very large letters.
// It compares nothing itself, but fails when something doesn't fit, so
// tool/check.ps1 runs it.
//
//   flutter test --update-goldens tool/draw_screens_test.dart
//
// The pictures go to build/screens/ and build/screens/small/. Add a screen here
// when a ticket builds it.

import 'dart:async';
import 'dart:io';

import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../testing/actions.dart';
import '../testing/app.dart';
import '../testing/models/fake_competitions.dart';
import '../testing/models/fake_messages.dart';
import '../testing/models/fake_student.dart';
import '../testing/models/fake_tests.dart';

/// Tests draw boxes for letters unless the real fonts are loaded.
Future<void> _loadFonts() async {
  Future<ByteData> read(String path) async => ByteData.sublistView(await File(path).readAsBytes());

  final inter = FontLoader('Inter');
  for (final weight in [400, 500, 600, 700]) {
    inter.addFont(read('assets/fonts/Inter-$weight.ttf'));
  }
  await inter.load();

  final flutter = Platform.environment['FLUTTER_ROOT'];
  final icons = File('$flutter/bin/cache/artifacts/material_fonts/MaterialIcons-Regular.otf');
  await (FontLoader('MaterialIcons')..addFont(read(icons.path))).load();
}

void main() {
  // The design's phone size.
  _drawAll('build/screens', const Size(390, 844), letters: 1);
  _drawAll('build/screens/small', const Size(320, 568), letters: 2);
}

void _drawAll(String folder, Size phone, {required double letters}) {
  testWidgets('draw every screen in $folder', (tester) async {
    await tester.runAsync(_loadFonts);
    tester.view.physicalSize = phone;
    tester.view.devicePixelRatio = 1;
    tester.platformDispatcher.textScaleFactorTestValue = letters;
    addTearDown(tester.view.reset);
    addTearDown(tester.platformDispatcher.clearAllTestValues);

    Future<void> draw(String code) =>
        expectLater(find.byType(MaterialApp), matchesGoldenFile('../$folder/$code.png'));

    final services = FakeServices();
    await pumpStudentApp(tester, services);
    await draw('L-1');
    await logIn(tester, 'AB10042', 'not it');
    await draw('L-2');
    for (var i = 0; i < 4; i++) {
      await logIn(tester, 'AB10042', 'not it');
    }
    await draw('L-3');
    final anu = services.api.students.first..wrongTries = 0;
    final held = services.api.testsHeld = Completer<void>();
    services.api.testsBroken = true;
    await logInAsAnu(tester);
    await draw('H-6');
    held.complete();
    await tester.pumpAndSettle();
    await draw('H-7');
    services.api.testsBroken = false;
    await reopenStudentApp(tester, services);
    await draw('H-4');
    Future<void> openTab(String label) async {
      await tester.tap(find.text(label).last);
      await tester.pumpAndSettle();
    }

    await openTab('Tests');
    await draw('T-2');
    await tapVisible(tester, const Key('messages'));
    await draw('M-3');
    await pressBack(tester);
    await tester.pumpAndSettle();
    await openTab('Competitions');
    await draw('C-8');
    anu.competitions = [
      fakeCompetition(1, 'State Open 2027', state: 'open', daysAhead: 0, secondsToChange: 3600),
    ];
    await reopenStudentApp(tester, services);
    await draw('H-3');
    anu
      ..loginPaused = true
      ..examToday = 1;
    await reopenStudentApp(tester, services);
    await draw('H-3-paused');
    await tapVisible(tester, const Key('messages'));
    await draw('M-1-paused');
    await pressBack(tester);
    await tester.pumpAndSettle();
    anu.loginPaused = false;
    await reopenStudentApp(tester, services);
    await tapVisible(tester, const Key('go-to-exam'));
    await draw('C-3');
    final exam = anu.examPapers[1] = FakePaper('State Open 2027', [
      for (var i = 0; i < 4; i++) (type: 'divide', numbers: [96, 8], answer: 12),
    ], secondsLeft: 50);
    await press(tester, 'start-exam');
    await tester.pump(const Duration(milliseconds: 500));
    await press(tester, 'skip');
    await press(tester, 'skip');
    await press(tester, 'key-1');
    await press(tester, 'key-2');
    await draw('C-4');
    await press(tester, 'skipped');
    await draw('S-9');
    await press(tester, 'close-skipped');
    services.api.offline = true;
    await press(tester, 'save-next');
    await draw('C-4-offline');
    await pressBack(tester);
    await draw('C-4-leave');
    await press(tester, 'stay');
    services.api.offline = false;
    await answerSum(tester, '12');
    await draw('S-10');
    await tester.pump(const Duration(seconds: 50));
    await tester.pumpAndSettle();
    await draw('C-4-time-up');
    await press(tester, 'see-marks');
    await draw('C-5');
    exam.handedIn = false;
    anu.competitions = [
      fakeCompetition(1, 'State Open 2027', state: 'open', daysAhead: 0, started: true),
    ];
    await reopenStudentApp(tester, services);
    await tapVisible(tester, const Key('go-to-exam'));
    await draw('C-3-running');
    anu.competitions = [
      fakeCompetition(1, 'State Open 2027'),
      fakeCompetition(2, 'Winter Sprint', state: 'handed_in', daysAhead: -5),
      fakeCompetition(3, 'District Speed Cup', state: 'results_out', daysAhead: -10),
      fakeCompetition(4, 'Diwali Mental Maths', state: 'absent', day: '2026-11-02', hour: 16),
    ];
    await reopenStudentApp(tester, services);
    await openTab('Competitions');
    await draw('C-1');
    await tapVisible(tester, const Key('competition-1'));
    await draw('C-2');
    await pressBack(tester);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.byKey(const Key('competition-3')), 200);
    await tapVisible(tester, const Key('competition-3'));
    await draw('C-6');
    await pressBack(tester);
    await tester.pumpAndSettle();
    await tester.scrollUntilVisible(find.byKey(const Key('competition-4')), 200);
    await tapVisible(tester, const Key('competition-4'));
    await draw('C-7');
    await pressBack(tester);
    await tester.pumpAndSettle();
    await openTab('Progress');
    await draw('P-4');
    final day = DateTime.utc(2026, 12, 21, 12);
    anu.messages = [
      fakeMessage(
        1,
        'Weekly 15: a test for Anu',
        text:
            'Hello,\n\nSri Abacus Academy has sent Anu a test: Weekly 15 (10 minutes).\n'
            'Please take it before 25 Dec, 8:00 pm.\n\nSri Abacus Academy',
        testId: 1,
      ),
      fakeMessage(2, 'Reminder: Weekly 15 for Anu', kind: 'reminder', testId: 1),
      fakeMessage(3, 'State Open 2027', kind: 'competition', sentAt: day, seen: true),
      fakeMessage(
        5,
        'District Speed Cup results are out',
        kind: 'result',
        text: "Hello,\n\nThe results of District Speed Cup are out. See Anu's result in the Student app.\n\nMarkitech",
        sentAt: day,
        seen: true,
        competitionId: 3,
      ),
      fakeMessage(4, 'Moved up to Level 2', kind: 'level', sentAt: day, seen: true),
    ];
    anu
      ..toTake = [
        fakeToTake(1, 'Weekly 15', endsIn: Duration.zero),
        fakeToTake(2, 'Holiday practice', questions: 30, minutes: 8),
      ]
      ..finished = [
        fakeFinished(3, 'Weekly 14'),
        fakeFinished(4, 'Weekly 13', score: 44, day: '2026-12-11'),
        fakeMissed(5, 'Monthly Nov'),
      ];
    await reopenStudentApp(tester, services);
    await draw('H-1');
    await tapVisible(tester, const Key('messages'));
    await draw('M-1');
    await tapVisible(tester, const Key('message-1'));
    await draw('M-2');
    await pressBack(tester);
    await tester.pumpAndSettle();
    services.alerts.press(99);
    await tester.pumpAndSettle();
    await draw('M-2-not-here');
    await pressBack(tester);
    await tester.pumpAndSettle();
    await pressBack(tester);
    await tester.pumpAndSettle();
    await tapVisible(tester, const Key('profile'));
    await draw('U-1');
    await tapVisible(tester, const Key('logout'));
    await draw('U-2');
    await tapVisible(tester, const Key('stay-logged-in'));
    await pressBack(tester);
    await tester.pumpAndSettle();
    services.api.newestVersion = '99.0.0';
    await reopenStudentApp(tester, services);
    await draw('H-1-new-version');
    services.api.newestVersion = null;
    await reopenStudentApp(tester, services);
    await openTab('Tests');
    await draw('T-1');
    final finished = anu.finished;
    anu.finished = [
      fakeFinished(3, 'Weekly 14'),
      fakeFinished(4, 'Weekly 13', score: 44, day: '2026-12-11', seconds: 510),
      fakeFinished(5, 'Weekly 12', score: 41, day: '2026-12-04', seconds: 520),
      fakeFinished(6, 'Weekly 11', score: 42, day: '2026-11-27', seconds: 545),
      fakeFinished(7, 'Weekly 10', score: 40, day: '2026-11-20', seconds: 560),
      fakeFinished(8, 'Weekly 9', score: 39, day: '2026-11-13', seconds: 590),
    ];
    await reopenStudentApp(tester, services);
    await openTab('Progress');
    await draw('P-1');
    await openTab('Marks');
    await draw('P-2');
    anu.levels = [
      fakeLevel(2, '2026-11-05'),
      fakeLevel(1, '2026-08-10'),
      fakeLevel(0, '2026-06-02'),
    ];
    await reopenStudentApp(tester, services);
    await openTab('Progress');
    await openTab('Levels');
    await draw('P-3');
    final messages = anu.messages;
    anu.messages = [messages.last];
    await reopenStudentApp(tester, services);
    await tapVisible(tester, const Key('messages'));
    await tapVisible(tester, const Key('message-4'));
    await tapVisible(tester, const Key('message-open'));
    await draw('P-3-from-a-message');
    anu.messages = messages;
    anu.finished = finished;
    Future<void> takeTest(FakePaper paper) async {
      anu.papers[1] = paper;
      await reopenStudentApp(tester, services);
      await startTest(tester, 1);
    }

    await takeTest(
      FakePaper('Weekly 15', [
        (type: 'add_sub', numbers: [45, 12, -8, 23], answer: 72),
        (type: 'multiply', numbers: [34, 7], answer: 238),
      ]),
    );
    await tester.tap(find.byKey(const Key('key-7')));
    await settle(tester);
    await draw('T-4');
    await answerSum(tester, '2');
    await draw('T-5');
    await answerSum(tester, '238');
    await draw('T-9');
    await press(tester, 'hand-in');
    await tester.pumpAndSettle();
    await draw('T-11');
    // Sums of the design: a right, a wrong and a skipped one.
    final weekly14 = anu.papers[3] = FakePaper('Weekly 14', [
      (type: 'add_sub', numbers: [45, 12, -8, 23], answer: 72),
      (type: 'add_sub', numbers: [26, 9, -14, 30], answer: 51),
      (type: 'add_sub', numbers: [45.5, -12.25, 38, 27, -19, 64, -33, 21], answer: 131.25),
    ])..answers.addAll({1: 72, 2: 41});
    weekly14.answersExpectedAt = DateTime.now();
    await reopenStudentApp(tester, services);
    await tapVisible(tester, const Key('finished-test-3'));
    await draw('T-13');
    await tapVisible(tester, const Key('every-question'));
    await draw('T-12');
    weekly14.answersOpen = true;
    await pressBack(tester);
    await tester.pumpAndSettle();
    await tapVisible(tester, const Key('every-question'));
    await draw('T-14');
    await takeTest(
      FakePaper('Weekly 15', [
        for (var i = 0; i < 13; i++) (type: 'add_sub', numbers: [18, 43, -9, 27], answer: 79),
      ]),
    );
    await press(tester, 'skip');
    await draw('S-2');
    await press(tester, 'skipped');
    await draw('S-3');
    await press(tester, 'skipped-1');
    await press(tester, 'key-5');
    await draw('S-4');
    await press(tester, 'key-backspace');
    await press(tester, 'leave-skipped');
    for (var i = 0; i < 11; i++) {
      await press(tester, 'skip');
    }
    await press(tester, 'skipped');
    await draw('S-7');
    await press(tester, 'close-skipped');
    await answerSum(tester, '79');
    await draw('S-8');
    await pressBack(tester);
    await press(tester, 'stay');
    await press(tester, 'skipped-12');
    await pressBack(tester);
    await draw('T-8');
    await tester.tap(find.byKey(const Key('leave')));
    await tester.pumpAndSettle();
    anu.papers[1]!
      ..skipped.remove(12)
      ..secondsLeft = 380;
    await reopenStudentApp(tester, services);
    await draw('H-2');
    await takeTest(
      FakePaper('Weekly 15', [
        (type: 'add_sub', numbers: [45, 12, -8, 23], answer: 72),
        (type: 'add_sub', numbers: [18, 43, -9, 27], answer: 79),
      ]),
    );
    services.api.offline = true;
    await answerSum(tester, '72');
    await draw('T-7');
    await answerSum(tester, '79');
    await press(tester, 'hand-in');
    await draw('T-7-handed-in');
    await tester.tap(find.byKey(const Key('waiting-done')));
    await tester.pumpAndSettle();
    await draw('T-7-home');
    services.api.offline = false;
    services.unsent.texts.clear(); // the next paper has the same id
    await takeTest(
      FakePaper('Weekly 15', [
        (type: 'add_sub', numbers: [45, 12, -8, 23], answer: 72),
        (type: 'add_sub', numbers: [18, 43, -9, 27], answer: 79),
      ]),
    );
    anu.papers[1]!.phoneKey = 'other phone';
    await answerSum(tester, '72');
    await draw('T-10-other-phone');
    await tester.tap(find.byKey(const Key('other-phone-done')));
    await tester.pumpAndSettle();
    await draw('T-10-other-phone-home');
    final level8 = FakePaper('Weekly 15', [
      (type: 'add_sub', numbers: [45.5, -12.25, 38, 27, -19, 64, -33, 21], answer: 131.25),
    ], level: 8)..timeUp = true;
    await takeTest(level8);
    await draw('T-6');
    await tester.pump(const Duration(seconds: 600));
    await tester.pumpAndSettle();
    await draw('T-10');
    anu.papers.clear();
    await reopenStudentApp(tester, services);
    await tapVisible(tester, const Key('open-test-1'));
    await draw('T-3');
    services.api.offline = true;
    await reopenStudentApp(tester, services);
    await draw('H-5');
    services.api.offline = false;
    anu.archived = true;
    await reopenStudentApp(tester, services);
    await draw('L-4');
    anu
      ..archived = false
      ..loginPaused = true
      ..papers.clear();
    await logInAsAnu(tester);
    await draw('L-4-paused');
  });
}
