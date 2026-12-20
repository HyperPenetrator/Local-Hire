# RELEASE — Dhulia (Android, Flutter)

Free Spark-plan Firebase only. No Cloud Functions, no Cloud Storage, no SMS phone login.
Push notifications go through a free Cloudflare Worker (`worker/`).

## Build

```
flutter pub get
flutter analyze
flutter test
cd rules_test && npm install && firebase emulators:exec --only auth,firestore --project dhulia-dev 'npm test'
```

Release APK with per-ABI splits (each under 30 MB):

```
flutter build apk --release --split-per-abi
```

Outputs: `build/app/outputs/flutter-apk/app-{arm64-v8a,armeabi-v7a,x86_64}-release.apk`

## Environment variables (build-time)

| Key | Purpose | Default |
|---|---|---|
| `SUPPORT_WHATSAPP_NUMBER` | WhatsApp number for support link (digits only, e.g. `919876543210`) | empty (support link hidden) |
| `PRIVACY_POLICY_URL` | HTTPS URL to the privacy policy | empty (privacy link hidden) |
| `APP_VERSION` | Version string shown in Settings | empty |

Set via `--dart-define=...` or in CI. Leave empty to hide the corresponding Settings row.

## Free-limit notes (docs/01 section 4.2 — see that file when present)

- Artist lists read `artists` only, 20 per page; never read photo documents in a list.
- One-time reads for filter/availability data; realtime listeners only on a booking the user owns.
- Writes are batched where the rules require it (review create updates the artist rating in the same batch).
- Photos are small compressed documents in Firestore, not Cloud Storage.

## Manual steps before each release (Suite E)

1. Sign in as a second account: confirm it does not see the Admin tile or `/admin` route.
2. Set `hidden: true` on an artist: confirm it disappears from customer lists and detail for everyone except admins and the artist.
3. Airplane mode on, cold start: confirm cached artists and offline banner within 3 seconds.
4. Delete an account in Settings: confirm bookings/reviews are blanked (not deleted) and the Auth user is gone.
5. Firestore usage tab after a few uses: check reads/writes stay within free tier for a low-end phone.

## Known limitations

- No Cloud Functions; account deletion and push are done client-side or by the Worker.
- No Cloud Storage; photos live in Firestore as compressed documents.
- Phone numbers are not OTP-verified; the admin-checked Verified badge is the trust signal.
- Push relies on a Cloudflare Worker and FCM; verify the Worker secret and FCM V1 credentials in the Firebase console.