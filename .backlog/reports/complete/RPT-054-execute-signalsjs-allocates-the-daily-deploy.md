---
id: RPT-054
title: execute-signals.js allocates the daily deploy cap in watchlist order, not by score, so a weak BUY takes the budget and a STRONG_BUY is dropped
type: bug
severity: medium
status: triaged
created: 2026-12-30
triaged: 2026-12-30
task-id: TSK-058
---

## Summary

`generateOrders()` sizes BUYs while iterating `signals.assets` in insertion order (current holdings first, then the hardcoded watchlist). Each BUY consumes the shared cash and deployment-velocity room, so the first symbol in the list takes the 15% daily cap even when a later symbol has a much higher score. The final sort by priority runs after sizing, when the losing orders have already been dropped.

## Where

- `scripts/execute-signals.js:237`: `for (const [symbol, data] of Object.entries(signals.assets))`, no ordering by score.
- `scripts/execute-signals.js:348-354`: velocity room minus `cashSpent`; what is left below EUR 50 is discarded as "position too small".
- `scripts/execute-signals.js:464`: `orders.sort(...)` only reorders the orders that survived.
- `scripts/generate-quant-signals.js:408`: the fixed watchlist order that decides who is first.
- `scripts/simulate-history.js:573-582`: the simulator sorts BUYs by score descending ("best signals first"). FINDINGS.md 2026-10-18 A4 used that simulator to justify the live caps, so live allocation differs from the tested behaviour.

## Reproduction

Scratch copy of `scripts/` and `data/` with 2026-12 trades emptied and a synthetic `.quant-signals-latest.json`: regime risk-on, SOL BUY 21, VWCE BUY 22, ASML STRONG_BUY 60, all with a 5% stop distance. `node scripts/execute-signals.js --dry-run`:

```
! SOL: BUY capped by deployment velocity (EUR 981 → 663; ...)
! VWCE: BUY signal but position too small (-1 EUR)
! ASML: BUY capped by deployment velocity (EUR 318 → 0; ...)
! ASML: BUY signal but position too small (-1 EUR)
ORDERS (1):
    BUY  SOL   Signal: BUY (score: 21)   Amount: EUR 663
```

The strongest signal gets no order.

## Impact

When several assets signal BUY on one day and the cap binds, selection depends on list position. The cap does bind live: on 2026-12-25 the LEDGER lists BUY for ITX (held), EQQQ, SXR8, VWCE and SIE, and only EQQQ, the first unheld one in the watchlist, was bought (EUR 659.58, about 15% of the balance). The scores of that day are not committed, so whether a better candidate was passed over then is unknown.

Position limits are still respected; this is about which signal gets the money.
