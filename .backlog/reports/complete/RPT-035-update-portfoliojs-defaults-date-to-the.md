---
id: RPT-035
title: update-portfolio.js defaults --date to the UTC day, so a run after midnight Madrid overwrites yesterday's daily file
type: bug
severity: low
status: triaged
created: 2026-12-06
triaged: 2026-12-06
task-id: TSK-039
---

## Summary

`update-portfolio.js` picks the daily file date with `new Date().toISOString().split("T")[0]`, which is the UTC date. The project timezone is Europe/Madrid. Between 00:00 and 01:00 CET (00:00 and 02:00 CEST) the UTC date is still yesterday. A run in that window treats yesterday's committed `data/YYYY-MM-DD.json` as "today" and rewrites it.

## Code path

- `scripts/update-portfolio.js:81`: `date: ... || new Date().toISOString().split("T")[0]` (UTC).
- `scripts/update-portfolio.js:159-160`: `isUpdate = fs.existsSync(entryPath)`, so yesterday's file is opened as an update.
- `scripts/update-portfolio.js:280-283`: on update, `change` is forced to `{ absolute: 0, percentage: 0 }`.
- `scripts/update-portfolio.js:321`: the file is overwritten with the current (next-day) prices as its balance.
- `scripts/pre-session.sh:31` calls `node scripts/update-portfolio.js` without `--date`. AGENTS.md documents `bash scripts/pre-session.sh` as the manual data-refresh command.

Scheduled sessions run at 09:00 or later, when the UTC and Madrid dates agree, so the scheduler does not hit this. The SessionStart hook runs `pre-session-summary.sh`, which does not call `update-portfolio.js`. The trigger is a manual `pre-session.sh` or `update-portfolio.js` run after midnight.

## Reproduction

```
$ TZ=Europe/Madrid node -e 'const d=new Date("2026-12-07T00:30:00+01:00");console.log("Madrid:",d.toLocaleDateString("sv-SE",{timeZone:"Europe/Madrid"}),"toISOString:",d.toISOString().split("T")[0])'
Madrid: 2026-12-07 toISOString: 2026-12-06
```

At that moment `update-portfolio.js` would write `data/2026-12-06.json` instead of `data/2026-12-07.json`.

## Impact

A past daily file gets the next day's balance and a zeroed daily change. That moves a past balance (CLAUDE.md invariant: past P&L only changes with a documented source). The next scheduled `git add -A` commits the rewrite. The same UTC pattern exists in `apply-trades.js:65` and `execute-signals.js:150`, but this report covers only the site that writes the daily snapshot.

## Suggested fix

Default `--date` to the Europe/Madrid calendar date (`toLocaleDateString('sv-SE', { timeZone: 'Europe/Madrid' })`), matching `session.sh:36` (`TODAY=$(date +%Y-%m-%d)`), or have `pre-session.sh` pass `--date "$(date +%Y-%m-%d)"`.
