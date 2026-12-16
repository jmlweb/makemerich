---
id: RPT-041
title: append-ledger.js always logs 'entry inserted at top', so every run reports a second insert and a replace reads as replace plus insert
type: bug
severity: low
status: triaged
created: 2026-12-16
triaged: 2026-12-16
task-id: TSK-045
---

## Description

`scripts/append-ledger.js:121` prints `LEDGER.md updated — entry inserted at top of Daily Log` unconditionally after `fs.writeFileSync`. Each branch above it already logs its own outcome:

- `append-ledger.js:79` — `replaced existing ### Day N entry` (same-day re-run)
- `append-ledger.js:85` — `entry inserted at top of Daily Log`
- `append-ledger.js:92` — `entry inserted at top of Daily Log (no day header found)`

So every run logs two outcome lines. A new entry reads as two inserts. A same-day replace reads as a replace followed by an insert. `daily-update.sh:173` and `session.sh` send this output to `/tmp/makemerich-*.log`, which `session-recovery` uses to decide what happened. An operator reading "inserted" twice will look for a duplicate LEDGER entry that does not exist. Under CLAUDE.md invariant 3 (LEDGER append-only), a false "inserted" after a "replaced" also hides that an existing entry was rewritten.

## Observed output

Live daily close, `/tmp/makemerich-daily.log`, 2026-12-16 21:30 CET (Day 296):

```
LEDGER.md updated — entry inserted at top of Daily Log
LEDGER.md updated — entry inserted at top of Daily Log
```

`rg -n "^### Day 296" LEDGER.md` in the live repo returns one match, so only one entry was written.

## Reproduction (same-day replace)

Copy `scripts/append-ledger.js`, `data/portfolio.json` and one daily file to a temp dir. Create a `LEDGER.md` with a `## Daily Log` section that already holds `### Day 247 — old`. Run:

```
$ printf '### Day 247 — new\nnew body\n' | node scripts/append-ledger.js --stdin
LEDGER.md updated — replaced existing ### Day 247 entry
LEDGER.md updated — entry inserted at top of Daily Log
$ rg -c "^### Day 247" LEDGER.md
1
```

## Expected

One log line per run, naming the action actually taken (inserted, replaced, or inserted without a day header).
