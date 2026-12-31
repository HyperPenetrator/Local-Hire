# Local Hire

A folk-artist booking app built with Flutter and Firebase. Customers browse artists, check availability, and request bookings; artists manage their profiles and requests; admins verify artists and moderate content.

## Tech stack

- Flutter (Dart) for the Android/iOS app
- Riverpod for state management, GoRouter for navigation
- Firebase Auth, Cloud Firestore, Cloud Messaging, Crashlytics, and App Check
- A Cloudflare Worker (`worker/`) for push notifications

No Cloud Functions, no Cloud Storage, and no SMS phone login. Artist profiles contain text metadata only (no photo upload).

## Features

- Browse, search, and filter artists by availability
- Artist profiles with bio, categories, districts, pricing, and availability
- Date availability and date filtering
- Booking requests with accept/decline/counter and a WhatsApp handoff
- Reviews and ratings after completed bookings
- Favourites and offline support (cached listings, offline banner)
- Admin: artist verification, hiding artists, and reports
- Multi-language UI (English, Assamese, Hindi)

## Prerequisites

- Flutter (stable channel) and an Android SDK
- Node.js 20+ and the Firebase CLI (`npm i -g firebase-tools`) for rules tests
- Git

## Get running

```bash
flutter pub get
flutter run
```

`android/app/google-services.json` is committed and must match the Android package `in.hyperpenetrator.artists`.

## Build a release APK

```bash
flutter pub get
flutter analyze
flutter test
flutter build apk --release --split-per-abi
```

Outputs (each under 30 MB):

```
build/app/outputs/flutter-apk/app-arm64-v8a-release.apk
build/app/outputs/flutter-apk/app-armeabi-v7a-release.apk
build/app/outputs/flutter-apk/app-x86_64-release.apk
```

Release builds are signed with the debug keystore (no Play Store signing; use for sideload or internal testing only).

## GitHub Actions

- `.github/workflows/ci.yml` — runs `flutter analyze` and `flutter test` on every push and pull request.
- `.github/workflows/release-apk.yml` — builds the three per-ABI release APKs on pushes to `main` and on manual dispatch, then uploads them as artifacts.

## Firebase

- Config: `android/app/google-services.json` (package `in.hyperpenetrator.artists`); the `google-services` and Crashlytics Gradle plugins are wired in `android/app/build.gradle.kts`.
- Security rules: `rules_test/` (npm + Firebase emulator). Run:

```bash
cd rules_test && npm install
firebase emulators:exec --only auth,firestore --project dhulia-dev 'npm test'
```

Free Spark-plan only: no Cloud Functions, no Cloud Storage, no OTP phone login. Push notifications go through a Cloudflare Worker in `worker/`.

## Build-time environment variables

Set with `--dart-define=...` (or in CI). Empty values hide the corresponding Settings row.

| Key | Purpose | Default |
|---|---|---|
| `SUPPORT_WHATSAPP_NUMBER` | WhatsApp number for the support link (digits only, e.g. `919876543210`) | empty (row hidden) |
| `PRIVACY_POLICY_URL` | HTTPS URL of the privacy policy | empty (row hidden) |
| `APP_VERSION` | Version string shown in Settings | empty |

## Project structure

```
lib/                 Dart code (features, core, localization)
android/             Android Gradle project
assets/              Assets and fonts
worker/              Cloudflare Worker for push notifications
test/                Flutter tests
rules_test/          Firestore/Auth emulator test harness
.github/workflows/   CI and release workflows
```

## Committing

Commit after every green step (`flutter analyze` and `flutter test` pass). If a step goes wrong, `git reset --hard` and rerun. Note that `test/` and `.github/` are in `.gitignore` but already tracked, so new files in those directories need `git add -f`.
