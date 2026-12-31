// AOS26: dates in India time.

import 'package:aos_student_app/utils/dates.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('days and times are India time, whatever the phone says', () {
    final lateUtc = DateTime.utc(2026, 12, 18, 19, 30); // 1:00 am on the 19th
    expect(formatDayMonth(lateUtc), '19 Dec');
    expect(formatTime(lateUtc), '1:00 am');
    expect(formatDay(DateTime.utc(2026, 12, 31, 19)), '1 Jan 2027');
    expect(formatTime(DateTime.utc(2026, 12, 18, 6, 35)), '12:05 pm');
    expect(formatMinutesSeconds(492), '8:12');
    expect(formatDuration(492), '8 min 12 sec');
    expect(formatDuration(600), '10 min');
    expect(formatDuration(45), '45 sec');
    expect(formatDuration(0), '0 sec');
  });

  test('exam days and Slots', () {
    DateTime ist(int day, int hour) =>
        DateTime.utc(2027, 1, day, hour).subtract(const Duration(hours: 5, minutes: 30));
    expect(formatLongDay(ist(20, 10)), 'Wed 20 January 2027');
    expect(formatSlot(ist(20, 10), ist(20, 11)), '10:00 to 11:00 am');
    expect(formatSlot(ist(20, 11), ist(20, 12)), '11:00 am to 12:00 pm');
    expect(daysUntil(ist(20, 1), ist(19, 23)), 1);
    expect(daysUntil(ist(20, 23), ist(20, 1)), 0);
  });

  test('how long ago', () {
    final now = DateTime.utc(2026, 12, 23, 12);
    expect(formatAgo(now, now), 'a moment ago');
    expect(formatAgo(now.subtract(const Duration(minutes: 1)), now), '1 minute ago');
    expect(formatAgo(now.subtract(const Duration(hours: 3)), now), '3 hours ago');
    expect(formatAgo(DateTime.utc(2026, 12, 18, 14, 30), now), '18 Dec, 8:00 pm');
  });

  test('the same date a year ago is not today', () {
    addTearDown(() => phoneNow = DateTime.now);
    phoneNow = () => DateTime.utc(2026, 12, 24, 6);
    expect(isToday(DateTime.utc(2026, 12, 24, 1)), isTrue);
    expect(isToday(DateTime.utc(2025, 12, 24, 6)), isFalse);
    expect(isToday(DateTime.utc(2026, 12, 24, 19)), isFalse); // the 25th in India
  });
}
