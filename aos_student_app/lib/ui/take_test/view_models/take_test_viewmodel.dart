// AOS26: taking one test (T-3 to T-6, T-9 to T-11) or sitting one exam (C-4,
// C-5): the rules, one sum at a time with the timer running, handing in, and
// the marks. An exam opens on the first sum: its rules are on its own page (C-3).

import 'dart:async';
import 'dart:math';

import '../../../data/repositories/competitions/competitions_repository.dart';
import '../../../data/repositories/sittings/sitting_repository.dart';
import '../../../data/repositories/tests/tests_repository.dart';
import '../../../domain/models/app_error.dart';
import '../../../domain/models/handed_in.dart';
import '../../../domain/models/sitting_status.dart';
import '../../../domain/models/student_tests.dart';
import '../../../domain/models/test_marks.dart';
import '../../../utils/command.dart';
import '../../../utils/countdown.dart';
import '../../../utils/quiet_notifier.dart';
import '../../../utils/result.dart';
import 'sitting.dart';
import 'sitting_rules.dart';
import 'typed_answer.dart';

class TakeTestViewModel extends QuietNotifier {
  TakeTestViewModel({required TestsRepository testsRepository, required int testId})
    : this._(
        testsRepository.sittings,
        testId,
        test: testsRepository.tests?.toTakeWith(testId),
        studentName: testsRepository.tests?.student.shortName ?? '',
      );

  TakeTestViewModel.exam({
    required CompetitionsRepository competitionsRepository,
    required int competitionId,
  }) : this._(
         competitionsRepository.sittings,
         competitionId,
         examName: competitionsRepository.find(competitionId)?.name,
       );

  TakeTestViewModel._(
    this._repository,
    this.testId, {
    this.test,
    this._examName,
    this.studentName = '',
  }) {
    start = Command0<void>(_start);
    save = Command0<void>(_save);
    handIn = Command0<void>(_handIn);
    seeMarks = Command0<void>(_seeMarks);
    _repository.addListener(_onRepository);
    _repository.pageOpened(_isRunning);
    if (continuing) start.execute();
  }

  final SittingRepository _repository;
  bool _isRunning() => running;

  late final SittingRules rules = SittingRules.of(_repository.kind);

  final String? _examName;
  String get title => test?.name ?? _examName ?? rules.title;

  /// The test, or the exam's Competition.
  final int testId;

  /// What the rules page tells about the test.
  final TestToTake? test;
  final String studentName;

  /// Start test. Also asks the server again when the family comes back to the
  /// app, because a phone's timer can stop while it sleeps.
  late final Command0<void> start;

  /// Save & next, or Skip when nothing is typed.
  late final Command0<void> save;
  late final Command0<void> handIn;
  late final Command0<void> seeMarks;

  Sitting _sitting = Sitting();

  /// What is on the screen now.
  Sitting get sitting => _sitting;
  TakeTestStep get step => _sitting.step;
  bool get running => _sitting.running;

  /// It opens without the rules: it was running already, or it is an exam.
  bool get continuing => !rules.rulesFirst || (test?.running ?? false);

  Countdown? _countdown;
  int get secondsLeft => _countdown?.secondsLeft ?? 0;

  /// Time is up, and the server hasn't answered the hand-in yet.
  bool get handingIn => _handedIn == null && (save.running || handIn.running);

  /// What the server said after the hand-in.
  HandedIn? _handedIn;
  bool get handedIn => _handedIn != null;
  TestMarks? get marks => _handedIn?.marks;

  /// Answers can't be sent right now; they are safe on this phone (T-7).
  bool get noInternet => switch (_status) {
    AnswersWait(:final noInternet) => noInternet,
    _ => false,
  };

  SittingStatus get _status => _repository.statusOf(testId);

  /// Handed in, but it waits on this phone for the internet.
  bool get handInWaits => _handedIn == null && _status is HandInWaits;

  /// It moved to another phone before this one had sent all its answers.
  bool get lostAnswers => switch (_status) {
    OnOtherPhone(:final lostAnswers) => lostAnswers,
    _ => false,
  };

  void _onRepository() {
    if (step != TakeTestStep.marks && _status is OnOtherPhone) {
      if (step != TakeTestStep.otherPhone) {
        // It can move back, so forget what was answered here: the server knows
        // what counts (SD-11).
        _countdown?.stop();
        _waited = false;
        _sitting = Sitting(TakeTestStep.otherPhone);
      }
      return notifyListeners();
    }
    // The server handed it in: show the marks.
    final ended = running && _status is HandedInElsewhere;
    // The hand-in that waited has arrived.
    final sent =
        _waited &&
        switch (_status) {
          HandInWaits() || AnswersWait() || NotReadYet() => false,
          AllSent() || HandedInElsewhere() || OnOtherPhone() => true,
        };
    if ((ended || sent) && !handIn.running) {
      _waited = false;
      unawaited(handIn.execute());
    }
    notifyListeners();
  }

  /// The last hand-in is waiting on the phone.
  bool _waited = false;

