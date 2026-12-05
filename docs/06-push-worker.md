# Free push notifications and the Worker (section 4.5)

> Part of the Dhulia spec pack. Section numbers (for example 3.1.2 or 4.5) match the cross-references in the other files. The map is in README.md.

## 4.5 Free push notifications (Cloudflare Worker)
Firebase Cloud Messaging is free, but sending a push when a booking changes normally needs Cloud Functions (paid). Instead, a tiny Cloudflare Worker (TypeScript) on Cloudflare's free plan, which needs no card, sends the notification.

Flow:
1. The app writes the booking or status change to Firestore.
2. After the write has synced, the app calls the Worker: `POST /notify` with the user's Firebase ID token, the `bookingId` and an event (`new_request`, `accepted`, `declined`, `counter_offer`, `cancelled`, `completed`).
3. The Worker verifies the ID token, loads the booking with a least-privilege service account, checks that the caller is the customer or the artist and that the event matches the booking's current status, then sends the message to the other party's `fcmToken` through FCM HTTP v1.
4. Message text comes from server-side templates in Assamese, Hindi and English. The client can never send free text. Rate limit: 30 notify calls per user per hour.

Limits and fallback:
- Cloudflare's free plan allows 100,000 requests per day and 10 ms of CPU per request. Keep signature checks efficient (WebCrypto) and cache Google's public keys and the FCM access token in memory. If the 10 ms limit proves too tight in testing, drop push and rely on the in-app Requests tab plus the WhatsApp message in 5.4.
- Push is a convenience, not required for correctness. The booking flow works without it.

**Suite F: Worker tests (run with `vitest` and a mocked FCM)**

| ID | Test | Expected |
|---|---|---|
| F1 | Missing or invalid ID token | 401, no push sent |
| F2 | Caller is not a party to the booking | 403, no push sent |
| F3 | Event not valid for the booking's current status | 400, no push sent |
| F4 | Valid `new_request` | One push to the artist, template text in the artist's language |
| F5 | 31st call within an hour from one user | 429 |
| F6 | FCM returns an error | 502 returned, Worker does not crash |
| F7 | Request body contains free text | Ignored; only template text is ever sent |
