---
id: RPT-036
title: update-portfolio.js values non-EUR holdings at a hardcoded USD 1.08 / DKK 7.46 rate when the FX fetch fails
type: bug
severity: low
status: triaged
created: 2026-12-08
triaged: 2026-12-08
task-id: TSK-040
---

## Summary

`scripts/update-portfolio.js:150-153` catches any error from the exchangerate-api.com request and returns a hardcoded `{ USD: 1.08, DKK: 7.46 }`. The script then continues and exits 0. The only signal is one `console.error` line in the log; no Telegram alert is sent.

- `scripts/update-portfolio.js:170` derives `eurUsd = 1 / rates.USD` from that table (0.9259 instead of the live ~0.897).
- `scripts/update-portfolio.js:253` converts every non-EUR holding (USD: CSPX, SGLD, NATO, BTC, ETH, SOL; DKK: NOVO) with `rateToEur` from the same table.
- The result is written into `amount_eur`, `portfolio.totals.balance_eur` and the daily file, which feed the position-limit checks in `execute-signals.js` and `validate-rules.js`.

Second path: if the API answers with a non-throwing error payload (no `rates` field), `fetchExchangeRates` returns `undefined`. Line 170 then throws `TypeError: Cannot read properties of undefined (reading 'USD')` and aborts `daily-update.sh:50` / `session.sh:126`.

## Observed

The fallback fired in production on 2026-10-21 (daily close, commit f94e757):

```
$ for d in 20 21 22; do jq -c '{date, eur: .metadata.eurUsd}' data/2026-10-$d.json; done
{"date":"2026-10-20","eur":0.8928571428571428}
{"date":"2026-10-21","eur":0.9259259259259258}   # = 1/1.08, the hardcoded fallback
{"date":"2026-10-22","eur":0.8928571428571428}
```

No USD or DKK position was held that day, so no past balance was affected. `metadata.eurUsd` itself has no downstream consumer in `scripts/`. The harm is forward-looking: with any USD/DKK holding, the balance would be mis-valued by about 3-4% with exit 0.

## Related

TSK-014 covers the separate EUR/USD fallback (0.92) in `scripts/fetch-prices.js:104-113`. That task's criteria do not touch `update-portfolio.js`, which has its own FX fetch (`/v4/latest/EUR`).

## Expected

An FX fetch failure must not silently substitute a stale constant. Either reuse the fresh `eurUsd` from `data/.prices-latest.json` (written by `fetch-prices.js` in the same run) or fail loudly via the pipeline's Telegram path. A response without `rates` must be handled, not crash.
