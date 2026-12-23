# AOS26 Student app

The Abacus Online app for students and their parents: a Flutter app for Android. Students take tests and competition exams here, and parents follow their child's marks with the same login.

**Status:** planned, no app code yet.

## What it will have

4 tabs (Home, Tests, Competitions, Progress), a bell for messages and a profile icon.

It is built in this order:

1. Login, Home and Tests
2. Messages and phone notifications
3. Progress
4. Competitions

## Where things are

| What | Where |
|------|-------|
| Spec | `design/AOS26-student-app-spec.md` in the [AOS26](https://github.com/TNlucfer01/AOS26) repo, with the other design documents |
| Decisions | D-81 to D-99 in `design/AOS26-00-overview.md`, same repo |
| Words we use | `AOS26-GLOSSARY.md`, same repo |
| Server (student routes) | `back/` in the AOS26 repo |
| Academy app | [AOS26-academy-app](https://github.com/TNlucfer01/AOS26-academy-app); this app follows its folder layout and theme |

## Company rule

- Commit messages start with `AOS26:`.
- Branches are named `AOS26-<topic>`.
- Every document is named `AOS26-<name>.md`, with `AOS26` on its first line. This README is exempt.
