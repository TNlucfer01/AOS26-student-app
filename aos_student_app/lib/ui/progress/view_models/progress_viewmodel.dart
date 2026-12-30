// AOS26: the Progress tab (P-1 to P-5). It shows the same tests as Home and
// the Tests tab, so it loads with them.

import '../../../data/repositories/tests/tests_repository.dart';
import '../../../domain/models/month_report.dart';
import '../../tests/view_models/tests_viewmodel.dart';

enum ProgressPart {
  growth('My graph'),
  marks('Marks'),
  levels('Levels');

  const ProgressPart(this.label);

  final String label;
}

class ProgressViewModel extends TestsViewModel {
  ProgressViewModel({required super.testsRepository}) : _tests = testsRepository;

  final TestsRepository _tests;

  /// This month for a parent, or null while there is none to show.
  MonthReport? get month => _tests.month;

  ProgressPart get part => _part;
  ProgressPart _part = ProgressPart.growth;

  void show(ProgressPart part) {
    _part = part;
    notifyListeners();
  }
}
