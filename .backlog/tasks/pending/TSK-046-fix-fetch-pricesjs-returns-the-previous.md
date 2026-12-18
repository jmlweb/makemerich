---
id: TSK-046
title: Fix: fetch-prices.js returns the previous session's close when Yahoo's newest daily bar has a null close
status: pending
priority: P3
tags: []
created: 2026-12-18
source: report/RPT-042
depends-on: []
---

# Fix: fetch-prices.js returns the previous session's close when Yahoo's newest daily bar has a null close

## Description

### Description

See RPT-042. `scripts/fetch-prices.js:88` takes the last non-null value of the daily `close` array and only falls back to `meta.regularMarketPrice` when that array is empty. When Yahoo's newest daily bar has `close: null` (observed for all six EU listings checked on 2026-12-19), the script writes the previous session's close as the current price (`prices[asset]` at `:165-169`) and computes `change` (`:95`) from it against `chartPreviousClose` (`:89`). The stale price feeds `update-portfolio.js`, `generate-signals.js` and `stoploss-watch.sh`; the wrong `change` drives `generate-signals.js:97-106` HIGH_VOLATILITY alerts.

Note: RPT-042 cites the write site as `:150-154`; the correct lines are `:165-169`.

## Acceptance Criteria

- [ ] fetchYahooPrice in scripts/fetch-prices.js uses meta.regularMarketPrice when present, so a payload whose newest close is null (e.g. EQQQ.DE close [620.60, null], regularMarketPrice 633.2) yields price 633.2, not 620.60
- [ ] change is measured against the close of the session before the returned price (EQQQ.DE example: +2.03%, not +4.87%)
- [ ] A replay against a saved Yahoo payload with a null newest close, and one with both closes filled (BTC-USD), produces correct price and change for both
- [ ] node --check scripts/fetch-prices.js passes; one live fetch-prices.js run writes data/.prices-latest.json with current prices
- [ ] validate-data.js passes

## Notes

## Learnings

## Progress Log

- [2026-12-18] Created