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
import '../../../domain/models/running_test.dart';
import '../../../domain/models/student_tests.dart';
import '../../../domain/models/test_marks.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';
import 'typed_answer.dart';

enum TakeTestStep { rules, question, last, timeUp, waiting, marks, otherPhone }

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
      () async => _justMoved && _step == TakeTestStep.last ? const Result.ok(null) : _handIn(),
    );
    seeMarks = Command0<void>(_seeMarks);
    _repository.addListener(_onRepository);
    // Start test may be where the button that opened this page was.
    continuing ? start.execute() : _markMoved();
  }

  final SittingRepository _repository;

  /// Ranked: late answers don't count, and marks come later.
  bool get isExam => _repository.kind == SittingKind.exam;

  final String? _examName;
  String get title => test?.name ?? _examName ?? (isExam ? 'Exam' : 'Test');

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

  TakeTestStep _step = TakeTestStep.rules;
  TakeTestStep get step => _step;

  /// It opens without the rules: it was running already, or it is an exam.
  bool get continuing => isExam || (test?.running ?? false);

  /// A sum is open, or all are done and it is not handed in yet.
  bool get running => _step == TakeTestStep.question || _step == TakeTestStep.last;

  RunningTest? _run;
  int get questionCount => _run?.questions.length ?? 0;

  /// Level 8 has decimal sums.
  bool get hasPointKey => _run?.level == 8;

  /// Answered since Start was pressed here, so a slow answer from the server
  /// can't bring one back.
  final Set<int> _answered = {};
  int get answeredCount => _answered.length;

  /// Skipped at any time, also those answered since.
  final Set<int> _everSkipped = {};

  /// The numbers of the sums still Skipped.
  List<int> get skippedNumbers => [
    for (final (i, q) in (_run?.questions ?? const <Question>[]).indexed)
      if (_everSkipped.contains(q.id) && !_answered.contains(q.id)) i + 1,
  ];

  /// On a Skipped sum. Answering it goes back to where the student was.
  bool _goingBack = false;
  bool get goingBack => _goingBack;

  /// The sum to go back to, or null when only the last page is left.
  int? get returnNumber => _nextIndex == -1 ? null : _nextIndex + 1;

  bool _showingSkipped = false;
  bool get showingSkipped => _showingSkipped && skippedNumbers.isNotEmpty;

  int _index = 0;
  int get questionNumber => _index + 1;
  Question get question => _run!.questions[_index];

  Timer? _timer;
  int _secondsLeft = 0;
  int get secondsLeft => _secondsLeft;

  /// How long the open sum has been showing, and earlier visits to a sum that
  /// the server doesn't know about yet.
  final Stopwatch _onQuestion = Stopwatch();
  final Map<int, int> _spentMs = {};
  int get _timeOnQuestion => (_spentMs[question.id] ?? 0) + _onQuestion.elapsedMilliseconds;

  /// What is typed on each sum, so it is still there after a visit to a
  /// Skipped one.
  final Map<int, TypedAnswer> _typedOn = {};
  TypedAnswer get _typed => _typedOn[question.id] ?? const TypedAnswer();
  String get typed => _typed.text;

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
    if (_step != TakeTestStep.marks && _repository.onOtherPhone(testId)) {
      if (_step != TakeTestStep.otherPhone) _toOtherPhone();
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

  /// The test is on another phone now (SD-11). It can move back, so forget what
  /// was answered here: the server knows what counts.
  void _toOtherPhone() {
    _timer?.cancel();
    _waited = false;
    _askingToLeave = false;
    _showingSkipped = false;
    _goingBack = false;
    _answered.clear();
    _everSkipped.clear();
    _typedOn.clear();
    _spentMs.clear();
    _onQuestion
      ..stop()
      ..reset();
    _step = TakeTestStep.otherPhone;
    _markMoved();
  }

  /// The last hand-in is waiting on the phone.
  bool _waited = false;

  /// A number key, or the point.
  void press(String key) => _type(_typed.press(key));

  void backspace() => _type(_typed.backspace());

  void _type(TypedAnswer next) {
    // While it saves, the answer on its way must stay the one on the screen.
    if (save.running) return;
    _typedOn[question.id] = next;
    if (save.failed) save.clearResult();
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
    final from = _step;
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
    if (_disposed || (_step != from && _step.index > TakeTestStep.last.index)) {
      return const Result.ok(null);
    }
    switch (result) {
      case Ok(:final value):
        // The test's time also ran while the answer was on its way.
        _open(value, value.secondsLeft - waited.elapsed.inSeconds);
        return const Result.ok(null);
      case Failure(:final error):
        return _isHandedIn(error) ? _handIn() : Result.failure(error);
    }
  }

  void _open(RunningTest run, int secondsLeft) {
    // Skip is where the Start button was.
    if (_step == TakeTestStep.rules) _markMoved();
    _run = run;
    for (final q in run.questions) {
      if (q.answered) _answered.add(q.id);
      if (q.skipped) _everSkipped.add(q.id);
    }
    _startTimer(max(0, secondsLeft));
    // Still on a Skipped sum when the family comes back to the app: stay there.
    if (_goingBack && !_answered.contains(question.id)) return notifyListeners();
    _toNextQuestion();
  }

  /// Opens the first sum not answered or Skipped yet, or the last page when
  /// there is none. After a Skipped sum that is the one the student left.
  void _toNextQuestion() {
    _goingBack = false;
    // The last Skipped sum was answered: the panel must not come back later.
    _showingSkipped = showingSkipped;
    final next = _nextIndex;
    if (next == -1) {
      if (_step != TakeTestStep.last) _markMoved();
      _step = TakeTestStep.last;
      _onQuestion.stop();
    } else {
      _step = TakeTestStep.question;
      _show(next);
    }
    notifyListeners();
  }

  int get _nextIndex =>
      _run!.questions.indexWhere((q) => !_answered.contains(q.id) && !_everSkipped.contains(q.id));

  void _show(int index) {
    if (index != _index) {
      _spentMs[question.id] = _timeOnQuestion;
      _onQuestion.reset();
      _markMoved();
    }
    _index = index;
    _onQuestion.start();
  }

  /// "Leave the test?" is open (T-8).
  bool _askingToLeave = false;
  bool get askingToLeave => _askingToLeave && running;

  void askToLeave(bool ask) {
    _askingToLeave = ask;
    notifyListeners();
  }

  /// The phone's back button: closes the panel that is open, or asks to leave.
  void back() => showingSkipped ? showSkipped(false) : askToLeave(!askingToLeave);

  /// Opens or closes the panel with the Skipped sums.
  void showSkipped(bool show) {
    _showingSkipped = show;
    notifyListeners();
  }

  /// Goes back to Skipped sum [number].
  void openSkipped(int number) {
    if (save.running || handIn.running || !skippedNumbers.contains(number)) return;
    _showingSkipped = false;
    _goingBack = true;
    _step = TakeTestStep.question;
    save.clearResult();
    _show(number - 1);
    notifyListeners();
  }

  /// Leaves a Skipped sum without an answer.
  void leaveSkipped() {
    if (save.running) return;
    save.clearResult();
    _toNextQuestion();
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
    _step = TakeTestStep.timeUp;
    // The answer on its way goes first; _save() then hands in.
    if (!save.running) handIn.execute();
  }

  Future<Result<void>> _save() async {
    final id = question.id;
    final answer = _typed.value;
    if (answer == null && _justMoved) return const Result.ok(null);
    // The phone may have just woken up, after the time ran out.
    _countDown();
    if (_step == TakeTestStep.timeUp) {
      unawaited(handIn.execute());
      return const Result.ok(null);
    }
    await _repository.saveAnswer(
      testId: testId,
      questionId: id,
      answer: answer,
      timeTakenMs: _timeOnQuestion,
      secondsLeft: _secondsLeft,
    );
    if (_disposed) return const Result.ok(null);
    if (_step == TakeTestStep.timeUp) unawaited(handIn.execute());
    if (_step != TakeTestStep.question) return const Result.ok(null);
    if (answer == null) {
      _everSkipped.add(id);
      // This time is kept with the Skip, and the next visit is added to it.
      _onQuestion.reset();
      _spentMs.remove(id);
    } else {
      _answered.add(id);
    }
    _toNextQuestion();
    return const Result.ok(null);
  }

  /// Also right when the server has already done it: it only sends the marks.
  Future<Result<void>> _handIn() async {
    final from = _step;
    final result = await _repository.handIn(testId, secondsLeft: _secondsLeft);
    if (_disposed || (_step == TakeTestStep.otherPhone && from != _step)) {
      return const Result.ok(null);
    }
    switch (result) {
      case Ok(:final value):
        // An exam that waits can still come too late: the timer tells.
        if (value != null || !isExam) _timer?.cancel();
        if (value == null) {
          _waited = true;
          if (_step != TakeTestStep.timeUp) _step = TakeTestStep.waiting;
          notifyListeners();
          return const Result.ok(null);
        }
        _handedIn = value;
        if (value.timeUp && (running || _step == TakeTestStep.waiting)) _step = TakeTestStep.timeUp;
        if (_step != TakeTestStep.timeUp) _step = TakeTestStep.marks;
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
    _step = TakeTestStep.marks;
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
