AOS26

# Retro: Login paused and plan ended (#13), 23 Dec 2026

## What went well
- The app needed almost no code: it already ends a login with the server's words.
- One rule on the server answers the login and every student request.

## What went wrong
- A Hand in pressed without internet, arriving more than 10 minutes later, got the student logged out before the marks. The time was counted from the press. The spec review found it, not the tests.
- The new check broke an older competition test, whose hand-made token had no `studentId`.
- The app's fake server followed the pause rule in one place and not in another.

## Added with this retro
- Server repo, `AOS26-CODING-STANDARDS.md`: count a grace period from the test's deadline; test tokens look like real ones.
- The fake server asks its pause rule for every student call.

## To add
- Logging in on the day of a paid exam while the academy is paused: #25.
- Still open: the pre-push hook on Aathi's PC, and a try on a real phone.
