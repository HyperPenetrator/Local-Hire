# Features and screens (sections 5 and 8)

> Part of the Dhulia spec pack. Section numbers (for example 3.1.2 or 4.5) match the cross-references in the other files. The map is in README.md.

## 5. MVP features

### 5.1 Auth and onboarding
- Language picker on first launch (Assamese / Hindi / English)
- Google Sign-In (one tap)
- Enter your phone/WhatsApp number (needed for the call and WhatsApp buttons; format check only)
- Choose role: **Customer** or **Artist** (a user can switch or hold both later)

### 5.2 Artist profile (artist role)
Fields:
- Name or troupe name
- Category (multi-select): Bihu dancer, Dhulia, Dhol, Pepa player, Gogona, Toka, Bihu troupe, Band, Other
- Group size (solo, 2 to 5, 6 to 15, 15+)
- Districts served (multi-select)
- Starting price and price note (e.g. "per event, within 50 km")
- Languages performed in
- Short bio (max 300 chars)
- Up to 4 photos
- Up to 3 video links (YouTube/Instagram/Facebook)
- Phone and WhatsApp number (entered by the artist, format-checked; the screen warns that customers will see them on the profile)
- Availability calendar: artist marks **unavailable dates** and navigates between months with prev/next buttons

### 5.3 Discovery (customer role)
- Home screen with category chips and a search bar
- Filters: district, category, budget range, group size, event date (hides artists unavailable that date)
- Query note: Firestore allows only one `array-contains` per query, so query by district on the server and apply category, budget, group size and date filters in memory on each 20-artist page (fetch up to 3 more pages if too few remain). Name search uses a prefix match on `nameLower` and takes the place of the district query when used.
- Artist card: photo, name, category, district, starting price, rating, verified badge
- Artist detail page: photos, video links, bio, price, calendar view, reviews, buttons for **Call**, **WhatsApp**, **Send booking request**
- Save/favourite artists (works offline)

### 5.4 Booking request flow
1. Customer picks the date, event type (wedding, Bihu function, puja, college fest, private party, other), location (district + village/town text), approximate audience size, and a note. The customer's phone number is copied from their profile onto the request.
2. Request is stored in Firestore with status `pending`.
3. Artist gets a push notification (see 4.5) and sees it in their **Requests** tab. The customer is also offered a one-tap, pre-filled WhatsApp message to the artist as a backup.
4. Artist can **Accept**, **Decline**, or **Propose different price**.
5. On Accept, the date is blocked on the artist calendar. Both sides see a confirmation screen with each other's contact details.
6. After the event date, the customer is prompted to leave a rating (1 to 5) and a short review.

Statuses: `pending`, `accepted`, `declined`, `counter_offered`, `completed`, `cancelled`.

### 5.5 Trust and safety
- **Verified badge** set manually by admin after a video call or a reference check
- Report profile button
- Only customers with a `completed` booking can leave a review
- Artist phone and WhatsApp numbers are public on the profile (the artist is told this when entering them). Customer phone numbers are stored on the booking request and are visible only to that booking's artist and customer.
- Phone numbers are not OTP-verified, so the admin-checked **Verified** badge is the trust signal customers should rely on

### 5.6 Basic admin
A minimal in-app admin screen (restricted to users with a document in the `admins` collection) to verify artists, hide profiles and view reports. A Firebase console workflow is acceptable for the very first release.

### 5.7 Remote-config home banner
A promotional or informational banner at the top of the customer home screen. The flag and copy (title, subtitle, optional link) are set in Firebase Remote Config per locale, so they can change without an app update. When disabled, offline, or the copy is missing, no banner is shown. See `lib/features/home/`.

### 5.8 Account deletion
A user can delete their account from Settings. The flow deletes every Firestore document owned by the user, anonymises personal fields (customerPhone, locationText, note) on their bookings and text/customerId on their reviews, then deletes the Firebase Auth user. Bookings and reviews are blanked, not deleted, so the booking/review history stays intact for the other party. See `lib/features/auth/data/account_deletion_service.dart` and `lib/features/auth/data/firestore_account_repository.dart`.

## 8. Screens
1. Splash and language picker
2. Sign in with Google
3. Role selection
4. Customer home (categories, search, featured)
5. Search results with filters
6. Artist detail
7. Booking request form
8. My bookings (customer)
9. Artist profile editor
10. Requests inbox (artist)
11. Availability calendar (artist)
12. Favourites
13. Settings (language, logout, support, admin)
