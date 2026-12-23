AOS26

# Retro: Level history (#22), 24 Dec 2026

## What went well
- No database change: every place on the server that changes a Level already keeps a promotions row.

## What went wrong
- A Level the student had moved down from showed a green "Done" tick.
- A page opened on top asked for tests while it was still being built, and the app threw an error. #18 had the same fault, fixed there in one page only. Now the repository waits first, so no page has to.
- The page that a message opens wasn't drawn, only the tab's part.

## Added with this retro
- `AOS26-CODING-STANDARDS.md`: a Level can go down; draw every way into a screen.

## For Aathi
- The server's pull request must be live before a family gets this app version: Home, Tests and Progress need the new `levels` field.
- "Joined" is the day the academy added the student, not the day Markitech approved them. The server doesn't keep that day.
