AOS26

# Retro: Phone alerts (#20), 24 Dec 2026

## What went well
- The server already had the table and the sender, so nothing changes in the live database.
- Log out ends the phone's token at Google instead of asking our server. It also works when the server ended the login itself, and it can be tried again later without remembering anything.
- Turning alerts on and off runs one at a time, so a slow Log out can't turn off the next child.

## What went wrong
- **An old alert would have opened again.** After Android closes the app, opening it from the recent apps gives Firebase the first alert once more. All tests passed, because the fake gave each alert only once. The review found it in the plugin's source.
- Alerts already on the screen stayed after Log out, where the next child would see them.
- The fake said it fails like the real thing, but two of its five parts never failed.
- The emulator doesn't start on this PC (its hypervisor driver isn't installed), so **no alert has been seen on a real phone yet**.

## Known limits
- Log out without internet: alerts for that child go on until the app is opened again with internet, or another child logs in.
- An alert pressed in a running test or exam opens nothing. The message waits at the bell.
- Android asks for permission at most twice. After that, alerts are turned on in the phone's settings.

## Added with this retro
- `AOS26-CODING-STANDARDS.md`: read the plugin's source for what comes back after a restart; what Android itself shows outlives Log out.
- `AOS26-release.md`: how to check alerts on a real phone.
- The glossary has **Phone alert**.

## For Aathi
- Try it on a real phone with the steps in `AOS26-release.md`, before families get the app.
