# Dhulia — Design system (final)

Source of truth for looks. Colours, type, shapes and spacing come from
`lib/core/theme/app_tokens.dart` (`AppColors`, `AppRadii`, `AppSpacing`,
`AppTextSizes`, `AppLineHeights`, `AppFonts`, `AppGradients`). Screens must not
hardcode colours, radii or font sizes — use the tokens and shared widgets in
`lib/core/widgets/` and `lib/core/widgets/chips.dart`.

## Colours (light only)

| Token | Hex | Use |
|---|---|---|
| ink | `#0F4448` | primary text, headings |
| paper | `#FFFFFF` | surfaces |
| bone | `#FBF8F2` | page background |
| red | `#B8322A` | brand, active tab underline |
| river | `#0F4448` | accepted/positive accents |
| muted | `#6B6B6B` | secondary text |
| line | `#E4DED2` | borders, dividers |
| amber | `#FFF1D0` | offline banner, pending sync pill |
| amberText | `#5B4200` | amber text |
| amberLine | `#ECD9A2` | amber bottom border |
| sand | `#F4C95D` | photo placeholder start |
| clay | `#C8512C` | photo placeholder end |

## Type

- Display/headings: **Crimson Pro** (serif), Bold 700.
- Body/labels: **Lato**.
- Bengali: **Noto Sans Bengali**; Devanagari: **Noto Sans Devanagari**.
- Sizes: wordmark 30, screenTitle 20, titleMd 16, body 14, bodySm 13, meta 12,
  chip 12, tiny 10. Line heights 1.2–1.4 per `AppLineHeights`.
- Fonts are bundled in `assets/fonts/` (Noto Serif, Noto Serif Bengali,
  Noto Serif Devanagari, plus Crimson Pro/Lato per stack). Never use a system
  fallback for brand text.

## Shapes

- Radii: xs 4, sm 6, default 10, md 12, lg 14, xl 22, full 9999; asymmetric
  `card` (top 14, bottom 4) and `primaryButton` (12 top, 3 bottom) per
  `AppRadii`.
- Chips: 15 radius (pill). Search field: 22. Tags: 5.
- No shadows. No default Material purple. No gradients except the gamosa band
  and photo placeholders (defined in `AppGradients`).

## Spacing

- Screen side: 14. Card inner: 10–12. Card gap: 10. Chip gap: 6. App bar
  horizontal: 14, top 10, bottom 4. Min tap target: 48×48 (`AppSpacing.minTapTarget`).

## Components

- `GamosaBand` — decorative gamosa stripe at the top of home/artist screens.
- `AppCard` — asymmetric card (top 14, bottom 4) for artist/booking listings.
- `PrimaryButton` / `SecondaryButton` — 12 top, 3 bottom radius.
- `SearchField`, `CategoryChip`, `LanguagePills`, `FavouriteHeart`.
- `OfflineBanner` — full width under the gamosa band when offline, amber fill,
  12 px, 1 px amberLine bottom border.
- `PendingSync` pill — amber/amberText for queued offline writes.
- `HomeBanner` — remote-config promo/info banner (amber fill when shown).

## Rules

- Light only (no dark theme in this release).
- Text must fit at 1.3× text scale (test with the longest Assamese/Hindi labels).
- Touch targets at least 48×48.
- All user-facing strings in `app_as.arb`, `app_hi.arb`, `app_en.arb`.
- No shadows, no gradients beyond the two defined, no default purple.