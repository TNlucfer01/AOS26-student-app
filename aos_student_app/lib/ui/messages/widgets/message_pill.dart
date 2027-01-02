// AOS26: what a message is about, as a small coloured label.

import 'package:material_ui/material_ui.dart';

import '../../../domain/models/message.dart';
import '../../core/ui/pill.dart';

class MessagePill extends StatelessWidget {
  const MessagePill(this.kind, {super.key});

  final MessageKind kind;

  @override
  Widget build(BuildContext context) => switch (kind) {
    MessageKind.test => const Pill('Test', tone: PillTone.brand),
    MessageKind.reminder => const Pill('Reminder', tone: PillTone.warning),
    MessageKind.competition => const Pill('Competition', tone: PillTone.accent),
    MessageKind.result => const Pill('Result', tone: PillTone.success),
    MessageKind.level => const Pill('Level'),
    MessageKind.answers => const Pill('Right answers', tone: PillTone.success),
    MessageKind.other => const Pill('Message'),
  };
}
