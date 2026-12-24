// AOS26: where the answers of one Sitting are. It is exactly one of these, so
// pages switch on it and can't forget a case.

import 'handed_in.dart';

sealed class SittingStatus {
  const SittingStatus({this.noInternet = false});

  /// Something waits on this phone and the last try to send it failed.
  /// Otherwise it is on its way.
  final bool noInternet;

  /// The server has it as handed in.
  bool get over => this is HandedInHere || this is HandedInElsewhere;
}

/// The app just opened: the phone's storage has not been read yet.
class NotReadYet extends SittingStatus {
  const NotReadYet();
}

/// Nothing waits on this phone.
class AllSent extends SittingStatus {
  const AllSent();
}

/// Answers wait on this phone.
class AnswersWait extends SittingStatus {
  const AnswersWait({required super.noInternet});
}

/// Hand in was pressed and is still on this phone.
class HandInWaits extends SittingStatus {
  const HandInWaits({required super.noInternet});
}

/// The server has the hand-in of this phone, and answered.
class HandedInHere extends SittingStatus {
  const HandedInHere(this.answer);

  final HandedIn answer;
}

/// The server refused an answer: it was handed in already.
class HandedInElsewhere extends SittingStatus {
  const HandedInElsewhere();
}

/// Another phone holds it now, until it is opened here again (SD-11).
class OnOtherPhone extends SittingStatus {
  const OnOtherPhone({required this.lostAnswers});

  /// This phone still had answers of it: those are lost.
  final bool lostAnswers;
}
