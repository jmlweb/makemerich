---
id: TSK-031
title: Fix: execute-signals.js caps a BUY at the cash above the 5% reserve, then adds the fee on top, so the order leaves cash below the reserve
status: pending
priority: P4
tags: []
created: 2026-11-30
source: report/RPT-027
depends-on: []
---

# Fix: execute-signals.js caps a BUY at the cash above the 5% reserve, then adds the fee on top, so the order leaves cash below the reserve

## Description

### Description

The BUY cap at scripts/execute-signals.js:315/:318 ignores the fee added at :359-361, so a cash-limited BUY leaves bare cash below the 5% reserve by the fee (see RPT-027). Cap at availableCash / (1 + feeRate) instead. The bare-cash reserve basis (FINDINGS.md A5) is out of scope.

## Acceptance Criteria

- [ ] A cash-limited BUY in scripts/execute-signals.js is sized so that amount plus fee fits inside the cash above the reserve
- [ ] Replaying the RPT-027 reproduction (cash 452.14, balance 4558.83, SAP STRONG_BUY) yields an order whose amount plus fee leaves cash at or above 5% of the post-trade balance
- [ ] node scripts/validate-rules.js reports no MIN_CASH_RESERVE violation on the portfolio produced by applying that order through the session.sh path (execute-signals.js then apply-trades.js)
- [ ] node --check scripts/execute-signals.js passes and validate-data.js passes

## Notes

## Learnings

## Progress Log

- [2026-11-30] Created