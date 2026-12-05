# Prompt 03: Offline foundation

**Goal:** the shared building blocks every later feature uses to behave well offline.

## Before you start (human steps)
None.

## Paste into Kilo
```text
Read AGENTS.md, docs/00-overview.md (section 3), docs/04-offline.md and docs/01-stack-limits-safety.md (4.2). Add connectivity_plus (exact pinned version). Do ONLY this step.

Build in lib/core/:
1. ConnectivityService: combines connectivity_plus with a real reachability check (a lightweight Firestore server read with a short timeout), so Wi-Fi without internet counts as offline. Expose a Riverpod provider with an isOnline stream. (Tests A1, A2)
2. OfflineBanner: appears after 3 seconds offline with "Offline. Your changes will be sent when you reconnect.", then a short "Back online. Syncing..." after reconnecting. Wrap the app shell with it. Strings in all three languages. (Test B1)
3. SyncState (pending sync, syncing, failed, synced) and a SyncChip widget, derived from Firestore snapshot metadata (hasPendingWrites, isFromCache) by a helper that accepts DocumentSnapshot and QuerySnapshot. (Test B2)
4. IdGenerator producing UUID v4 for every client-generated id. (Test A6)
5. AppError: map FirebaseException codes (unavailable, permission-denied, resource-exhausted, not-found, etc.) to typed errors with friendly, localised messages. resource-exhausted shows "Busy right now, please try again later." (Test B8)
6. StaleLabel widget showing "Last updated: <time>" for cached lists, and a helper that marks data older than 30 days as stale.
7. writeOptimistic(): a helper for UI code that starts a Firestore write WITHOUT awaiting the server, returns immediately, and exposes the pending state (this is the project rule: never await a Firestore write in the UI).

Tests: A1, A2, A6, B1, B2, B8 exactly as described in docs/04-offline.md, using mocktail fakes. Run flutter analyze and flutter test until clean. Summarise.
```

## Check yourself
- Turn on airplane mode in the running app: the banner appears after about 3 seconds and disappears when you turn it off.
- All new strings exist in the three ARB files (the parity test passes).

## Commit message
`feat: offline foundation (connectivity, banner, sync state, errors)`
