// AOS26: how a test and an exam differ while the student sits one: the rules
// and what the app promises. Every page takes these sentences from here, so a
// family never reads two different promises.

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

  /// For a small phone.
  final String noInternetShort;
  final String sendInTime;

  /// Answers or a hand-in are on this phone.
  String waiting({required bool noInternet}) => noInternet
      ? 'Your answers are saved on this phone. $sendInTime'
      : 'Sending your answers now.';

  /// After an exam, on every page.
  static const resultsLater =
      'Marks and rank show on the Competitions tab when the results are out. '
      "You'll get a message.";

  /// On Time's up: the button, and what became of the answers.
  final String timeUpButton;
  final String timeUpHandedIn;
  final String timeUpNotSent;

  /// Some answers arrived after it was over: how many, and what that means.
  String tooLate(int answers) => answers == 1
      ? '1 answer arrived after the $noun was submitted, so it gets no marks.'
      : '$answers answers arrived after the $noun was submitted, so they get no marks.';

  /// On Time's up, while the hand-in is still on this phone.
  String timeUpWaits({required bool noInternet}) =>
      lateAnswersCount ? waiting(noInternet: noInternet) : timeUpHandedIn;

  static const _testInTime =
      'Connect to the internet within 10 minutes after the time ends. '
      'Answers sent later get no marks.';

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
    timeUpHandedIn: 'Your answers were submitted for you.',
    timeUpNotSent: 'Every answer you saved counts. Press See my marks to try again.',
  );

  static const _examTimeUp = 'Only answers sent before the time ended are checked.';

  /// Ranked, so late answers never count and the marks come for all at once.
  static const exam = SittingRules._(
    title: 'Exam',
    noun: 'exam',
    rulesFirst: false,
    lateAnswersCount: false,
    marksAtOnce: false,
    openButton: 'Open exam',
    openWords: 'Keep your internet on. Answers sent after the time ends get no marks.',
    leaveWords:
        'The timer keeps running. You can come back until the time ends. Answers sent after '
        'that get no marks.',
    noInternet: 'No internet. Connect again before the time ends. Answers sent later get no marks.',
    noInternetShort: 'No internet. Connect before the time ends.',
    sendInTime: 'Connect to the internet before the time ends. Answers sent later get no marks.',
    timeUpButton: 'Continue',
    timeUpHandedIn: _examTimeUp,
    timeUpNotSent: _examTimeUp,
  );
}
