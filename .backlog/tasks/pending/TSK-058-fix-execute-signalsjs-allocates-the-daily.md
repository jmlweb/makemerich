---
id: TSK-058
title: Fix: execute-signals.js allocates the daily deploy cap in watchlist order, not by score, so a weak BUY takes the budget and a STRONG_BUY is dropped
status: pending
priority: P3
tags: []
created: 2026-12-30
source: report/RPT-054
depends-on: []
---

# Fix: execute-signals.js allocates the daily deploy cap in watchlist order, not by score, so a weak BUY takes the budget and a STRONG_BUY is dropped

## Description

See RPT-054 for the reproduction. `scripts/execute-signals.js:237` sizes BUYs in the insertion order of `signals.assets` (holdings, then the watchlist at `scripts/generate-quant-signals.js:408`), so the first BUY consumes the velocity room computed at `:346-348`. The sort at `:464` runs too late to matter.

Approach: sort the BUY candidates by score descending before sizing them, as `scripts/simulate-history.js:573-582` does. Process SELL signals independently of that order.

This changes which asset the live system buys, so the CLAUDE.md checklist for strategy changes applies. TSK-012 edits the same loop (per-class room within one run); do the two in sequence, not in parallel.

## Acceptance Criteria

- [ ] generateOrders() in scripts/execute-signals.js evaluates BUY candidates by composite score, highest first, before cash and velocity room are consumed; ties keep a fixed, documented order
- [ ] SELL, DUST_CLEANUP and LIMIT_VIOLATION orders are identical before and after the change for the same input
- [ ] Replay of the RPT-054 fixture (SOL 21, VWCE 22, ASML 60, risk-on, no recent trades) orders ASML and not SOL
- [ ] A dry-run replay of session.sh or its execute-signals.js and apply-trades.js steps in an isolated copy completes and stays within the 15% daily and 30% 5-day caps
- [ ] backtest.js is run and the result recorded, noting that it tests single symbols and cannot measure allocation order; the simulate-history.js --dry-run result, which already sorts by score, is recorded next to it
- [ ] The selection order is documented in STRATEGY.md and LEARNINGS.md, and in the AGENTS.md Rule Enforcement Map with the live script:line
- [ ] node --check passes; validate-data.js and validate-rules.js run after the change and validate-data.js passes

## Notes

## Learnings

## Progress Log

- [2026-12-30] Created