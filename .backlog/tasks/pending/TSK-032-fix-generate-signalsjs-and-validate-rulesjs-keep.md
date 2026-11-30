---
id: TSK-032
title: Fix: generate-signals.js and validate-rules.js keep reporting take-profit levels as TRIGGERED after stoploss-watch.sh has already sold them
status: pending
priority: P4
tags: []
created: 2026-11-30
source: report/RPT-028
depends-on: []
---

# Fix: generate-signals.js and validate-rules.js keep reporting take-profit levels as TRIGGERED after stoploss-watch.sh has already sold them

## Description

### Description

scripts/generate-signals.js:69/:81 and scripts/validate-rules.js:128/:134 test only pnl_pct, ignoring the tp_taken list that stoploss-watch.sh:146/:162 maintains, so already-executed take-profit levels are reported as TRIGGERED at every session start (see RPT-028).

## Acceptance Criteria

- [ ] scripts/generate-signals.js emits no TRIGGERED TAKE_PROFIT alert for a level listed in the holding tp_taken
- [ ] scripts/validate-rules.js emits no TAKE_PROFIT warning for a level listed in the holding tp_taken
- [ ] Checked against a portfolio that stoploss-watch.sh itself partially sold at +30% (tp_taken [30]): pre-session.sh output shows no Sell 25% line for that level, while the +50% level still triggers when reached
- [ ] node --check passes for both scripts and validate-data.js passes

## Notes

## Learnings

## Progress Log

- [2026-11-30] Created