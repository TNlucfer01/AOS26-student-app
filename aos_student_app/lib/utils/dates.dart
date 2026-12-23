// AOS26: dates as the app shows them, in India time whatever the phone says.

const _months = [
  'Jan', 'Feb', 'Mar', 'Apr', 'May', 'Jun', //
  'Jul', 'Aug', 'Sep', 'Oct', 'Nov', 'Dec',
];

/// [moment] as India's wall clock (a UTC DateTime whose fields read as IST).
DateTime toIst(DateTime moment) => moment.toUtc().add(const Duration(hours: 5, minutes: 30));

/// "19 Dec".
String formatDayMonth(DateTime moment) {
  final ist = toIst(moment);
  return '${ist.day} ${_months[ist.month - 1]}';
}

/// "5 Nov 2026".
String formatDate(DateTime moment) => '${formatDayMonth(moment)} ${toIst(moment).year}';

/// "8:00 PM".
String formatTime(DateTime moment) {
  final (:clock, :half) = timeParts(moment);
  return '$clock $half';
}

/// "8:00" and "PM", for a page that shows them apart.
({String clock, String half}) timeParts(DateTime moment) {
  final ist = toIst(moment);
  final hour12 = ist.hour % 12 == 0 ? 12 : ist.hour % 12;
  return (
    clock: '$hour12:${ist.minute.toString().padLeft(2, '0')}',
    half: ist.hour < 12 ? 'AM' : 'PM',
  );
}

bool isSameDay(DateTime a, DateTime b) => formatDayMonth(a) == formatDayMonth(b);

/// "8:12" for 492 seconds.
String formatMinutesSeconds(int seconds) =>
    '${seconds ~/ 60}:${(seconds % 60).toString().padLeft(2, '0')}';

/// "10 minutes ago", or the day and time once it is a day old.
String formatAgo(DateTime moment, DateTime now) {
  String count(int n, String unit) => '$n $unit${n == 1 ? '' : 's'} ago';
  final ago = now.difference(moment);
  if (ago.inMinutes < 1) return 'a moment ago';
  if (ago.inHours < 1) return count(ago.inMinutes, 'minute');
  if (ago.inDays < 1) return count(ago.inHours, 'hour');
  return '${formatDayMonth(moment)}, ${formatTime(moment)}';
}
