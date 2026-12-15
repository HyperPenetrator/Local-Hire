# Helper prompts

Use these between steps. Replace anything in `<angle brackets>`.

## Fix a failing test
```text
Read AGENTS.md. This test fails: <test name or paste the output>. Find the root cause in the code under test (not in the test), fix it, and rerun flutter analyze and flutter test. Do not delete, skip or weaken any test. If you believe the test itself is wrong, explain why and wait for me.
```

## Debug something on a device
```text
Read AGENTS.md. Problem on a real phone: <what you did, what you expected, what happened>. Logs: <paste>. First list your top 3 hypotheses and how you would confirm each. Then check them one by one, fix the cause, and add a test that would have caught it.
```

## Review the last step
```text
Read AGENTS.md and the docs the last prompt referenced. Review the uncommitted changes (git diff) against the docs. List: (1) anything the docs require that is missing, (2) anything built that the docs do not ask for, (3) security problems in firestore.rules or secrets handling, (4) strings missing from any of the three ARB files, (5) reads, writes or data transfer that threaten the free limits in docs/01-stack-limits-safety.md (4.2). Do not change code yet; report only.
```

## Stuck in a loop
```text
Stop. Do not make further changes. Summarise in 5 lines: what you were trying to do, what you tried, what failed, what you think the real blocker is, and the smallest thing I could do or decide to unblock you.
```

## Rules review
```text
Read docs/03-data-model-rules.md and firebase/firestore.rules. For every collection and subcollection, list who can read, create, update and delete, and mark any rule that is broader than the docs allow. Then list rules tests that are missing. Do not change anything until I approve.
```

## Free-limit audit
```text
Read docs/01-stack-limits-safety.md (4.2). Walk through the code for these flows and count Firestore reads, writes and bytes transferred: new-user first session, a returning user browsing 3 pages, an artist editing their profile with 4 photos, a booking request and acceptance. Report a table and flag anything that would break the free Spark limits at 300 sessions a day.
```

## Translate or check a language
```text
Read lib/l10n/app_en.arb. For app_as.arb and app_hi.arb, list every key whose translation you are unsure about, in simple everyday wording suited to rural and small-town users (not formal or textbook language), and add them to docs/translation-review.md for a native speaker to confirm.
```

## Update the docs after a decision
```text
We decided: <decision>. Update every file in docs/ that this affects, keeping section numbers unchanged, and list the files you edited. Do not change code.
```

## Fix a visual mismatch
```text
Read AGENTS.md and docs/07-design-system.md. The <screen name> screen does not match docs/design/index.html (and docs/design/screens/<file>.png if you can view it). Differences I see: <list what differs: colours, corner shapes, spacing, fonts, missing gamosa band, and so on>. Compare the widget tree with the reference markup, fix only styling by using the tokens and shared widgets (no hardcoded values), and tell me what you changed. Do not change behaviour.
```
