# Local-HIRE — User Guide

Local-HIRE is a folk-artist booking app for Android (iOS supported via Flutter). It serves three user roles:

- **Customers** — browse artists, check availability, and request bookings.
- **Artists** — manage profiles, photos, availability, and booking requests.
- **Admins** — verify artists, hide artists, and review reports.

## 1. Install and sign up

### Requirements
- Android 7.0+ (API 24+) for the APK.
- A Google account (used for sign-in via Google Sign-In).
- Internet connection for browsing and booking; limited offline support for cached listings.

### Install
1. Download the release APK from the project's release artifacts (built per-ABI: `arm64-v8a`, `armeabi-v7a`, `x86_64`).
2. Enable "Install from unknown sources" in your device settings if sideloading.
3. Install the APK and open Local-HIRE.

> Release builds are signed with the debug keystore. Use for sideload or internal testing only — not for Play Store publishing.

### Sign up / sign in
1. Open the app and tap **Sign in with Google**.
2. Choose your Google account and grant the requested permissions.
3. On first sign-in, you are prompted to select your role: **Customer**, **Artist**, or (if you are an admin) sign in with an admin UID.
4. Choose your language: **English**, **Assamese**, or **Hindi**. This can be changed later in Settings.

> Local-HIRE does not use SMS phone login or email/password auth. Google Sign-In is the only authentication method.

## 2. Customer guide

### Browse and search artists
- Open the **Home** tab to see the artist listing.
- Use the search bar to search by artist name or craft.
- Filter artists by availability date using the date picker.
- Tap **Favourite** (heart) on an artist to save them to your Favourites tab.

### Check availability
- Open an artist's profile to view their available dates.
- Availability is shown per day; blocked/unavailable dates are greyed out.

### Request a booking
1. From an artist's profile, select a date and tap **Request booking**.
2. Enter your booking details and submit.
3. The artist receives the request and can accept, decline, or counter it.
4. You are notified of the artist's response via push notification.

### WhatsApp handoff
- On a booking or artist profile, tap the WhatsApp icon to open a WhatsApp chat with the artist (requires `SUPPORT_WHATSAPP_NUMBER` or the artist's number configured).

### Reviews and ratings
- After a booking is completed, you can rate the artist (1–5 stars) and leave a review.
- Reviews are public on the artist's profile.

### Favourites and offline
- Your favourites and recently viewed listings are cached for offline browsing.
- An offline banner appears at the top when you have no internet; cached data is shown where available.

### Settings
- Change language, view app version, and access support/privacy links (if configured via build-time variables).

## 3. Artist guide

### Manage your profile
1. Open the **Profile** tab.
2. Edit your display name, craft, bio, location (district), and contact details.
3. Upload up to N photos of your work. Photos are compressed before storage.
4. Set your availability calendar (available vs. blocked dates).

### Handle booking requests
1. Open the **Requests** tab to see incoming booking requests.
2. For each request, choose **Accept**, **Decline**, or **Counter** (propose a different date/price).
3. The customer is notified of your decision via push notification.
4. Use the WhatsApp handoff to coordinate details directly.

### Reviews
- Completed bookings allow customers to rate and review you. Reviews appear on your public profile.

## 4. Admin guide

Admin access is restricted to verified admin UIDs (configured in Firestore/security rules, not self-assignable in-app).

### Verify artists
1. Open the **Admin** tab → **Artists**.
2. Review unverified artist profiles and documents.
3. Tap **Verify** to approve an artist (they gain full booking privileges) or **Reject** with a reason.

### Hide artists
- Tap **Hide** on an artist to remove them from public listings (for policy violations or inactivity). Hidden artists are not shown to customers but retain their data.

### Reports
- View customer/artist reports flagged for review. Take action (dismiss, warn, suspend) as appropriate.

## 5. Language support

Local-HIRE supports **English**, **Assamese**, and **Hindi**. Switch languages in Settings or at first sign-in. All UI strings are localised.

## 6. Troubleshooting

| Issue | Fix |
|---|---|
| Can't sign in | Ensure internet and a valid Google account. Check Firebase App Check status. |
| Artists not loading | Check internet; try offline/cached listings. Confirm date filter isn't too restrictive. |
| Push notifications not arriving | Confirm FCM is enabled; check the Cloudflare Worker push endpoint configuration. |
| App crashes on launch | Send the crash report via Crashlytics; ensure you are on the latest APK. |
| Language not changing | Restart the app after selecting a new language in Settings. |

## 7. Support

- In-app Settings → Support (WhatsApp link, if configured).
- Privacy policy link in Settings (if `PRIVACY_POLICY_URL` is configured).
