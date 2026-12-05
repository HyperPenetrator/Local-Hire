# Prompt 08: Booking flow

**Goal:** customers send requests; artists accept, decline or counter; statuses are enforced by the database rules. This is the most security-sensitive step.

## Before you start (human steps)
- Use two phones or an emulator plus a phone, signed in as a customer and as an artist.

## Paste into Kilo
```text
Read AGENTS.md, docs/02-features-screens.md (5.4, 5.5), docs/03-data-model-rules.md, docs/04-offline.md (3.1.1, 3.1.3, 3.1.4, and Suites C and D). Use planning first: list the files you will change before writing code. Do ONLY this step. No push notifications yet.

1. BookingRepository (abstract, Firestore, fake) for bookings/{bookingId}. Fields: customerId, artistId, date (ISO yyyy-mm-dd), eventType, district, locationText, customerPhone, audienceSize, note, status, offeredPrice, createdAt, updatedAt. Ids are client-generated UUIDs so retries never duplicate (tests A7, D4).
2. Status machine in the domain layer: pending -> accepted | declined | counter_offered | cancelled; accepted -> completed | cancelled; counter_offered -> accepted | declined | cancelled. Implement a validator used by the app AND mirrored in firestore.rules. Either party may mark an accepted booking completed once the event date has passed. (Test A10)
3. Customer: booking request form from the artist detail page (date picker that blocks the artist's unavailable dates using isAvailable, event type, district and place text, audience size, note). customerPhone is copied from the customer's profile. After sending, offer a one-tap pre-filled WhatsApp message to the artist (wa.me link via url_launcher with the date, event type and place). My bookings list with status and SyncChip.
4. Artist: Requests inbox with Accept, Decline and Propose different price. Accepting is ONE batched write that: sets the booking to accepted, adds the date to the artist's unavailableDates (arrayUnion), and sets every other pending booking of that artist for the same date to declined with reason date_taken. (Tests D5, D7)
5. Cancel and completed actions with the allowed transitions only. An action that becomes invalid at sync time (for example accepting a booking the customer cancelled meanwhile) shows Failed with a plain-language message and leaves no corrupt state (test D6).
6. Rules for bookings: only the customer or the artist of a booking can read it; a customer can create a booking only as themselves (customerId == auth uid) with status pending; transitions follow the machine and only the permitted party can make each one; fields other than status, offeredPrice, updatedAt cannot be changed after creation. Rules tests C1, C2, C3, C4, C5, C9, C10.
7. Tests: A7, A10, D3 to D7 (integration tests tagged device where they need network toggling), widget tests for both inboxes, and the rules tests.

Run flutter analyze, flutter test and the rules tests until clean. Summarise, and list which D tests I must run by hand on a device.
```

## Check yourself
- Customer on phone A requests a date, artist on phone B accepts: both see accepted, and the date is blocked.
- Two customers request the same date: accepting one declines the other.
- Rules tests C1 to C5, C9, C10 pass.

## Commit message
`feat: booking requests, status machine, accept batch and rules`
