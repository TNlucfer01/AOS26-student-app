AOS26

# Retro: student login (#3), 23 Dec 2026

## What went well
- Copying the Academy app's shared parts gave a working base quickly.
- The review with two readers (standards, spec) found bugs that all 54 passing tests had missed.

## What went wrong
- Server work started in the wrong clone. Several copies of the server repo sit in the same folder on Aathi's PC.
- The first version skipped the Academy app's structure (shell view model, test actions, ADR, check script) and had to be redone.
- A failing phone storage would have left the app on a spinner for ever. The Academy app has the same gap.
- `dart format .` failed after the first APK build, because `build/` has paths too long for Windows.
- Log out was a plain function, not a `Command`, against the ADR.

## Added with this retro
- `CLAUDE.md` names the right server folder and the way to draw screens.
- `tool/draw_screens_test.dart` draws each screen to compare with the design.
- `tool/check.ps1` refuses a button that calls the view model without a `Command`.

## To add
- Academy app: the storage and closed-screen fixes from `command.dart`, `token_storage_service.dart` and `auth_repository.dart`.
- Turn on the pre-push hook on each PC: `git config core.hooksPath .githooks`.
- Try login on a real phone before #17.
