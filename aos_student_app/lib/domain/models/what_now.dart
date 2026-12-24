// AOS26: what a student can do with a test or an exam now. Every page asks
// here and only draws the answer, so they all agree.

import 'sitting_status.dart';
import 'student_competition.dart';
import 'student_tests.dart';

enum WhatNow {
  /// The Slot is still to come.
  notYet,
  start,

  /// Started already, and the time still runs.
  goOn,

  /// A test starts and goes on only with internet (H-5).
  startWhenOnline,
  goOnWhenOnline,

  /// Handed in without internet: it is still on this phone.
  handInWaits,

  /// The server has it; the results aren't out yet.
  handedIn,
  resultsOut,

  /// The Slot passed without a start.
  missed,

  /// A newer server says something this app doesn't know.
  unknown;

  /// It can be opened now.
  bool get canOpen => this == start || this == goOn;

  /// The student started it and it isn't handed in.
  bool get timeRuns => this == goOn || this == goOnWhenOnline;
}

/// The list may be older than the hand-in, so what waits on the phone counts
/// first.
WhatNow whatNowForTest(TestToTake test, {required SittingStatus sitting, required bool offline}) =>
    switch (test.running) {
      _ when sitting is HandInWaits => WhatNow.handInWaits,
      _ when sitting.over => WhatNow.handedIn,
      true => offline ? WhatNow.goOnWhenOnline : WhatNow.goOn,
      false => offline ? WhatNow.startWhenOnline : WhatNow.start,
    };

WhatNow whatNowForExam(StudentCompetition exam, {required SittingStatus sitting}) =>
    switch (exam.state) {
      CompetitionState.coming ||
      CompetitionState.open when sitting is HandInWaits => WhatNow.handInWaits,
      CompetitionState.coming || CompetitionState.open when sitting.over => WhatNow.handedIn,
      CompetitionState.coming => WhatNow.notYet,
      CompetitionState.open => exam.started ? WhatNow.goOn : WhatNow.start,
      CompetitionState.handedIn => WhatNow.handedIn,
      CompetitionState.resultsOut => WhatNow.resultsOut,
      CompetitionState.absent => WhatNow.missed,
      CompetitionState.unknown => WhatNow.unknown,
    };
