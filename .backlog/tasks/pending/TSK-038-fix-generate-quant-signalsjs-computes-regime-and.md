---
id: TSK-038
title: Fix: generate-quant-signals.js computes regime and signals from stale history caches without any age check
status: pending
priority: P3
tags: []
created: 2026-12-06
source: report/RPT-034
depends-on: []
---

# Fix: generate-quant-signals.js computes regime and signals from stale history caches without any age check

## Description

Source: RPT-034.

`fetch-history.js` keeps the old cache on fetch errors and exits 0; `session.sh:122` and `daily-update.sh:46` swallow failures. `generate-quant-signals.js:44-49` checks only series length, and `dataAsOf` (`:130`, `:358`) is never compared to today. Reproduced: on 2026-12-06 a cache ending 2026-09-08 yields `Market Regime: RISK-ON` with no warning.

Add the guard at the consumer (generate-quant-signals.js, plus a dataAsOf check in execute-signals.js), so a stale regime falls back to the TSK-026 unknown-regime gating. If the trading logic changes, run backtest.js and record the result.

## Acceptance Criteria

- [ ] generate-quant-signals.js marks the market regime unknown when the SP500 or VIX last bar is older than the staleness threshold, and prints a warning naming the stale series
- [ ] generate-quant-signals.js marks an asset with stale history as an error (no composite signal) instead of scoring it
- [ ] execute-signals.js emits no BUY or SELL order for an asset whose dataAsOf is stale
- [ ] A session.sh run with a stale history cache (fetch-history failure simulated) produces no orders for the stale assets and logs the stale warning
- [ ] AGENTS.md Rule Enforcement Map cites the live script:line of the staleness guard

## Notes

## Learnings

## Progress Log

- [2026-12-06] Created