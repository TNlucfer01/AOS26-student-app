// AOS26: taking one test (T-3 to T-6, T-9 to T-11) or sitting one exam (C-4,
// C-5): the rules, one sum at a time with the timer running, handing in, and
// the marks. An exam opens on the first sum: its rules are on its own page (C-3).

import 'dart:async';
import 'dart:math';

import 'package:flutter/foundation.dart';

import '../../../data/repositories/competitions/competitions_repository.dart';
import '../../../data/repositories/sittings/sitting_repository.dart';
import '../../../data/repositories/tests/tests_repository.dart';
import '../../../data/services/api/api_exception.dart';
import '../../../domain/models/handed_in.dart';
import '../../../domain/models/student_tests.dart';
import '../../../domain/models/test_marks.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';
import 'sitting.dart';
import 'sitting_rules.dart';
import 'typed_answer.dart';

class TakeTestViewModel extends ChangeNotifier {
  TakeTestViewModel({
    required TestsRepository testsRepository,
    required int testId,
    DateTime Function() now = DateTime.now,
  }) : this._(
         testsRepository,
         testId,
         now,
         test: testsRepository.tests?.toTake.where((t) => t.id == testId).firstOrNull,
         studentName: testsRepository.tests?.student.shortName ?? '',
       );

  TakeTestViewModel.exam({
    required CompetitionsRepository competitionsRepository,
    required int competitionId,
  }) : this._(
         competitionsRepository,
         competitionId,
         DateTime.now,
         examName: competitionsRepository.competitions
             ?.where((c) => c.id == competitionId)
             .firstOrNull
             ?.name,
       );

  TakeTestViewModel._(
    this._repository,
    this.testId,
    this._now, {
    this.test,
    this._examName,
    this.studentName = '',
  }) {
    start = Command0<void>(_start);
    save = Command0<void>(_save);
    handIn = Command0<void>(
      () async => _justMoved && step == TakeTestStep.last ? const Result.ok(null) : _handIn(),
    );
    seeMarks = Command0<void>(_seeMarks);
    _repository.addListener(_onRepository);
    // Start test may be where the button that opened this page was.
    continuing ? start.execute() : _markMoved();
  }

  final SittingRepository _repository;

  late final SittingRules rules = SittingRules.of(_repository.kind);

  final String? _examName;
  String get title => test?.name ?? _examName ?? rules.title;

  /// The phone's clock; tests pass their own.
  final DateTime Function() _now;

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

  Timer? _timer;
  int _secondsLeft = 0;
  int get secondsLeft => _secondsLeft;

  /// Time is up, and the server hasn't answered the hand-in yet.
  bool get handingIn => _handedIn == null && (save.running || handIn.running);

  /// What the server said after the hand-in.
  HandedIn? _handedIn;
  bool get handedIn => _handedIn != null;
  TestMarks? get marks => _handedIn?.marks;

  /// Answers can't be sent right now; they are safe on this phone (T-7).
  bool get noInternet => _repository.noInternetForAnswers;

  /// Handed in, but it waits on this phone for the internet.
  bool get handInWaits => _handedIn == null && _repository.handInWaits(testId);

  /// It moved to another phone before this one had sent all its answers.
  bool get lostAnswers => _repository.lostAnswers(testId);

