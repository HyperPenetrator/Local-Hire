# Visual design system (the app must look like docs/design/index.html)

> Part of the Dhulia spec pack. The reference page is `docs/design/index.html`. Open it in a browser: it shows four screens in phone frames. Screenshots of them live in `docs/design/screens/`. When code and this document disagree, this document wins. When this document and the reference page disagree, the reference page wins.

## 7.1 Character
Warm, clean and confident, drawn from the **gamosa**, the white Assamese cloth with a woven red border. White surfaces, deep red as the single strong colour, a dark river-green for secondary actions, and small gold touches. The one memorable element is the **gamosa band** (7.4). Everything else stays quiet.

## 7.2 Tokens
Create `lib/core/theme/app_tokens.dart` and use ONLY these values. Never write a colour, radius or font size directly in a widget.

| Token | Value | Use |
|---|---|---|
| red | `#A8142B` | Primary actions, wordmark, active tab, selected language, main buttons |
| redDark | `#7D0E20` | Screen titles on large headings, prices, darker accents |
| ink | `#1D1A1A` | Body text |
| muted | `#6F6764` | Secondary text, labels, inactive tabs |
| bone | `#FBFAF7` | App background |
| paper | `#FFFFFF` | Cards, app bar, bottom tabs, form fields |
| line | `#E6E0D8` | All 1 px borders and dividers |
| river | `#0F4448` | Selected chips, verified badge, secondary (outlined) buttons, info accents |
| riverTint | `#DCEBE8` | District tags, positive pills |
| infoTint | `#EEF5F3` | Info box background |
| sand | `#F1ECE4` | Neutral tags and neutral pills |
| gold | `#C8962C` | Rating star only |
| amber / amberText / amberLine | `#FFF1D0` / `#5B4200` / `#ECD9A2` | Offline banner and Pending sync pill |
| struck / struckText | `#F4EFE9` / `#B4AAA2` | Unavailable calendar days |
| dashed | `#B9AFA5` | Dashed filter buttons |

Photo placeholder gradients (used only when an artist has no photo yet): `#F4C95D` to `#C8512C` (160 deg), `#7FC1B6` to `#0F4448`, `#E9A0B0` to `#7D0E20`. Artist detail hero placeholder: 150 deg, `#F4C95D` 0%, `#C8512C` 55%, `#7D0E20` 100%.

