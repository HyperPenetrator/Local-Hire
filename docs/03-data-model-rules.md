# Data model and Firestore rules (section 7)

> Part of the Dhulia spec pack. Section numbers (for example 3.1.2 or 4.5) match the cross-references in the other files. The map is in README.md.

## 7. Data model (Firestore)

```
users/{uid}
  name, phone, role, language, createdAt, fcmToken

artists/{uid}
  name, nameLower, categories[], groupSize, districts[], priceFrom, priceNote,
  languages[], bio, coverThumb (bytes, at most 15 KB), videoLinks[], phone, whatsapp,
  unavailableDates[] (ISO yyyy-mm-dd),
  verified (bool), ratingSum, ratingCount (average = sum / count), hidden (bool)

artists/{uid}/photos/{photoId}
  order, thumb (bytes), full (bytes), createdAt

users/{uid}/favourites/{artistId}
  addedAt

admins/{uid}
  (empty document, added by hand in the Firebase console)

bookings/{bookingId}
  customerId, artistId, date, eventType, district, locationText,
  customerPhone, audienceSize, note, status, offeredPrice, createdAt, updatedAt

reviews/{reviewId}
  bookingId, artistId, customerId, rating, text, createdAt

reports/{reportId}
  artistId, reporterId, reason, createdAt
```

Rules to implement in `firestore.rules`:
- Users can edit only their own `users` and `artists` documents.
- `verified` and `hidden` fields can be changed only by admins.
- A review can be created only if the linked booking is `completed` and belongs to that customer.
- Photo documents: only the owning artist can write them, at most 4 per artist, and `full` must be 150 KB or less.
- `ratingSum` and `ratingCount` on an artist can be changed by a customer only in the same batched write that creates their review for a completed booking, and only by exactly that review's rating (and 1 in the count).
- A booking is readable only by its customer and its artist.
- Favourites are readable and writable only by their owner.
- A customer can blank their personal fields on their own booking (customerPhone, locationText, note to empty strings) as part of account deletion; other fields and the status are unchanged.
- A customer can blank their own review (text to empty string and customerId to `deleted_user`) as part of account deletion; rating, bookingId, artistId and createdAt are unchanged.
- App Check must pass for every request.
