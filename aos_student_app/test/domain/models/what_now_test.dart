// AOS26: what a student can do, for every state of a test and an exam.

import 'package:aos_student_app/domain/models/sitting_status.dart';
import 'package:aos_student_app/domain/models/student_competition.dart';
import 'package:aos_student_app/domain/models/student_tests.dart';
import 'package:aos_student_app/domain/models/what_now.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../testing/models/fake_competitions.dart';
import '../../../testing/models/fake_tests.dart';

void main() {
  test('a test', () {
    WhatNow now({bool running = false, bool offline = false, bool handIn = false}) =>
        whatNowForTest(
          TestToTake.fromJson({...fakeToTake(1, 'Weekly 15'), if (running) 'secondsLeft': 60}),
          sitting: handIn ? const HandInWaits(noInternet: true) : const AllSent(),
          offline: offline,
        );
    expect(now(), WhatNow.start);
    expect(now(running: true), WhatNow.goOn);
    expect(now(offline: true), WhatNow.startWhenOnline);
    expect(now(running: true, offline: true), WhatNow.goOnWhenOnline);
    expect(now(handIn: true, offline: true), WhatNow.handInWaits);
  });

  test('an exam', () {
    WhatNow now(String state, {bool started = false, SittingStatus sitting = const AllSent()}) =>
        whatNowForExam(
          StudentCompetition.fromJson(
            fakeCompetition(1, 'State Open 2027', state: state, started: started),
          ),
          sitting: sitting,
        );
    expect(now('coming'), WhatNow.notYet);
    expect(now('open'), WhatNow.start);
    expect(now('open', started: true), WhatNow.goOn);
    expect(now('open', sitting: const HandInWaits(noInternet: true)), WhatNow.handInWaits);
    expect(now('open', sitting: const AnswersWait(noInternet: true)), WhatNow.start);
    expect(now('handed_in'), WhatNow.handedIn);
    expect(now('results_out', sitting: const HandInWaits(noInternet: true)), WhatNow.resultsOut);
    expect(now('absent'), WhatNow.missed);
  });
}
