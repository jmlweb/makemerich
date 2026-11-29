---
id: RPT-025
title: generate-ledger-entry.js prints losing days' Day P&L as a positive euro amount
type: bug
severity: low
status: triaged
created: 2026-11-28
triaged: 2026-11-28
task-id: TSK-029
---

## Summary

The LEDGER draft's `**Day P&L:**` line drops the minus sign on losing days. The euro amount shows as a positive number while the percentage is negative. `session.sh` and `daily-update.sh` feed this draft to the agent prompt, and it ends up in `LEDGER.md`. LEDGER is append-only (invariant 3), so the wrong entries stay wrong.

## Evidence

- `scripts/generate-ledger-entry.js:41-43`: `sign(n)` returns `"+"` for `n >= 0` and `""` otherwise.
- `scripts/generate-ledger-entry.js:97`: `${sign(dayChangeAbs)}€${formatNum(Math.abs(dayChangeAbs))}`. `Math.abs()` strips the minus, and `sign()` adds nothing back for negatives.
- Callers: `scripts/session.sh:174` and `scripts/daily-update.sh:86`.

## Observed output

`LEDGER.md:230` (Day 241, 2026-10-22):

```
**Day P&L:** €68.81 (-1.5%) vs Day 240 (€4,551.24)
```

The source data shows a loss: `jq '.balance.total' data/2026-10-21.json data/2026-10-22.json` gives `4551.24` and `4482.43`, a change of −68.81.

The same pattern appears at `LEDGER.md:344`, `:459`, `:518`, `:577` and `:635`. On each line the amount has no sign and the percentage is negative.

## Impact

A reader of the public ledger sees a loss as a gain in the euro amount. The fix is local: emit `-` for negative values, e.g. `-€68.81`. Past entries must not be edited; any correction note goes forward per invariant 3.
