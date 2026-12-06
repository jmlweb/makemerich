---
id: RPT-034
title: generate-quant-signals.js computes regime and signals from stale history caches without any age check
type: bug
severity: medium
status: triaged
created: 2026-12-06
triaged: 2026-12-06
task-id: TSK-038
---

## Summary

When `fetch-history.js` fails for a symbol, the old cache in `data/history/<SYMBOL>.json` stays in place. `generate-quant-signals.js` then computes the market regime and every asset signal from that old cache. It never compares the last bar date (`dataAsOf`) with today and prints no warning. `execute-signals.js` builds trade orders from the output without checking `dataAsOf` either.

## Code path

- `scripts/fetch-history.js:207-212`: a fetch error increments `errors` and keeps the old cache file. `main()` (`:218`) never exits nonzero when `errors > 0`.
- `scripts/session.sh:122` and `scripts/daily-update.sh:46` swallow any fetch-history failure with only a warning.
- `scripts/generate-quant-signals.js:44-49`: `computeMarketRegime()` checks only the series length (`sp500Data.length < 50 || vixData.length < 1`), not the age of the last bar.
- `scripts/generate-quant-signals.js:130` and `:358`: `dataAsOf` is recorded per asset but never compared to the current date.
- `scripts/execute-signals.js`: no reference to `dataAsOf` at all (`rg -n dataAsOf scripts/execute-signals.js` returns nothing).

## Reproduction

In a temp copy of `scripts/` and `data/`, write synthetic `data/history/{SP500,VIX,EQQQ}.json` whose last bar is 2026-09-08, then run on 2026-12-06:

```
$ node scripts/generate-quant-signals.js | head -3
=== MakeMeRich Quantitative Signals ===
Generated: 2026-12-06T23:01:31.095Z
Market Regime: RISK-ON (SP500 +4.97% vs SMA50, VIX 15)

$ node scripts/generate-quant-signals.js --json | jq -c '{regime:.marketRegime.regime, eqqq:{signal:.assets.EQQQ.composite.signal,dataAsOf:.assets.EQQQ.dataAsOf}}'
{"regime":"risk-on","eqqq":{"signal":"HOLD","dataAsOf":"2026-09-08"}}
```

The regime is reported as current RISK-ON from bars three months old, with no warning.

## Impact

During a Yahoo outage or a per-symbol fetch failure, regime gating and BUY/SELL signals run on stale data. A VIX spike after the last good fetch is invisible, so BUYs can pass the risk-off/crisis gate. This differs from TSK-026 (RPT-022): that task covers a *missing* regime (`unknown`); this report covers a *stale* regime and stale per-asset signals, which pass every existing check.

## Suggested fix

In `generate-quant-signals.js`, treat a series whose last bar is older than N trading days (e.g. 4 calendar days, to allow weekends and holidays) as stale. Mark the regime `unknown` (so the TSK-026 gating applies) and the asset as `error: stale history`. Have `execute-signals.js` skip any asset without a fresh `dataAsOf`.
