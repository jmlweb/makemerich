---
id: TSK-051
title: Fix: stoploss-watch.sh and update-portfolio.js write portfolio.json without a lock, so a stop-loss exit can be undone and sold again
status: pending
priority: P3
tags: []
created: 2026-12-24
source: report/RPT-047
depends-on: []
---

# Fix: stoploss-watch.sh and update-portfolio.js write portfolio.json without a lock, so a stop-loss exit can be undone and sold again

## Description

### Description

See RPT-047 for the reproduction. `scripts/update-portfolio.js:166` loads `portfolio.json`, waits for one request per holding, and `:325` writes the old copy back. A sale made by `scripts/stoploss-watch.sh:35-174` in between is lost from the holdings while its SELL record stays, and the next watcher run can sell the position again.

Serialise the writers in the shell scripts with one shared lock (for example `flock`). `apply-trades.js` runs inside the same scripts, so the shell lock covers it too.

Related: TSK-006 may add a price fetch to the watcher; keep that fetch inside or before the locked section as appropriate. TSK-050 bounds the request time, which also bounds how long the lock is held.

Do not change past trade records or balances.

## Acceptance Criteria

- [ ] session.sh, daily-update.sh, stoploss-watch.sh and pre-session.sh take the same lock around every step that reads and then writes data/portfolio.json or data/trades/
- [ ] Replay of the RPT-047 overlap (update-portfolio step running with delayed responses, watcher started during it) ends with the position sold once, its proceeds in CASH and one SELL record
- [ ] A watcher run that cannot get the lock logs a line and exits 0 without changing data
- [ ] A session that cannot get the lock within a bounded wait logs the failure and sends the existing Telegram error alert
- [ ] The lock is released when its holder exits or is killed, and is not held during the Claude CLI call
- [ ] The lock file is not committed by git add -A
- [ ] bash -n passes on the changed scripts, validate-data.js passes, and AGENTS.md documents the lock

## Notes

## Learnings

## Progress Log

- [2026-12-24] Created