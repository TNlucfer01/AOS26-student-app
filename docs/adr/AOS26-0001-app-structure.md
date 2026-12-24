AOS26

# ADR 0001: The Student app follows the Academy app's layout

Date: 23 Dec 2026. Status: accepted.

## Context

SD-3 puts the Student app in its own repo, and the spec asks for the Academy app's folders, API client, theme file and way of testing. The Academy app follows Flutter's Compass sample (its own ADR 0001).

## Decision

```
aos_student_app/
  lib/
    config/          dependencies.dart (provider wiring), environment.dart (server address)
    routing/         routes.dart, router.dart: the screens opened on top of the tabs
    domain/models/   app data types (Student, ...)
    data/
      services/      the outside world: api/ (HTTP client, server codes, session), what is kept on the phone
      repositories/  the app's data for view models, one folder per area
    ui/
      core/          shared helpers; core/themes/ the ONE theme; core/ui/ shared widgets
      <feature>/view_models/  one view model per screen
      <feature>/widgets/      <feature>_screen.dart and its parts
    utils/           Result, Command, small helpers
    main.dart              live server
    main_development.dart  server on this PC (port 4000)
  test/              same folders as lib/
  testing/           app.dart, repositories.dart (without widgets), actions.dart, fakes/services/,
                     models/, server_examples.json (what the real server answers)
  tool/check.ps1     every check, the same file on the PC and on GitHub
```

- Widgets talk only to their view model, view models only to repositories, repositories only to services. `auth_gate.dart` (the first screen and the tabs) and `routing/router.dart` (screens on top) are the two places that build view models from repositories.
- A call that can fail returns `Result<T>` and never throws to the screen. Its error is an `AppError` (`domain/models/`): only `services/api/` knows the server's codes. A screen action is a `Command` on its view model.
- Screens use `AppColors`, `AppText` and `AppSizes`, never a raw colour or font size.
- Widget tests build the whole app on `FakeApiClient`, which speaks JSON under the real `ApiClient` (seam 2).
- Copy a shared part from the Academy app when a ticket first needs it, not before.

`tool/check.ps1` and `test/ui/core/theme_applied_test.dart` enforce the import, colour and text rules.

## What differs from the Academy app

- `dart format` is a check here (ticket #3), at 100 characters a line.
- GitHub runs `tool/check.ps1` itself instead of a second copy of the guardrails.
- Only the server ends a login. Any other failure when the app opens keeps the token and shows Try again.
