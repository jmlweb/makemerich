---
id: RPT-056
title: update-portfolio.js stores a two-session move as change24h because chartPreviousClose with range=2d is the close before the first bar
type: bug
severity: low
status: triaged
created: 2026-12-30
triaged: 2026-12-30
task-id: TSK-060
---

## Summary

`fetchYahooPrice()` in `update-portfolio.js` requests `range=2d` and computes `change24h` against `meta.chartPreviousClose`. That field is the close before the first bar of the requested range, so with two bars returned it is normally the close from two sessions ago. The committed daily files therefore often store a two-session move as `change24h`.

## Where

- `scripts/update-portfolio.js:122`: `?interval=1d&range=2d`
- `scripts/update-portfolio.js:129-131`: `prevClose = meta.chartPreviousClose || meta.previousClose`, then `change`
- `scripts/update-portfolio.js:243` and `:265`: written to `positions[].change24h` in `data/YYYY-MM-DD.json`

## Reproduction

Yahoo chart API, queried after the 2026-12-30 close:

| Symbol | Price 12-30 | Close 12-29 | chartPreviousClose, range=2d | chartPreviousClose, range=1d | change24h in data/2026-12-30.json | Real one-session change |
|---|---|---|---|---|---|---|
| EQQQ.DE | 643.20 | 639.40 | 635.70 (12-28 close) | 639.40 | +1.18% | +0.59% |
| SXR8.DE | 755.94 | 751.32 | 749.64 (12-28 close) | 751.32 | +0.84% | +0.61% |
| ALV.DE | 486.40 | 485.50 | 486.00 (12-28 close) | 485.50 | +0.08% | +0.19% |

The sign can be wrong too: `data/2026-12-29.json` has ALV at +0.60%, while it closed at 485.50 after 486.00 the day before (-0.10%). Not every symbol is affected on every day: ITX.MC and BTC-USD returned the correct previous close in the same query.

## Impact

Wrong per-position daily change in the public daily files. `pnlPercent`, values and stops do not use it, and no script in the repo reads `positions[].change24h`, so there is no trading effect.

## Relation to TSK-046

`scripts/fetch-prices.js:80,89` has the same pattern and feeds the LEDGER "24h" figures and the HIGH_VOLATILITY alert. TSK-046 already requires a correct `change` there, but it describes only the null-close case. The error also occurs with both closes filled: ^GSPC returned closes [7393.40, 7331.44] with chartPreviousClose 7418.97, and the Day 310 LEDGER entry prints SP500 7,322.09 (-1.31%), when the move from 7393.40 is -0.96%. This report covers `update-portfolio.js` only.
