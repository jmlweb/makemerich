---
id: RPT-049
title: No pipeline script enforces the 2027-01-27 end of the simulation, so trading continues after the final day
type: bug
severity: high
status: triaged
created: 2026-12-26
triaged: 2026-12-26
task-id: TSK-053
---

## Summary

RULES.md and README.md say the simulation ends when one year passes, on January 27, 2027. No script knows that date. The scheduled pipeline will keep opening positions, writing daily files and committing after the final day.

## Where

- `RULES.md` "End Conditions" and `README.md:68`: "One year passes (January 27, 2027)".
- `rg -n "2027|END_DATE|endDate" scripts` returns no match.
- `scripts/execute-signals.js:189` (`generateOrders`) and `scripts/apply-trades.js:45` (`main`) have no date check.
- `scripts/session.sh`, `scripts/daily-update.sh` and `scripts/stoploss-watch.sh` have no end-date guard before they run.
- The AGENTS.md "Rule Enforcement Map" has no row for the end condition.

## Reproduction

Scratch copy of `scripts/` and `data/`, a synthetic risk-on BUY signal for SAP, and a `node -r` preload that moves the clock to 2027-02-10:

```
$ node -r ./clock.js scripts/execute-signals.js
Generated: 2027-02-10T10:00:00.003Z
ORDERS (1):
    BUY  SAP
    Amount: EUR 659.38 (fee: EUR 0.66)

$ node -r ./clock.js scripts/apply-trades.js
  BUY SAP: 3.4755 units @ EUR 189.72 = EUR 659.38 (fee EUR 0.66)
Trades appended to: .../data/trades/2027-02.json
{"tradesExecuted":1,...}
```

Expected: no order and no trade after 2027-01-27.

## Impact

From 2027-01-28 the public balance, README and LEDGER stop representing the one-year result. Fees and new trades change the final tally. The date is one month away.

## Suggested direction

Keep the end date in one place and make the three scheduled scripts exit early after it, with a log line. Decide nothing about liquidating positions: RULES.md only asks for a final tally, so the close of 2027-01-27 is the final record.
