---
id: TSK-057
title: Fix: fetch-history.js accepts a zero-volume outlier bar from Yahoo, which distorts the EQQQ ATR, position size and stop
status: pending
priority: P3
tags: []
created: 2026-12-28
source: report/RPT-053
depends-on: []
---

# Fix: fetch-history.js accepts a zero-volume outlier bar from Yahoo, which distorts the EQQQ ATR, position size and stop

## Description

See RPT-053 for the bar, the comparison with other listings and the before/after table. `scripts/fetch-history.js:124` only rejects null closes, so the bar reaches ATR14 in `scripts/generate-quant-signals.js:142` and the stop and size at `:341-346`.

Filter in `fetchHistory()`, so signals, regime and backtest all read clean data. Do not filter on zero volume alone: every VIX bar and four valid ALV and DTE bars have volume 0. Do not replace the bar with an invented price; drop it, as already happens with null closes.

## Acceptance Criteria

- [ ] fetch-history.js drops a bar that is both structurally suspect (four identical prices and zero volume) and an outlier against the previous valid close, and prints a warning with symbol, date and value
- [ ] A fixture with the 2026-12-18 EQQQ.DE bar from RPT-053 produces a cache without that bar, and generate-quant-signals.js gives the same ATR14 and stop as a fixture that never had it
- [ ] Valid zero-volume bars are kept: all VIX bars, ALV 2026-07-21 and 2026-09-15, DTE 2026-01-12 and 2026-06-25
- [ ] A real move above 5% with normal volume and range is kept
- [ ] A session.sh replay in an isolated copy with the bad bar in the Yahoo response logs the warning and completes
- [ ] backtest.js is run and the result recorded; validate-data.js passes after the change

## Notes

## Learnings

## Progress Log

- [2026-12-28] Created