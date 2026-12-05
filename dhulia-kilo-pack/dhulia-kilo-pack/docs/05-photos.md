# Photos (section 3.2)

> Part of the Dhulia spec pack. Section numbers (for example 3.1.2 or 4.5) match the cross-references in the other files. The map is in README.md.

## 3.2 Photo overview

Photos are the main trust signal for an artist, but also the biggest data cost. Cloud Storage for Firebase needs a paid plan (see section 4), so this app stores small compressed photos directly in Firestore. That keeps everything free and in one place, and Firestore then handles offline queuing and caching for photos too. All photo access goes through a `PhotoRepository` interface, so moving to Cloud Storage or an image host later changes one file, not the whole app.

### 3.2.1 Rules at a glance

| Item | Rule |
|---|---|
| Photos per artist | Up to 4; the first one is the **cover photo** |
| Who uploads | Artists only (customers do not upload photos in the MVP) |
| Picker | Android system photo picker, gallery only (no storage permission needed, no camera permission) |
| Full-size image | Compressed on the phone to at most 1024 px on the longest side and at most 120 KB (WebP, quality about 70, lowered in steps if needed) |
| Thumbnail | 320 px on the longest side, at most 15 KB |
| Privacy | Strip EXIF metadata (GPS location, device info) by re-encoding with EXIF kept off |
| Where stored | Photo documents at `artists/{uid}/photos/{photoId}` with fields `order`, `thumb` (bytes), `full` (bytes), `createdAt`. The cover's thumbnail is also copied into the artist document as `coverThumb`, so lists need no extra reads |
| Hard limit | A Firestore document is capped at 1 MiB; the rules reject any `full` over 150 KB |
| Order | Artist can reorder by drag and drop and delete; the first one is the cover |
| Moderation | Report button on every artist profile; admin can hide a profile or a photo |

### 3.2.2 Where photos appear in the app

| Screen | What is shown | Source |
|---|---|---|
| Home / search results (artist card) | Cover photo | `coverThumb` in the artist document (no extra read) |
| Artist detail | Swipeable gallery with a "1/4" counter; tap for full screen with pinch-to-zoom | Photo documents (at most 4 reads), loaded only when this screen opens |
| Artist profile editor | Grid of up to 4 slots with an "Add photo" tile, drag handles, delete icon, and save status per photo (Pending sync, Synced, Failed) | Photo documents |
| Booking request and confirmation | Small cover photo next to the artist's name | `coverThumb` |
| Favourites | Cover photo | `coverThumb` |

### 3.2.3 Loading and offline behaviour
- Lists never read photo documents. This protects the free read and data-transfer limits (section 4.2).
- Show a neutral placeholder while loading, and a category icon (dhol, dancer, band) if there is no photo.
- Photos are cached by Firestore persistence (100 MB cap, section 3.1.2), so a gallery that was viewed before opens offline.
- Saving a photo is an ordinary Firestore write. Offline, Firestore queues and retries it automatically, so a dropped connection never loses a photo.
- When the artist deletes a photo, delete its photo document. If it was the cover, copy the next photo's thumbnail into `coverThumb` in the same batched write.
- Do not raise the size limits without re-checking the free-limit budget in section 4.2.

### 3.2.4 Photo tests (add to Suite A and Suite D)

| ID | Test | Expected |
|---|---|---|
| P1 | Compress a 12 MP photo | Full-size at most 1024 px and 120 KB; thumbnail at most 320 px and 15 KB |
| P2 | Save a photo containing GPS EXIF data | Stored bytes contain no EXIF location |
| P3 | Try to add a 5th photo | Blocked with a clear message (and rejected by the rules if the app check is bypassed) |
| P4 | Delete the cover photo | Photo document deleted; next photo becomes cover; `coverThumb` updated |
| P5 | Reorder photos, then reopen the profile | Order preserved |
| P6 | Scroll a list of 50 artists | Only artist documents are read, no photo documents |
| P7 | Open the detail page offline for a viewed artist | Gallery loads from cache |
| P8 | Open an artist detail page online | At most 1 artist read + 4 photo reads |
