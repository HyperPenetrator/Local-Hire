# Local-HIRE — Architecture

> ⚠️ Developer-only sections: security rule internals, provider wiring, and infrastructure details are intended for the development team. Do not distribute API keys, service-account details, or emulator configuration outside the team.

## 1. Overview

Local-HIRE is a Flutter (Dart) mobile application backed by Firebase, with a Cloudflare Worker for push notifications. It follows a clean feature-based structure under `lib/` with Riverpod for state management and GoRouter for navigation.

**Platforms:** Android (primary), iOS (Flutter-supported)  
**Auth:** Google Sign-In only (Firebase Auth); no email/password, no SMS phone login.

## 2. Tech stack

| Layer | Technology |
|---|---|
| UI framework | Flutter (Dart SDK 3.13.7+) |
| State management | Flutter Riverpod 2.6.1 |
| Navigation | GoRouter 14.8.1 |
| Local storage | shared_preferences 2.5.3 |
| Database | Cloud Firestore (Native mode) |
| Auth | Firebase Auth + Google Sign-In |
| Push | Firebase Cloud Messaging (configured) + Cloudflare Worker (`worker/`) |
| Crash reporting | Firebase Crashlytics |
| App integrity | Firebase App Check (debug / Play Integrity) |
| Remote config | Firebase Remote Config |
| Localisation | Flutter intl (English, Assamese, Hindi) |
| CI | GitHub Actions (`ci.yml`, `release-apk.yml`) |

## 3. Directory structure (`lib/`)

```
lib/
  main.dart                 App entry point; Firebase init, providers, router
  firebase_options.dart     Firebase per-platform configuration
  core/
    config/                 App config (app_config.dart)
    connectivity/           ConnectivityService, OfflineBanner
    errors/                 AppError, CrashlyticsReporter
    firestore/              Firestore settings
    notification/           NotificationService
    routing/                AppRouter, LocaleController
    sync/                   SyncChip, SyncState
    theme/                  AppTheme, AppTokens
    utils/                  formatters, id_generator, stale_label, write_optimistic
    widgets/                Shared UI widgets
  features/
    auth/                   Auth + user repositories & controllers
    artists/                Artist + photo repositories (domain + data)
    booking/                Booking repository (domain + data)
    favourites/             Favourite repository (domain + data)
    home/                   Home screen + remote config setup
    reviews/                Review repository (domain + data)
  l10n/                     Localisation (app_localizations, arb files)
```

Each feature splits into `domain/` (repository interfaces, entities) and `data/` (Firestore implementations). This keeps business logic testable with `fake_cloud_firestore` and `mocktail`.

## 4. Data flow

### Booking request (core flow)
1. Customer selects a date on an artist profile and submits a booking request.
2. `FirestoreBookingRepository` writes a booking document to Firestore (optimistic write where supported).
3. Artist's `bookingRepositoryProvider` listens to the request stream and displays it in the Requests tab.
4. Artist accepts/declines/counters; the booking document is updated.
5. Customer listens to the same document and is notified of the status change.
6. WhatsApp handoff: app opens a `wa.me`/`whatsapp` URL with the artist's number via `url_launcher`.

### Artist profile
1. Artist edits profile/photos; `FirestoreArtistRepository` + `FirestorePhotoRepository` write compressed photo documents to Firestore (no Cloud Storage).
2. Availability dates are stored per artist document and queried by the date filter.

### Admin moderation
1. Admin queries unverified/hidden artists via Firestore (admin UID checked against security rules).
2. Verify/hide actions update artist document fields; security rules enforce admin-only writes.

### Offline support
1. `ConnectivityService` monitors network via `connectivity_plus`.
2. `OfflineBanner` shows when offline.
3. Cached listings (from prior fetches held in provider state / shared_preferences) display offline; new data is blocked until reconnected.

## 5. Security rules (developer-only)

Firestore security rules live in `rules_test/` and are validated against the Firebase emulator. They enforce:
- Customers can read public artist/listing data; write own booking requests.
- Artists can read/write own profile and booking responses.
- Admins (verified UIDs) can verify/hide artists and read reports.
- No unauthenticated writes.

> Rule source and emulator setup are internal. Do not share rule files or emulator config with non-developers.

## 6. Secrets and weak infrastructure (developer-only)

The following must NOT appear in public documentation or be committed:

- Firebase service-account credentials / `google-services.json` contents (committed for local dev but treated as sensitive).
- API keys, web keys, or push sender IDs.
- Cloudflare Worker endpoint URLs and auth tokens (if any).
- Emulator configuration and local Firebase project IDs.
- Debug keystore details (release APKs are debug-signed; not for Play Store).

## 7. CI / release

- `.github/workflows/ci.yml` — `flutter analyze` + `flutter test` on push/PR.
- `.github/workflows/release-apk.yml` — builds three per-ABI release APKs on push to `main` or manual dispatch; uploads as artifacts.
- Release APKs are signed with the debug keystore (< 30 MB each). Suitable for sideload/internal testing only.

## 8. Limitations

- No Cloud Functions, no Cloud Storage; photos stored as compressed documents in Firestore.
- Push notifications route through a Cloudflare Worker (not FCM in MVP).
- Single Firebase project; multi-tenancy not supported.
- Auth is Google Sign-In only.
