# AOS26 Student app

The Abacus Online app for students and their parents: a Flutter app for Android. Students take tests and competition exams here, and parents follow their child's marks with the same login.

**Status:** part 1 is being built. Login and an almost empty Home work.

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
| App code | `aos_student_app/` |
| Guide for agents | [CLAUDE.md](CLAUDE.md) |
| Spec | [design/AOS26-student-app-spec.md](design/AOS26-student-app-spec.md) |
| Decisions | SD-1 to SD-22 in [design/AOS26-student-app-decisions.md](design/AOS26-student-app-decisions.md) |
| Signing key, releases, Firebase | [docs/AOS26-release.md](docs/AOS26-release.md) |
| Words we use | [AOS26-GLOSSARY.md](AOS26-GLOSSARY.md), on top of the glossary in the [AOS26](https://github.com/TNlucfer01/AOS26) repo |
| Server (student routes) | `back/` in the AOS26 repo |
| Academy app | [AOS26-academy-app](https://github.com/TNlucfer01/AOS26-academy-app); this app follows its folder layout and theme |

## Run it

From `aos_student_app/`:

```powershell
flutter pub get
flutter run                                # the live server
flutter run -t lib/main_development.dart   # the server on this PC, from the Android emulator
```

## Company rule

- Commit messages start with `AOS26:`.
- Branches are named `AOS26-<topic>`.
- Every document is named `AOS26-<name>.md`, with `AOS26` on its first line. This README is exempt.