  /// A number key, or the point.
  void press(String key) => _type(_sitting.typed.press(key));

  void backspace() => _type(_sitting.typed.backspace());

  void _type(TypedAnswer next) {
    // While it saves, the answer on its way must stay the one on the screen.
    if (save.running) return;
    if (save.failed) save.clearResult();
    _change(() => _sitting.type(next));
  }

  /// Runs [change] on the sitting and draws it.
  void _change(void Function() change) {
    change();
    notifyListeners();
  }

  Future<Result<void>> _start() async {
    final from = step;
    if (from != TakeTestStep.otherPhone && _status is OnOtherPhone) {
      // Found out while no test was open: tell it first.
      _onRepository();
      return const Result.ok(null);
    }
    final waited = Stopwatch()..start();
    // A phone that only woke up must not take the test back.
    final result = await _repository.start(testId, takeOver: !running);
    if (closed || (step != from && step.index > TakeTestStep.last.index)) {
      return const Result.ok(null);
    }
    switch (result) {
      case Ok(:final value):
        // The test's time also ran while the answer was on its way.
        _countdown?.stop();
        _countdown = Countdown(
          max(0, value.secondsLeft - waited.elapsed.inSeconds),
          onTick: notifyListeners,
          onEnd: _timeUp,
        );
        _change(() => _sitting.open(value));
        return const Result.ok(null);
      case Failure(:final error):
        return error is TestOver ? _handIn() : Result.failure(error);
    }
  }

  void askToLeave(bool ask) => _change(() => _sitting.askToLeave(ask));

  /// The phone's back button: closes the panel that is open, or asks to leave.
  void back() => _sitting.showingSkipped ? showSkipped(false) : askToLeave(!_sitting.askingToLeave);

  /// Opens or closes the panel with the Skipped sums.
  void showSkipped(bool show) => _change(() => _sitting.showSkipped(show));

  /// Goes back to Skipped sum [number].
  void openSkipped(int number) {
    if (save.running || handIn.running || !_sitting.skippedNumbers.contains(number)) return;
    save.clearResult();
    _change(() => _sitting.openSkipped(number));
  }

  /// Leaves a Skipped sum without an answer.
  void leaveSkipped() {
    if (save.running) return;
    save.clearResult();
    _change(_sitting.leaveSkipped);
  }

  void _timeUp() {
    _sitting.step = TakeTestStep.timeUp;
    // The answer on its way goes first; _save() then hands in.
    if (!save.running) handIn.execute();
  }

  Future<Result<void>> _save() async {
    final questionId = _sitting.question.id;
    final answer = _sitting.typed.value;
    // The phone may have just woken up, after the time ran out.
    _countdown?.check();
    if (step == TakeTestStep.timeUp) {
      unawaited(handIn.execute());
      return const Result.ok(null);
    }
    await _repository.saveAnswer(
      testId: testId,
      questionId: questionId,
      answer: answer,
      timeTakenMs: _sitting.timeOnQuestion,
      secondsLeft: secondsLeft,
    );
    if (closed) return const Result.ok(null);
    if (step == TakeTestStep.timeUp) unawaited(handIn.execute());
    if (step != TakeTestStep.question) return const Result.ok(null);
    _change(() => _sitting.saved(questionId, skipped: answer == null));
    return const Result.ok(null);
  }

  /// Also right when the server has already done it: it only sends the marks.
  Future<Result<void>> _handIn() async {
    final from = step;
    final result = await _repository.handIn(testId, secondsLeft: secondsLeft);
    if (closed || (step == TakeTestStep.otherPhone && from != step)) {
      return const Result.ok(null);
    }
    switch (result) {
      case Ok(:final value):
        // An exam that waits can still come too late: the timer tells.
        if (value != null || rules.lateAnswersCount) _countdown?.stop();
        if (value == null) {
          _waited = true;
          if (step != TakeTestStep.timeUp) _sitting.step = TakeTestStep.waiting;
          notifyListeners();
          return const Result.ok(null);
        }
        _handedIn = value;
        if (value.timeUp && (running || step == TakeTestStep.waiting)) {
          _sitting.step = TakeTestStep.timeUp;
        }
        if (step != TakeTestStep.timeUp) _sitting.step = TakeTestStep.marks;
        notifyListeners();
        return const Result.ok(null);
      case Failure(:final error):
        return Result.failure(error);
    }
  }

  Future<Result<void>> _seeMarks() async {
    if (_handedIn == null) {
      if (await _handIn() case Failure(:final error)) return Result.failure(error);
    }
    if (closed || _handedIn == null) return const Result.ok(null);
    _sitting.step = TakeTestStep.marks;
    notifyListeners();
    return const Result.ok(null);
  }

  @override
  void dispose() {
    _repository.removeListener(_onRepository);
    _repository.pageClosed(_isRunning);
    _countdown?.stop();
    start.dispose();
    save.dispose();
    handIn.dispose();
    seeMarks.dispose();
    super.dispose();
  }
}
