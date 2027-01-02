// AOS26: one Sitting: which page and sum show, what is typed, answered and
// Skipped, the time on each sum, and how it ends. It knows no server and no
// timer: the view model tells it what happened, and it decides the page. When
// it moves to another phone, a new one takes this one's place.

import '../../../domain/models/handed_in.dart';
import '../../../domain/models/running_test.dart';
import 'typed_answer.dart';

enum TakeTestStep { rules, question, last, timeUp, waiting, marks, otherPhone }

/// How far handing in is.
enum HandInState {
  notYet,

  /// The server hasn't answered yet.
  sending,

  /// Still on this phone; it is sent by itself.
  waits,

  /// The server said no.
  refused,
  done,
}

class Sitting {
  /// With [lateAnswersCount] a hand-in that waits can still arrive after the
  /// time is up (SD-6).
  Sitting({required this._lateAnswersCount}) : _step = TakeTestStep.rules;

  /// It is on another phone now.
  Sitting.moved({required this._lateAnswersCount}) : _step = TakeTestStep.otherPhone;

  final bool _lateAnswersCount;

  TakeTestStep get step => _step;
  TakeTestStep _step;

  HandInState get handIn => _handIn;
  HandInState _handIn = HandInState.notYet;

  /// What the server said after the hand-in.
  HandedIn? get handedIn => _handedIn;
  HandedIn? _handedIn;

  /// The server may still give the paper. Not once the sitting has ended.
  bool get canOpen => switch (step) {
    TakeTestStep.rules ||
    TakeTestStep.question ||
    TakeTestStep.last ||
    TakeTestStep.otherPhone => true,
    TakeTestStep.timeUp || TakeTestStep.waiting || TakeTestStep.marks => false,
  };

  /// The time ran out. True when it must be handed in now.
  bool timeRanOut() {
    if (_handIn == HandInState.done) return false;
    final waits = _handIn == HandInState.waits;
    if (waits && _lateAnswersCount) return false;
    _step = TakeTestStep.timeUp;
    if (!waits) _handIn = HandInState.sending;
    return !waits;
  }

  /// The hand-in is on its way.
  void handInSent() {
    if (_handIn != HandInState.done) _handIn = HandInState.sending;
  }

  /// It couldn't be sent, and stays on this phone.
  void handInWaits() {
    if (_handIn == HandInState.done) return;
    _handIn = HandInState.waits;
    if (step != TakeTestStep.timeUp) _step = TakeTestStep.waiting;
  }

  /// The server said no. A student who was waiting can press Hand in again.
  void handInRefused() {
    if (_handIn == HandInState.done) return;
    _handIn = HandInState.refused;
    if (step == TakeTestStep.waiting) _step = TakeTestStep.last;
  }

  /// The server has it, now or after a wait.
  void handInArrived(HandedIn answer) {
    if (_handIn == HandInState.done) return;
    final byTheClock = answer.timeUp && (running || step == TakeTestStep.waiting);
    _handIn = HandInState.done;
    _handedIn = answer;
    if (step == TakeTestStep.timeUp) return;
    _step = byTheClock ? TakeTestStep.timeUp : TakeTestStep.marks;
  }

  /// From Time's up to the marks, when they are here.
  void seeMarks() {
    if (_handIn == HandInState.done) _step = TakeTestStep.marks;
  }

  /// A sum is open, or all are done and it is not handed in yet.
  bool get running => step == TakeTestStep.question || step == TakeTestStep.last;

  RunningTest? _run;
  List<Question> get _questions => _run?.questions ?? const [];
  int get questionCount => _questions.length;

  /// Level 8 has decimal sums.
  bool get hasPointKey => _run?.level == 8;

  int _index = 0;
  int get questionNumber => _index + 1;
  Question get question => _questions[_index];

  /// Answered since Start was pressed here, so a slow answer from the server
  /// can't bring one back.
  final Set<int> _answered = {};
  int get answeredCount => _answered.length;

