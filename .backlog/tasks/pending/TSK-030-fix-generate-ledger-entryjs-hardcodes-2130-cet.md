---
id: TSK-030
title: Fix: generate-ledger-entry.js hardcodes 21:30 CET in the LEDGER header, mislabelling every summer-time entry
status: pending
priority: P4
tags: []
created: 2026-11-28
source: report/RPT-026
depends-on: []
---

# Fix: generate-ledger-entry.js hardcodes 21:30 CET in the LEDGER header, mislabelling every summer-time entry

## Description

Derive the zone label in scripts/generate-ledger-entry.js:94 from Europe/Madrid for the entry date (see RPT-026). Past LEDGER entries are not edited (invariant 3).

## Acceptance Criteria

- [ ] The header zone is derived for the entry date in Europe/Madrid with stdlib Intl, no new dependency
- [ ] --date 2026-10-20 yields 21:30 CEST and --date 2026-10-28 yields 21:30 CET
- [ ] No past LEDGER.md entry is modified
- [ ] node --check scripts/generate-ledger-entry.js passes

## Notes

## Learnings

## Progress Log

- [2026-11-28] Created