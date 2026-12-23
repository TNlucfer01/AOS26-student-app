AOS26

# Retro: Sit a paid exam when the academy is paused (#25), 24 Dec 2026

## What went well
- The rules sit in one place on the server (`student.access.js`), so the login and every other request agree.
- An ended plan needed no new code. A test now proves it: login paused and plan ended, and the exam still works.

## What went wrong
- The guard read the id from the address with its own pattern and let through what the pattern didn't know. `/tests/%35/start` opened test 5. The reviewer found it.
- The first version hid the student's other paid exams from the list. Their page then said "You aren't in this competition any more", which was false.
- "You can only sit today's exam" stayed after the exam was handed in.
- The test's comment said "every tab says why", but it checked two of the four tabs.
- The app's and the server's full tests ran at the same time and slowed each other down (200 seconds became 300).

## Added with this retro
- `AOS26-CODING-STANDARDS.md`: a guard refuses what it doesn't recognise; what is shut is shown with its reason, not hidden.

## For Aathi
- While the login is paused, a student with an exam today can still read the names of their tests, their last marks and their Level history. They can open nothing but the exam. Hiding these too would be a small server change.
- The login stays open until midnight of the exam day, also after the exam is handed in.
