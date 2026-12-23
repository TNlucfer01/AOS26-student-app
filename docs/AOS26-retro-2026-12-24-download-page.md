AOS26

# Retro: Families can download the app (#17), 24 Dec 2026

The page and the message are in the server repo. This app needed no code: "A new version is ready" (#15) already opens the page set on the server.

## What went well
- "Please change your password after logging into the Student app" was already gone, with a test that keeps it away (server, student app #5).
- One setting, `STUDENT_APP_DOWNLOAD_URL`, turns on both the link in the login message and the message about a new version.

## What went wrong
- **There is no release yet, so the download link gives "not found" today.** Sending the page's link as soon as the code is live would have sent families to a dead button.
- **A fourth gap in the old WhatsApp template would have stopped every WhatsApp login.** Meta refuses a message whose number of gaps doesn't match the approved template.
- The server's #159 and #158 change the same lines of `render.yaml`. Nobody had tried merging the open pull requests with each other. The first repair lost a line (`sync: false`), seen only because the result was read again.

## Added with this retro
- `AOS26-CODING-STANDARDS.md`: a message links only to what is there; a template with a new gap is a new template.

## For Aathi, in this order
1. Make the signing key and the first release (`docs/AOS26-release.md`, in #42).
2. On a real phone: install it from `https://aos26-web.onrender.com/student-app`, and read each step on the page next to what the phone says. The words differ between phones, above all on Samsung.
3. Install a second file, with a higher number after `+`, over the first: it must keep the login.
4. Ask Meta to approve a new login template for students with 4 gaps: who it is for, username, password, page. Then set `WHATSAPP_TEMPLATE_STUDENT_LOGIN`. Until then WhatsApp logins come without the link. Check that the approved text doesn't ask to change the password.
5. Last, set `STUDENT_APP_DOWNLOAD_URL` to `https://aos26-web.onrender.com/student-app` on Render. From then on families get the link.
