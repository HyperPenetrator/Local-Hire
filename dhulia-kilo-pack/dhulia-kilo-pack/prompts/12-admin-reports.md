# Prompt 12: Admin and reports

**Goal:** you can verify artists, hide bad profiles and see reports, with no admin power in the public app.

## Before you start (human steps)
- In the Firebase console, create the document `admins/<your-uid>` (an empty document). Your uid is on the Authentication tab.

## Paste into Kilo
```text
Read AGENTS.md, docs/02-features-screens.md (5.5, 5.6), docs/01-stack-limits-safety.md (4.3) and docs/03-data-model-rules.md. Do ONLY this step.

1. Report button on every artist profile (reason picker plus optional note, max 200 chars). Creates reports/{reportId} (client-generated id) with artistId, reporterId, reason, createdAt. Users can create reports but cannot read, edit or delete them. Works offline (queued).
2. Admin screen, visible only when the signed-in user has a document in the admins collection. Tabs: Pending verification (artists with verified == false and a completed profile), Reports (newest first, with the artist and reason), and Hidden artists. Actions: set verified true or false, set hidden true or false. Use one-time reads with pagination.
3. Rules: only users with a document in admins can change verified and hidden on any artist, and can read reports; nobody can delete artists, and the admins collection itself cannot be written from the app. Rules tests: non-admin cannot change verified or hidden (C8), admin can, non-admin cannot read reports, user can create a report.
4. Hidden artists disappear from lists and detail for everyone except the artist and admins. Confirm the discovery queries already exclude them.
5. Tests: rules tests above, widget tests for the admin screen with a fake repository (admin vs non-admin), and a widget test for the report dialog.

Run flutter analyze, flutter test and the rules tests until clean. Summarise.
```

## Check yourself
- Your account sees the Admin screen; a second account does not.
- Setting `hidden` removes an artist from the customer list.
- A non-admin cannot flip `verified` (rules test C8).

## Commit message
`feat: admin verification, hiding and reports`
