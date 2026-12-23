AOS26

# Abacus Online: Student app

A Flutter app for Android, used by students and their parents. It talks to the shared server in `TNlucfer01/AOS26` (`back/`, routes under `/api/student`), on Aathi's PC in `C:\Users\WIN10\Aathi\mt\Abacus-online\AOS26`.

## Where things are

| What | Where |
|------|-------|
| Words, decisions, spec | `docs/agents/AOS26-domain.md` says which file to read |
| Tickets and labels | `docs/agents/AOS26-issue-tracker.md`, `docs/agents/AOS26-triage-labels.md` |
| Drawn screens (codes like L-1) | https://claude.ai/artifact/1skmS2h64YJGfz5iVtSSY9, file `screens.json` |
| The app | `aos_student_app/` |

## Company rule

- Commit messages start with `AOS26:`. Branches are named `AOS26-<topic>`.
- Every document is `AOS26-<name>.md`, with `AOS26` on line 1. `README.md` is exempt.

## App structure

Put new code where `docs/adr/AOS26-0001-app-structure.md` says, with tests in the matching `test/` folder. The Academy app (`TNlucfer01/AOS26-academy-app`) is the model for structure and coding style: look there first, and copy a shared part when a ticket first needs it.

- A tab shows once `auth_gate.dart` gives `AppShell` its screen.
- The first ticket that opens a screen on top of the tabs copies `routing/` from the Academy app, with the code in its `main.dart` that closes those screens when the login ends.

## Checks

From `aos_student_app/`: `.\tool\check.ps1` (`-SkipTests` for a quick run). GitHub runs the same file. `git config core.hooksPath .githooks`, once per clone, also runs it before every push.

To compare a screen with the design, draw it: `flutter test --update-goldens tool/draw_screens_test.dart`, then look in `build/screens/`.

Server changes: a migration merged to `main` in `TNlucfer01/AOS26` changes the live database at once. Ask Aathi first.
