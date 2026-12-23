// AOS26: dates in India time.

import 'package:aos_student_app/utils/dates.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('days and times are India time, whatever the phone says', () {
    final lateUtc = DateTime.utc(2026, 12, 18, 19, 30); // 1:00 AM on the 19th
    expect(formatDayMonth(lateUtc), '19 Dec');
    expect(formatTime(lateUtc), '1:00 AM');
    expect(formatDate(DateTime.utc(2026, 12, 31, 19)), '1 Jan 2027');
    expect(formatTime(DateTime.utc(2026, 12, 18, 6, 35)), '12:05 PM');
    expect(formatMinutesSeconds(492), '8:12');
  });

  test('how long ago', () {
    final now = DateTime.utc(2026, 12, 23, 12);
    expect(formatAgo(now, now), 'a moment ago');
    expect(formatAgo(now.subtract(const Duration(minutes: 1)), now), '1 minute ago');
    expect(formatAgo(now.subtract(const Duration(hours: 3)), now), '3 hours ago');
    expect(formatAgo(DateTime.utc(2026, 12, 18, 14, 30), now), '18 Dec, 8:00 PM');
  });
}
