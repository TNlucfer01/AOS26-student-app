// AOS26: the Progress tab (P-1 to P-4). It shows the same tests as Home and
// the Tests tab, so it loads with them.

import '../../../domain/models/test_progress.dart';
import '../../tests/view_models/tests_viewmodel.dart';

enum ProgressPart {
  growth('Growth'),
  marks('Marks'),
  levels('Levels');

  const ProgressPart(this.label);

  final String label;
}

class ProgressViewModel extends TestsViewModel {
  ProgressViewModel({required super.testsRepository});

  ProgressPart get part => _part;
  ProgressPart _part = ProgressPart.growth;

  void show(ProgressPart part) {
    _part = part;
    notifyListeners();
  }

  /// Null before the first load.
  TestProgress? get progress => tests == null ? null : TestProgress(tests!);
}
