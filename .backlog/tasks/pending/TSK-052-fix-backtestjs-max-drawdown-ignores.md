---
id: TSK-052
title: Fix: backtest.js max drawdown ignores open positions and losses inside a trade, so it can be smaller than the total loss
status: pending
priority: P4
tags: []
created: 2026-12-24
source: report/RPT-048
depends-on: []
---

# Fix: backtest.js max drawdown ignores open positions and losses inside a trade, so it can be smaller than the total loss

## Description

### Description

See RPT-048. `scripts/backtest.js:243-258` updates `equity` only on trade exit dates, so price falls while holding and the final open position never reach the drawdown figure.

Build the equity series in the existing walk-forward loop and compute the peak-to-trough decline from it. Include the exit fee consistently with how `totalReturn` marks the open position (`scripts/backtest.js:216`).

This is an analysis tool. Live signals and orders do not change.

## Acceptance Criteria

- [ ] backtest.js computes equity on every bar of the tested period (cash when flat, units times close when holding) and takes max drawdown from that series
- [ ] For the RPT-048 case (open position at a loss) the reported max drawdown is at least as large as the total loss
- [ ] A position that falls 20 percent and recovers before its exit reports a max drawdown of about 20 percent
- [ ] Trades, win rate, total return and buy-and-hold output are unchanged for the same history
- [ ] node --check passes and node scripts/backtest.js --all completes on real history

## Notes

## Learnings

## Progress Log

- [2026-12-24] Created