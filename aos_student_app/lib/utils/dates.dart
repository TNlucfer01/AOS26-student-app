// AOS26: dates as the app shows them, in India time whatever the phone says.

const _months = [
  'January', 'February', 'March', 'April', 'May', 'June', //
  'July', 'August', 'September', 'October', 'November', 'December',
];

const _weekdays = ['Mon', 'Tue', 'Wed', 'Thu', 'Fri', 'Sat', 'Sun'];

/// [moment] as India's wall clock (a UTC DateTime whose fields read as IST).
DateTime toIst(DateTime moment) => moment.toUtc().add(const Duration(hours: 5, minutes: 30));

/// "19 Dec".
String formatDayMonth(DateTime moment) {
  final ist = toIst(moment);
  return '${ist.day} ${_months[ist.month - 1].substring(0, 3)}';
}

/// "5 Nov 2026".
String formatDay(DateTime moment) => '${formatDayMonth(moment)} ${toIst(moment).year}';

/// "Wed 20 January 2027".
String formatLongDay(DateTime moment) {
  final ist = toIst(moment);
  return '${_weekdays[ist.weekday - 1]} ${ist.day} ${_months[ist.month - 1]} ${ist.year}';
}

/// "10:00 to 11:00 AM", or "11:00 AM to 12:00 PM".
String formatSlot(DateTime opens, DateTime closes) {
  final from = timeParts(opens);
  final sameHalf = from.half == timeParts(closes).half;
  return '${sameHalf ? from.clock : formatTime(opens)} to ${formatTime(closes)}';
}

/// How many days after [now]'s day [moment] is, in India: 1 is tomorrow.
int daysUntil(DateTime moment, DateTime now) {
  DateTime dayOf(DateTime m) {
    final ist = toIst(m);
    return DateTime.utc(ist.year, ist.month, ist.day);
  }

  return dayOf(moment).difference(dayOf(now)).inDays;
}

/// "8:00 PM".
String formatTime(DateTime moment) {
  final (:clock, :half) = timeParts(moment);
  return '$clock $half';
}

/// "8:00" and "PM".
({String clock, String half}) timeParts(DateTime moment) {
  final ist = toIst(moment);
  final hour12 = ist.hour % 12 == 0 ? 12 : ist.hour % 12;
  return (
    clock: '$hour12:${ist.minute.toString().padLeft(2, '0')}',
    half: ist.hour < 12 ? 'AM' : 'PM',
  );
}

/// The phone's clock. A test can set its own, and puts this one back after.
DateTime Function() phoneNow = DateTime.now;

/// How many days from today [moment] is, in India: 1 is tomorrow.
int daysFromToday(DateTime moment) => daysUntil(moment, phoneNow());

bool isToday(DateTime moment) => daysFromToday(moment) == 0;

/// "8:12" for 492 seconds.
String formatMinutesSeconds(int seconds) =>
    '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';

/// "8 min 12 sec": how long it took, which "8:12" reads as a time of day.
String formatDuration(int seconds) => [
  if (seconds >= 60) '${seconds ~/ 60} min',
  if (seconds < 60 || seconds % 60 > 0) '${seconds % 60} sec',
].join(' ');

/// The same for a screen reader: "8 minutes 12 seconds".
String sayMinutesSeconds(int seconds) {
  String count(int n, String unit) => '$n $unit${n == 1 ? '' : 's'}';
  return '${count(seconds ~/ 60, 'minute')} ${count(seconds % 60, 'second')}';
}

/// "10 minutes ago", or the day and time once it is a day old.
String formatAgo(DateTime moment, DateTime now) {
  String count(int n, String unit) => '$n $unit${n == 1 ? '' : 's'} ago';
  final ago = now.difference(moment);
  if (ago.inMinutes < 1) return 'a moment ago';
  if (ago.inHours < 1) return count(ago.inMinutes, 'minute');
  if (ago.inDays < 1) return count(ago.inHours, 'hour');
  return '${formatDayMonth(moment)}, ${formatTime(moment)}';
}
