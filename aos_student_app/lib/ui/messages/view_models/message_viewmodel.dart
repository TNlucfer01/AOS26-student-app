// AOS26: one message in full (M-2). Opening it marks it as Seen.

import 'dart:async';

import 'package:flutter/foundation.dart';

import '../../../data/repositories/messages/messages_repository.dart';
import '../../../data/repositories/tests/tests_repository.dart';
import '../../../domain/models/freshness.dart';
import '../../../domain/models/message.dart';
import '../../../domain/models/student_tests.dart';
import '../../../domain/models/what_now.dart';
import '../../../utils/command.dart';
import '../../../utils/result.dart';

/// What a message's button opens.
enum MessageLink { openTest, continueTest, marks, level, competition, result }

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

  bool get _aboutTest => message?.kind == MessageKind.test || message?.kind == MessageKind.reminder;

  /// What the button opens, or null for no button.
  MessageLink? get link {
    if (message?.kind == MessageKind.level) return MessageLink.level;
    if (message?.competitionId != null) {
      return message!.kind == MessageKind.result ? MessageLink.result : MessageLink.competition;
    }
    if (!_aboutTest) return null;
    if (_toTake case final test?) {
      return switch (_whatNow(test)) {
        WhatNow.start => MessageLink.openTest,
        WhatNow.goOn => MessageLink.continueTest,
        _ => null,
      };
    }
    if (_finished case final test? when !test.missed) return MessageLink.marks;
    return null;
  }

  /// Why a message about a test has no button, or null.
  String? get noLinkReason {
    if (!_aboutTest || link != null) return null;
    if (_toTake case final test? when _whatNow(test) == WhatNow.handInWaits) {
      return 'Handed in. Your answers are sent when the internet is back.';
    }
    if (_finished != null) return 'This test has ended.';
    return switch (_tests.freshness) {
      Offline() => "You're offline. You can open the test when the internet is back.",
      Shut(:final reason) => reason,
      LoadFailed() => "The test didn't load. Open this message again.",
      // Only the newest list can say that it is gone.
      _ when _tests.tests == null || _tests.refreshing => null,
      _ => "This test isn't on your list any more.",
    };
  }

  /// Back from the test: how far it is may have changed.
  Future<void> reloadTests() => _tests.reload();

  WhatNow _whatNow(TestToTake test) => whatNowForTest(
    test,
    handInWaits: _tests.handInWaits(test.id),
    offline: _tests.freshness is Offline,
  );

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
