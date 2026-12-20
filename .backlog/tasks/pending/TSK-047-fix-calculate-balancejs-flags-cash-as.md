---
id: TSK-047
title: Fix: calculate-balance.js flags CASH as a 50% position-limit breach, ignores its documented --date flag and uses a -20% stop-loss
status: pending
priority: P4
tags: []
created: 2026-12-20
source: report/RPT-043
depends-on: []
---

# Fix: calculate-balance.js flags CASH as a 50% position-limit breach, ignores its documented --date flag and uses a -20% stop-loss

## Description

From RPT-043. `scripts/calculate-balance.js` is a manual tool (AGENTS.md:169), so no pipeline or backtest change is needed.

- `:47-52` applies the 50% single-position limit to CASH; skip CASH as `validate-rules.js:56` does.
- `:8` documents `--date`, but `main()` (`:76-79`) ignores argv; parse it and read that daily file.
- `:53` uses -20% for the stop-loss warning; RULES.md section 6 says -15%. Align with the TSK-011 fix for `check-alerts.js`.

## Acceptance Criteria

- [ ] calculate-balance.js skips CASH in the 50% single-position check, matching validate-rules.js:56
- [ ] node scripts/calculate-balance.js --date YYYY-MM-DD reads data/YYYY-MM-DD.json and exits 1 with a clear error when that file is missing
- [ ] STOP-LOSS warning fires at pnlPercent <= -15 with the constant marked // from RULES.md
- [ ] Running calculate-balance.js and validate-rules.js on the same daily file reports no conflicting limit breach

## Notes

## Learnings

## Progress Log

- [2026-12-20] Created