  void _onRepository() {
    if (step != TakeTestStep.marks && _repository.onOtherPhone(testId)) {
      if (step != TakeTestStep.otherPhone) {
        // It can move back, so forget what was answered here: the server knows
        // what counts (SD-11).
        _timer?.cancel();
        _waited = false;
        _sitting = Sitting(TakeTestStep.otherPhone);
        _markMoved();
      }
      return notifyListeners();
    }
    // The server handed it in: show the marks.
    final ended = running && _repository.wasHandedInElsewhere(testId);
    // The hand-in that waited has arrived.
    final sent = _waited && !_repository.hasUnsent(testId);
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

  /// Runs [change] on the sitting. When another page or sum shows after it, a
  /// double tap must not reach that one's button.
  void _change(void Function() change) {
    final before = (step, _sitting.questionNumber);
    change();
    if (before != (step, _sitting.questionNumber)) _markMoved();
    notifyListeners();
  }

  /// The page (not the test) changed a moment ago. The second tap of a double tap would land
  /// on the new page's button, which can be Skip or Hand in: it does nothing.
  bool get _justMoved => _moved?.isActive ?? false;
  Timer? _moved;

  void _markMoved() {
    _moved?.cancel();
    _moved = Timer(const Duration(milliseconds: 400), () {});
  }

  Future<Result<void>> _start() async {
    final from = step;
    if (from == TakeTestStep.rules && !continuing && _justMoved) return const Result.ok(null);
    if (from == TakeTestStep.otherPhone) {
      if (_justMoved) return const Result.ok(null);
    } else if (_repository.onOtherPhone(testId)) {
      // Found out while no test was open: tell it first.
      _onRepository();
      return const Result.ok(null);
    }
    final waited = Stopwatch()..start();
    // A phone that only woke up must not take the test back.
    final result = await _repository.start(testId, takeOver: !running);
    if (_disposed || (step != from && step.index > TakeTestStep.last.index)) {
      return const Result.ok(null);
    }
    switch (result) {
      case Ok(:final value):
        // The test's time also ran while the answer was on its way.
        _startTimer(max(0, value.secondsLeft - waited.elapsed.inSeconds));
        _change(() => _sitting.open(value));
        return const Result.ok(null);
      case Failure(:final error):
        return _isHandedIn(error) ? _handIn() : Result.failure(error);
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

  void _startTimer(int seconds) {
    _timer?.cancel();
    _secondsLeft = seconds;
    final startedAt = _now();
    _timer = Timer.periodic(const Duration(seconds: 1), (_) => _countDown());
    // The timer stops while the phone sleeps and the phone's clock doesn't, so
    // the one that says more counts. Sleeping must not give extra time.
    _elapsed = () => max(_timer!.tick, _now().difference(startedAt).inSeconds);
    _timerStart = seconds;
  }

  int _timerStart = 0;
  int Function() _elapsed = () => 0;

  void _countDown() {
    _secondsLeft = max(0, _timerStart - _elapsed());
    if (_secondsLeft == 0) _timeUp();
    notifyListeners();
  }

  void _timeUp() {
    _timer?.cancel();
    _sitting.step = TakeTestStep.timeUp;
    // The answer on its way goes first; _save() then hands in.
    if (!save.running) handIn.execute();
  }

  Future<Result<void>> _save() async {
    final questionId = _sitting.question.id;
    final answer = _sitting.typed.value;
    if (answer == null && _justMoved) return const Result.ok(null);
    // The phone may have just woken up, after the time ran out.
    _countDown();
    if (step == TakeTestStep.timeUp) {
      unawaited(handIn.execute());
      return const Result.ok(null);
    }
    await _repository.saveAnswer(
      testId: testId,
      questionId: questionId,
      answer: answer,
      timeTakenMs: _sitting.timeOnQuestion,
      secondsLeft: _secondsLeft,
    );
    if (_disposed) return const Result.ok(null);
    if (step == TakeTestStep.timeUp) unawaited(handIn.execute());
    if (step != TakeTestStep.question) return const Result.ok(null);
    _change(() => _sitting.saved(questionId, skipped: answer == null));
    return const Result.ok(null);
  }

  /// Also right when the server has already done it: it only sends the marks.
  Future<Result<void>> _handIn() async {
    final from = step;
    final result = await _repository.handIn(testId, secondsLeft: _secondsLeft);
    if (_disposed || (step == TakeTestStep.otherPhone && from != step)) {
      return const Result.ok(null);
    }
    switch (result) {
      case Ok(:final value):
        // An exam that waits can still come too late: the timer tells.
        if (value != null || rules.lateAnswersCount) _timer?.cancel();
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
    if (_disposed || _handedIn == null) return const Result.ok(null);
    _sitting.step = TakeTestStep.marks;
    notifyListeners();
    return const Result.ok(null);
  }

  static bool _isHandedIn(Exception error) => error is ApiException && error.isHandedIn;

  bool _disposed = false;

  @override
  void dispose() {
    _disposed = true;
    _repository.removeListener(_onRepository);
    _timer?.cancel();
    _moved?.cancel();
    start.dispose();
    save.dispose();
    handIn.dispose();
    seeMarks.dispose();
    super.dispose();
  }
}
