// AOS26: every question of a finished test (T-12, T-14), all of them or only
// the wrong or skipped ones.

import '../../../domain/models/test_review.dart';
import 'marks_viewmodel.dart';

class EveryQuestionViewModel extends MarksViewModel {
  EveryQuestionViewModel({required super.testsRepository, required super.testId});

  QuestionResult? _only;

  /// Shows only these; null shows all.
  QuestionResult? get only => _only;

  void show(QuestionResult? only) {
    _only = only;
    notifyListeners();
  }

  List<ReviewedQuestion> get questions => _having(_only);

  int count(QuestionResult? result) => _having(result).length;

  List<ReviewedQuestion> _having(QuestionResult? result) => [
    for (final q in review?.questions ?? const <ReviewedQuestion>[])
      if (result == null || q.result == result) q,
  ];
}
