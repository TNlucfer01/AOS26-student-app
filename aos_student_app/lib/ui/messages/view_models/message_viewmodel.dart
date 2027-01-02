// AOS26: one message in full (M-2). Opening it marks it as Seen.

import 'dart:async';

import '../../../data/repositories/messages/messages_repository.dart';
import '../../../data/repositories/tests/tests_repository.dart';
import '../../../domain/models/found.dart';
import '../../../domain/models/freshness.dart';
import '../../../domain/models/message.dart';
import '../../../domain/models/what_now.dart';
import '../../../domain/models/wire.dart';
import '../../../utils/result.dart';
import '../../core/loaded_viewmodel.dart';
import '../../take_test/view_models/sitting_rules.dart';

/// What a message's button opens.
enum MessageLink { openTest, continueTest, marks, answers, level, competition, result }

/// Where a message leads: a door, or why it is shut. Never both, never neither.
sealed class LeadsTo {
  const LeadsTo();
}

class Door extends LeadsTo {
  const Door(this.link);

  final MessageLink link;
}

class ShutDoor extends LeadsTo {
  const ShutDoor(this.reason);

  final String reason;
}

/// The page still asks the server.
class NotSureYet extends LeadsTo {
  const NotSureYet();
}

class MessageViewModel extends LoadedViewModel<List<Message>> {
  MessageViewModel({
    required MessagesRepository messagesRepository,
    required TestsRepository testsRepository,
    required this.messageId,
    this._goesOn = false,
  }) : _messages = messagesRepository,
       _tests = testsRepository,
       super(messagesRepository, messagesRepository.list) {
    follow(_tests);
  }

  final MessagesRepository _messages;
  final TestsRepository _tests;
  final int messageId;

  /// Opened by pressing its alert: it goes on to the test once (SD-26).
  bool _goesOn;

  Found<Message> get message => _messages.find(messageId);

  LeadsTo leadsTo(Message message) => switch (message.kind) {
    MessageKind.level => const Door(MessageLink.level),
    MessageKind.competition || MessageKind.result when message.competitionId == null =>
      const ShutDoor("You aren't in this competition any more."),
    MessageKind.competition => const Door(MessageLink.competition),
    MessageKind.result => const Door(MessageLink.result),
    MessageKind.test || MessageKind.reminder => _toTest(message.testId),
    MessageKind.answers => switch (_toTest(message.testId)) {
      Door(link: MessageLink.marks) => const Door(MessageLink.answers),
      final other => other,
    },
    MessageKind.other => const ShutDoor(updateTheApp),
  };

  LeadsTo _toTest(int? testId) {
    if (_tests.tests?.finishedWith(testId) case final test?) {
      return test.missed ? const ShutDoor('This test has ended.') : const Door(MessageLink.marks);
    }
    return switch (_tests.list.find((tests) => tests.toTakeWith(testId))) {
      Here(value: final test) => switch (_tests.whatNow(test)) {
        WhatNow.start => const Door(MessageLink.openTest),
        WhatNow.goOn => const Door(MessageLink.continueTest),
        WhatNow.startWhenOnline || WhatNow.goOnWhenOnline => _offline,
        WhatNow.handInWaits => ShutDoor(_waiting(test.id)),
        WhatNow.handedIn ||
        WhatNow.resultsOut => const ShutDoor('Submitted. Your marks show here soon.'),
        WhatNow.notYet ||
        WhatNow.missed ||
        WhatNow.unknown => const ShutDoor('This test has ended.'),
      },
      Gone() => const ShutDoor("This test isn't on your list any more."),
      NotKnownYet(:final freshness) => switch (freshness) {
        Offline() => _offline,
        Shut(:final reason) => ShutDoor(reason),
        LoadFailed() => const ShutDoor("The test didn't load. Open this message again."),
        Loading() || MayBeOld() || Fresh() => const NotSureYet(),
      },
    };
  }

  static const _offline = ShutDoor('No internet. You can open the test when the internet is back.');

  String _waiting(int testId) {
    final sittings = _tests.sittings;
    final status = sittings.statusOf(sittings.idOf(testId));
    return SittingRules.test.waiting(noInternet: status.noInternet);
  }

  MessageLink? _next;

  /// Where a pressed alert goes on to, once: the test, its marks or its sums.
  MessageLink? takeNext() {
    final next = _next;
    _next = null;
    return next;
  }

  void _goOn(Message message) {
    if (!_goesOn) return;
    _goesOn = false;
    if (leadsTo(message) case Door(:final link) when message.testId != null) {
      _next = link;
      notifyListeners();
    }
  }

  @override
  Future<Result<void>> loadPage() async {
    await null; // the page is still being built, so nothing may change yet
    // The button depends on the test as it is now.
    final tests = _tests.list.load();
    if (message is! Here) {
      final result = await super.loadPage();
      if (result is Failure<void>) return result;
    }
    if (message case Here(value: final message)) {
      unawaited(_messages.open(message));
      unawaited(tests.then((_) => _goOn(message)));
    }
    return const Result.ok(null);
  }
}
