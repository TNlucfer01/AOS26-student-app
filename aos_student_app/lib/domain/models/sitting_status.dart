// AOS26: where the student's answers to one test or exam are. It is exactly one
// of these, so pages switch on it and can't forget a case.

sealed class SittingStatus {
  const SittingStatus();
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
  const AnswersWait({required this.noInternet});

  /// The last try found no internet. Otherwise they are on their way.
  final bool noInternet;
}

/// Hand in was pressed and is still on this phone.
class HandInWaits extends SittingStatus {
  const HandInWaits();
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
