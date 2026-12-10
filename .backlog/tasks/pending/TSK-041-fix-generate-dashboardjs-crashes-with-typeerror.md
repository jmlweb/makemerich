---
id: TSK-041
title: Fix: generate-dashboard.js crashes with TypeError because daily files have no allocation.cash
status: pending
priority: P3
tags: []
created: 2026-12-10
source: report/RPT-037
depends-on: []
---

# Fix: generate-dashboard.js crashes with TypeError because daily files have no allocation.cash

## Description

From RPT-037. `scripts/generate-dashboard.js:101` and `:185` read `latest.allocation.cash`, which no daily snapshot has. Take cash from the `CASH` entry in `positions` (or `portfolio.json`) and drop the `|| 500` fallback. Run the fix on a scratch copy or check that `dashboard.html` stays gitignored or is meant to be committed.

## Acceptance Criteria

- [ ] node scripts/generate-dashboard.js finishes without error on the current data/ snapshot and writes dashboard.html
- [ ] Cash stat and doughnut slice come from the CASH position (or portfolio.json), with no hardcoded 500 fallback
- [ ] Re-running the monthly-audit dashboard step (SKILL.md:71) succeeds

## Notes

## Learnings

## Progress Log

- [2026-12-10] Created