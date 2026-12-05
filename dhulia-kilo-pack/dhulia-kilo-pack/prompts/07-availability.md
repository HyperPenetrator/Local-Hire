# Prompt 07: Availability calendar

**Goal:** artists mark dates they are unavailable, and customers can filter by event date.

## Before you start (human steps)
None.

## Paste into Kilo
```text
Read AGENTS.md, docs/02-features-screens.md (5.2, 5.3), docs/04-offline.md (3.1.4) and docs/03-data-model-rules.md. Add table_calendar (exact pinned version). Do ONLY this step.

1. Artist availability screen: a calendar where the artist taps dates to mark or unmark them as unavailable. Writes use FieldValue.arrayUnion and arrayRemove, never overwrite the array (test A8; document the A9 outcome: when one device removes a date and another adds the same date offline, add wins). Works offline with SyncChip. Store dates as ISO yyyy-mm-dd strings.
2. Artist detail: read-only calendar view showing unavailable dates.
3. Discovery: an event-date filter. Firestore cannot query "array does not contain", so apply it in memory on each loaded page (same approach as the other filters in 5.3).
4. A helper in the domain layer, isAvailable(artist, date), used by both the filter and the booking form later.
5. Past dates cannot be edited. Limit the calendar to 18 months ahead.
6. Rules: only the owner can change unavailableDates (already covered by owner update rules; add a rules test).
7. Tests: A8, A9, D9 (write it as an integration test tagged device), a widget test for the calendar, and unit tests for isAvailable.

Run flutter analyze and flutter test until clean. Summarise.
```

## Check yourself
- Mark two dates on one phone and the same artist's profile on another phone: both dates show.
- Filtering by a date hides the artist who marked it.

## Commit message
`feat: availability calendar and date filtering`
