---
id: TSK-045
title: Fix: append-ledger.js always logs 'entry inserted at top', so every run reports a second insert
status: pending
priority: P4
tags: []
created: 2026-12-16
source: report/RPT-041
depends-on: []
---

# Fix: append-ledger.js always logs 'entry inserted at top', so every run reports a second insert

## Description

Triaged from RPT-041. `scripts/append-ledger.js:121` logs "entry inserted at top of Daily Log" after every write, on top of the branch-specific line at :79, :85 or :92. The live 2026-12-16 daily-close log shows two "inserted" lines for one Day 296 entry, and a same-day replace logs "replaced" then "inserted". Low impact: LEDGER content is correct, but the pipeline logs used for session recovery misreport what happened to an append-only file.

## Acceptance Criteria

- [ ] scripts/append-ledger.js prints exactly one outcome line per run: inserted, replaced, or inserted without a day header
- [ ] The unconditional log at scripts/append-ledger.js:121 is removed or replaced by a neutral write confirmation that does not claim an insert
- [ ] A same-day re-run in a temp copy logs only the replaced line and leaves one ### Day N header in LEDGER.md
- [ ] node --check scripts/append-ledger.js passes; validate-data.js passes

## Notes

## Learnings

## Progress Log

- [2026-12-16] Created