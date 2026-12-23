AOS26

# Retro: Profile (#14), 23 Dec 2026

## What went well
- The page matched the design the first time, also with very large letters.
- `url_launcher`, the panel, the page layout and the initials were already in one of the two apps.

## What went wrong
- With no app for a link, Android throws an error. The fake returned `false`, so the test passed and a family would not have seen the academy's number.
- The view model talked straight to a service. ADR 0001 forbids it, but nothing checked it.
- An open Profile kept the old details after the academy corrected them. #12 had the same kind of fault.

## Added with this retro
- `aos_student_app/tool/check.ps1` fails when a view model or the router uses a service.
- `AOS26-CODING-STANDARDS.md`: a fake fails the way the real thing fails.

## To add
- The Academy app's link service has the same fault with errors from Android.
- Still open: the pre-push hook on Aathi's PC, and a try on a real phone.
