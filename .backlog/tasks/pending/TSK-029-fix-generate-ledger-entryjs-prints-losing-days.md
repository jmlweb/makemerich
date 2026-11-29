---
id: TSK-029
title: Fix: generate-ledger-entry.js prints losing days' Day P&L as a positive euro amount
status: pending
priority: P4
tags: []
created: 2026-11-28
source: report/RPT-025
depends-on: []
---

# Fix: generate-ledger-entry.js prints losing days' Day P&L as a positive euro amount

## Description

Fix the Day P&L sign in scripts/generate-ledger-entry.js:97 (see RPT-025). Past LEDGER entries are not edited; correct forward only (invariant 3).

## Acceptance Criteria

- [ ] A negative day change renders as -€<amount> (e.g. -€68.81 (-1.5%)) in the LEDGER draft
- [ ] A positive change still renders as +€<amount> and a zero change as +€0.00
- [ ] No past LEDGER.md entry is modified
- [ ] node --check scripts/generate-ledger-entry.js passes and one draft run is checked, with data/.ledger-draft.md restored if it is tracked

## Notes

## Learnings

## Progress Log

- [2026-11-28] Created