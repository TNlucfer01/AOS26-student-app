AOS26

# Retro: Home to offline answers (#6 to #10), 23 Dec 2026

## What went well
- The two-reader review found a serious bug in most tickets that every test had missed: an answer lost at 0:00 (#7), a double tap that hands in (#8), Home saying "Start test" for a running test (#9), extra time while the phone sleeps (#10).
- A test for brothers and sisters on one phone caught an answer sent under the wrong login (#10).

## What went wrong
- The drawing tool broke in #6, #9 and #10, and nothing noticed until it was run by hand.
- Four check runs in #7 and #8 failed on small-phone sizes, each time after the screen was built. Only a few screens had such a test.
- The review had no written rules for slow calls, timers and double taps, so each was found from scratch.
- Edits by script stopped halfway five times, because `dart format` had changed the lines they looked for. Once this removed the letter-size limit without a word.
- A server test looked for "77" anywhere in the reply and failed at random. It now checks the exact fields.
- A pull request text was sent twice for each push, because the push check asks for the same command again.

## Added with this retro
- `tool/draw_screens_test.dart` draws every screen on a 320x568 phone with double-size letters too.
- `tool/check.ps1` runs it, so GitHub does as well.
- `AOS26-CODING-STANDARDS.md`: five rules for the review.

## To add
- Turn on the pre-push hook on Aathi's PC. It is still off: `git config core.hooksPath .githooks`.
- Rules page: very large letters split "questions" and "minutes" in the middle of the word (seen in the new small pictures).
- Server repo: a check that refuses `.level = at.level` in `back/src/models/`. An old Attempt has no level; use `levelSatSql` (#9).
- Try sleep, flight mode and closing the app on a real phone against `main_development.dart`. So far the app has only talked to the fake server in the tests.
- When working by script: check every replacement was found before saving any file, and write pull request texts in a step before the push.
