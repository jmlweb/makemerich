---
id: RPT-052
title: validate-data.js never reconciles CASH with the trade log, so EUR 1,000 of phantom cash passes every check
type: bug
severity: medium
status: triaged
created: 2026-12-28
triaged: 2026-12-28
task-id: TSK-056
---

## Summary

`validate-data.js` is the gate that runs before the daily commit. It never compares cash movements with the trade log. A wrong cash balance passes as long as `portfolio.json` and the latest daily file contain the same wrong number, which is the normal case because `update-portfolio.js` copies cash from one to the other. TSK-021 fixes the unit side of check 5 and does not cover cash.

## Where

- `scripts/validate-data.js:153`, `:166` and `:167`: check 5 skips CASH.
- `scripts/validate-data.js:130`: the per-position comparison in check 4 skips CASH.
- Check 2 only tests that the positions add up to the balance, so inflated cash inflates both sides.

## Reproduction

Scratch copy. Add 1000 to CASH and to the total in both `data/portfolio.json` and `data/2026-12-28.json`, with no trade:

```
$ node scripts/validate-data.js
[4] Portfolio ↔ latest-daily sync
  ✅ portfolio.json matches 2026-12-28 (€5408.54, 6 holdings)
[5] Trades ↔ holdings reconciliation
  ✅ no unexplained unit changes or rebalance boundaries
✅ ALL CHECKS PASS (16 informational)
exit 0
```

## The check is feasible on real history

Comparing each daily CASH change with that day's trades (BUY: minus amount and fee, SELL: plus amount minus fee), the only mismatches above EUR 0.05 after 2026-04-07 are:

```
2026-04-11  +1899.77    2026-04-12  -1899.77
2026-08-11    -28.74    2026-08-12    +26.92    2026-08-13  +1.82
```

Each group sums to zero: the trade reached the daily file on a later day. A cumulative check from a baseline after 2026-04-07 therefore passes on committed data. A strict per-day check would not. Earlier mismatches fall in the seed period (2026-01-28 to 2026-04-07).

## Impact

Cash is an input to position sizing and to the published balance. An error in fee, proceeds or a lost write (see TSK-016 and TSK-051) would be committed and published as valid data.
