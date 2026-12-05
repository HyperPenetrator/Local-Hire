# Prompt 05: Artist profile

**Goal:** an artist can create and edit a complete profile, with photos, even offline.

## Before you start (human steps)
- Prepare the district list: Assam districts plus districts of the other Northeast states. Kilo will draft it; you must check it against an official list.

## Paste into Kilo
```text
Read AGENTS.md, docs/02-features-screens.md (5.2), docs/03-data-model-rules.md, docs/05-photos.md and docs/04-offline.md (3.1.1, 3.1.4). Do ONLY this step.

1. ArtistRepository (abstract, Firestore, fake) for artists/{uid}. Fields per the data model: name, nameLower, categories[], groupSize, districts[], priceFrom, priceNote, languages[], bio (max 300 chars), coverThumb, videoLinks[], whatsapp, phone, unavailableDates[] (empty for now), verified (false, read-only for the user), ratingSum 0, ratingCount 0, hidden (false, read-only for the user). Keep nameLower in sync with name.
2. Static data assets: categories (Bihu dancer, Dhulia, Dhol, Pepa player, Gogona, Toka, Bihu troupe, Band, Other), group sizes, and a districts list (Assam first, then the other Northeast states). Put the districts in a JSON asset and note in docs/translation-review.md that I must verify it. Names must be localisable.
3. Artist profile editor screen (only for users with role artist): all fields in 5.2, the PhotoGridEditor from the previous step wired in, and a warning next to the phone and WhatsApp fields that customers will see them on the profile. Video links accept only https links to youtube.com, youtu.be, instagram.com or facebook.com; reject anything else. Max 3.
4. Saving works offline using writeOptimistic and shows SyncChip state. Edit with update() of changed fields only, never set() of the whole document (docs/04-offline.md 3.1.4).
5. Profile completeness indicator (name, category, district, price, at least 1 photo) shown on the artist's home.
6. Firestore rules for artists/{uid}: owner can create and update; owner cannot change verified, hidden, ratingSum, ratingCount; everyone signed in can read non-hidden artists (the owner can always read their own); validate field types and lengths (bio at most 300, videoLinks at most 3, categories and districts non-empty). Add rules tests, including C8 (a user setting their own verified to true is denied).
7. Tests: validation unit tests (links, bio length, price), widget tests for the editor (required fields, offline save shows Pending sync), and rules tests.

Run flutter analyze, flutter test and the rules tests until clean. Summarise.
```

## Check yourself
- Create a profile as an artist, kill the app, reopen: it is all there.
- Save with airplane mode on, then reconnect: the chip goes from Pending sync to Synced.
- You cannot save a video link to a random website.

## Commit message
`feat: artist profile editor with photos, rules and tests`
