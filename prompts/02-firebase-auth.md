# Prompt 02: Firebase, Google Sign-In and roles

**Goal:** users can sign in with Google, choose Customer or Artist, and the database has its first locked-down rules. Everything stays on the free Spark plan.

## Before you start (human steps)
1. In the Firebase console create a project. Stay on the **Spark (free) plan**. Do not add a billing card.
2. Add an Android app using your package name. Add your **debug SHA-1** (`cd android && ./gradlew signingReport`) in Project settings.
3. Authentication: enable the **Google** provider.
4. Firestore: create a database in **production mode**. Pick a location near India (for example Mumbai, `asia-south1`). The location cannot be changed later.
5. App Check: register the Android app with the **Play Integrity** provider. Leave enforcement OFF for now (you turn it on in prompt 13 after testing with the debug provider).
6. Run `dart pub global activate flutterfire_cli`, then `flutterfire configure` in the repo to create `firebase_options.dart`. Run `firebase init firestore emulators` (Auth and Firestore emulators).
7. In Google Cloud Console, restrict the Android API key to your package name and SHA-1 (see section 4.3).

## Paste into Kilo
```text
Read AGENTS.md, docs/01-stack-limits-safety.md (4.1, 4.3, 4.4), docs/02-features-screens.md (5.1) and docs/03-data-model-rules.md. Do ONLY this step.

Firebase is already created and configured (firebase_options.dart exists). Add these packages with exact pinned versions: firebase_core, firebase_auth, google_sign_in, cloud_firestore, firebase_app_check, firebase_crashlytics.

1. Initialise Firebase in main(). Initialise App Check with the debug provider in debug builds and Play Integrity in release builds. Initialise Crashlytics. Configure Firestore with persistence ON and cacheSizeBytes = 100 MB in one function in lib/core (this is test A11).
2. AuthRepository (abstract, in domain) with a Firebase implementation and a fake for tests: signInWithGoogle, signOut, authState stream.
3. Screens: Sign in with Google (one button, friendly errors, works in all 3 languages); Role selection (Customer or Artist, plus name and language already chosen); Phone number entry (Indian 10-digit format check only, no OTP), shown to artists and customers and saved on the user document.
4. Firestore users/{uid}: name, phone, role, language, createdAt, fcmToken (null for now). Write it through a UserRepository (abstract + Firestore + fake).
5. Auth-aware routing in go_router: signed out goes to sign-in; signed in with no role goes to role selection; otherwise Home. Sign out from a basic Settings stub.
6. firebase/firestore.rules version 1: default deny everything; users can read and write only their own users/{uid}; everyone signed in can read artists (collection exists later, allow read only for now); no other access.
7. rules_test/: a Node project using @firebase/rules-unit-testing with the Firestore emulator. Tests: user reads/writes own doc (allowed); user reads another user's doc (denied); unauthenticated access to anything (denied).
8. Tests: A11 (Firestore settings), widget tests for the routing logic using the fake AuthRepository, and widget tests for role selection.

Run flutter analyze, flutter test and the rules tests until all are clean. Summarise, and list any step I still need to do by hand.
```

## Check yourself
- Real sign-in works on a phone and creates `users/{uid}` in the console.
- Signing out and in again keeps the role.
- A second Google account cannot read the first account's document (rules test).

## Commit message
`feat: Firebase, Google sign-in, roles, first Firestore rules`
