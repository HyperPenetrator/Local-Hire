# Prompt 06: Discovery (browse, filter, search, detail)

**Goal:** customers can find artists quickly, with very few reads and small downloads.

## Before you start (human steps)
- Add 10 to 20 test artists (use the app with a few test Google accounts, or ask Kilo for a debug-only seeding tool that uses the emulator, not production).

## Paste into Kilo
```text
Read AGENTS.md, docs/02-features-screens.md (5.3 and its query note), docs/01-stack-limits-safety.md (4.2), docs/05-photos.md (3.2.2, 3.2.3) and docs/04-offline.md (3.1.1, 3.1.2). Do ONLY this step.

1. Customer Home: category chips, a search bar, and a paginated artist list (20 per page, cursor-based, load more on scroll). Cards show coverThumb, name, category, district, starting price, rating (ratingSum / ratingCount) and the verified badge. Lists must read artist documents only, never photo documents (test P6).
2. Filters: district, category, budget range, group size. Per the query note in 5.3: query by district on the server (array-contains), then apply the other filters in memory on each page, fetching up to 3 more pages when too few results remain. Name search uses a prefix match on nameLower and takes the place of the district query. Exclude hidden artists. Document these limitations in a code comment.
3. One-time reads (get) for lists, never realtime listeners for lists. Cache first: repeat visits use the Firestore cache. Show StaleLabel when offline.
4. Artist detail: swipeable photo gallery (max 4 photo reads, loaded only when the screen opens; test P8), full-screen pinch-to-zoom, bio, price, languages, video links (open externally), reviews area (empty placeholder for now), buttons Call and WhatsApp (url_launcher, add it with a pinned version) and Send booking request (disabled placeholder until prompt 08). The calendar view is added in prompt 07.
5. Empty, loading and error states for every screen. Offline never-loaded list shows the offline empty state, not a spinner loop (test B4); a cached list shows with the Last updated label (test B5).
6. Handle resource-exhausted with the friendly message (B8).
7. Tests: filter logic unit tests, pagination test with a fake repository, B4, B5, P6, P7, P8, and a widget test of the card.

Run flutter analyze and flutter test until clean. Summarise, and report how many Firestore reads one browsing session of the home list plus one detail page makes.
```

## Check yourself
- Home list loads about 20 artists; scrolling loads the next 20.
- Airplane mode after browsing: previously seen artists still show.
- Firebase console usage tab: reads stay low while browsing.

## Commit message
`feat: discovery list, filters, search and artist detail`
