# Offline behaviour and its test suites (section 3.1)

> Part of the Dhulia spec pack. Section numbers (for example 3.1.2 or 4.5) match the cross-references in the other files. The map is in README.md.

## 3.1 Offline-first behaviour (detailed)

This section expands principle 2 in docs/00-overview.md. It is the contract Kilo must implement and the tests must verify.

### 3.1.1 What works offline

| Feature | Offline read | Offline write | Notes |
|---|---|---|---|
| Login (Google Sign-In) | n/a | No | Signing in needs network. Once logged in, the session persists and the app opens offline. |
| Browse artists already viewed | Yes | n/a | Served from Firestore cache. |
| Browse artists never loaded | No | n/a | Show "You're offline. Connect to see more artists." |
| Artist detail (previously viewed) | Yes | n/a | Photos come from the Firestore cache (see 3.2). |
| Favourites | Yes | Yes | Stored locally first, synced after. |
| My bookings (customer and artist) | Yes | n/a | Last synced state, with "Last updated" time. |
| Send booking request | n/a | Yes (queued) | Shown as **Pending sync** until the server confirms. |
| Accept / Decline / Counter (artist) | n/a | Yes (queued) | Shown as **Pending sync**. |
| Edit availability dates | Yes | Yes (queued) | Merged on sync (see 3.1.4). |
| Edit artist profile text | Yes | Yes (queued) | Last write wins per field. |
| Photo save | n/a | Yes (queued) | Photos are Firestore documents, so Firestore queues them automatically (see 3.2). |
| Reviews | Yes | Yes (queued) | One review per booking, enforced by ID. |
| Verification, reports | n/a | Report only (queued) | Admin actions need network. |
| Video links in artist profile | n/a | Yes (queued) | Offline playback not supported; links stored in Firestore, queued on save; UI shows "Saved. Syncing when online." |
| Filter persistence (category/budget/district/date) | Yes | n/a | Filter selections retained in local storage; cached artist list shown with "Last updated" label; filters applied on reconnect. |
| Availability calendar month navigation | Yes | n/a | If previously viewed month, cached unavailable dates display; if never loaded offline, empty state with "Connect to load <month>". |
| Support link/email in Settings | n/a | n/a | Support link may be disabled when offline; shows "Offline. Tap again when reconnected." banner; intent re-attempts on reconnect. |
| Featured artist highlight | Yes | n/a | Offline shows last featured artist from prior session; if none cached, empty state "No featured artist available." |
| In-app admin screen (admins collection restricted) | Yes | n/a | Admin status checked via Firestore read; if offline, last cached auth token state used; admin actions queued per offline write queue. |

### 3.1.2 Data caching rules
- Keep Firestore persistence on with a **100 MB** cache. Firestore evicts the least recently used documents when the cache is full. Photos live in Firestore (section 3.2), so this one cache covers data and photos.
- Cached lists show a subtle "Last updated: <time>" label when offline.
- Cached data older than **30 days** is marked stale and refreshed on the next connection.
- Use Firestore snapshot metadata (`isFromCache`, `hasPendingWrites`) to drive UI state. Do not guess from the connectivity icon alone.

### 3.1.3 Write queue and sync
- **Do not block the UI waiting for a Firestore write.** Offline Firestore writes only complete when the server acknowledges them, so `await` on a write can hang for hours. Update the UI optimistically and listen for `hasPendingWrites` to turn false.
- **Client-generated IDs** (UUID v4) for bookings, reviews and reports, so a retry can never create duplicates (idempotent writes).
- **Photos need no separate upload queue.** Each photo is a Firestore document (section 3.2), so Firestore queues it, keeps it across app restarts and retries it automatically. Show per-photo state from `hasPendingWrites`. The only call the app must retry itself is the push-notification request to the Worker (section 4.5), which is sent after the Firestore write has synced; retry it with backoff (5s, 15s, 60s, 5min), maximum 5 attempts, then give up silently (the in-app Requests tab still shows the booking).
- **Real connectivity check:** `connectivity_plus` only reports a network interface. Wi-Fi with no internet is common, so confirm reachability with a lightweight Firestore or HTTPS ping before flushing the queue.
- Every queued item has a visible state: **Pending sync**, **Syncing**, **Failed (tap to retry)**, **Synced**.
- A global banner appears after 3 seconds of being offline: "Offline. Your changes will be sent when you reconnect." It disappears on reconnect, replaced by a short "Back online. Syncing…" message.

### 3.1.4 Conflict rules
- **Unavailable dates:** use `FieldValue.arrayUnion` and `arrayRemove`, never overwrite the whole array. Two devices editing offline must both keep their changes.
- **Double booking:** if two customers send requests for the same artist and date while offline, both are stored as `pending`. The artist chooses; accepting one automatically marks the other `declined` (reason: `date_taken`). This is done in the artist's accept action as one batched write (no Cloud Functions, because they need a paid plan).
- **Booking status:** only valid transitions are allowed (enforced in Firestore rules): `pending` to `accepted/declined/counter_offered/cancelled`, `accepted` to `completed/cancelled`, `counter_offered` to `accepted/declined/cancelled`. An offline action that is no longer valid on sync (e.g. accepting a booking the customer cancelled meanwhile) becomes **Failed** with a plain-language message such as "This request was cancelled by the customer."
- **Profile fields:** last write wins per field (use `update` with only changed fields, never `set` the whole document).
- **Reviews:** document ID is `bookingId`, so a second review for the same booking is rejected.

### 3.1.5 Test suites

