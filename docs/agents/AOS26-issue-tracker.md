AOS26

# Issue tracker: GitHub

Specs and tickets are GitHub issues in `TNlucfer01/AOS26-student-app`, managed with the `gh` CLI. The spec is #1; every ticket is its sub-issue.

- **Read a ticket:** `gh issue view <number> --comments`. Its Parent, Screens and User stories lines point into `design/AOS26-student-app-spec.md`.
- **Pick the next one:** open, labelled `ready-for-agent`, with every ticket under "Blocked by" closed. The lowest number goes first. `ready-for-human` tickets are Aathi's.
- **Finish one:** the PR body says `Closes #<number>`. Server work goes in a PR in `TNlucfer01/AOS26` that says `Part of TNlucfer01/AOS26-student-app#<number>`, and is merged first, so the app never calls a route that isn't live.
- **Comment, label, close:** `gh issue comment`, `gh issue edit --add-label`, `gh issue close`.

"Publish to the issue tracker" means create a GitHub issue. Pull requests are not used as feature requests here.