## 7.3 Typography
- **Headings** (wordmark, screen titles, artist name on detail) use a serif: Noto Serif Bold, with Noto Serif Bengali Bold (covers Assamese) and Noto Serif Devanagari Bold (Hindi) as fallbacks. Bundle only these three Bold files as assets in `assets/fonts/` (they are free, SIL Open Font License). Do NOT use the `google_fonts` package (it downloads fonts at runtime and breaks offline use).
- **Everything else** uses the system font (Android's Roboto/Noto handles Assamese and Hindi).
- Sizes (logical px): wordmark 30, screen title 20 (line height 1.2), artist name on detail 21, card title 15 bold, body 14, meta and chips 12, bottom-tab label 10.5, buttons 14 semibold (small buttons 12.5).
- Sentence case everywhere. No all-caps labels. No arrows added to button text.

## 7.4 Signature element: the gamosa band
A 9 px tall red band (`red`) with a lattice of small white diamonds on a 9 px tile, full width. Build it as one reusable `GamosaBand` widget (a `CustomPainter` or a repeated 9x9 tile). Place it directly under the status bar on: Home, Booking request, Requests, Language picker, Sign-in and Role selection. The artist detail screen has the photo hero instead of the band.

## 7.5 Shapes (deliberately not all the same)
Radii are given as top-left, top-right, bottom-right, bottom-left.
- Artist card and request card: **14, 14, 14, 4**. Border 1 px `line`, fill `paper`, **no shadow**.
- Card photo (76 x 84): **10, 10, 4, 10**.
- Primary button: **12, 12, 12, 3**. Other buttons: **12** all round.
- Chips and language pills: **fully round (15)**. Search field: **22**. Form fields: **10**. Info/boxes: **12**. Tags: **5**. Filter buttons: **6** with a 1 px `dashed` `dashed` border.
- Info box: **4** radius with a 3 px `river` left border on `infoTint`.
- No elevation or drop shadows anywhere. Structure comes from borders and spacing.

## 7.6 Spacing
Screen side padding **14**. Card inner padding **10 to 12**. Gap between cards **10**. Gap between chips **6**. App bar padding **10 / 14 / 4**. Minimum tap target **48 x 48 dp** even where the mock-up looks smaller.

## 7.7 Components
- **Language pills** (app bar, right side): "অসমীয়া", "হिन्दি", "English". **12 px**, 1 px `line` border. Selected: `red` fill, white text.
- **Category chip:** **12 px**, `paper` fill, 1 px `line`. Selected: `river` fill, white text.
- **Verified badge:** **15 px** `river` circle with a white check, next to the artist name.
- **Rating:** gold star, then "4.8 (32)" in the price line.
- **Price:** **13 px semibold** `redDark`, written "From ₹8,000".
- **Buttons:** primary (`red` fill, white text), secondary (1.5 px `river` outline, `river` text, `paper` fill), quiet (1 px `line` outline, `muted` text), on-dark (white outline, used inside the dark toast).
- **Pills** (status): amber pill "Pending sync", river-tint pill for positive (for example "5 from Dipankar"), sand pill for neutral. **11 px**, radius **10**. The existing SyncChip must use these pills.
- **Offline banner:** full width under the band, `amber` fill, `amberText` text, **12 px**, 1 px `amberLine` bottom border.
- **Toast:** `ink` fill, white text, radius **12**, **12.5 px**.
- **Bottom tabs:** `paper`, 1 px top `line`. Icon 17 plus label **10.5**. Active tab `red` and semibold; inactive `muted`. Customer tabs: Browse, Saved, Bookings, Profile. Artist tabs: Requests, Calendar, My profile. Use Material icons, not emoji.
- **Calendar day states:** normal; unavailable (`struck` fill, `struckText`, line-through); selected (`red` fill, white).
- **Empty photo:** a category icon (dhol, dancer, band; simple Material icons are fine) on a placeholder gradient. Real photos replace it. Emoji in the reference page are stand-ins only.

## 7.8 Screen blueprints (top to bottom)

**Customer Home (Browse)**
Status bar, gamosa band, app bar (wordmark "Dhulia" left, language pills right), title "Find artists for your event" (serif 20), search field, category chips (All, Bihu dancer, Dhulia, Dhol, Pepa, Band), three dashed filter buttons (district, date, budget), then artist cards (photo left; name with verified badge, category, districts, rating and price on the right), bottom tabs.

**Artist detail**
Photo hero 170 px high with a round white back button (top left) and a dark "1/4" counter (bottom right); name in serif 21 with badge; rating line; tags (category tags in `sand`, district tags in `riverTint`, language tags in `sand`); bio; "Unavailable dates" box with a 7-column month calendar; price box ("From ₹8,000 per event" plus one line of terms); two outlined buttons side by side (Call, WhatsApp); full-width primary button "Send booking request".

**Booking request**
Gamosa band; title "Request <artist name>"; fields with small `muted` labels above: Event date (with a river-green "Available" line), Type of event (chips), Where (district plus place), Guests (chips), Note for the artist; info box about the phone number being shared; primary button "Send request"; after sending, the dark toast "Request saved. It will be sent when you are back online." with an on-dark button "Also message <artist> on WhatsApp".

**Artist requests**
Gamosa band; amber offline banner when offline; title "Requests"; underlined tabs New / Accepted / Past (active `red` with 2.5 px underline); request cards (title "Wedding on 14 Apr 2027", two `muted` lines, a status pill, then three small buttons: Accept primary, Decline quiet, Counter price secondary); a card for a clashing date with a sand pill; a past card with a river-tint review pill; bottom tabs.

## 7.9 Applying the style to the other screens
Language picker, Sign-in, Role selection, Phone entry, Artist profile editor, Availability calendar, Reviews, Favourites, Admin, Settings and Report dialog have no mock-up. Build them from the same parts: gamosa band under the status bar where it is a full-screen page, serif title, `paper` cards with the 14/14/14/4 shape, the button, chip, pill and field styles above, and the same spacing. Do not introduce new colours, shadows or gradients.

## 7.10 Do not
- Do not use Material's default purple or a seed-generated colour scheme. Set every colour explicitly from the tokens.
- Do not use shadows, elevation, glass effects or gradients (except photo placeholders).
- Do not give every element the same corner radius.
- Do not hardcode colours, radii or font sizes in widgets; use the theme.
- Do not make text smaller than the sizes above. The layout must still fit at 1.3x text scale.
- Do not use a wordmark smaller than 30 px.