Tools: `flutter_test`, `mocktail`, `fake_cloud_firestore`, `integration_test`, Firebase Local Emulator Suite (Auth, Firestore), `@firebase/rules-unit-testing` for rules. Test IDs below are the acceptance criteria. A feature is not done until its suite passes.

**Suite A: Unit tests (run on every commit)**

| ID | Test | Expected |
|---|---|---|
| A1 | `ConnectivityService` reports offline when interface is down | `isOnline == false` |
| A2 | `ConnectivityService` reports offline when interface is up but ping fails (Wi-Fi without internet) | `isOnline == false` |
| A3 | Save a photo document while offline | Document appears locally with `hasPendingWrites == true`; no exception |
| A4 | Replay the same photo write after reconnect (client-generated ID) | Exactly one photo document |
| A5 | Compressor cannot get a photo under 150 KB | Fails with a clear message before any write |
| A6 | Booking ID generator | UUID v4, unique across 10,000 generations |
| A7 | Retrying the same booking write twice | Exactly one document exists |
| A8 | Availability merge: device A adds 12 Apr, device B adds 13 Apr, both offline | Final array contains both dates |
| A9 | Availability merge: A removes 12 Apr, B adds 12 Apr offline | Defined, documented outcome (add wins) |
| A10 | Booking status transition validator | Every valid transition passes, every invalid one throws |
| A11 | App start-up Firestore settings | Persistence on and cache size set to 100 MB |
| A12 | Stale marker | Items older than 30 days flagged stale |
| A13 | Image compression | Full-size at most 120 KB and 1024 px; thumbnail at most 15 KB and 320 px |

**Suite B: Widget tests**

| ID | Test | Expected |
|---|---|---|
| B1 | Offline banner appears 3s after going offline, hides on reconnect | Banner visibility matches state |
| B2 | Pending booking card | Shows **Pending sync** chip |
| B3 | Failed queue item | Shows **Failed (tap to retry)**, tap re-queues item |
| B4 | Never-loaded artist list offline | Shows offline empty state, no spinner loop |
| B5 | Cached artist list offline | Cards render with "Last updated" label |
| B6 | Favourite toggle offline | Heart fills immediately |
| B7 | All offline strings exist in Assamese, Hindi and English | No missing keys; no hardcoded strings |
| B8 | Firestore returns `resource-exhausted` (free quota used up) | Friendly "Busy right now, please try again later" message in all three languages; no crash |

**Suite C: Firestore rules tests (emulator)**

| ID | Test | Expected |
|---|---|---|
| C1 | Customer creates booking with their own `customerId` | Allowed |
| C2 | Customer creates booking with someone else's `customerId` | Denied |
| C3 | Artist accepts a booking addressed to them | Allowed |
| C4 | Artist accepts a booking addressed to another artist | Denied |
| C5 | Invalid status jump (`pending` to `completed`) | Denied |
| C6 | Review for booking not `completed` | Denied |
| C7 | Second review for the same booking | Denied |
| C8 | User sets own `verified` to true | Denied |
| C9 | Queued writes replayed after long offline period | Rules evaluated at sync time, results as above |
| C10 | A third user reads someone else's booking | Denied |
| C11 | Customer raises rating totals by more than their review's rating | Denied |
| C12 | Customer creates review and bumps `ratingSum`/`ratingCount` by exactly that review in one batch | Allowed |

**Suite D: Integration tests (emulator + device, scripted network toggling)**

| ID | Scenario | Expected |
|---|---|---|
| D1 | Load home online, enable airplane mode, restart app | Previously loaded artists visible; banner shown |
| D2 | Offline: open a viewed artist detail | Loads fully, photos from cache |
| D3 | Offline: send a booking request, close the app, reopen, then go online | Request shows Pending sync, then Synced; artist sees exactly one request |
| D4 | Offline: send the same request and repeatedly toggle network during sync | Exactly one booking exists |
| D5 | Artist offline accepts a request, then reconnects | Status `accepted`, date blocked, customer notified |
| D6 | Artist offline accepts, but customer cancelled meanwhile | Action marked Failed with clear message; no state corruption |
| D7 | Two customers request the same date offline, then sync | Both `pending`; accepting one declines the other with `date_taken` |
| D8 | Add 4 photos on a throttled connection that drops mid-save | All 4 photos sync after reconnect; no duplicates |
| D9 | Edit availability on two devices offline, then sync | Both edits preserved |
| D10 | Offline for 7 days, then reconnect | Queue flushes; stale data refreshed; no crash |
| D11 | Kill the app during Syncing | On restart, pending writes resume without data loss |
| D12 | Wi-Fi connected but no internet | Treated as offline; banner shown; no infinite spinner |

**Suite E: Manual device checklist (before each release)**
Run on a **4GB RAM Android phone** (the minimum target) plus one cheaper low-RAM phone if available:
1. Airplane mode test for every row in the 3.1.1 table.
2. Switch from Wi-Fi to mobile data in the middle of a photo upload.
3. Slow network (use Android Developer options or an emulator throttle to 2G/EDGE speeds): all screens show loading and error states, none freeze.
4. App backgrounded for 1 hour while offline, then reopened.
5. Low storage (under 500 MB free): cache pruning works and the app does not crash.
6. Check the three languages for every offline message.

**Exit criteria for the offline feature**
- All of Suites A to D pass in CI against the Firebase emulator.
- Suite E signed off on at least one physical device.
- Zero duplicate bookings across 100 scripted retry runs (D4).
- Cold start offline shows cached content in under 3 seconds on the test device.
