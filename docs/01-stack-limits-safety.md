# Tech stack, free limits and safety (section 4, except 4.5)

> Part of the Dhulia spec pack. Section numbers (for example 3.1.2 or 4.5) match the cross-references in the other files. The map is in README.md.

## 4. Tech stack

**Selection rules.** Every choice must be (1) free with no card needed, so nothing can bill you by surprise, (2) mainstream and well documented, so coding agents like Kilo write it correctly, (3) few moving parts, and (4) able to deliver every feature in section 5 end to end.

### 4.1 Stack at a glance

| Layer | Choice | Why | Cost |
|---|---|---|---|
| App | Flutter (Dart), Material 3, Android first | One codebase and strong typing; `flutter analyze` and `flutter test` give Kilo instant feedback | Free |
| State management | Riverpod | Simple, testable, widely used | Free |
| Navigation | `go_router` | Maintained by the Flutter team | Free |
| Login | Firebase Auth with Google Sign-In | No SMS fees; every Android phone already has a Google account | Free, no card |
| Database | Cloud Firestore | Built-in offline persistence and realtime updates (this is what makes section 3.1 achievable) | Free on the Spark plan |
| Photos | Compressed photos stored in Firestore (section 3.2) | Cloud Storage for Firebase needs the paid plan | Inside the Firestore limits |
| Push notifications | Firebase Cloud Messaging, sent by a small Cloudflare Worker (section 4.5) | Cloud Functions need the paid plan | Free, no card |
| Remote toggles | Firebase Remote Config | Banners and flags without an app update | Free |
| Crash reports | Firebase Crashlytics | Find bugs on real phones | Free |
| Abuse protection | Firebase App Check (Play Integrity) | Blocks fake clients from your database | Free |
| Localisation | `flutter_localizations` + ARB files (`app_as.arb`, `app_hi.arb`, `app_en.arb`) | Assamese, Hindi, English | Free |
| Local settings | `shared_preferences` | Language choice, onboarding flags | Free |
| Tests and CI | `flutter_test`, `integration_test`, Firebase Emulator Suite, GitHub Actions | Same suites run locally and on every push | Free (check GitHub's current minutes allowance for private repos) |
| Test builds | Firebase App Distribution | Send APKs to testers without the Play Store | Free |
| Maps/location | District-level selection from a static list (no live maps in MVP) | No map fees or API keys | Free |
| Payments | None in MVP. Advance is settled directly between customer and artist via UPI. Razorpay/UPI integration is a later phase. | | |

Firebase's paid-only items as of November 2026 (confirm at firebase.google.com/pricing before you start): Cloud Storage for Firebase, Cloud Functions and SMS phone login all need the paid Blaze plan, which needs a card and has no hard spending cap. This spec avoids all three, so the project stays on the free Spark plan, where a feature simply pauses when a free limit is reached instead of charging you.

One cost that is not free: publishing on the Google Play Store needs a one-time developer registration fee (about US$25). Until then, share APKs through Firebase App Distribution.

### 4.2 Staying inside the free limits
The Spark plan limits (approximate; confirm in the Firebase console): about 1 GiB stored, 50,000 reads per day, 20,000 writes per day, and about 10 GiB of data out per month. Rules for Kilo:
- Paginate artist lists at 20 per page. Never load all artists.
- Lists read only artist documents (using `coverThumb`), never photo documents.
- Use one-time reads for lists and search. Use realtime listeners only for the signed-in user's own bookings and requests.
- Serve repeat visits from the on-device cache instead of re-reading.
- Handle `resource-exhausted` errors with the friendly message tested in B8.

Planning estimates (measure them in the Firebase usage tab from the first week):
- Storage: each artist's photos take roughly 0.55 MB, so about 1,000 artists fit comfortably.
- Data transfer is the tightest limit: roughly 300 to 400 fresh browsing sessions per day. Repeat views come from the cache and do not count.
- When you reach about 70 percent of any limit, either move to the paid plan with budget alerts (alerts only notify you, they do not stop spending) or move photos out of Firestore through `PhotoRepository`.

### 4.3 Safety rules
- **Firestore rules are default deny.** Every collection has explicit rules, covered by Suite C.
- **App Check is enforced** for Firestore (Play Integrity), so only the real app can talk to the database.
- **Restrict the Android API key** to the app's package name and signing SHA-1 in the Google Cloud console.
- **Admins** are users with a document in the `admins` collection, created by hand in the Firebase console. No admin logic ships in the app binary beyond checking that document.
- **No secrets in the repo or the app.** The Worker's service-account key is stored only as a Worker secret. `google-services.json` is public configuration; protection comes from rules, App Check and key restrictions.
- **Dependencies:** commit `pubspec.lock`, pin exact versions when the project is created, turn on GitHub Dependabot, and use only the approved packages below. Adding any other package needs a one-line reason in the commit message.
- **Personal data:** collect only name, phone number and language. A customer's phone number is visible only to the artist of that booking request. Provide an in-app "Delete my account and data" action.

### 4.4 Approved packages
Runtime: `firebase_core`, `firebase_auth`, `google_sign_in`, `cloud_firestore`, `firebase_messaging`, `firebase_remote_config`, `firebase_crashlytics`, `firebase_app_check`, `flutter_riverpod`, `go_router`, `shared_preferences`, `image_picker`, `flutter_image_compress`, `connectivity_plus`, `url_launcher` (call and WhatsApp links), `table_calendar`, `intl`, `uuid`.
Development: `flutter_test`, `integration_test`, `mocktail`, `fake_cloud_firestore`, `flutter_lints`.

### 4.6 Repo layout and rules for Kilo Code
```
lib/
  core/            theme, routing, errors, connectivity, firestore setup
  features/
    auth/  artists/  booking/  reviews/  favourites/  admin/
      data/          Firestore repositories (implement the interfaces)
      domain/        models and abstract repository interfaces
      presentation/  screens, widgets, Riverpod providers
  l10n/            app_as.arb, app_hi.arb, app_en.arb
firebase/          firestore.rules, firebase.json, emulator config
worker/            Cloudflare Worker (TypeScript) and its tests
test/              unit and widget tests (Suites A, B)
integration_test/  Suite D
rules_test/        Suite C
AGENTS.md          the rules below
```

Put these rules in the file Kilo reads for project instructions (`AGENTS.md` in the repo root, or Kilo's rules folder; check Kilo's current docs for the exact path):
1. Read `SPEC.md` first and work on one build step at a time.
2. After every change run `flutter analyze` and `flutter test`; fix failures before continuing. Commit after each green step.
3. Use only the approved packages in 4.4.
4. Every feature talks to Firestore through an abstract repository with a fake for tests. Photos only through `PhotoRepository`.
5. No hardcoded user-facing strings; add keys to all three ARB files.
6. Never edit generated files. Never put keys, tokens or service-account files in the repo.
7. Do not add features, screens or packages that are not in `SPEC.md`.

**Definition of done (every feature is built end to end).** A feature is finished only when it has: the screen(s), the data layer, Firestore rules, strings in all three languages, offline behaviour from section 3.1, empty and error states, and its tests passing.
