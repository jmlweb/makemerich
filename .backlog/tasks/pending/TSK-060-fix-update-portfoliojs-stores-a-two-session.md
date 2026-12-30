---
id: TSK-060
title: Fix: update-portfolio.js stores a two-session move as change24h because chartPreviousClose with range=2d is the close before the first bar
status: pending
priority: P4
tags: []
created: 2026-12-30
source: report/RPT-056
depends-on: []
---

# Fix: update-portfolio.js stores a two-session move as change24h because chartPreviousClose with range=2d is the close before the first bar

## Description

See RPT-056. `scripts/update-portfolio.js:122` requests `range=2d` and `:129` uses `meta.chartPreviousClose`, which is the close before the first of the two bars.

Approach: either request `range=1d`, for which `chartPreviousClose` was the correct previous close for the three symbols checked in RPT-056, or take the last non-null close strictly older than the session of `regularMarketTime`. Use the same method as TSK-046, which covers `scripts/fetch-prices.js`. RPT-056 shows that the wrong reference there also occurs when both closes are filled, so TSK-046 should be tested with that case too.

## Acceptance Criteria

- [ ] fetchYahooPrice() in scripts/update-portfolio.js computes change24h against the close of the session immediately before the returned price
- [ ] A replay with the EQQQ.DE values from RPT-056 (price 643.20, closes 12-28 635.70 and 12-29 639.40) yields +0.59%, not +1.18%
- [ ] Replays with a null newest close, with both closes filled, and with a symbol whose chartPreviousClose is already correct (BTC-USD) all yield the one-session change
- [ ] Price, value, pnlPercent and stop results are unchanged for the same payload
- [ ] Past daily files are not rewritten; FINDINGS.md records that change24h in earlier files can span two sessions
- [ ] node --check passes, one end-to-end run in an isolated copy completes, and validate-data.js passes

## Notes

## Learnings

## Progress Log

- [2026-12-30] Created