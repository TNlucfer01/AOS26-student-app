AOS26

# Coding standards

Judgement rules for code review. What a machine can check is in `aos_student_app/tool/check.ps1`; the layers are in `docs/adr/AOS26-0001-app-structure.md`.

## Messages to families

- **A message links only to what is there.** It can't be taken back. Keep the link behind a setting that is filled in once the page or file really opens. (#17 the login message)
- **A WhatsApp template with a new gap is a new template.** Meta refuses a wrong number of gaps, so the old one stays in use until the new one is approved and set. (#17)

## Slow calls and timers

- **Ask again after every `await`.** The student may have logged out, left the page, moved to another sum or run out of time meanwhile. Compare the login, the step or the question with what it was before the call. (#6 logout, #7 answer at 0:00)
- **A retry belongs to whoever is logged in now.** Look up the student when the retry runs, not when it was set. Brothers and sisters share a phone. (#10)
- **Brothers and sisters can share a number too.** A Competition's id is the same for both, a test's isn't. What the phone remembers is kept by student and id. (#24)
- **A phone's timer stops while it sleeps.** Work out time left from the server's seconds and the clock time that passed, and check it again just before saving. (#10)
- **The server's clock decides what is open, late or over.** The server sends the answer and the seconds until it changes; the app shows it and asks again then. (#23 Start by)

## Pages that wait for something

- **A page that says "shows here later" asks again by itself.** Load again when the family comes back to the app, and on pulling down. (#12 right answers)
- **"This may be old" comes from the repository.** A page's own Command doesn't know that another load worked or failed. (#18)
- **Only the newest list can say that something is gone.** While it loads, or after a failed load, show that instead. (#18 tests, #23 a new exam)

- **Everything a page can be is one `switch` without `_`.** Then a new state stops the build at each page that must say something about it. A word from a newer server becomes `unknown` and says "Update the app to see this." (second review)

## Buttons that can't be undone

- **The second tap of a double tap lands on the next page.** When a page change puts Hand in, or anything else that can't be undone, where another button was, it ignores taps for a moment. A page opened on top counts too. Put such a button in a `SettledButton`. (#8, #18 Start test)

## One thing, two doors

- **A second way to open something keeps every rule of the first.** Read the first button's code and list when it is off, what it says, and what it does on coming back. Draw the screen from each door. (#18: a message opened tests that Home keeps shut; #22)
- **Read every sentence again when a page gets a second use.** What a test promises (saved, 10 minutes, marks now) can be false for an exam. (#24)
- **Show what is shut, with the reason.** Something that disappears looks deleted, and another page may then say it is gone. (#25)
- **A guard refuses what it doesn't recognise.** It names what may pass and stops the rest: an id can be written in many ways (`5`, `%35`, `0x5`). (#25)
- **A server test makes its own data known.** On GitHub all test files share one database, so another file's questions, Competitions and academies are there too. Look for your own rows. (#26)
- **A new automatic message joins `listToRetry` on the server,** or one that fails is never sent. (#26)

## Server answers

- **Only the server's own words mean saved.** Check a field in the reply, not only status 200: a Wi-Fi login page also answers 200. (#10)
- **An installed app can't be corrected.** Families may keep a version for years. Where a person types a server setting the app reads, accept every sensible way to type it, and test those. (#15 newest version)
- **Read every line a find and replace changed on the server.** One controller serves Owners, academies and students. For each changed route, find the test that calls it, or write one. (#23 mark paid)

## Fakes

- **A fake fails the way the real thing fails.** Before a fake returns `false` or an error, look in the package or the server for what really comes back: a thrown exception, a code, a status. (#14 opening WhatsApp, #13 the pause rule)

- **A changed server answer changes the examples first.** `testing/server_examples.json` is a copy of `back/src/__tests__/student-app-examples.json` in the AOS26 repo. The server's test checks it against the real server, and the app's test checks the fake against it. Nothing compares the two copies, so copy the file in the same change.

## The phone outside the app

- **Android can start the app again with what opened it the first time.** For anything that opens the app (an alert, a link), read in the plugin's source what comes back after a restart from the recent apps. (#20 an old alert)
- **What Android shows stays after Log out.** Take it away with the login: brothers and sisters share the phone. (#20 shown alerts)

## Levels

- **A Level can go down.** An academy or Markitech can correct it, so an older Level isn't always a lower one. Compare the numbers, not the order. (#22 the Done tick)

## Numbers and choices

- **Rounding down after a division needs a hair added first.** 80 can come out as 79.99999. Test with papers of 30, not only 50. (#21 average)
- **A button that shows a choice tells a screen reader too.** Use `ChoiceChip`, or `Semantics(selected:)` inside `MergeSemantics`; without the merge nothing is said. Test it with `isSemantics`. (#21 Growth and Marks)
