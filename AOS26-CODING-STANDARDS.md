AOS26

# Coding standards

Judgement rules for code review. What a machine can check is in `aos_student_app/tool/check.ps1`; the layers are in `docs/adr/AOS26-0001-app-structure.md`.

## Messages to families

- **A message links only to what is there.** It can't be taken back. Keep the link behind a setting that is filled in once the page or file really opens. (#17 the login message)
- **A WhatsApp template with a new gap is a new template.** Meta refuses a wrong number of gaps, so the old one stays in use until the new one is approved and set. (#17)

## Slow calls and timers

- **Ask again after every `await`.** The student may have logged out, left the page, moved to another sum or run out of time meanwhile. Compare the login, the step or the question with what it was before the call. (#6 logout, #7 answer at 0:00)
- **A retry belongs to whoever is logged in now.** Look up the student when the retry runs, not when it was set. Brothers and sisters share a phone. (#10)
- **A phone's timer stops while it sleeps.** Work out time left from the server's seconds and the clock time that passed, and check it again just before saving. (#10)

## Pages that wait for something

- **A page that says "shows here later" asks again by itself.** Load again when the family comes back to the app, and on pulling down. (#12 right answers)

## Buttons that can't be undone

- **The second tap of a double tap lands on the next page.** When a page change puts Hand in, or anything else that can't be undone, where another button was, it ignores taps for a moment. (#8)

## Server answers

- **Only the server's own words mean saved.** Check a field in the reply, not only status 200: a Wi-Fi login page also answers 200. (#10)
- **An installed app can't be corrected.** Families may keep a version for years. Where a person types a server setting the app reads, accept every sensible way to type it, and test those. (#15 newest version)

## Fakes

- **A fake fails the way the real thing fails.** Before a fake returns `false` or an error, look in the package or the server for what really comes back: a thrown exception, a code, a status. (#14 opening WhatsApp, #13 the pause rule)
