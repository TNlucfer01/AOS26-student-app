AOS26

# Retro: See every question (#12), 23 Dec 2026

## What went well
- The server tests came first and covered who may see right answers and when. The review found nothing wrong in that rule.
- The drawn screens matched the design the first time.

## What went wrong
- The page says "Right answers show here" but never asked again while it was open. The tests passed; the spec review found it.
- Marks and Take test imported each other's widgets. Nothing checked for that.
- The server's database tests took almost 3 minutes, one file at a time, also when each file has its own in-memory database.

## Added with this retro
- `aos_student_app/tool/check.ps1` fails when two features import each other.
- `AOS26-CODING-STANDARDS.md`: a page that waits for something asks again by itself.
- Server repo, `scripts/run-db-tests.js`: three files at once without `DATABASE_URL`, about 85 seconds.

## To add
- From the last retro, still open: the pre-push hook on Aathi's PC, and a try on a real phone.
