AOS26

# Retro: my Competitions (#23), 24 Dec 2026

## What went well
- The server says where each Competition is and when that changes, so a wrong clock on the phone can't open or close an exam.
- Two reviewers reading separately found the same serious fault before anything was pushed.

## What went wrong
- A find and replace on the server also changed an Owner route: an Owner could no longer mark students as paid. All tests passed, because no test called that route. One does now.
- With two exams on one day, the list was sorted by the Competition's first hour, not by the student's own Slot.
- "Start by 10:30" stayed on the page after 10:30, and Home checked it with the phone's clock.
- After a failed load, a message about a new exam said "You aren't in this competition any more". The test page had this rule already.
- The word "Competitions" was too wide for its tab on a small phone.

## Added with this retro
- `AOS26-CODING-STANDARDS.md`: read every line a find and replace changed; the server's clock decides; only the newest list can say that something is gone.

## For Aathi
- The server's pull request must be live before a family gets this app version.
- Don't give families a new app version between #23 and #24: the exam page has no Start button yet.
