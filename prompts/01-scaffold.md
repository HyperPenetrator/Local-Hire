# Prompt 01: Scaffold the app

**Goal:** a clean Flutter project with theme, three languages, language picker, routing and CI. No Firebase yet.

## Before you start (human steps)
- Have your Android package name ready (for example `in.yourname.dhulia`).
- Download Noto Serif, Noto Serif Bengali and Noto Serif Devanagari (Bold 700) from Google Fonts into `assets/fonts/` (free, open licence).
- Create an empty GitHub repository (private is fine) and push your initial commit with `AGENTS.md`, `docs/` and `prompts/`.

## Paste into Kilo
```text
Read AGENTS.md, then docs/00-overview.md, docs/01-stack-limits-safety.md and docs/07-design-system.md. Do ONLY this step. Do not add Firebase yet.

1. Create the Flutter project in the repo root, Android only: flutter create --platforms=android --org <ORG> --project-name dhulia . The Android application id must be <PACKAGE>.
2. Create the folder layout from section 4.6: lib/core, lib/features/{auth,artists,booking,reviews,favourites,admin}/{data,domain,presentation}, lib/l10n, firebase/, worker/, rules_test/, integration_test/, test/. Put a .gitkeep in empty folders.
3. Add only these packages, with exact pinned versions: flutter_riverpod, go_router, shared_preferences, intl, uuid, flutter_localizations (from the SDK). Dev packages: mocktail, flutter_lints. Commit pubspec.lock.
4. Theme and design tokens exactly as in docs/07-design-system.md (explicit colours, no seed colour, no shadows, serif headings with bundled Bold fonts, the gamosa band, asymmetric card and button shapes), light only, large touch targets, and text that still fits at 1.3x text scale. Create lib/core/theme/app_tokens.dart and the shared widgets GamosaBand, LanguagePills, PrimaryButton and AppCard now, and build the language picker and splash from them so they match docs/design/index.html.
5. Localisation with l10n.yaml and ARB files app_as.arb, app_hi.arb, app_en.arb. Keys: appName, chooseLanguage, continueButton, languageAssamese, languageHindi, languageEnglish, offlineBanner, backOnline. Write sensible Assamese and Hindi text and list every string you are unsure about in docs/translation-review.md so a native speaker can check it.
6. Screens: Splash (decides the route), Language picker (first launch only; saves the choice with shared_preferences), and a placeholder Home. Use go_router. The app locale follows the saved choice.
7. CI: .github/workflows/ci.yml running flutter pub get, flutter analyze and flutter test on every push and pull request. Add .github/dependabot.yml for pub and github-actions.
8. Tests: (a) ARB key parity: all three ARB files have identical key sets (this is test B7); (b) widget test: picking a language saves it and moves to Home; (c) widget test: app starts on the picker on first launch and on Home afterwards.

Run flutter analyze and flutter test until both are clean. Then summarise what you built and anything I must do by hand.
```

## Check yourself
- `flutter run` on a phone or emulator shows the picker once, then Home.
- Switching language changes the text.
- CI is green on GitHub.

## Commit message
`feat: scaffold app, theme, localisation, language picker, CI`
