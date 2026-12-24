---
id: RPT-048
title: backtest.js max drawdown ignores open positions and losses inside a trade, so it can be smaller than the total loss
type: bug
severity: low
status: triaged
created: 2026-12-24
triaged: 2026-12-24
task-id: TSK-052
---

## Summary

`scripts/backtest.js` computes max drawdown from an equity value that changes only on the day a trade closes. Price falls while a position is held are ignored, and a position still open at the end never enters the calculation. RULES.md defines max drawdown as the largest peak-to-trough decline.

## Where

- `scripts/backtest.js:243-258`: `equity` starts at 10000 and is updated only when `data[i].date === t.exit` (`:252`).
- `scripts/backtest.js:216`: the open position is marked to market for `totalReturn`, but not for the drawdown loop.
- `scripts/backtest.js:288`: the value is reported as `maxDrawdown`.

## Reproduction

Scratch copy with a synthetic 220-day history for VWCE, then `node scripts/backtest.js --symbol VWCE`:

```
  Trades:        2
  Total return:  -8.29%
  Max drawdown:  -1.38%
...
  2026-08-02 → OPEN  | 113.4853 → 105.7359 | -6.83% (6d) *still held*
```

An account that starts at 10000 and ends 8.29% lower has a max drawdown of at least 8.29%.

## Impact

CLAUDE.md requires a recorded `backtest.js` run for every change to trading logic, and the monthly audit runs `backtest.js --all`. Both read a risk figure that is too low, so a riskier change can look safe. Live trading does not use this value.

## Suggested direction

Compute equity on every bar: cash when flat, `units * close` when holding. Take the drawdown from that series, including the open position.
