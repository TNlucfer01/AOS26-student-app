// AOS26: draws the app's screens as pictures, to compare with the design
// (screen codes like L-1), and again on a small phone with very large letters.
// It compares nothing itself, but fails when something doesn't fit or a word is
// cut in two, so tool/check.ps1 runs it.
//
//   flutter test --update-goldens tool/draw_screens_test.dart
//   flutter test --update-goldens tool/draw_screens_test.dart --name Messages
//
// The pictures go to build/screens/ and build/screens/small/. Each scene starts
// with its own student and app. Add a screen to its scene when a ticket builds it.

import 'dart:async';
import 'dart:io';

import 'package:flutter/rendering.dart';
import 'package:flutter/services.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:material_ui/material_ui.dart';

import '../testing/actions.dart';
import '../testing/app.dart';
import '../testing/fakes/services/fake_api_client.dart';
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
  setUpAll(_loadFonts);
  _drawAll('build/screens', designPhone, letters: 1);
  _drawAll('build/screens/small', const Size(320, 568), letters: 2);
}

const _scenes = {
  'Log in': _logIn,
  'Home': _home,
  'Messages': _messages,
  'Profile': _profile,
  'Competitions': _competitions,
  'Exam': _exam,
  'Progress': _progress,
  'Tests': _tests,
  'Marks': _marks,
  'Skipped': _skipped,
  'No internet': _noInternet,
  'Other phone': _otherPhone,
};

void _drawAll(String folder, Size phone, {required double letters}) {
  for (final MapEntry(key: name, value: play) in _scenes.entries) {
    testWidgets('draw $name in $folder', (tester) async {
      usePhone(tester, phone, letters: letters);
      await play(_Scene(tester, folder));
    });
  }
}

/// A new app on a new fake server, with Anu's phone in the hand.
class _Scene {
  _Scene(this.tester, this._folder);

  final WidgetTester tester;
  final String _folder;
  final services = FakeServices();
  late final FakeStudent anu = services.api.students.first;

  Future<void> draw(String code) async {
    final cut = [
      for (final text in tester.renderObjectList<RenderParagraph>(find.byType(RichText)))
        // At its narrowest a text is as wide as its longest word. One that never
        // goes to a second line ends in dots instead.
        if (text.softWrap && text.getMinIntrinsicWidth(double.infinity) > text.size.width + 1)
          text.text.toPlainText(),
    ];
    expect(cut, isEmpty, reason: 'a word on $code is cut in two');
    await expectLater(find.byType(MaterialApp), matchesGoldenFile('../$_folder/$code.png'));
  }

  Future<void> logIn() async {
    await pumpStudentApp(tester, services);
    await logInAsAnu(tester);
  }

  Future<void> reopen() => reopenStudentApp(tester, services);

  Future<void> tap(String key) => tapVisible(tester, Key(key));

  Future<void> openTab(String label) async {
    await tester.tap(find.text(label).last);
    await tester.pumpAndSettle();
  }

  Future<void> back() async {
    await pressBack(tester);
    await tester.pumpAndSettle();
  }

