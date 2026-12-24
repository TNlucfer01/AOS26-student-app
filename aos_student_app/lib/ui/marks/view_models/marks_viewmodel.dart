// AOS26: the marks of a finished test (T-13). "Every question" builds on it,
// because it shows the same test.

import '../../../data/repositories/tests/tests_repository.dart';
import '../../../domain/models/test_review.dart';
import '../../core/loaded_viewmodel.dart';

class MarksViewModel extends LoadedViewModel<TestReview> {
  MarksViewModel({required TestsRepository testsRepository, required this.testId})
    : _repository = testsRepository,
      super(testsRepository, testsRepository.review(testId));

  final TestsRepository _repository;
  final int testId;

  /// The list already knows the name while the rest loads.
  String get name => value?.marks.name ?? _repository.tests?.finishedWith(testId)?.name ?? '';
}
