# Prompt 13: Polish and release

**Goal:** a safe, small, tested APK your first artists and customers can install.

## Before you start (human steps)
1. Turn on **App Check enforcement** for Firestore in the Firebase console only after you have tested a release build on a real phone (Play Integrity needs a build installed from a trusted source; use the debug provider for development builds).
2. Write a short privacy policy (what you collect: name, phone number, language, photos; why; how to delete). Host it at a public link (a GitHub Pages page is free).
3. Set up Firebase App Distribution and invite 5 to 10 testers.
4. For the Play Store you need a developer account (one-time fee of about US$25). Skip until your testers are happy.

## Paste into Kilo
```text
Read AGENTS.md, docs/01-stack-limits-safety.md (4.2, 4.3), docs/02-features-screens.md (screens list) and docs/00-overview.md (section 9). Do ONLY this step.

1. Settings screen: language switch (applies immediately), logout, support (opens a WhatsApp chat to a number from configuration), privacy policy link (configuration), app version.
2. "Delete my account and data": deletes the user's artist document and photo documents, favourites, reports they made, and users/{uid}; for bookings and reviews, blank the personal fields (customerPhone, locationText, note) but keep the records so the other party's history stays intact; then deletes the Firebase Auth user (handle the recent-login requirement). Works with clear confirmation text in all three languages. Add rules or repository changes needed, with tests.
3. Remote Config: a home-screen banner (text in three languages, on/off, optional link) so I can switch on a Bohag Bihu banner without an update. Safe defaults when offline.
4. Crashlytics: record non-fatal errors from the AppError mapper (no personal data in logs).
5. Audit pass: (a) find hardcoded user-facing strings and move them to the ARB files; (b) verify every screen has loading, empty, error and offline states; (c) text scale 1.3 does not overflow; (d) no list reads photo documents; (e) no Firestore listener is left open after leaving a screen.
6. Size check: run flutter build apk --release --split-per-abi and report the sizes. If any APK is over 30 MB, find and fix the biggest causes (unused assets, large fonts).
7. Free-limit audit: from the code, estimate the reads, writes and data transferred for one new-user session (sign in, browse 2 pages, open 2 artists, send 1 booking) and compare with docs/01-stack-limits-safety.md (4.2). Report the numbers.
8. Write RELEASE.md: build commands, how to distribute via Firebase App Distribution, Play Store checklist (privacy policy link, data safety answers, screenshots), and a rollback plan.

Run flutter analyze and flutter test until clean. Summarise.
```

## Check yourself
- Release APK installed on a 4GB phone: sign in, create an artist profile, send a booking, go offline, come back.
- Delete account really removes the data (check the console).
- Firebase usage tab after a day of testing is far below the free limits.

## Commit message
`feat: settings, account deletion, remote banner, release prep`
