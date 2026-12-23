AOS26

# Retro: Sit the exam (#24), 24 Dec 2026

## What went well
- Tests and exams now share one piece of code (`SittingRepository`), so Skip, the timer and "moved to another phone" work the same in both.
- A test that calls the real server route showed that the numbers of a sum came as text. The app would have crashed on the first sum.

## What went wrong
- Two brothers in the same Competition share its number. One brother's late answer would have handed in the other's exam on the same phone. A test never has this, because each student has their own test number.
- A double tap on "Go to exam" could press Start exam on the next page, and that timer can't be stopped.
- Some words were true only for tests: "Your answers are saved", and "Get back online before the time ends" after the time had ended.
- The server told a phone that lost its exam "already submitted", not that its answers were lost.

## Added with this retro
- `AOS26-CODING-STANDARDS.md`: a number may be shared by brothers and sisters; read every sentence again when a page gets a second use.

## For Aathi
- The server's pull request changes the live database as soon as it is merged (one new empty column). It must be live before a family gets this app version.
- If someone sets the phone's clock forward during an exam, the app thinks the time is up and hands in. Tests have done this since #10.
