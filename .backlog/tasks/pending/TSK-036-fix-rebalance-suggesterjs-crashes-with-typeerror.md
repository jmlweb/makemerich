---
id: TSK-036
title: Fix: rebalance-suggester.js crashes with TypeError on every daily file: reads missing entry.allocation
status: pending
priority: P4
tags: []
created: 2026-12-04
source: report/RPT-032
depends-on: []
---

# Fix: rebalance-suggester.js crashes with TypeError on every daily file: reads missing entry.allocation

## Description

See RPT-032. `scripts/rebalance-suggester.js:57` reads `entry.allocation.cash`. No daily file has that key, so the script throws on every run.

## Acceptance Criteria

- [ ] node scripts/rebalance-suggester.js exits 0 against the latest daily file
- [ ] Cash allocation comes from the CASH position in the daily file, with no hardcoded 500 fallback
- [ ] Or: the script and its AGENTS.md row are removed together

## Notes

## Learnings

## Progress Log

- [2026-12-04] Created