---
id: TSK-048
title: Fix: generate-ledger-entry.js crashes when the market regime is unknown, and daily-update.sh then aborts the close with no LEDGER, commit or Telegram
status: pending
priority: P3
tags: []
created: 2026-12-22
source: report/RPT-044
depends-on: []
---

# Fix: generate-ledger-entry.js crashes when the market regime is unknown, and daily-update.sh then aborts the close with no LEDGER, commit or Telegram

## Description

See RPT-044 for the replay output. `scripts/generate-ledger-entry.js:165` calls `.toFixed()` on `sp500vsSma50Pct`, which is absent when the regime is `unknown`. `scripts/daily-update.sh:87` has no failure handler, so `set -e` ends the close silently. `scripts/session.sh:175` continues, but `:195` then reads the committed draft of an earlier run.

Related: TSK-026 (BUY gating on unknown regime), TSK-038 (stale history may resolve to unknown), TSK-044 (same field access in pre-session-summary.sh).

## Acceptance Criteria

- [ ] generate-ledger-entry.js exits 0 and prints an UNKNOWN regime line without figures when marketRegime is {regime: unknown}
- [ ] daily-update.sh handles a generate-ledger-entry.js failure explicitly: it logs a warning and either continues or sends a Telegram alert, never a silent exit
- [ ] session.sh and daily-update.sh never append a .ledger-draft.md left over from an earlier date
- [ ] daily-update.sh replay in an isolated copy with data/history/ missing reaches the validation gate and commit step
- [ ] node --check and bash -n pass; validate-data.js passes after the change

## Notes

## Learnings

## Progress Log

- [2026-12-22] Created