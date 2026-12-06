# Prompt 14: Apply the design to the existing app

**Goal:** make the real app look like `docs/design/index.html`. Use this if you already built steps 01 to 13 with an earlier version of the pack. (New builds get the design from prompt 01 onward, and this prompt is then a final polish pass.) This step changes presentation only: no behaviour, data, rules, routes or tests of logic.

## Before you start (human steps)
1. Copy `docs/07-design-system.md` and `docs/design/index.html` into your repo's `docs/` folder (keep the same paths). Update `AGENTS.md` from this pack so it points at the design rules.
2. Download these three font files from Google Fonts (free, open licence), Bold 700 only: **Noto Serif**, **Noto Serif Bengali**, **Noto Serif Devanagari**. Put them in `assets/fonts/`.
3. Open `docs/design/index.html` in Chrome at 100% zoom. Take one screenshot of each of the four phones and save them as `docs/design/screens/1-browse.png`, `2-detail.png`, `3-booking.png`, `4-requests.png`. If your Kilo model accepts images, attach all four to the chat as well.
4. Run the app on your phone or emulator and take your own screenshot of each of those four screens (same names with `-app` added) so you can compare afterwards.

## Paste into Kilo
```text
Read AGENTS.md and docs/07-design-system.md completely. Then open docs/design/index.html (read its CSS and markup) and look at the screenshots in docs/design/screens/ if you can view images. They are the visual target. The app already works. Change ONLY presentation: theme, shared widgets and screen layouts. Do not change behaviour, data, routes, rules or the logic of any test. Work in this order and run flutter analyze and flutter test after each part.

Part A, foundations
1. Create lib/core/theme/app_tokens.dart with every token from 7.2 (colours, radii as BorderRadius values, spacing, text sizes). Build ThemeData from the tokens only: explicit ColorScheme (no seed colour), text theme per 7.3, button, chip, input, card and tab themes per 7.5 to 7.7. No elevation or shadows. Register the three bundled Bold fonts in pubspec.yaml as assets (not the google_fonts package) and use them for headings with the Bengali and Devanagari fonts as fallbacks.
2. Build shared widgets in lib/core/widgets/: GamosaBand (7.4), LanguagePills, AppCard (14/14/14/4 shape, 1px border, no shadow), PrimaryButton, SecondaryButton, QuietButton, CategoryChip, StatusPill (amber, river tint, sand), VerifiedBadge, RatingText, PhotoPlaceholder (gradient plus category icon), OfflineBanner (restyle the existing one), and restyle the existing SyncChip to use StatusPill. Keep their public behaviour the same.
3. Bottom navigation per 7.7 (customer and artist variants) using Material icons.

Part B, the four reference screens (match docs/design/index.html as closely as Flutter allows)
4. Customer Home (7.8), 5. Artist detail, 6. Booking request including the toast, 7. Artist requests including the offline banner and pills. Use the existing providers and repositories; only change the widget tree and styling.

Part C, every other screen (7.9)
8. Language picker, Sign-in, Role selection, Phone entry, Artist profile editor, Availability calendar (day states per 7.7), Reviews, Favourites, Admin, Settings, Report dialog, Delete-account dialog. Same parts, same tokens.

Part D, checks
9. Search the code for hardcoded colours (Color(0x...), Colors.), radii and font sizes outside lib/core/theme and lib/core/widgets, and replace them with tokens.
10. Verify nothing overflows at 1.3x text scale and that every tap target is at least 48 x 48.
11. Add golden tests (flutter_test matchesGoldenFile, tagged "golden", excluded from CI) for the four reference screens using fake data from the existing fakes: Browse, Detail, Booking request, Requests. Generate the goldens with flutter test --update-goldens --tags golden.
12. Run flutter analyze and flutter test until clean. Then report, for each of the four reference screens, what matches the reference and what still differs and why. Also report the APK size change from the fonts (flutter build apk --release --split-per-abi); if any APK exceeds 30 MB, find the cause.
```

## Check yourself
- Put your `-app` screenshots next to the reference screenshots. Check: red gamosa band under the status bar, serif headings, white cards with the slightly flatter bottom-left corner, no shadows, river-green selected chips, amber offline banner.
- Switch to Assamese and Hindi: headings still render in a serif and nothing is clipped.
- APK size has not jumped by more than a few MB.
- If one screen is still off, use "Fix a visual mismatch" in `prompts/_templates.md`.

## Commit message
`style: apply Dhulia design system to all screens`
