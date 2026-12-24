// AOS26: which Sitting: one Student taking one test or one exam. Brothers and
// sisters share a phone and can sit the same exam, so whose it is counts too.
// It is fixed when the page opens and never looked up again.

/// [paperId] is the id of the test, or of the exam's Competition.
typedef SittingId = ({int studentId, int paperId});
