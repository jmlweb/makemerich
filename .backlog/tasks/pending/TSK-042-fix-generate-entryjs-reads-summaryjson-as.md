---
id: TSK-042
title: Fix: generate-entry.js reads summary.json as the last daily entry and crashes
status: pending
priority: P4
tags: []
created: 2026-12-10
source: report/RPT-038
depends-on: []
---

# Fix: generate-entry.js reads summary.json as the last daily entry and crashes

## Description

From RPT-038. `scripts/generate-entry.js:28-36` sorts every `*.json` in `data/`, so it picks `summary.json` as the latest entry. Use the same date-file regex as `calculate-balance.js:32`.

## Acceptance Criteria

- [ ] getLastEntry in scripts/generate-entry.js only considers files matching ^\d{4}-\d{2}-\d{2}\.json$
- [ ] node scripts/generate-entry.js --date <next date> prints a template with a numeric day equal to the latest daily file day + 1
- [ ] No file is written to data/ by the script

## Notes

## Learnings

## Progress Log

- [2026-12-10] Created