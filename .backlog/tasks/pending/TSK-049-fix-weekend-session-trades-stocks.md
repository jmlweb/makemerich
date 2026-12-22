---
id: TSK-049
title: Fix: Weekend session trades stocks and ETFs on closed markets although it is documented as crypto only
status: pending
priority: P3
tags: []
created: 2026-12-22
source: report/RPT-045
depends-on: []
---

# Fix: Weekend session trades stocks and ETFs on closed markets although it is documented as crypto only

## Description

See RPT-045 for the dry-run and the Saturday 2026-04-11 EQQQ buy. `scripts/session.sh:3` and AGENTS.md:93 document weekends as crypto only, but `scripts/execute-signals.js:237` processes every asset on any day.

Put the guard in `execute-signals.js`, not in `session.sh`, so every caller gets it. The asset type is already in `ASSET_META`. Exchange holidays are out of scope.

## Acceptance Criteria

- [ ] execute-signals.js emits no BUY or SELL for non-crypto assets on Saturday or Sunday (Europe/Madrid), including dust-cleanup and limit-violation sells, and prints a warning per skipped order
- [ ] Crypto orders are still emitted on weekends, and weekday output is unchanged for the same inputs
- [ ] A session.sh weekend replay in an isolated copy with a SAP BUY and an ITX SELL signal applies no trades
- [ ] The 2026-04-11 EQQQ trade record is unchanged and is flagged in FINDINGS.md for Jose
- [ ] AGENTS.md schedule and Rule Enforcement Map cite the live script:line of the weekend guard
- [ ] backtest.js is run and the result recorded; validate-data.js passes after the change

## Notes

## Learnings

## Progress Log

- [2026-12-22] Created