---
id: TSK-035
title: Fix: Risk-off and crisis regimes can never buy XEON or 4GLD: defensive BUY path is unreachable
status: pending
priority: P3
tags: []
created: 2026-12-04
source: report/RPT-031
depends-on: []
---

# Fix: Risk-off and crisis regimes can never buy XEON or 4GLD: defensive BUY path is unreachable

## Description

See RPT-031. XEON and 4GLD are analyzed only when held (`scripts/generate-quant-signals.js:396-408`), and BUYs need `!hasPosition` (`scripts/execute-signals.js:275`). The documented defensive BUYs in risk-off and crisis can never fire.

## Acceptance Criteria

- [ ] Either XEON and 4GLD are scored by generate-quant-signals.js on every live run, or RULES/STRATEGY/HUSTLE and the AGENTS.md Rule Enforcement Map state that risk-off and crisis block all BUYs (dated, superseded text struck through)
- [ ] If the watchlist changes: a replayed execute-signals.js run with regime risk-off and a 4GLD STRONG_BUY emits a 4GLD BUY order, and the same run blocks a non-defensive STRONG_BUY
- [ ] If trading logic changes: backtest.js is run and the result recorded
- [ ] validate-data.js passes

## Notes

## Learnings

## Progress Log

- [2026-12-04] Created