# Overview, principles and scope (sections 1, 2, 3, 6, 9, 11)

> Part of the Dhulia spec pack. Section numbers (for example 3.1.2 or 4.5) match the cross-references in the other files. The map is in README.md.

## 1. What we're building
A mobile app (Android first) where people in Assam and the Northeast can find and book folk artists for weddings, Bihu functions, community pujas and festivals: Bihu dancers, Dhulia/Dhol players, Pepa/Gogona/Toka musicians, Bihu troupes, and local bands.

Artists get a simple profile and a steady stream of enquiries. Customers get a trusted, searchable list with samples, prices and reviews, instead of relying on word of mouth.

## 2. Target users
- **Customers:** families planning weddings, organisers of Bohag/Magh/Kati Bihu events, club and puja committees, college fest committees, event planners.
- **Artists:** individual performers and troupe leaders, often with low-end Android phones, limited English, and patchy internet.

## 3. Design principles
1. **Low-end Android first.** Keep APK small, avoid heavy animation, test on a phone with 4GB RAM minimum.
2. **Offline-tolerant.** Browsing previously loaded artists and viewing saved bookings must work with no network. Writes queue and sync later.
3. **Language:** Assamese, Hindi and English from day one using i18n files. No hardcoded UI strings.
4. **Google Sign-In.** One tap on any Android phone, free, no SMS fees. The user's phone number is collected on their profile (for the call and WhatsApp buttons), not used to log in. No email/password screens.
5. **WhatsApp and calls are the main contact channel.** Do not build in-app chat in the MVP.
6. **Data-light media.** Photos compressed on upload; videos are linked (YouTube/Instagram/Facebook) rather than uploaded in the MVP.

## 6. Out of scope for MVP
In-app chat, in-app payments, video upload, live location, iOS release, multi-city beyond Assam and the Northeast, subscription plans.

## 9. Seasonal considerations
- **Wedding season:** roughly November to February
- **Magh Bihu:** mid-January
- **Bohag Bihu:** mid-April (the biggest demand spike for Bihu dancers and Dhulis)
- **Kati Bihu and puja season:** October

Plan the launch and artist onboarding a month or two before these peaks. A "Bohag Bihu special" home banner should be easy to toggle remotely (Firebase Remote Config).

## 11. Success metrics for the first 3 months
- 100 artist profiles across at least 5 districts
- 50 booking requests sent
- 20 confirmed bookings
- Artist response rate above 60 percent within 24 hours
