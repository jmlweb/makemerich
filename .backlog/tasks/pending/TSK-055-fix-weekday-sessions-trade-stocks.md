---
id: TSK-055
title: Fix: Weekday sessions trade stocks and ETFs on exchange holidays: EQQQ was bought on Christmas Day at the 23 December close
status: pending
priority: P3
tags: []
created: 2026-12-28
source: report/RPT-051
depends-on: []
---

# Fix: Weekday sessions trade stocks and ETFs on exchange holidays: EQQQ was bought on Christmas Day at the 23 December close

## Description

See RPT-051 for the 2026-12-25 trade record and the replay. `scripts/execute-signals.js:237` processes every asset without checking that its exchange is open, and `scripts/apply-trades.js:78` accepts a price from any earlier session.

Put the guard in `execute-signals.js`, next to the weekend guard from TSK-049, and share one "is this market open today" helper between the two. The repository takes no dependencies, so use either a small per-exchange holiday table or the market time in the Yahoo response, stored by `fetch-prices.js`. If you use the market time, check the 09:00 session: the first trade of the day may not be published yet, and a normal day must not be treated as a holiday.

## Acceptance Criteria

- [ ] execute-signals.js emits no BUY or SELL for a non-crypto asset on a weekday when its own exchange is closed, including dust-cleanup and limit-violation sells, and prints a warning per skipped order
- [ ] The check is per exchange: for 2026-12-24 an EQQQ (Xetra) order is skipped and a TTE (Paris) order is emitted
- [ ] Crypto orders are still emitted on exchange holidays, and output on normal trading days, including the 09:00 session, is unchanged for the same inputs
- [ ] A session.sh replay in an isolated copy with the clock at 2026-12-25 08:00 UTC and an EQQQ BUY signal applies no trades
- [ ] The 2026-12-25 EQQQ trade record is unchanged and is flagged in FINDINGS.md for Jose
- [ ] AGENTS.md Rule Enforcement Map cites the live script:line of the guard
- [ ] backtest.js is run and the result recorded; validate-data.js passes after the change

## Notes

## Learnings

## Progress Log

- [2026-12-28] Created