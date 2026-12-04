---
id: RPT-033
title: analyze-portfolio.js correlation matrix prints 0.00 for every asset pair
type: bug
severity: low
status: triaged
created: 2026-12-04
triaged: 2026-12-04
task-id: TSK-037
---

## Observed

`scripts/analyze-portfolio.js:31-32`: `calculateCorrelation()` returns 0 whenever the two series differ in length. The per-asset series built at lines 99-108 only hold days on which the asset appears in both consecutive daily files. Assets entered on different days, so the series always differ in length. Every off-diagonal cell is then 0.00, and the "highly correlated" recommendation (line 140) can never fire. AGENTS.md:144 documents the script as "Portfolio analytics (volatility, Sharpe, correlation)".

## Reproduction

```
$ node scripts/analyze-portfolio.js | sed -n '/CORRELATION/,/RECOMMENDATIONS/p'
             CASH    XEON    EQQQ     ITX    VWCE     TTE
   CASH     1.00    0.00    0.00    0.00    0.00    0.00
   XEON     0.00    1.00    0.00    0.00    0.00    0.00
   EQQQ     0.00    0.00    1.00    0.00    0.00    0.00
   ITX      0.00    0.00    0.00    1.00    0.00    0.00
   VWCE     0.00    0.00    0.00    0.00    1.00    0.00
   TTE      0.00    0.00    0.00    0.00    0.00    1.00
```

The per-asset returns also come from `value` deltas, so a trade that changes units counts as a price return.

## Expected

Align the two series by date (only days present in both) and compute returns from per-unit price, not position value. Otherwise print "insufficient overlap" instead of 0.00.
