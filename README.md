# Dhulia: Kilo Code build pack

A step-by-step pack for building the Dhulia folk-artist booking app with Kilo Code. It contains the rules file, the split-up spec, and one ready-to-paste prompt per build step.

## What is in the pack
```
AGENTS.md              rules Kilo follows on every task (keep in the repo root)
docs/                  the spec, split by topic (07-design-system.md plus design/index.html is the visual target)
prompts/               15 build prompts, run in order, plus helper templates
```
Section numbers inside the docs (like 3.1.2 or 4.5) match across files. The map is at the bottom of AGENTS.md.

## Set up (10 minutes)
1. Install Flutter (stable), Android Studio with an Android SDK, Node.js 20 or newer, Git, and the Firebase CLI (`npm i -g firebase-tools`).
2. Create an empty project folder, `git init`, and copy `AGENTS.md`, `docs/` and `prompts/` into it. Commit.
3. Open the folder in VS Code with the Kilo Code extension.
4. If your version of Kilo does not pick up `AGENTS.md` by itself, copy it into Kilo's project rules folder (`.kilocode/rules/`; check Kilo's current docs for the exact path).
5. Put a screenshot of each phone in `docs/design/index.html` into `docs/design/screens/` (see prompt 14). Kilo matches the app to this design.
6. Decide your Android package name now (for example `in.yourname.dhulia`). Changing it later is painful.

## How to run a step
1. Open `prompts/NN-name.md`. Do the **Human steps first** (console clicks, keys, devices).
2. Start a **new Kilo task** for each prompt. This keeps the context small and the output sharper.
3. Copy the text inside the code block under **Paste into Kilo** and send it. Replace anything in `<angle brackets>`.
4. Let Kilo finish. Run the **Check yourself** list, review the diff, then commit.
5. If something fails, use the helpers in `prompts/_templates.md` instead of rewriting the prompt.

## Order of steps
| # | Prompt | Result |
|---|---|---|
| 01 | Scaffold | Flutter app, theme, 3 languages, language picker, CI |
| 02 | Firebase and sign-in | Google Sign-In, App Check, roles, first Firestore rules |
| 03 | Offline foundation | Connectivity, offline banner, sync states, error handling |
| 04 | Photo engine | Compression, `PhotoRepository`, photo rules |
| 05 | Artist profile | Artist creates and edits their profile with photos |
| 06 | Discovery | Browse, filter, search, artist detail |
| 07 | Availability | Unavailable dates and date filtering |
| 08 | Booking flow | Requests, accept/decline/counter, status rules, WhatsApp message |
| 09 | Push notifications | Cloudflare Worker and FCM |
| 10 | Reviews | Ratings after completed bookings |
| 11 | Favourites and offline hardening | Full offline suites |
| 12 | Admin and reports | Verification, hiding, reports |
| 13 | Polish and release | Settings, delete account, size check, test builds |
| 14 | Apply the design | Restyle an existing build to match `docs/design/index.html` (new builds get this from step 01) |
| 15 | Stitch designs to Flutter | Inventory, decisions, restyle in batches, and real functionality for each new component |

## Tips
- Use a strong coding model for steps 02, 08, 09 and 10 (rules and security matter most there).
- If Kilo offers planning and coding modes, use planning mode first for steps 08 and 09, then switch to coding mode.
- Never paste real keys or service-account files into a Kilo chat. Prompt 09 shows where secrets go.
- Commit after every green step. If a step goes wrong, `git reset --hard` and rerun it.
- Ask a native Assamese and Hindi speaker to review `docs/translation-review.md` (created in step 01) before you publish.
