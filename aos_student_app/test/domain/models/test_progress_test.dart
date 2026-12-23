// AOS26: the average on the Progress tab (ticket #21).

import 'package:aos_student_app/domain/models/student_tests.dart';
import 'package:aos_student_app/domain/models/test_progress.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../testing/models/fake_tests.dart';

void main() {
  test('30/30, 28/30 and 14/30 are 80% on average, not 79%', () {
    final tests = StudentTests.fromJson({
      'student': {
        'id': 1,
        'name': 'Anu',
        'rollNumber': 'AB1',
        'level': 2,
        'levelName': 'Level 2',
        'academyName': 'Sri',
        'academyPhone': '1',
        'academyWhatsapp': '1',
      },
      'toTake': <Object>[],
      'levels': <Object>[],
      'finished': [
        for (final score in [30, 28, 14]) {...fakeFinished(score, 'T', score: score), 'outOf': 30},
      ],
    });
    expect(TestProgress(tests).averagePercent, 80);
  });
}
