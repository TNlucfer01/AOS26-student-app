AOS26

# Retro: Progress graphs and all marks (#21), 24 Dec 2026

## What went well
- No new server route: the graphs come from the tests the app already loads, so they work without internet too.

## What went wrong
- The average could show 1% too low: 30/30, 28/30 and 14/30 gave 79%, not 80%. The tests only had papers of 50, which hide it.
- A screen reader didn't say whether Growth or Marks was chosen.
- Marks had its own copy of the Tests tab's row.

## Added with this retro
- `AOS26-CODING-STANDARDS.md`: rounding down after a division; a chosen button says so.

## To add
- #22: the Levels part, beside Growth and Marks.

## For Aathi
- The Student app rounds an average down (86%); the Academy app shows one decimal (86.6%). A parent may notice.
