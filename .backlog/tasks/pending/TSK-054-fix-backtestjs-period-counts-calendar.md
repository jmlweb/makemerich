---
id: TSK-054
title: Fix: backtest.js --period counts calendar days as trading bars, so 6mo tests over 8 months and an unknown period is ignored
status: pending
priority: P4
tags: []
created: 2026-12-26
source: report/RPT-050
depends-on: []
---

# Fix: backtest.js --period counts calendar days as trading bars, so 6mo tests over 8 months and an unknown period is ignored

## Description

See RPT-050. `parsePeriod` (`scripts/backtest.js:302-314`) returns calendar days and `runBacktest` (`scripts/backtest.js:155`) subtracts them from a bar count. Resolve the period to a cutoff date and reject values that do not match the documented format.

This is an analysis tool. Live signals and orders do not change. TSK-052 changes the drawdown loop in the same function, so expect a small merge overlap.

## Acceptance Criteria

- [ ] backtest.js starts the tested window at the first bar on or after the last bar date minus the requested calendar period
- [ ] With a weekday-only history ending 2026-12-24, --period 6mo reports a start date within one week of 2026-06-24
- [ ] The same --period gives start dates within one week of each other for a crypto and an ETF history that end on the same day
- [ ] An unrecognised value such as 6m exits non-zero with a message that lists the accepted formats
- [ ] Runs without --period give the same output as before
- [ ] node --check passes and node scripts/backtest.js --all --period 6mo completes on real history

## Notes

## Learnings

## Progress Log

- [2026-12-26] Created