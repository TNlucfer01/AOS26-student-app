// AOS26: the average on the Progress tab (ticket #21).

import 'package:aos_student_app/domain/models/month_report.dart';
import 'package:aos_student_app/domain/models/student_tests.dart';
import 'package:aos_student_app/domain/models/test_progress.dart';
import 'package:flutter_test/flutter_test.dart';

import '../../../testing/models/fake_tests.dart';

void main() {
  Map<String, dynamic> withScores(List<int> scores, {int outOf = 30}) => {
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
        for (final score in scores) {...fakeFinished(score, 'T', score: score), 'outOf': outOf},
      ],
    };

  test('30/30, 28/30 and 14/30 are 80% on average, not 79%', () {
    expect(TestProgress(StudentTests.fromJson(withScores([30, 28, 14]))).averagePercent, 80);
  });

  test('percents have one decimal and are rounded down, as everywhere else', () {
    final tests = StudentTests.fromJson(withScores([299, 300], outOf: 300));
    expect(tests.finished.first.accuracyPercent, 99.6);
    expect(tests.finished.last.accuracyPercent, 100);
    expect(TestProgress(tests).averagePercent, 99.8);
  });

  test("the server's own percents are the ones shown", () {
    final json = withScores([20]);
    final tests = StudentTests.fromJson({
      ...json,
      'finished': [
        {...(json['finished'] as List).single as Map<String, dynamic>, 'accuracyPercent': 66.7},
      ],
      'averagePercent': 66.7,
    });
    expect(tests.finished.single.accuracyPercent, 66.7);
    expect(TestProgress(tests).averagePercent, 66.7);
  });

  test('the month keeps the decimal', () {
    final month = MonthReport.fromJson({
      'month': {
        'name': 'December 2026',
        'taken': 2,
        'missed': 0,
        'averagePercent': 79.7,
        'lastMonthPercent': 79.5,
        'strongest': {'typeWords': 'Divide', 'percent': 91.6},
        'bestYet': {'testName': 'Weekly 14', 'percent': 94.3},
      },
    });
    expect(month.averagePercent, 79.7);
    expect(month.lastMonthPercent, 79.5);
    expect(month.strongest?.percent, 91.6);
    expect(month.bestYet?.percent, 94.3);
  });
}
