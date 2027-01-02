// AOS26: every question of a finished test (T-12, T-14), all of them or only
// the wrong or skipped ones. From the alert that the right answers are ready it
// starts on the sums that were not right (SD-26).

import '../../../domain/models/test_review.dart';
import 'marks_viewmodel.dart';

class EveryQuestionViewModel extends MarksViewModel {
  EveryQuestionViewModel({
    required super.testsRepository,
    required super.testId,
    this._onNotRight = false,
  });

  /// Until the family presses a chip.
  bool _onNotRight;
  QuestionResult? _only;

  /// Shows only these; null shows all.
  QuestionResult? get only {
    if (!_onNotRight) return _only;
    if (count(QuestionResult.wrong) > 0) return QuestionResult.wrong;
    return count(QuestionResult.skipped) > 0 ? QuestionResult.skipped : null;
  }

  void show(QuestionResult? only) {
    _onNotRight = false;
    _only = only;
    notifyListeners();
  }

  List<ReviewedQuestion> get questions => _having(only);

  int count(QuestionResult? result) => _having(result).length;

  List<ReviewedQuestion> _having(QuestionResult? result) => [
    for (final q in value?.questions ?? const <ReviewedQuestion>[])
      if (result == null || q.result == result) q,
  ];
}
