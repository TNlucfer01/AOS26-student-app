// AOS26: the marks of a finished test (T-13). "Every question" builds on it,
// because it shows the same test.

import 'package:flutter/foundation.dart';

import '../../../data/repositories/tests/tests_repository.dart';
import '../../../domain/models/test_review.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';

class MarksViewModel extends ChangeNotifier {
  MarksViewModel({required TestsRepository testsRepository, required this.testId})
    : _repository = testsRepository {
    load = Command0<void>(_load)..execute();
  }

  final TestsRepository _repository;
  final int testId;

  late final Command0<void> load;

  TestReview? _review;

  /// Null until it has loaded.
  TestReview? get review => _review;

  /// The list already knows the name while the rest loads.
  String get name =>
      review?.marks.name ??
      _repository.tests?.finished.where((t) => t.id == testId).firstOrNull?.name ??
      '';

  Future<Result<void>> _load() async {
    final result = await _repository.getReview(testId);
    if (result case Ok(:final value)) _review = value;
    return result;
  }

  @override
  void dispose() {
    load.dispose();
    super.dispose();
  }
}
