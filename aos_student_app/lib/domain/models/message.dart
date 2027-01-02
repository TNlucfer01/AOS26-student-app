// AOS26: one message to the family, from the academy or Markitech.

import 'wire.dart';

enum MessageKind {
  test,
  reminder,
  competition,
  result,
  level,

  /// The right answers of a finished test can be seen now.
  answers,

  /// One a newer server sends and this app doesn't know: still shown.
  other;

  static final _words = values.asNameMap();
  static MessageKind fromWire(Object? word) => readWord(_words, word, unknown: other);
}

class Message {
  const Message({
    required this.id,
    required this.kind,
    required this.title,
    required this.text,
    required this.sentAt,
    required this.seen,
    required this.testId,
    required this.competitionId,
  });

  final int id;
  final MessageKind kind;
  final String title;
  final String text;
  final DateTime sentAt;
  final bool seen;

  /// The test it is about; null when there is none, or not any more.
  final int? testId;

  /// The Competition it is about; null when there is none, or the student isn't
  /// in it any more.
  final int? competitionId;

  /// The first paragraph on one line, without the greeting.
  String get preview =>
      text.replaceFirst(RegExp(r'^Hello,\s*'), '').split('\n\n').first.replaceAll('\n', ' ');

  factory Message.fromJson(Map<String, dynamic> json) => Message(
    id: (json['id'] as num).toInt(),
    kind: MessageKind.fromWire(json['kind']),
    title: json['title'] as String,
    text: json['text'] as String,
    sentAt: DateTime.parse(json['sentAt'] as String),
    seen: json['seen'] as bool,
    testId: (json['testId'] as num?)?.toInt(),
    competitionId: (json['competitionId'] as num?)?.toInt(),
  );
}
