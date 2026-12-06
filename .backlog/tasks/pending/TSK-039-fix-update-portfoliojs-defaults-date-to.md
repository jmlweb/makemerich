---
id: TSK-039
title: Fix: update-portfolio.js defaults --date to the UTC day, so a run after midnight Madrid overwrites yesterday's daily file
status: pending
priority: P4
tags: []
created: 2026-12-06
source: report/RPT-035
depends-on: []
---

# Fix: update-portfolio.js defaults --date to the UTC day, so a run after midnight Madrid overwrites yesterday's daily file

## Description

Source: RPT-035.

`update-portfolio.js:81` defaults the date to `new Date().toISOString().split("T")[0]` (UTC). Between 00:00 and 01:00 CET (02:00 CEST) this is yesterday, so `:159-160` opens yesterday's committed file as an update, `:280-283` zeroes its change, and `:321` overwrites its balance with next-day prices. Trigger: manual `pre-session.sh` (`:31`, no `--date`) or `update-portfolio.js` after midnight; scheduled sessions run at 09:00+ and are not affected.

Fix: default to the Europe/Madrid date, or pass `--date "$(date +%Y-%m-%d)"` from pre-session.sh. Same UTC pattern in apply-trades.js:65 and execute-signals.js:150 is out of scope unless it is fixed in the same helper.

## Acceptance Criteria

- [ ] update-portfolio.js without --date writes the daily file for the Europe/Madrid calendar date (TZ=UTC node run at 2026-12-07T00:30+01:00 targets 2026-12-07)
- [ ] pre-session.sh run after midnight Madrid creates the new day file and leaves the previous day file byte-identical
- [ ] session.sh and daily-update.sh still write the same daily file as before (TODAY from session.sh:36 matches the update-portfolio.js date)
- [ ] validate-data.js passes after the change

## Notes

## Learnings

## Progress Log

- [2026-12-06] Created