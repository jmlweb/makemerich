---
id: RPT-039
title: session.sh pre-check ignores TRIGGERED stop-loss and CRITICAL drawdown alerts, so a breached stop is reported as nothing actionable
type: bug
severity: medium
status: triaged
created: 2026-12-12
triaged: 2026-12-12
task-id: TSK-043
---

## Summary

`scripts/session.sh:136` builds `NEAR_TRIGGERS` only from the `NEAR TRIGGER:` section of
`generate-signals.js` output. `scripts/generate-signals.js:144-155` prints stop-loss alerts with
status `TRIGGERED` (price at or below the stop) and the `PORTFOLIO_DRAWDOWN` alert with status
`CRITICAL` (P&L <= -20%) in a separate `TRIGGERED:` section. The pre-check at
`scripts/session.sh:150` treats an empty `NEAR_TRIGGERS` as "nothing actionable", so a session where
the only alert is a breached stop or a critical drawdown exits at lines 151-155: no agent analysis,
no LEDGER draft, and the (on-demand) Telegram message says `HOLD — sesion automatica, sin novedades`.

The same gap hides the TRIGGERED take-profit alerts described in TSK-034.

## Reproduction

Copy `generate-signals.js` and a `portfolio.json` with VWCE's stop raised above its price into a temp
dir, then run the exact `session.sh:136` pipeline:

```
T=$(mktemp -d); mkdir -p $T/scripts $T/data
cp scripts/generate-signals.js $T/scripts/
jq '.holdings.VWCE.stop_loss_eur=180' data/portfolio.json > $T/data/portfolio.json
OUT=$(node $T/scripts/generate-signals.js)
echo "$OUT" | grep -A20 "NEAR TRIGGER:" | grep -v "NEAR TRIGGER:" | grep -v "ACTIVE MONITORS:" | grep "\S" | head -5
```

Observed `generate-signals.js` output:

```
TRIGGERED:
  VWCE [STOP_LOSS] EUR 171.94 → stop at 180 (-4.7% away)

ACTIVE MONITORS:
  EQQQ [STOP_LOSS] EUR 651.2 → stop at 588.87 (9.6% away)
```

`NEAR_TRIGGERS` is empty, so with no violations and no orders `session.sh` takes the pre-check skip.

## Expected

The pre-check counts `TRIGGERED:` entries (stop-loss, critical drawdown, take-profit) as actionable,
exactly like `NEAR TRIGGER:` entries. `daily-update.sh:239` already treats `TRIGGERED` as an event.

## Suggested fix

Read `data/.signals-latest.json` with `jq`/python and count alerts whose status is in
`NEAR, WARNING, TRIGGERED, CRITICAL`, instead of grepping the human-readable section header.
