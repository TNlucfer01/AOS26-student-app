AOS26

# Release the app

## Make the signing key (once, ever)

Phones accept an update only when it is signed with the same key as the app they have. If the key is lost, every family must uninstall and install again.

In your own PowerShell window, so the password stays out of chats and logs:

```powershell
New-Item -ItemType Directory "$HOME\AOS26-keys"
& "C:\Program Files\Android\Android Studio\jbr\bin\keytool.exe" -genkeypair -keystore "$HOME\AOS26-keys\AOS26-student.jks" -alias aos26-student -keyalg RSA -keysize 4096 -validity 10000 -dname "CN=Markitech"
```

It asks for one new password. Use letters and numbers only: `key.properties` reads `\` as a special character. Then:

1. Save the password in a password manager.
2. Copy the `.jks` file to a second safe place that is not this PC, such as a private Drive folder. Keep the password out of that folder.
3. Create `aos_student_app/android/key.properties` (git ignores it), with `/` in the path:

```properties
storeFile=C:/Users/WIN10/AOS26-keys/AOS26-student.jks
storePassword=<the password>
keyAlias=aos26-student
keyPassword=<the same password>
```

## Get a test APK from GitHub

Every pull request and every push to `main` builds one. On GitHub: Actions > AOS26 app checks > a run > Artifacts > `AOS26-student-test-apk`. Unzip it and install `app-debug.apk`.

It uses the live server. It is for testing only: each run signs it with a new throwaway key, so uninstall the app that is on the phone first, and never give this file to families.

## Build a release

1. Raise `version:` in `pubspec.yaml`. The number after `+` must go up every time, or phones refuse the update.
2. From `aos_student_app/`: `flutter build apk --release`. Without `key.properties` it stops.
3. Copy `build/app/outputs/flutter-apk/app-release.apk` to `AOS26-student.apk` and add it to a new release on the public [AOS26](https://github.com/TNlucfer01/AOS26/releases) repo (SD-20). The name must stay the same: https://github.com/TNlucfer01/AOS26/releases/latest/download/AOS26-student.apk then always gives the newest file. Any other release made there must not be marked "latest", or this link breaks.

## Emails from the live server

Emails go through an SMTP server (SD-22). Render's free plan blocks ports 25, 465 and 587, so Gmail's server can't work there. Brevo's can, on port 2525.

1. In [Brevo](https://www.brevo.com) (free: 300 emails a day), add and confirm the sender address, then make an SMTP key.
2. On Render's Environment page of `aos26-api`, set `MAIL_PROVIDER=smtp`, `MAIL_FROM` (the sender), `SMTP_HOST=smtp-relay.brevo.com`, `SMTP_PORT=2525`, `SMTP_USER` (Brevo's SMTP login) and `SMTP_PASS` (the SMTP key).
3. Check it: press Forgot password on the website for a real owner address, and see that the email arrives.

## Firebase (phone alerts)

1. The project is [`aos26-mobileapp`](https://console.firebase.google.com/project/aos26-mobileapp), shared with the Academy app. This app is in it as `com.markitech.aos_student_app`.
2. Its file is `aos_student_app/android/app/google-services.json`. It names the project and is not a secret. To get it again: `firebase apps:sdkconfig ANDROID 1:667730019776:android:d68981a3d8c50f1046b425 --project aos26-mobileapp`.
3. Project settings > Service accounts > Generate new private key. **This file is a secret.** Paste it on one line into `FCM_SERVICE_ACCOUNT` on Render. This copies it that way:

```powershell
Get-Content -Raw "<the downloaded file>" | ConvertFrom-Json | ConvertTo-Json -Compress | Set-Clipboard
```

4. Delete the downloaded key file. A new one can be made at any time.

## Check phone alerts on a real phone

After the server with #20 is live and has its Firebase key. Use a test academy, not a real family's login.

1. Install the app, log in as a test student, and allow alerts.
2. Close the app (swipe it away). Send that student a test from the Academy app: an alert arrives. Press it: the rules of that test open.
3. Press Home, then open the app from the recent apps: Home or the same page shows, and the message doesn't open by itself.
4. Send two reminders. Leave the alerts, log out: they go away. Send another: nothing arrives.
5. Log in as a brother or sister: only their alerts arrive.
6. On a second phone, say no to alerts: the message is still in the app.

## Check the login link on a real phone

The link is in the login message once `STUDENT_APP_DOWNLOAD_URL` is set on the server. Use a test student.

1. Without the app: press the link, then **Open the app and log in**: the same page stays, with the download.
2. Install the app and press both again: the app opens and is logged in.
3. Log out, close the app and open it from the recent apps: the login page shows, and nobody is logged in by itself.
4. Send the student a new login, then press the old link: the login page says that the link no longer works.
