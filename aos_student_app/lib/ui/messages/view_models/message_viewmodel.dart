// AOS26: one message in full (M-2). Opening it marks it as Seen.

import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../data/repositories/messages/messages_repository.dart';
import '../../../data/repositories/tests/tests_repository.dart';
import '../../../domain/models/message.dart';
import '../../../domain/models/student_tests.dart';
import '../../../routing/routes.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';

class MessageViewModel extends ChangeNotifier {
  MessageViewModel({
    required MessagesRepository messagesRepository,
    required TestsRepository testsRepository,
    required this.messageId,
  }) : _messages = messagesRepository,
       _tests = testsRepository {
    _messages.addListener(notifyListeners);
    _tests.addListener(notifyListeners);
    load = Command0<void>(_load)..execute();
  }

  final MessagesRepository _messages;
  final TestsRepository _tests;
  final int messageId;

  late final Command0<void> load;

  Message? get message => _messages.find(messageId);

  /// What the button opens, or null for no button.
  ({String label, String route})? get link => switch (message?.kind) {
    MessageKind.level => (label: 'See your Level', route: Routes.profile),
    MessageKind.test || MessageKind.reminder => _testLink,
    _ => null,
  };

  ({String label, String route})? get _testLink {
    if (_toTake case final test?) {
      return (label: test.running ? 'Continue test' : 'Open test', route: Routes.takeTest(test.id));
    }
    if (_finished case final test? when !test.missed) {
      return (label: 'See marks', route: Routes.marks(test.id));
    }
    return null;
  }

  /// Why a message about a test has no button, or null.
  String? get noLinkReason {
    final message = this.message;
    if (message == null || link != null) return null;
    if (message.kind != MessageKind.test && message.kind != MessageKind.reminder) return null;
    if (_finished != null) return 'This test has ended.';
    // Only the newest list can say that it is gone.
    if (_tests.tests == null || _tests.refreshing || _tests.problem != null) return null;
    return "This test isn't on your list any more.";
  }

  TestToTake? get _toTake => _tests.tests?.toTake.where((t) => t.id == message?.testId).firstOrNull;
  FinishedTest? get _finished =>
      _tests.tests?.finished.where((t) => t.id == message?.testId).firstOrNull;

  Future<Result<void>> _load() async {
    await null; // the page is still being built, so nothing may change yet
    // The button depends on the test as it is now.
    unawaited(_tests.load());
    if (message == null) {
      final result = await _messages.load();
      if (result is Failure<void>) return result;
    }
    if (message case final message?) unawaited(_messages.open(message));
    return const Result.ok(null);
  }

  @override
  void dispose() {
    _messages.removeListener(notifyListeners);
    _tests.removeListener(notifyListeners);
    load.dispose();
    super.dispose();
  }
}
