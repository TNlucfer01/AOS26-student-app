// AOS26: one sitting of a test or an exam: which page and sum show, what is
// typed, answered and Skipped, and the time on each sum. It knows no server and
// no timer; the view model passes on taps and answers. When the test moves to
// another phone, a new sitting takes this one's place.

import '../../../domain/models/running_test.dart';
import 'typed_answer.dart';

enum TakeTestStep { rules, question, last, timeUp, waiting, marks, otherPhone }

class Sitting {
  Sitting([this.step = TakeTestStep.rules]);

  TakeTestStep step;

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
    step = TakeTestStep.question;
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
      step = TakeTestStep.last;
      _onQuestion.stop();
    } else {
      step = TakeTestStep.question;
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
