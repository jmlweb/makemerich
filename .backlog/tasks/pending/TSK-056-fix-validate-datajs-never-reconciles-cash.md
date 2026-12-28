---
id: TSK-056
title: Fix: validate-data.js never reconciles CASH with the trade log, so EUR 1,000 of phantom cash passes every check
status: pending
priority: P3
tags: []
created: 2026-12-28
source: report/RPT-052
depends-on: []
---

# Fix: validate-data.js never reconciles CASH with the trade log, so EUR 1,000 of phantom cash passes every check

## Description

See RPT-052 for the reproduction and the measured per-day differences. `scripts/validate-data.js:153`, `:166` and `:167` skip CASH in check 5, and `:130` skips it in check 4.

Use a cumulative check, not a per-day one: trades reached the daily file one or two days late in April and August 2026, and those differences cancel out. Differences before 2026-04-08 belong to the seed period. Document the baseline, do not rewrite history.

TSK-021 makes the unit side of check 5 cumulative, so the two can share the running-sum code. TSK-016 can leave cent-sized differences on stop-loss sales; choose the tolerance with that in mind.

## Acceptance Criteria

- [ ] validate-data.js reconciles CASH cumulatively against BUY, SELL and deposit records, fees included, from a documented baseline after the 2026-04-07 seed period, with a tolerance that absorbs cent rounding
- [ ] Adding 1000 to CASH and to the total in both portfolio.json and the latest daily file of a temp copy makes validate-data.js exit 1 with a message that names CASH and the difference
- [ ] Committed history passes, including the 2026-04-11/12 and 2026-08-11/13 timing shifts, without editing any past daily file or trade record
- [ ] The header comment of validate-data.js describes the new check
- [ ] A daily-update.sh replay in an isolated copy with the phantom cash skips the commit

## Notes

## Learnings

## Progress Log

- [2026-12-28] Created