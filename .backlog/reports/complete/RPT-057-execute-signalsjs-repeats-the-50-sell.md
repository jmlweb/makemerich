---
id: RPT-057
title: execute-signals.js repeats the 50% SELL in every session while the signal persists, so one SELL signal liquidates the whole position within a day
type: bug
severity: medium
status: triaged
created: 2027-01-01
triaged: 2027-01-01
task-id: TSK-061
---

## Summary

HUSTLE.md step 5 says a `SELL` sells 50% of the position and only `STRONG_SELL` sells 100%. Nothing records that a SELL signal was already acted on. Signals come from daily bars, so the same signal is normally still there at the next session (five runs on weekdays), and each run sells half of what is left.

## Where

- `scripts/execute-signals.js:248`: `alreadySelling` only looks at orders of the current run, not at the trade log.
- `scripts/execute-signals.js:253`: `sellPct` is 0.5 for every `SELL`.
- `scripts/execute-signals.js:124` `loadRecentTrades()` already loads this and last month's trades, but they are used only for the BUY cooldown and the deployment caps.

The A7 fix (FINDINGS.md 2026-10-18) only sells the remainder when half is below EUR 50. It removed the dust, not the repetition.

## Reproduction

Scratch copy of `scripts/` and `data/` at Day 312 (ITX 19.555182 units, EUR 1,161.58). One fixed `.quant-signals-latest.json` with ITX `SELL`, score -25, regime risk-on. `execute-signals.js` then `apply-trades.js`, five times:

```
run 1  SELL ITX 50%   EUR 580.79
run 2  SELL ITX 50%   EUR 290.39
run 3  SELL ITX 50%   EUR 145.20
run 4  SELL ITX 50%   EUR 72.60
run 5  SELL ITX 100%  EUR 72.60   -> position gone
```

Live precedent, `data/trades/2026-08.json`: on 2026-08-11 4GLD was sold at 10:00, 13:30, 16:00 and 19:30 UTC (1.884596, 0.94243, 0.471683, 0.2358 units), all with the same trend and RSI 66.0 reason. About 94% of the position went in one day on a signal documented as a 50% sell.

## Impact

`SELL` and `STRONG_SELL` end in nearly the same result, and the size sold depends on how many sessions run that day, not on the signal strength.
