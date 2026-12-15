# Dhulia: rules for coding agents

Dhulia is an Android-first Flutter app where people in Assam and the Northeast find and book folk artists (Bihu dancers, Dhulia/Dhol players, bands) for weddings and festivals. Users are on low-end phones with patchy internet, and the app must work in Assamese, Hindi and English.

## How to work
1. The human gives you ONE prompt at a time from `prompts/`. Do only that step. Do not build ahead.
2. Read the files the prompt names in `docs/` before writing code. If the prompt and a doc disagree, the doc wins; tell the human about the conflict.
3. Before coding, write a short plan: the files you will create or change. Then build.
4. After every change run `flutter analyze` and `flutter test`. Fix failures before moving on. Never delete or weaken a test to make it pass.
5. Rules and Worker tests have their own commands (see below). Run them when you touch `firebase/` or `worker/`.
6. When the step is done, commit with the message the prompt suggests, then give a summary: what was built, which tests pass, what the human must do by hand.
7. If a step needs something only a human can do (Firebase or Cloudflare console, signing keys, device testing), STOP and list the exact steps. Do not invent keys, IDs or config values.

## Stack (details in docs/01-stack-limits-safety.md)
- Flutter (Dart), Material 3, Android only. Riverpod for state, `go_router` for navigation.
- Firebase on the FREE Spark plan only: Auth (Google Sign-In), Firestore, FCM, Remote Config, Crashlytics, App Check.
- NOT allowed (they need a paid plan): Cloud Storage for Firebase, Cloud Functions, SMS phone login.
- Photos are small compressed documents in Firestore (docs/05-photos.md), always through `PhotoRepository`.
- Push notifications go through a free Cloudflare Worker (docs/06-push-worker.md).
- Only the approved packages in docs/01-stack-limits-safety.md (section 4.4). Pin exact versions. Adding any other package needs a one-line reason in the commit message.

## Hard rules
- No hardcoded user-facing strings. Every string goes in all three ARB files (`app_as.arb`, `app_hi.arb`, `app_en.arb`).
- Never `await` a Firestore write in UI code (it hangs offline). Update the UI optimistically and show sync state.
- Client-generated UUIDs for bookings, reviews and reports.
- Lists read artist documents only, 20 per page. Never read photo documents in a list. Never load all artists.
- Every feature talks to Firestore through an abstract repository with a fake for tests.
- Every feature is "done" only when it has: screens, data layer, Firestore rules, strings in 3 languages, offline behaviour (docs/04-offline.md), empty and error states, and passing tests.
- No secrets in the repo or the app. Service-account keys exist only as Worker secrets.
- Firestore rules are default deny. Any new collection needs explicit rules and rules tests.
- Do not add features, screens or packages that are not in the docs.
- All UI follows docs/07-design-system.md and the reference page docs/design/index.html. Use the theme tokens and shared widgets; never hardcode colours, radii or font sizes in screens. No shadows, no default Material purple.
- Never edit generated files.

## Commands
- App: `flutter pub get`, `flutter analyze`, `flutter test`
- Emulators: `firebase emulators:start --only auth,firestore`
- Rules tests: `cd rules_test && npm install && npm test`
- Worker: `cd worker && npm install && npm test`
- Release size check: `flutter build apk --release --split-per-abi`

## Section map
| Section | File |
|---|---|
| 1, 2, 3 (principles), 6, 9, 11 | docs/00-overview.md |
| 4 (stack, free limits, safety, packages, repo layout) | docs/01-stack-limits-safety.md |
| 5 (features), 8 (screens) | docs/02-features-screens.md |
| 7 (data model, rules) | docs/03-data-model-rules.md |
| 3.1 (offline, tests A to E) | docs/04-offline.md |
| 3.2 (photos, tests P1 to P8) | docs/05-photos.md |
| 4.5 (push Worker, tests F1 to F7) | docs/06-push-worker.md |
| 7 (visual design: colours, type, shapes, components, screens) | docs/07-design-system.md and docs/design/index.html |
