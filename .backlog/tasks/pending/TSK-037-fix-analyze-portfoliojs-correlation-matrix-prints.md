---
id: TSK-037
title: Fix: analyze-portfolio.js correlation matrix prints 0.00 for every asset pair
status: pending
priority: P4
tags: []
created: 2026-12-04
source: report/RPT-033
depends-on: []
---

# Fix: analyze-portfolio.js correlation matrix prints 0.00 for every asset pair

## Description

See RPT-033. `scripts/analyze-portfolio.js:31-32` returns 0 when the series lengths differ. The per-asset series always differ in length, so every off-diagonal correlation is 0.00.

## Acceptance Criteria

- [ ] calculateCorrelation pairs returns by date over the days both assets exist, instead of returning 0 on length mismatch
- [ ] Per-asset returns come from per-unit price, not position value, so trades do not count as returns
- [ ] Pairs with fewer than 2 overlapping days print n/a instead of 0.00
- [ ] node scripts/analyze-portfolio.js shows non-zero off-diagonal values for long-held pairs (e.g. EQQQ/XEON)

## Notes

## Learnings

## Progress Log

- [2026-12-04] Created