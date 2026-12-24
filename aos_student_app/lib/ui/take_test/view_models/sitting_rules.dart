// AOS26: how a test and an exam differ while the student sits one: the rules
// and the words. Pages ask here, never which of the two it is.

import '../../../domain/models/running_test.dart';

class SittingRules {
  const SittingRules._({
    required this.title,
    required this.noun,
    required this.rulesFirst,
    required this.lateAnswersCount,
    required this.marksAtOnce,
    required this.openButton,
    required this.openWords,
    required this.leaveWords,
    required this.noInternet,
    required this.noInternetShort,
    required this.sendInTime,
    required this.timeUpButton,
    required this.timeUpHandedIn,
    required this.timeUpWaits,
    required this.timeUpNotSent,
  });

  static SittingRules of(SittingKind kind) => switch (kind) {
    SittingKind.test => test,
    SittingKind.exam => exam,
  };

  /// When its own name isn't known.
  final String title;

  /// In a sentence.
  final String noun;

  /// It opens on the rules page. An exam's rules are on its own page (C-3).
  final bool rulesFirst;

  /// Answers given in time still count when they arrive a little late (SD-6).
  final bool lateAnswersCount;

  /// The marks show after the hand-in, not when results are released.
  final bool marksAtOnce;

  final String openButton;
  final String openWords;
  final String leaveWords;
  final String noInternet;

  /// One line, for a small phone.
  final String noInternetShort;
  final String sendInTime;

  /// On Time's up: the button, and what became of the answers.
  final String timeUpButton;
  final String timeUpHandedIn;
  final String timeUpWaits;
  final String timeUpNotSent;

  static const _testInTime =
      'Get back online within 10 minutes after the time ends, so your answers count.';

  static const test = SittingRules._(
    title: 'Test',
    noun: 'test',
    rulesFirst: true,
    lateAnswersCount: true,
    marksAtOnce: true,
    openButton: 'Continue test',
    openWords: 'Your answers are saved. The timer keeps running.',
    leaveWords:
        'The timer keeps running. Your answers are saved, and you can come back until the '
        'time ends.',
    noInternet: 'No internet. Keep going, your answers are saved on this phone.',
    noInternetShort: 'No internet. Keep going.',
    sendInTime: _testInTime,
    timeUpButton: 'See my marks',
    timeUpHandedIn: 'Your answers were handed in for you.',
    timeUpWaits: 'Your answers will be sent when the internet is back. $_testInTime',
    timeUpNotSent: 'Every answer you saved counts. Press See my marks to try again.',
  );

  static const _examTimeUp = 'Every answer that reached us in time counts.';

  /// Ranked, so late answers never count and the marks come for all at once.
  static const exam = SittingRules._(
    title: 'Exam',
    noun: 'exam',
    rulesFirst: false,
    lateAnswersCount: false,
    marksAtOnce: false,
    openButton: 'Open exam',
    openWords: 'Stay online. Only answers that reach us before the time ends count.',
    leaveWords:
        'The timer keeps running, and you can come back until the time ends. Answers count '
        'only if they reach us before that.',
    noInternet:
        'No internet. Get back online: answers count only if they reach us before the '
        'time ends.',
    noInternetShort: 'No internet. Get back online.',
    sendInTime: 'Get back online before the time ends, so your answers count.',
    timeUpButton: 'Continue',
    timeUpHandedIn: _examTimeUp,
    timeUpWaits: _examTimeUp,
    timeUpNotSent: _examTimeUp,
  );
}
