# Prompt 10: Reviews and ratings

**Goal:** customers rate artists after a completed booking, and ratings cannot be faked. No Cloud Functions are available, so the rules must enforce the arithmetic.

## Before you start (human steps)
None.

## Paste into Kilo
```text
Read AGENTS.md, docs/02-features-screens.md (5.4, 5.5), docs/03-data-model-rules.md and docs/04-offline.md (3.1.4, Suite C). Use planning first: explain how the rules will verify the rating totals before you write them. Do ONLY this step.

1. ReviewRepository (abstract, Firestore, fake) for reviews/{reviewId}, where reviewId == bookingId (so a second review for the same booking is impossible; test C7). Fields: bookingId, artistId, customerId, rating (integer 1 to 5), text (max 300 chars), createdAt.
2. Submitting a review is ONE batched write that creates the review and updates the artist document: ratingSum += rating and ratingCount += 1. Use FieldValue.increment.
3. Rules: a review can be created only by the booking's customer, only if the booking status is completed (C6), only once (C7), and only together with an artist update where ratingSum and ratingCount change by exactly the review's rating and 1, verified with getAfter() (C11, C12). Reviews are readable by any signed-in user and cannot be edited or deleted by users. If getAfter-based verification proves impossible, stop and tell me instead of weakening the rules.
4. Prompt the customer to review after the event date for an accepted or completed booking (a card on My bookings; no push needed).
5. Artist detail shows the average (ratingSum / ratingCount, one decimal), the count, and the latest reviews (paginated, 10 per page, one-time reads). Cards in lists already show the rating.
6. Offline: review submission works offline and shows Pending sync. Reviews are read from cache when offline.
7. Tests: rules tests C6, C7, C11, C12; unit tests for the average; widget tests for the review form and the review list.

Run flutter analyze, flutter test and the rules tests until clean. Summarise.
```

## Check yourself
- Review after a completed booking: the artist's average changes.
- A second review for the same booking is refused.
- In the rules tests, trying to raise `ratingSum` by 50 is denied.

## Commit message
`feat: reviews with rules-enforced rating totals`
