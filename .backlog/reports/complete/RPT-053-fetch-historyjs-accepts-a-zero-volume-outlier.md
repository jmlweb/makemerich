---
id: RPT-053
title: fetch-history.js accepts a zero-volume outlier bar from Yahoo, which distorts the EQQQ ATR, position size and stop
type: bug
severity: medium
status: triaged
created: 2026-12-28
triaged: 2026-12-28
task-id: TSK-057
---

## Summary

`fetch-history.js` rejects a bar only when its close is null. Yahoo currently serves an invalid EQQQ.DE bar for 2026-12-18, and it goes straight into the indicators that size positions and set stops. EQQQ is a current holding.

## Evidence

History fetched on 2026-12-28 with the repository script:

```
2026-12-17  open 607.8     high 621       low 607.5     close 620.6     volume 9768
2026-12-18  open 669.5423  high 669.5423  low 669.5423  close 669.5423  volume 0
2026-12-21  open 641.2     high 641.6     low 632.1     close 633.5     volume 5769
```

The bar is +7.9% on zero volume with four identical prices. QQQ closed +1.6% that day, and the EQQQ.MI, EQQQ.PA and SXRV.DE listings all return null for 2026-12-18.

## Where

- `scripts/fetch-history.js:124`: `if (c == null) continue;` is the only validation.
- `scripts/fetch-history.js:206`: the bar is written to the cache.
- `scripts/generate-quant-signals.js:142` and `:341-346`: ATR14 sets the stop price, the stop distance and the size.

## Reproduction

Scratch copy, `generate-quant-signals.js --json --symbol EQQQ` with the cache as served and with only that bar removed:

| Last bar | 2026-12-18 bar | ATR14 | Stop price | Stop distance | Suggested units |
|----------|----------------|-------|------------|---------------|-----------------|
| 2026-12-23 | present | 17.84 | 597.72 | 5.63% | 2.4710 |
| 2026-12-23 | removed | 14.91 | 603.58 | 4.71% | 2.9563 |
| 2026-12-28 | present | 16.90 | 601.90 | 5.32% | 2.6083 |
| 2026-12-28 | removed | 14.18 | 607.33 | 4.46% | 3.1084 |

## Impact

The bar raises ATR14 by about 19%, so the stop is wider and the suggested size smaller than the real market supports. The composite score was 23 (BUY) in both cases, so this bar did not change a signal. RSI and the Bollinger upper band also moved (59.4 to 55.9, and 640.1 to 652.1), so a similar bar could change one near a threshold. The SP500 series that decides the market regime passes through the same code.

A zero-volume test alone is not a safe filter: indices such as VIX and some valid bars report volume 0. In the 18 series fetched today, the combination of four identical prices and a move above 5% matched only this bar.