  /// A normal week: tests to take, finished ones and messages, the first one
  /// read already.
  void giveWeek({bool firstSeen = true}) {
    final day = DateTime.utc(2026, 12, 21, 12);
    anu
      ..messages = [
        fakeMessage(
          1,
          'Weekly 15: a test for Anu',
          text:
              'Hello,\n\nSri Abacus Academy has sent Anu a test: Weekly 15 (10 minutes).\n'
              'Please take it before 25 Dec, 8:00 pm.\n\nSri Abacus Academy',
          testId: 1,
          seen: firstSeen,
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
      ]
      ..toTake = [
        fakeToTake(1, 'Weekly 15', endsIn: Duration.zero),
        fakeToTake(2, 'Holiday practice', questions: 30, minutes: 8),
      ]
      ..finished = [
        fakeFinished(3, 'Weekly 14'),
        fakeFinished(4, 'Weekly 13', score: 44, day: '2026-12-11'),
        fakeMissed(5, 'Monthly Nov'),
      ];
  }

  /// Logs in to a normal week and starts Weekly 15 with [paper].
  Future<void> takeTest(FakePaper paper) async {
    giveWeek();
    anu.papers[1] = paper;
    await logIn();
    await startTest(tester, 1);
  }
}

const FakeQuestion _add = (type: 'add_sub', numbers: [45, 12, -8, 23], answer: 72);
const FakeQuestion _add2 = (type: 'add_sub', numbers: [18, 43, -9, 27], answer: 79);
const FakeQuestion _longest = (
  type: 'add_sub',
  numbers: [45.5, -12.25, 38, 27, -19, 64, -33, 21],
  answer: 131.25,
);

Future<void> _logIn(_Scene s) async {
  final _Scene(:tester, :services, :anu) = s;
  await pumpStudentApp(tester, services);
  await s.draw('L-1');
  await logIn(tester, 'AB10042', 'not it');
  await s.draw('L-2');
  for (var i = 0; i < 4; i++) {
    await logIn(tester, 'AB10042', 'not it');
  }
  await s.draw('L-3');
  anu.wrongTries = 0;
  await logInAsAnu(tester);
  anu.archived = true;
  await s.reopen();
  await s.draw('L-4');
  anu
    ..archived = false
    ..loginPaused = true;
  await logInAsAnu(tester);
  await s.draw('L-4-paused');
  anu.loginPaused = false;
  services.loginLinks.press('an old one');
  await tester.pumpAndSettle();
  await s.draw('L-5');
}

Future<void> _home(_Scene s) async {
  final _Scene(:tester, :services, :anu) = s;
  final loading = services.api.on(Call.tests)
    ..held = Completer<void>()
    ..fault = Fault.broken;
  await s.logIn();
  await s.draw('H-6');
  loading.held!.complete();
  await tester.pumpAndSettle();
  await s.draw('H-7');
  loading.fault = null;
  await s.reopen();
  await s.draw('H-4');
  s.giveWeek(firstSeen: false);
  await s.reopen();
  await s.draw('H-1');
  s.giveWeek();
  services.api.newestVersion = '99.0.0';
  await s.reopen();
  await s.draw('H-1-new-version');
  services.api
    ..newestVersion = null
    ..offline = true;
  await s.reopen();
  await s.draw('H-5');
}

Future<void> _messages(_Scene s) async {
  final _Scene(:tester, :services, :anu) = s;
  await s.logIn();
  await s.tap('messages');
  await s.draw('M-3');
  await s.back();
  s.giveWeek(firstSeen: false);
  await s.reopen();
  await s.tap('messages');
  await s.draw('M-1');
  await s.tap('message-1');
  await s.draw('M-2');
  await s.back();
  services.alerts.press(99);
  await tester.pumpAndSettle();
  await s.draw('M-2-not-here');
  anu
    ..loginPaused = true
    ..examToday = 1;
  await s.reopen();
  await s.tap('messages');
  await s.draw('M-1-paused');
}

Future<void> _profile(_Scene s) async {
  s.giveWeek();
  await s.logIn();
  await s.tap('profile');
  await s.draw('U-1');
  await s.tap('logout');
  await s.draw('U-2');
}

Future<void> _competitions(_Scene s) async {
  final _Scene(:tester, :anu) = s;
  await s.logIn();
  await s.openTab('Competitions');
  await s.draw('C-8');
  anu.competitions = [
    fakeCompetition(1, 'State Open 2027'),
    fakeCompetition(2, 'Winter Sprint', state: 'handed_in', daysAhead: -5),
    fakeCompetition(3, 'District Speed Cup', state: 'results_out', daysAhead: -10),
    fakeCompetition(4, 'Diwali Mental Maths', state: 'absent', day: '2026-11-02', hour: 16),
    fakeCompetition(5, 'City Cup', state: 'moved_online', daysAhead: -60),
  ];
  await s.reopen();
  await s.openTab('Competitions');
  await s.draw('C-1');
  await s.tap('competition-1');
  await s.draw('C-2');
  for (final (id, code) in [(3, 'C-6'), (4, 'C-7'), (5, 'C-update')]) {
    await s.back();
    await tester.scrollUntilVisible(find.byKey(Key('competition-$id')), 200);
    await s.tap('competition-$id');
    await s.draw(code);
  }
}

Future<void> _exam(_Scene s) async {
  final _Scene(:tester, :services, :anu) = s;
  anu.competitions = [
    fakeCompetition(1, 'State Open 2027', state: 'open', daysAhead: 0, secondsToChange: 3600),
  ];
  await s.logIn();
  await s.draw('H-3');
  anu
    ..loginPaused = true
    ..examToday = 1;
  await s.reopen();
  await s.draw('H-3-paused');
  anu.loginPaused = false;
  await s.reopen();
  await s.tap('go-to-exam');
  await s.draw('C-3');
  final exam = anu.examPapers[1] = FakePaper('State Open 2027', [
    for (var i = 0; i < 4; i++) (type: 'divide', numbers: [96, 8], answer: 12),
  ], secondsLeft: 50);
  await startExam(tester);
  await press(tester, 'skip');
  await press(tester, 'skip');
  await press(tester, 'key-1');
  await press(tester, 'key-2');
  await s.draw('C-4');
  await press(tester, 'skipped');
  await s.draw('S-9');
  await press(tester, 'close-skipped');
  services.api.offline = true;
  await press(tester, 'save-next');
  await s.draw('C-4-offline');
  await pressBack(tester);
  await s.draw('C-4-leave');
  await press(tester, 'stay');
  services.api.offline = false;
  await answerSum(tester, '12');
  await s.draw('S-10');
  await tester.pump(const Duration(seconds: 50));
  await tester.pumpAndSettle();
  await s.draw('C-4-time-up');
  await press(tester, 'see-marks');
  await s.draw('C-5');
  exam.handedIn = false;
  anu.competitions = [
    fakeCompetition(1, 'State Open 2027', state: 'open', daysAhead: 0, started: true),
  ];
  await s.reopen();
  await s.tap('go-to-exam');
  await s.draw('C-3-running');
  services.api.on(Call.answer).fault = Fault.offline;
  services.api.on(Call.handIn).fault = Fault.offline;
  await startExam(tester);
  await press(tester, 'hand-in');
  await press(tester, 'hand-in-yes');
  await tester.tap(find.byKey(const Key('waiting-done')));
  await tester.pumpAndSettle();
  await s.back();
  await s.openTab('Competitions');
  await s.draw('C-1-waits');
}

Future<void> _progress(_Scene s) async {
  final _Scene(:anu) = s;
  await s.logIn();
  await s.openTab('Progress');
  await s.draw('P-4');
  s.giveWeek();
  anu.finished = [
    fakeFinished(3, 'Weekly 14'),
    fakeFinished(4, 'Weekly 13', score: 44, day: '2026-12-11', seconds: 510),
    fakeFinished(5, 'Weekly 12', score: 41, day: '2026-12-04', seconds: 520),
    fakeFinished(6, 'Weekly 11', score: 42, day: '2026-11-27', seconds: 545),
    fakeFinished(7, 'Weekly 10', score: 40, day: '2026-11-20', seconds: 560),
    fakeFinished(8, 'Weekly 9', score: 39, day: '2026-11-13', seconds: 590),
  ];
  await s.reopen();
  await s.openTab('Progress');
  await s.draw('P-1');
  anu.month = fakeMonth();
  await s.reopen();
  await s.openTab('Progress');
  await s.draw('P-5');
  await s.openTab('Marks');
  await s.draw('P-2');
  anu.levels = [fakeLevel(2, '2026-11-05'), fakeLevel(1, '2026-08-10'), fakeLevel(0, '2026-06-02')];
  await s.reopen();
  await s.openTab('Progress');
  await s.openTab('Levels');
  await s.draw('P-3');
  anu.messages = [anu.messages.last];
  await s.reopen();
  await s.tap('messages');
  await s.tap('message-4');
  await s.tap('message-open');
  await s.draw('P-3-from-a-message');
}

Future<void> _tests(_Scene s) async {
  final _Scene(:tester, :anu) = s;
  await s.logIn();
  await s.openTab('Tests');
  await s.draw('T-2');
  s.giveWeek();
  await s.reopen();
  await s.openTab('Tests');
  await s.draw('T-1');
  await s.openTab('Home');
  await s.tap('open-test-1');
  await s.draw('T-3');
  anu.papers[1] = FakePaper('Weekly 15', [
    _add,
    (type: 'multiply', numbers: [34, 7], answer: 238),
  ]);
  await press(tester, 'start-test');
  await tester.tap(find.byKey(const Key('key-7')));
  await settle(tester);
  await s.draw('T-4');
  await answerSum(tester, '2');
  await s.draw('T-5');
  await answerSum(tester, '238');
  await s.draw('T-9');
  await press(tester, 'hand-in');
  await tester.pumpAndSettle();
  await s.draw('T-11');
  anu.papers[1] = FakePaper('Weekly 15', [_longest], level: 8);
  await s.reopen();
  await startTest(tester, 1);
  await s.draw('T-6');
  anu.papers[1]!.runOut();
  await tester.pump(const Duration(seconds: 600));
  await tester.pumpAndSettle();
  await s.draw('T-10');
}

Future<void> _marks(_Scene s) async {
  s.giveWeek();
  // Sums of the design: a right, a wrong and a skipped one.
  final weekly14 = s.anu.papers[3] = FakePaper('Weekly 14', [
    _add,
    (type: 'add_sub', numbers: [26, 9, -14, 30], answer: 51),
    _longest,
  ])..answers.addAll({1: 72, 2: 41});
  weekly14.answersExpectedAt = DateTime.now();
  await s.logIn();
  await s.tap('finished-test-3');
  await s.draw('T-13');
  await s.tap('every-question');
  await s.draw('T-12');
  weekly14.answersOpen = true;
  await s.back();
  await s.tap('every-question');
  await s.draw('T-14');
  s.services.api.offline = true;
  await pullDown(s.tester, find.byKey(const Key('question-1')));
  await s.draw('T-14-offline');
}

Future<void> _skipped(_Scene s) async {
  final _Scene(:tester, :anu) = s;
  await s.takeTest(FakePaper('Weekly 15', [for (var i = 0; i < 13; i++) _add2]));
  await press(tester, 'skip');
  await s.draw('S-2');
  await press(tester, 'skipped');
  await s.draw('S-3');
  await press(tester, 'skipped-1');
  await press(tester, 'key-5');
  await s.draw('S-4');
  await press(tester, 'key-backspace');
  await press(tester, 'leave-skipped');
  for (var i = 0; i < 11; i++) {
    await press(tester, 'skip');
  }
  await press(tester, 'skipped');
  await s.draw('S-7');
  await press(tester, 'close-skipped');
  await answerSum(tester, '79');
  await s.draw('S-8');
  await press(tester, 'hand-in');
  await s.draw('S-8-submit');
  await press(tester, 'hand-in-no');
  await pressBack(tester);
  await press(tester, 'stay');
  await press(tester, 'skipped-12');
  await pressBack(tester);
  await s.draw('T-8');
  await tester.tap(find.byKey(const Key('leave')));
  await tester.pumpAndSettle();
  anu.papers[1]!
    ..skipped.remove(12)
    ..secondsLeft = 380;
  await s.reopen();
  await s.draw('H-2');
}

Future<void> _noInternet(_Scene s) async {
  final _Scene(:tester, :services) = s;
  await s.takeTest(FakePaper('Weekly 15', [_add, _add2]));
  services.api.offline = true;
  await answerSum(tester, '72');
  await s.draw('T-7');
  await answerSum(tester, '79');
  await press(tester, 'hand-in');
  await s.draw('T-7-handed-in');
  await tester.tap(find.byKey(const Key('waiting-done')));
  await tester.pumpAndSettle();
  await s.draw('T-7-home');
}

Future<void> _otherPhone(_Scene s) async {
  final _Scene(:tester, :anu) = s;
  await s.takeTest(FakePaper('Weekly 15', [_add, _add2]));
  anu.papers[1]!.phoneKey = 'other phone';
  await answerSum(tester, '72');
  await s.draw('T-10-other-phone');
  await tester.tap(find.byKey(const Key('other-phone-done')));
  await tester.pumpAndSettle();
  await s.draw('T-10-other-phone-home');
}
