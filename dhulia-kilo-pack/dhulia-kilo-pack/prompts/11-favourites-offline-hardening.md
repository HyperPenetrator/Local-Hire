# Prompt 11: Favourites and offline hardening

**Goal:** favourites that work offline, then prove the whole offline contract with the full test suites.

## Before you start (human steps)
- Have one 4GB RAM Android phone ready for Suite E, and an emulator with a network on/off option.

## Paste into Kilo
```text
Read AGENTS.md, docs/04-offline.md (all of it) and docs/05-photos.md. Do ONLY this step.

1. Favourites: users/{uid}/favourites/{artistId} (fields: addedAt). Heart toggle on cards and detail, a Favourites screen, works offline (optimistic update, test B6). Rules: only the owner can read or write their favourites. Add a rules test.
2. Audit the whole app against the table in 3.1.1: for every row, check the behaviour matches (offline read, offline write, states shown). Fix any gaps.
3. Complete every test in Suites A, B, C and D and photo tests P1 to P8 that is not yet written. Tests that need network toggling (D1, D2, D3, D4, D5, D6, D7, D8, D10, D11, D12) go in integration_test/ with a device tag, and a small helper that switches the emulator network on and off. List them in docs/offline-test-runbook.md with the exact command to run each.
4. Write docs/suite-e-checklist.md from Suite E (the manual device checklist) as a printable checklist with pass/fail boxes.
5. Make sure CI runs Suites A, B and C. Device-tagged tests are excluded from CI and run by hand.
6. Report: which tests pass in CI, which I must run by hand, and any behaviour in 3.1 you could not make work.

Run flutter analyze, flutter test and the rules tests until clean. Summarise.
```

## Check yourself (you, on a device)
- Run the device-tagged tests listed in `docs/offline-test-runbook.md`.
- Go through `docs/suite-e-checklist.md` on a 4GB phone. Note failures and paste them back to Kilo using the "fix a failing test" template.
- Exit criteria in `docs/04-offline.md`: zero duplicate bookings across 100 scripted retry runs, and cold start offline under 3 seconds.

## Commit message
`feat: favourites and full offline test coverage`
