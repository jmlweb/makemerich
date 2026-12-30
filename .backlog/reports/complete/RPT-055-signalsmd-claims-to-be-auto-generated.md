---
id: RPT-055
title: SIGNALS.md claims to be auto-generated each session but no script writes it: it lists active stops for ETH, DXS3 and 4GLD, none of them held
type: finding
severity: low
status: triaged
created: 2026-12-30
triaged: 2026-12-30
task-id: TSK-059
---

## Summary

The public `SIGNALS.md` is documented as updated every session, but nothing in the pipeline writes it. Its content dates from 2026-04-07 and contradicts `portfolio.json`.

## Where

- `SIGNALS.md:3`: "Auto-generated signals and alerts. Updated each session by scripts."
- `SIGNALS.md:22-26`: ETH, DXS3 and 4GLD stop-loss and take-profit rows, all with status Active.
- `AGENTS.md:30`: update frequency "Each session".
- `scripts/generate-signals.js:6`: "Replaces manual SIGNALS.md updates", but it writes only `data/.signals-latest.json`.
- `CLAUDE.md:83` requires README, portfolio.json, SIGNALS.md and ASSETS.md to agree.

## Observed output

- `rg -n "SIGNALS\.md" scripts hooks` returns only the comment in `generate-signals.js:6`.
- `git log -1 --format='%h %ad' --date=short -- SIGNALS.md` returns `2ec39f4 2026-04-07`.
- `data/portfolio.json` (2026-12-30) holds CASH, XEON, ITX, ALV, EQQQ and SXR8. The live stops are ITX EUR 54.504, ALV EUR 437.76, EQQQ EUR 595.3525 and SXR8 EUR 717.775. None is in SIGNALS.md.
- The watchlist table (`:36-39`) has 4 symbols; the quant universe in `generate-quant-signals.js:408` has 15.

## Impact

Public readers and agents that open SIGNALS.md see stops for positions that are not held and miss every real one. No trading effect: no script reads the file. The `monthly-audit` skill has a manual check for this, which has not kept the file current.
