AOS26

# Retro: Exam results and their message (#26), 24 Dec 2026

## What went well
- The marks travel inside the list the app already loads, so the result page needs no loading of its own.
- Results that were already out when this goes live stay quiet, so no family gets a message about an old Competition.

## What went wrong
- **Five pull requests were red on GitHub (#46 to #48, server #164 and #165) and were called finished.** Only this PC's result was looked at.
- The server's red mark was a test that expected its own question. On GitHub all test files share one database, so another file's question was drawn. On the PC each file has its own.
- The app's red mark is GitHub's billing: its tests don't start.
- The push was believed to run the app's checks, but the hook was never switched on in this clone. #49 was pushed before it was tested.
- A failed "results are out" message would never have been tried again.

## Added with this retro
- `CLAUDE.md`: work is finished when GitHub is green, and how to see that.
- `AOS26-CODING-STANDARDS.md`: a server test makes its own data known; a new automatic message joins the retry list.

## For Aathi
- GitHub, Settings, Billing & plans: until this is fixed, the app's tests run only on the PC.
- `git config core.hooksPath .githooks` in this folder makes every push run them.
- The server's pull request changes the live database as soon as it is merged. Families are messaged at the next release, and about results released in the day before.
- If the server is down for more than a day after a release, the families it hadn't reached get no message.
