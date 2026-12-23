// AOS26: what Home (H-3) and the exam's page (C-3) say while the exam is open.

import '../../../domain/models/student_competition.dart';
import '../../../utils/dates.dart';

String openWords(StudentCompetition competition) {
  final StudentCompetition(:started, :fullTime, :closesAt, :startBy, :minutes) = competition;
  if (started) return 'The timer keeps running. Go on before the time ends.';
  final until = 'Your slot is open until ${formatTime(closesAt)}.';
  return fullTime
      ? '$until Start by ${formatTime(startBy)} to get the full $minutes minutes.'
      : '$until Then the exam stops.';
}