  /// Skipped at any time, also those answered since.
  final Set<int> _everSkipped = {};

  /// The numbers of the sums still Skipped.
  List<int> get skippedNumbers => [
    for (final (i, q) in _questions.indexed)
      if (_everSkipped.contains(q.id) && !_answered.contains(q.id)) i + 1,
  ];

  /// On a Skipped sum. Answering it goes back to where the student was.
  bool get goingBack => _goingBack;
  bool _goingBack = false;

  /// The sum to go back to, or null when only the last page is left.
  int? get returnNumber => _nextIndex == -1 ? null : _nextIndex + 1;

  int get _nextIndex =>
      _questions.indexWhere((q) => !_answered.contains(q.id) && !_everSkipped.contains(q.id));

  /// The panel with the Skipped sums is open.
  bool get showingSkipped => _showingSkipped && skippedNumbers.isNotEmpty;
  bool _showingSkipped = false;

  void showSkipped(bool show) => _showingSkipped = show;

  /// "Leave the test?" is open (T-8).
  bool get askingToLeave => _askingToLeave && running;
  bool _askingToLeave = false;

  void askToLeave(bool ask) => _askingToLeave = ask;

  /// "Submit with 3 sums skipped?" is open (SD-27). It closes when the time is up.
  bool get askingToHandIn =>
      _askingToHandIn && step == TakeTestStep.last && skippedNumbers.isNotEmpty;
  bool _askingToHandIn = false;

  void askToHandIn(bool ask) => _askingToHandIn = ask;

  /// How long the open sum has been showing, and earlier visits to a sum that
  /// the server doesn't know about yet.
  final Stopwatch _onQuestion = Stopwatch();
  final Map<int, int> _spentMs = {};
  int get timeOnQuestion => (_spentMs[question.id] ?? 0) + _onQuestion.elapsedMilliseconds;

  /// What is typed on each sum, so it is still there after a visit to a
  /// Skipped one.
  final Map<int, TypedAnswer> _typedOn = {};
  TypedAnswer get typed => _typedOn[question.id] ?? const TypedAnswer();

  void type(TypedAnswer next) => _typedOn[question.id] = next;

  /// The server gave the test, at the start or again when the family comes back.
  void open(RunningTest run) {
    _run = run;
    for (final q in run.questions) {
      if (q.answered) _answered.add(q.id);
      if (q.skipped) _everSkipped.add(q.id);
    }
    // Still on a Skipped sum when the family comes back to the app: stay there.
    if (_goingBack && !_answered.contains(question.id)) return;
    _toNextQuestion();
  }

  /// Sum [id] is kept: answered, or Skipped.
  void saved(int id, {required bool skipped}) {
    if (skipped) {
      _everSkipped.add(id);
      // This time is kept with the Skip, and the next visit is added to it.
      _onQuestion.reset();
      _spentMs.remove(id);
    } else {
      _answered.add(id);
    }
    _toNextQuestion();
  }

  /// Goes back to Skipped sum [number].
  void openSkipped(int number) {
    _showingSkipped = false;
    _goingBack = true;
    _step = TakeTestStep.question;
    _show(number - 1);
  }

  /// Leaves a Skipped sum without an answer.
  void leaveSkipped() => _toNextQuestion();

  /// Opens the first sum not answered or Skipped yet, or the last page when
  /// there is none. After a Skipped sum that is the one the student left.
  void _toNextQuestion() {
    _goingBack = false;
    // The last Skipped sum was answered: the panel must not come back later.
    _showingSkipped = showingSkipped;
    final next = _nextIndex;
    if (next == -1) {
      _step = TakeTestStep.last;
      _onQuestion.stop();
    } else {
      _step = TakeTestStep.question;
      _show(next);
    }
  }

  void _show(int index) {
    if (index != _index) {
      _spentMs[question.id] = timeOnQuestion;
      _onQuestion.reset();
    }
    _index = index;
    _onQuestion.start();
  }
}
