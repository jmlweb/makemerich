---
id: TSK-040
title: Fix: update-portfolio.js values non-EUR holdings at a hardcoded USD 1.08 / DKK 7.46 rate when the FX fetch fails
status: pending
priority: P4
tags: []
created: 2026-12-08
source: report/RPT-036
depends-on: []
---

# Fix: update-portfolio.js values non-EUR holdings at a hardcoded USD 1.08 / DKK 7.46 rate when the FX fetch fails

## Description

See RPT-036. `scripts/update-portfolio.js:150-153` falls back to a hardcoded `{ USD: 1.08, DKK: 7.46 }` FX table on any fetch error and exits 0; the fallback fired on 2026-10-21 (`metadata.eurUsd` = 0.9259). Non-EUR holdings would be mis-valued by ~3-4%. A response without `rates` crashes the script at line 170. Related to TSK-014 (fetch-prices.js fallback), but a separate code path.

## Acceptance Criteria

- [ ] An FX fetch failure in update-portfolio.js no longer writes the hardcoded USD 1.08 / DKK 7.46 rates into amount_eur, totals or the daily file (uses the fresh eurUsd from data/.prices-latest.json or fails the step)
- [ ] The fallback or failure path emits a warning visible in the pipeline (Telegram via _send-telegram.js or a non-zero exit handled by daily-update.sh/session.sh)
- [ ] An API response without a rates field does not crash update-portfolio.js with a TypeError
- [ ] node --check scripts/update-portfolio.js and validate-data.js pass after the change

## Notes

## Learnings

## Progress Log

- [2026-12-08] Created