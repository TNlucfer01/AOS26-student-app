AOS26

# Retro: Read messages in the app (#18), 23 Dec 2026

## What went well
- No database change: the message log's once-only key already says which test a message is about.
- The bell and the Profile icon are one widget, so every new tab gets both.

## What went wrong
- A double tap on Open test in a message could start the test and its timer.
- A message offered Continue for a test that was handed in without internet, and Open test without internet. Home already had both rules.
- The note "There may be newer messages" stayed after a load that worked.
- Only new messages lost the old web link. Those already sent still had it.
- Four competition tests on the server fail between 23:00 and midnight in India: they make a Slot that ends on the next day.

## Added with this retro
- `AOS26-CODING-STANDARDS.md`: a second way to open something keeps every rule of the first; "this may be old" comes from the repository; the double tap rule counts a page opened on top.

## To add
- #22: a promotion opens Levels instead of Profile.
- #23: a competition message gets its button, and the four server tests work at any hour.
- #20: a message's id is its message-log id, the same as `logId` in the alert.
