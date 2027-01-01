---
id: TSK-061
title: Fix: execute-signals.js repeats the 50% SELL in every session while the signal persists, so one SELL signal liquidates the whole position within a day
status: pending
priority: P3
tags: []
created: 2027-01-01
source: report/RPT-057
depends-on: []
---

# Fix: execute-signals.js repeats the 50% SELL in every session while the signal persists, so one SELL signal liquidates the whole position within a day

## Description

See RPT-057 for the five-run replay and the 2026-08-11 4GLD precedent.

`scripts/execute-signals.js:248` checks for an existing SELL only among the orders of the current run. `loadRecentTrades()` (`:124`) already returns the logged trades, so the guard can go next to the existing `alreadySelling` check.

Approach: skip a plain `SELL` when a signal-driven SELL of the same canonical ticker is already logged for today. Trade records do not store the signal type, only the free-text `reason`, and stop-loss records carry `session: "stoploss-watch"`. Adding a `signal` field to new records in `scripts/apply-trades.js` makes the check reliable. Past records stay unchanged.

This changes live trading behaviour: a persistent SELL exits more slowly than today. Keep the default to one 50% sale per day unless Jose chooses otherwise.

## Acceptance Criteria

- [ ] A SELL that persists across several sessions of one Europe/Madrid day produces at most one 50% sale of that asset; execute-signals.js prints a warning for each skipped repeat
- [ ] STRONG_SELL, stop-loss, take-profit, dust-cleanup and limit-violation sells are not blocked by the guard, and a STRONG_SELL after a same-day SELL still exits in full
- [ ] The guard reads the trade log and resolves ticker aliases, so it holds across separate session.sh and daily-update.sh processes
- [ ] Replay in an isolated copy through execute-signals.js and apply-trades.js: five runs with the RPT-057 ITX signal leave about 50% of the units, and validate-data.js passes
- [ ] The rule for a SELL that persists on the next day is stated in HUSTLE.md step 5, and the AGENTS.md Rule Enforcement Map has a row citing the live script:line
- [ ] backtest.js is run and the result recorded, noting that it models full exits only and cannot measure partial sells; a LEARNINGS.md entry explains the change

## Notes

## Learnings

## Progress Log

- [2027-01-01] Created