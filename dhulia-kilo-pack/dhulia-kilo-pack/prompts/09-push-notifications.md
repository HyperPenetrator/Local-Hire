# Prompt 09: Push notifications (free Cloudflare Worker)

**Goal:** artists and customers get notified without Cloud Functions or any paid plan.

## Before you start (human steps)
1. Create a free Cloudflare account (no card needed) and install the CLI: `npm i -g wrangler`, then `wrangler login`.
2. In Google Cloud Console (same project as Firebase) create a **dedicated service account** for the Worker with only the roles it needs: read access to Firestore (Cloud Datastore Viewer) and permission to send FCM messages (Firebase Cloud Messaging API Admin). Check the current role names in the console. Create a JSON key for it.
3. Never paste the key into Kilo or commit it. You will store it with `wrangler secret put` after Kilo has written the Worker.
4. On Android 13 and above the app must ask for the notification permission. Kilo handles this.

## Paste into Kilo
```text
Read AGENTS.md, docs/06-push-worker.md, docs/01-stack-limits-safety.md (4.1, 4.3) and docs/04-offline.md (3.1.3). Add firebase_messaging (exact pinned version). Do ONLY this step.

Worker (worker/, TypeScript, Cloudflare Workers free plan, vitest):
1. POST /notify accepts the user's Firebase ID token (Authorization: Bearer), bookingId and event (new_request, accepted, declined, counter_offer, cancelled, completed). Nothing else; any free-text field is ignored.
2. Verify the ID token with Google's public keys using WebCrypto (cache the keys in memory). Load the booking through the Firestore REST API with the service account (the key comes from a Worker secret named SERVICE_ACCOUNT_JSON; the project id from a plain variable). Check the caller is the booking's customer or artist, and that the event is valid for the booking's current status and for that caller's role. Find the OTHER party's users/{uid}.fcmToken and send through FCM HTTP v1. Cache the FCM access token in memory until it expires.
3. Message text comes from server-side templates in Assamese, Hindi and English, chosen by the recipient's saved language.
4. Rate limit: 30 calls per user per hour (in-memory best effort is acceptable on the free plan; document the limit of that approach).
5. Keep CPU use low (the free plan allows 10 ms per request). Add a README in worker/ with deploy steps and what secrets are needed. No secrets in the repo; add worker/.dev.vars to .gitignore.
6. Tests F1 to F7 from docs/06-push-worker.md with a mocked FCM and a mocked Firestore REST client.

App:
7. NotificationService: ask for notification permission (Android 13+), save the FCM token to users/{uid}.fcmToken, refresh it when it changes, and handle foreground and tapped notifications by opening the right booking.
8. After a booking write has synced (hasPendingWrites false), call the Worker with the event. Retry with backoff (5s, 15s, 60s, 5min), maximum 5 attempts, then give up silently. The Worker URL is configuration, not a secret.
9. Push is a convenience: nothing in the booking flow may depend on it. If the Worker is unreachable the booking still works.
10. Tests: unit tests for the retry schedule and for "call only after sync", plus widget tests for opening a booking from a notification payload.

Run flutter analyze, flutter test and cd worker && npm test until clean. Summarise, and give me the exact wrangler commands to deploy and set the secret.
```

## Check yourself
- `npm test` in `worker/` passes (F1 to F7).
- After deploying, a request on phone A produces a notification on phone B, in B's language.
- If you turn the Worker URL off, bookings still work.

## If the free 10 ms limit is too tight
If the Worker hits CPU limits in real use, stop and tell Kilo: "Remove the Worker call and keep push out of the MVP; rely on the Requests tab and the WhatsApp message." Nothing else in the app depends on push.

## Commit message
`feat: push notifications via free Cloudflare Worker`
