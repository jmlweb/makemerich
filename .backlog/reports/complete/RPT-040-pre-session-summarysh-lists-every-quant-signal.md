---
id: RPT-040
title: pre-session-summary.sh lists every quant signal as HOLD because it reads a recommendation field generate-quant-signals.js never writes
type: bug
severity: medium
status: triaged
created: 2026-12-14
triaged: 2026-12-14
task-id: TSK-044
---

## Description

The SessionStart summary's `[Quant Signals]` block (`scripts/pre-session-summary.sh:118-131`) misreports the quant output in two ways.

1. `scripts/pre-session-summary.sh:124` reads `a.get('recommendation', 'HOLD')` for each asset. `scripts/generate-quant-signals.js:362-366` writes the classification to `assets[sym].composite.signal` (values `STRONG_BUY`, `BUY`, `HOLD`, `SELL`, `STRONG_SELL`). No `recommendation` key exists, so every asset falls into the HOLD list. The summary never shows a BUY or SELL, even when execute-signals.js will act on one. STRONG_BUY/STRONG_SELL would be dropped as well, since the script only compares to `BUY` and `SELL`.
2. `scripts/pre-session-summary.sh:121` indexes `mr["sp500vsSma50Pct"]` unconditionally. When the regime cannot be computed, `generate-quant-signals.js:477` writes `marketRegime: { regime: 'unknown' }` with no such key. The `KeyError` is swallowed by `2>/dev/null || echo`, and the whole block prints `(quant signals unavailable)`, hiding all asset signals.

Impact: the interactive maintenance session starts from a summary that says "all HOLD" while the pipeline may be buying or selling. The trade path itself is unaffected.

## Reproduction

Copy `scripts/pre-session-summary.sh` and `data/{portfolio.json,.prices-latest.json,.signals-latest.json}` into a temp dir. Add `data/.quant-signals-latest.json` in the shape generate-quant-signals.js writes:

```json
{"marketRegime":{"regime":"risk-on","sp500vsSma50Pct":2.1,"vix":14},
 "assets":{"EQQQ":{"composite":{"score":35,"signal":"BUY"}},
           "TTE":{"composite":{"score":-30,"signal":"SELL"}},
           "ITX":{"composite":{"score":0,"signal":"HOLD"}}}}
```

Observed output:

```
[Quant Signals]
Regime: RISK-ON (SP500 +2.10% vs SMA50, VIX 14)
HOLD: EQQQ, TTE, ITX
```

Expected: `BUY: EQQQ`, `SELL: TTE`, `HOLD: ITX`.

With `"marketRegime":{"regime":"unknown"}` the output is `(quant signals unavailable)`.

## Suggested fix

Read `a.get('composite', {}).get('signal', 'HOLD')`, group STRONG_BUY with BUY and STRONG_SELL with SELL (or print them separately), skip assets with an `error` key, and print the regime line only when `sp500vsSma50Pct` is present.
