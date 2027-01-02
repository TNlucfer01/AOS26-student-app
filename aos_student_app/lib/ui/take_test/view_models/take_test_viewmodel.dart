// AOS26: taking one test (T-3 to T-6, T-9 to T-11) or sitting one exam (C-4,
// C-5): the rules, one sum at a time with the timer running, handing in, and
// the marks. An exam opens on the first sum: its rules are on its own page (C-3).

import 'dart:async';
import 'dart:math';

import '../../../data/repositories/competitions/competitions_repository.dart';
import '../../../data/repositories/sittings/sitting_repository.dart';
import '../../../data/repositories/tests/tests_repository.dart';
import '../../../domain/models/app_error.dart';
import '../../../domain/models/found.dart';
import '../../../domain/models/sitting_id.dart';
import '../../../domain/models/sitting_status.dart';
import '../../../domain/models/student_tests.dart';
import '../../../utils/command.dart';
import '../../../utils/countdown.dart';
import '../../../utils/result.dart';
import '../../core/view_model.dart';
import 'sitting.dart';
import 'sitting_rules.dart';
import 'typed_answer.dart';

class TakeTestViewModel extends ViewModel {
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
         examName: switch (competitionsRepository.find(competitionId)) {
           Here(:final value) => value.name,
           Gone() || NotKnownYet() => null,
         },
       );

  TakeTestViewModel._(
    this._repository,
    int paperId, {
    this.test,
    this._examName,
    this.studentName = '',
  }) : id = _repository.idOf(paperId) {
    follow(_repository, _onRepository);
    _repository.pageOpened(_isRunning);
    if (continuing) start.execute();
  }

  final SittingRepository _repository;
  bool _isRunning() => running;

  /// Whose Sitting it is, and of what. It never changes, whoever logs in.
  final SittingId id;

  late final SittingRules rules = SittingRules.of(_repository.kind);

  final String? _examName;
  String get title => test?.name ?? _examName ?? rules.title;

  /// What the rules page tells about the test.
  final TestToTake? test;
  final String studentName;

  /// Start test. Also asks the server again when the family comes back to the
  /// app, because a phone's timer can stop while it sleeps.
  late final Command0<void> start = command(Command0<void>(_start));

  /// Save & next, or Skip when nothing is typed.
  late final Command0<void> save = command(Command0<void>(_save));
  late final Command0<void> handIn = command(Command0<void>(_handIn));
  late final Command0<void> seeMarks = command(Command0<void>(_seeMarks));

  late Sitting _sitting = Sitting(lateAnswersCount: rules.lateAnswersCount);

  /// What is on the screen now.
  Sitting get sitting => _sitting;
  TakeTestStep get step => _sitting.step;
  bool get running => _sitting.running;

  /// It opens without the rules: it was running already, or it is an exam.
  bool get continuing => !rules.rulesFirst || (test?.running ?? false);

  Countdown? _countdown;
  int get secondsLeft => _countdown?.secondsLeft ?? 0;

  SittingStatus get _status => _repository.statusOf(id);

  /// What is on this phone can't be sent right now; it is safe here (T-7).
  bool get noInternet => _status.noInternet;

  /// What became of answers that arrived too late, or null without any.
  String? get tooLate => switch (_repository.lateAnswers(id)) {
    0 => null,
    final answers => rules.tooLate(answers),
  };

  /// It moved to another phone before this one had sent all its answers.
  bool get lostAnswers => switch (_status) {
    OnOtherPhone(:final lostAnswers) => lostAnswers,
    _ => false,
  };

  /// Tells the sitting what became of its answers.
  void _onRepository() {
    switch (_status) {
      case OnOtherPhone() when step != TakeTestStep.marks && step != TakeTestStep.otherPhone:
        // It can move back, so forget what was answered here: the server knows
        // what counts (SD-11).
        _countdown?.stop();
        _sitting = Sitting.moved(lateAnswersCount: rules.lateAnswersCount);
      case HandedInHere(:final answer):
        _countdown?.stop();
        _sitting.handInArrived(answer);
      case HandedInElsewhere() when running:
        unawaited(handIn.execute()); // it only fetches the marks
      case AllSent() when _sitting.handIn == HandInState.waits:
        // The server said no while it waited: ask again, to show why.
        _sitting.handInRefused();
        unawaited(handIn.execute());
      case NotReadYet() ||
          AllSent() ||
          AnswersWait() ||
          HandInWaits() ||
          HandedInElsewhere() ||
          OnOtherPhone():
        break;
    }
    notifyListeners();
  }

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
    final from = _sitting;
    if (step != TakeTestStep.otherPhone && _status is OnOtherPhone) {
      // Found out while no test was open: tell it first.
      _onRepository();
      return const Result.ok(null);
    }
    final waited = Stopwatch()..start();
    // A phone that only woke up must not take the test back.
    final result = await _repository.start(id, takeOver: !running);
    // It ended or moved meanwhile.
    if (closed || !identical(from, _sitting) || !_sitting.canOpen) return const Result.ok(null);
    switch (result) {
      case Ok(:final value):
        // The test's time also ran while the answer was on its way.
        _countFrom(value.secondsLeft - waited.elapsed.inSeconds);
        _change(() => _sitting.open(value));
        return const Result.ok(null);
      case Failure(:final error):
        return error is TestOver ? _handIn() : Result.failure(error);
    }
  }

  void askToLeave(bool ask) => _change(() => _sitting.askToLeave(ask));

  /// Opens or closes the question before a hand-in with Skipped sums (SD-27).
  void askToHandIn(bool ask) => _change(() => _sitting.askToHandIn(ask));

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

  void _countFrom(int secondsLeft) {
    _countdown?.stop();
    _countdown = Countdown(max(0, secondsLeft), onTick: notifyListeners, onEnd: _atZero);
  }

  void _atZero() {
    if (!running || _countdown!.counted) return _timeUp();
    _asking = _askServer().whenComplete(() => _asking = null);
  }

  /// While the server is asked whether the time is really up.
  Future<void>? _asking;

  /// Only the phone's clock says the time is up. It may have been set right
  /// just now, and handing in is for good, so the server decides. When it can't
  /// be reached, the phone's clock counts.
  Future<void> _askServer() async {
    final sitting = _sitting;
    final waited = Stopwatch()..start();
    final result = await _repository.start(id, takeOver: false);
    // It was handed in or moved meanwhile.
    if (closed || !identical(sitting, _sitting) || !running) return;
    if (result case Ok(:final value)) {
      final left = value.secondsLeft - waited.elapsed.inSeconds;
      if (left > 0) return _change(() => _countFrom(left));
    }
    _change(_timeUp);
  }

  void _timeUp() {
    final handInNow = _sitting.timeRanOut();
    // The answer on its way goes first; _save() then hands in.
    if (handInNow && !save.running) handIn.execute();
  }

  Future<Result<void>> _save() async {
    final sitting = _sitting;
    final questionId = sitting.question.id;
    final answer = sitting.typed.value;
    // The phone may have just woken up, after the time ran out.
    _countdown?.check();
    await _asking;
    if (closed || !identical(sitting, _sitting)) return const Result.ok(null);
    if (step == TakeTestStep.timeUp) {
      unawaited(handIn.execute());
      return const Result.ok(null);
    }
    await _repository.saveAnswer(
      id,
      questionId: questionId,
      answer: answer,
      timeTakenMs: sitting.timeOnQuestion,
      secondsLeft: secondsLeft,
    );
    if (closed || !identical(sitting, _sitting)) return const Result.ok(null);
    if (step == TakeTestStep.timeUp) unawaited(handIn.execute());
    if (step != TakeTestStep.question) return const Result.ok(null);
    _change(() => sitting.saved(questionId, skipped: answer == null));
    return const Result.ok(null);
  }

  /// Also right when the server has already done it: it only sends the marks.
  Future<Result<void>> _handIn() async {
    final sitting = _sitting;
    _change(sitting.handInSent);
    final result = await _repository.handIn(id, secondsLeft: secondsLeft);
    if (closed || !identical(sitting, _sitting)) return const Result.ok(null);
    // When it arrived, the sitting knows that already from _onRepository().
    _change(_status is HandInWaits ? sitting.handInWaits : sitting.handInRefused);
    return result;
  }

  Future<Result<void>> _seeMarks() async {
    if (_sitting.handIn != HandInState.done) {
      if (await _handIn() case Failure(:final error)) return Result.failure(error);
    }
    if (!closed) _change(_sitting.seeMarks);
    return const Result.ok(null);
  }

  @override
  void dispose() {
    _repository.pageClosed(_isRunning);
    _countdown?.stop();
    super.dispose();
  }
}
