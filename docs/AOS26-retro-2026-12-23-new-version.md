AOS26

# Retro: A new version is ready (#15), 23 Dec 2026

## What went well
- Two settings on the server and no database change.
- The rules from the earlier retros worked: the review used "a fake fails the way the real thing fails" and "ask again after every await" to find faults.

## What went wrong
- A version copied from `pubspec.yaml` (`1.2.0+2`) would have hidden the message on every phone, with no error anywhere.
- After a failed check, Home didn't ask again on pulling down. It is the third ticket with this kind of fault (#12, #14).
- The message showed on Home while a test's timer ran.

## Added with this retro
- `AOS26-CODING-STANDARDS.md`: an installed app can't be corrected.

## To add
- #17, the download page: its address goes in `STUDENT_APP_DOWNLOAD_URL`.
- Still open: the pre-push hook on Aathi's PC, and a try on a real phone.
