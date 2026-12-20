# Local-HIRE — Features

Existing features, mapped to user roles. All features are implemented in the Flutter + Firebase codebase (`lib/features/`).

## Feature index

| # | Feature | Customer | Artist | Admin | Notes |
|---|---|---|---|---|---|
| 1 | Browse artists | ✅ | | | List view of all verified artists. |
| 2 | Search artists by name/craft | ✅ | | | Search bar on Home tab. |
| 3 | Filter artists by availability date | ✅ | | | Date picker filters available artists. |
| 4 | Artist profile with compressed photos | | ✅ | | Photos compressed; stored in Firestore (no Cloud Storage). |
| 5 | Set availability calendar | | ✅ | | Available vs. blocked dates per artist. |
| 6 | Submit booking request | ✅ | | | Customer requests a booking on a selected date. |
| 7 | Accept/decline/counter booking | | ✅ | | Artist responds to incoming requests. |
| 8 | WhatsApp handoff | ✅ | ✅ | | Opens WhatsApp chat via `url_launcher`. |
| 9 | Reviews and ratings | ✅ | ✅ | | Post-completion 1–5 star rating + review text. |
| 10 | Favourites | ✅ | | | Save artists to a Favourites tab. |
| 11 | Offline support (cached listings + banner) | ✅ | | | `connectivity_plus`; offline banner shown when offline. |
| 12 | Admin: verify artists | | | ✅ | Approve/reject artist profiles (admin UID only). |
| 13 | Admin: hide artists | | | ✅ | Remove artists from public listings. |
| 14 | Admin: reports | | | ✅ | Review flagged customer/artist reports. |
| 15 | Multi-language UI (English, Assamese, Hindi) | ✅ | ✅ | ✅ | Localisation via Flutter intl; set at sign-in/Settings. |
| 16 | Google Sign-In | ✅ | ✅ | ✅ | Only auth method; no email/password, no SMS. |
| 17 | Crashlytics + App Check | ✅ | ✅ | ✅ | Crash reporting + app integrity (debug/Play Integrity). |
| 18 | Remote Config | ✅ | ✅ | ✅ | Feature flags / remote toggles. |

## Role summaries

### Customer
- Browse, search, and filter artists.
- View artist profiles and availability.
- Request bookings; accept artist responses.
- WhatsApp handoff to artists.
- Leave reviews and ratings.
- Favourite artists; offline cached listings.
- Multi-language UI.

### Artist
- Manage profile, bio, location, contact details.
- Upload compressed work photos.
- Set availability calendar.
- Handle booking requests (accept/decline/counter).
- Receive reviews and ratings.
- WhatsApp handoff to customers.
- Multi-language UI.

### Admin
- Verify or reject artist profiles.
- Hide artists from public listings.
- Review reports.
- Multi-language UI.

## Implementation notes

- Features are organised under `lib/features/<feature>/` with `domain/` (interfaces/entities) and `data/` (Firestore implementations).
- State is managed with Riverpod providers; navigation with GoRouter.
- Offline behaviour uses `connectivity_plus` and cached provider state.
- No Cloud Functions or Cloud Storage; photos are compressed documents in Firestore.
