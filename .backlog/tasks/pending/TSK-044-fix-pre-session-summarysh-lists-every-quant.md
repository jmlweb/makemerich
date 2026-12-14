---
id: TSK-044
title: Fix: pre-session-summary.sh lists every quant signal as HOLD because it reads a recommendation field generate-quant-signals.js never writes
status: pending
priority: P3
tags: []
created: 2026-12-14
source: report/RPT-040
depends-on: []
---

# Fix: pre-session-summary.sh lists every quant signal as HOLD because it reads a recommendation field generate-quant-signals.js never writes

## Description

Triaged from RPT-040. `scripts/pre-session-summary.sh:124` reads `recommendation`, but `scripts/generate-quant-signals.js:362-366` writes `composite.signal`, so the SessionStart `[Quant Signals]` block lists every asset as HOLD. `scripts/pre-session-summary.sh:121` also raises KeyError on `sp500vsSma50Pct` when the regime is `unknown` (`generate-quant-signals.js:477`), and the block degrades to `(quant signals unavailable)`. Display-only: the trade path (execute-signals.js) is unaffected. Related but distinct: TSK-010 fixes the `[Signals]` block of the same script.

## Acceptance Criteria

- [ ] scripts/pre-session-summary.sh reads each asset signal from composite.signal, the field generate-quant-signals.js writes
- [ ] STRONG_BUY and STRONG_SELL assets appear in the summary, not silently dropped or listed as HOLD
- [ ] With marketRegime {regime: unknown} the block still lists asset signals instead of printing (quant signals unavailable)
- [ ] Replay against a .quant-signals-latest.json produced by generate-quant-signals.js shows the same BUY/SELL groups as its stdout summary
- [ ] bash -n scripts/pre-session-summary.sh passes

## Notes

## Learnings

## Progress Log

- [2026-12-14] Created