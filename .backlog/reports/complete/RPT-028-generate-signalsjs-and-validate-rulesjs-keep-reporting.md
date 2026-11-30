---
id: RPT-028
title: generate-signals.js and validate-rules.js keep reporting take-profit levels as TRIGGERED after stoploss-watch.sh has already sold them
type: bug
severity: low
status: triaged
created: 2026-11-30
triaged: 2026-11-30
task-id: TSK-032
---

## Summary

`stoploss-watch.sh` records each executed take-profit level in the holding's `tp_taken` list, because `pnl_pct` is measured against the immutable entry price and stays above the threshold after a partial sell (FINDINGS.md A1, resolved 2026-10-18). The two reporting scripts were not updated. They test only `pnl_pct`, so a level already sold is reported as TRIGGERED "Sell 25%" on every run until the position falls below the threshold.

## Evidence

- `scripts/stoploss-watch.sh:146`: a level already in `tp_taken` is skipped; `:162` appends each executed level.
- `scripts/generate-signals.js:69` (`if (data.pnl_pct >= 30)`) and `:81` (`>= 50`): no `tp_taken` check. Status is hardcoded `'TRIGGERED'`, action `'Sell 25%'`.
- `scripts/validate-rules.js:128` and `:134`: same, no `tp_taken` check. Emits a `TAKE_PROFIT_30` / `TAKE_PROFIT_50` warning telling the reader to take profits.
- Both outputs are printed at session start by `scripts/pre-session.sh:41` (`generate-signals.js`) and `:51` (`validate-rules.js`).
- Not affected: `generate-ledger-entry.js:177-186` and the Telegram alert builders in `session.sh` / `daily-update.sh` handle only `STOP_LOSS` and `PORTFOLIO_DRAWDOWN`, so the stale line does not reach LEDGER or Telegram.

## Reproduction

Temp copy of the repo, live `data/portfolio.json` with EQQQ set to the state `stoploss-watch.sh` leaves after selling the +30% level (`pnl_pct: 35`, `tp_taken: [30]`):

`node scripts/generate-signals.js`:

```
TRIGGERED:
  EQQQ [TAKE_PROFIT_30] P&L +35% — Sell 25%
```

`node scripts/validate-rules.js`:

```
WARNINGS (1):
  [TAKE_PROFIT_30] EQQQ up 35.0% — consider taking first 25% profits
```

## Impact

The session-start context tells the reader to sell 25% of a position whose 25% was already sold. That invites a manual, out-of-pipeline action (CLAUDE.md invariant 1). EQQQ is at +24.1% today, so this becomes live once it crosses +30%. Fix: skip a level present in `holding.tp_taken` in both scripts (or report it as `TAKEN`).
