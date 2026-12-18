---
id: RPT-042
title: fetch-prices.js returns the previous session's close when Yahoo's newest daily bar has a null close
type: bug
severity: medium
status: triaged
created: 2026-12-18
triaged: 2026-12-18
task-id: TSK-046
---

## Summary

`scripts/fetch-prices.js:88` picks the price as the last non-null value of the daily `close` array: `quotes?.close?.filter(c => c != null).pop() || meta.regularMarketPrice`. When Yahoo returns the newest daily bar with `close: null`, the filter silently skips that bar and returns the previous session's close. `meta.regularMarketPrice` holds the current price, but the `||` fallback never runs because the older close is truthy. `change` (`:95`) is then computed from that stale close against `meta.chartPreviousClose` (`:89`), so the reported move belongs to the wrong session.

## Observed output

Query used by the script (`:80`), run 2026-12-19 00:00 CET, after the Friday 2026-12-18 session closed:

```
curl -s "https://query1.finance.yahoo.com/v8/finance/chart/<SYM>?interval=1d&range=2d"
```

| Symbol | Bars | close[] | regularMarketPrice | chartPreviousClose | Script price | Script change | Change from regularMarketPrice vs 12-17 close |
|---|---|---|---|---|---|---|---|
| EQQQ.DE | 12-17, 12-18 | [620.60, null] | 633.2 | 591.8 | 620.60 | +4.87% | +2.03% |
| ITX.MC | 12-17, 12-18 | [58.24, null] | 59.16 | 58.24 | 58.24 | 0.00% | +1.58% |
| TTE.PA | 12-17, 12-18 | [75.31, null] | 76.57 | 75.31 | 75.31 | 0.00% | +1.67% |
| VWCE.DE | 12-17, 12-18 | [166.46, null] | 169.28 | 161.68 | 166.46 | +2.96% | +1.69% |
| SAP.DE | 12-17, 12-18 | [183.34, null] | 187.2 | 179.08 | 183.34 | +2.38% | +2.11% |
| XEON.DE | 12-17, 12-18 | [151.16, null] | 151.179 | 151.132 | 151.16 | +0.02% | +0.01% |

All six EU listings had a null close for the newest bar, so every EU price would be one session old. BTC-USD in the same query had both closes filled and was not affected.

## Impact

- `priceEUR` / `priceUSD` written to `data/.prices-latest.json` (`:150-154`) lag one session. That file feeds `update-portfolio.js` valuation, `generate-signals.js` stop distances and `stoploss-watch.sh` stop checks.
- `generate-signals.js:97-106` raises `HIGH_VOLATILITY` ("moved X% in 24h") from `change`. With a stale close, the alert fires on the wrong session's move (EQQQ above: reported +4.87%, actual +2.03%), or misses a real move (ITX reported 0.00%).

## Suggested direction

Prefer `meta.regularMarketPrice` when it is present, and compute `change` against the close of the session before it (for example the last non-null close that is strictly older than `regularMarketTime`), rather than mixing `chartPreviousClose` with a filtered close array.
