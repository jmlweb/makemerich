---
id: RPT-027
title: execute-signals.js caps a BUY at the cash above the 5% reserve, then adds the fee on top, so the order leaves cash below the reserve
type: bug
severity: low
status: triaged
created: 2026-11-30
triaged: 2026-11-30
task-id: TSK-031
---

## Summary

`execute-signals.js` sizes a BUY so it never spends more than the cash above the 5% bare-cash reserve. It then adds the fee on top of that capped amount. When cash is the binding limit, the order's total cost (amount + fee) exceeds the available cash by the fee, so cash ends below the reserve. `validate-rules.js` then reports a `MIN_CASH_RESERVE` violation caused by the mechanical pipeline itself.

## Evidence

- `scripts/execute-signals.js:304`: `availableCash = state.cashValue - cashSpent - state.balance * LIMITS.MIN_CASH_RESERVE`.
- `scripts/execute-signals.js:315` / `:318`: `buyAmount = Math.min(..., availableCash)`. The cap ignores the fee.
- `scripts/execute-signals.js:359-361`: `fee = buyAmount * feeRate; cashSpent += buyAmount + fee`. The fee is spent beyond the cap.
- `scripts/apply-trades.js` only checks `costEur <= cashEur`, so it executes the order.
- `scripts/validate-rules.js:70`: `cashPct < RULES.MIN_CASH_RESERVE_PCT`, with no tolerance.

Scope: RULES.md §4 sets the floor on XEON + cash combined. AGENTS.md:209 (FINDINGS.md A5) records that `execute-signals.js` and `validate-rules.js` deliberately use bare cash only. This report is about the script's own guard missing by the fee. It breaches RULES.md itself only when XEON holdings are near zero. Adjacent to TSK-012 (same `cashSpent` block, but that task covers high-risk and inverse limits, not the reserve).

## Reproduction

Temp copy of the repo with the live `data/portfolio.json` (cash EUR 452.14, balance EUR 4558.83) and this `data/.quant-signals-latest.json`:

```json
{"marketRegime":{"regime":"risk-on"},"assets":{"SAP":{"composite":{"signal":"STRONG_BUY","score":60},"signals":{},"positionSizing":{"stopDistancePct":5,"stopPrice":190}}}}
```

`node scripts/execute-signals.js --dry-run --json` returns one order: `BUY SAP estimatedValueEur 224.2, estimatedFeeEur 0.22`.

Cash after the order: 452.14 - 224.20 - 0.22 = EUR 227.72. Reserve: 5% of 4558.83 = EUR 227.94. Cash = 4.995%.

Applying that state to the temp portfolio (CASH 227.72, SAP 224.20, balance 4558.61) and running `node scripts/validate-rules.js` prints (exit 1):

```
Cash: 5.0%
VIOLATIONS (1):
  [MIN_CASH_RESERVE] Cash is 5.0% (minimum: 5%)
```

The "5.0%" label is rounded, so the violation line reads as self-contradictory.

## Impact

Every cash-limited BUY leaves cash below the reserve by the fee (0.1% for stocks/ETFs, 0.5% for crypto), and the next validation reports a rule breach no human caused. Fix: cap at `availableCash / (1 + feeRate)` so amount + fee fits inside the available cash.
