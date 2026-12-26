---
id: RPT-050
title: backtest.js --period counts calendar days as trading bars, so 6mo tests over 8 months and an unknown period is ignored
type: bug
severity: low
status: triaged
created: 2026-12-26
triaged: 2026-12-26
task-id: TSK-054
---

## Summary

`scripts/backtest.js` converts `--period` to calendar days, then uses the number as a count of history bars. ETFs and stocks have about 21 bars per month, not 30. The documented `--period 6mo` therefore covers more than 8 months. An unrecognised value such as `6m` silently runs the full history.

## Where

- `scripts/backtest.js:302-314` (`parsePeriod`): `mo` returns `num * 30`, `y` returns `num * 365`, and anything unrecognised returns `null`.
- `scripts/backtest.js:155`: `startIdx = data.length - periodDays` subtracts that value from the bar count.
- The usage lines in the header document `[--period 6mo]`.

## Reproduction

Scratch copy with a synthetic weekday-only VWCE history of 260 bars, 2025-12-26 to 2026-12-24. Second output line of `node scripts/backtest.js --symbol VWCE --period <p>`:

```
3mo   Period: 2026-08-21 to 2026-12-24 (90 trading days)
6mo   Period: 2026-04-17 to 2026-12-24 (180 trading days)
6m    Period: 2026-03-06 to 2026-12-24 (210 trading days)
none  Period: 2026-03-06 to 2026-12-24 (210 trading days)
```

Expected: `3mo` starts near 2026-09-24, `6mo` starts near 2026-06-24, and `6m` is rejected.

## Impact

Return, alpha and win rate are reported for a different window than the one requested. Crypto has a bar every day, so the same `--period` compares different windows between crypto and ETFs. Live trading does not use this script.

## Suggested direction

Compute a cutoff date from the last bar's date and start at the first bar on or after it. Exit with an error for an unrecognised period.
