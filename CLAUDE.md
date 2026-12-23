AOS26

# Abacus Online: Student app

A Flutter app for Android, used by students and their parents. It talks to the shared server in `TNlucfer01/AOS26` (`back/`, routes under `/api/student`).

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

Same layout as the Academy app: `docs/adr/AOS26-0001-app-structure.md` in `TNlucfer01/AOS26-academy-app` (data / domain / ui, view models, `Result` and `Command`). Copy a shared part from there when a ticket first needs it.

- Tests build the whole app on `testing/app.dart`; the fake server is `testing/fakes/services/fake_api_client.dart`.
- A tab shows once `auth_gate.dart` gives `AppShell` its screen.
- There is no `routing/` yet. The first ticket that opens a screen on top of the tabs copies it from the Academy app, with the code in its `main.dart` that closes those screens when the login ends.

## Checks

From `aos_student_app/`, the same as `.github/workflows/AOS26-app-checks.yml`: `dart format .`, `flutter analyze`, `flutter test`.

Server changes: a migration merged to `main` in `TNlucfer01/AOS26` changes the live database at once. Ask Aathi first.
