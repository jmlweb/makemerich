---
id: RPT-047
title: stoploss-watch.sh and update-portfolio.js write portfolio.json without a lock, so a stop-loss exit can be undone and sold again
type: bug
severity: medium
status: triaged
created: 2026-12-24
triaged: 2026-12-24
task-id: TSK-051
---

## Summary

`data/portfolio.json` has several writers that each load the whole file, work on it in memory and write it all back. None of them takes a lock or checks that the file changed in between. When `scripts/stoploss-watch.sh` sells a position while `scripts/update-portfolio.js` is fetching prices, the later write restores the sold position and removes the sale proceeds from cash. The SELL record stays in the trade log.

## Where

- `scripts/update-portfolio.js:166` loads the file, then makes one FX request and one Yahoo request per holding in sequence. `scripts/update-portfolio.js:325` writes the old copy back. The window lasts as long as those requests.
- `scripts/stoploss-watch.sh:35` loads the file and `scripts/stoploss-watch.sh:174` writes it.
- `scripts/apply-trades.js:61` loads and `scripts/apply-trades.js:231` writes. This window is short.
- `flock` and `lockfile` do not appear anywhere in `scripts/`.

The schedules coincide: AGENTS.md runs the watcher every 5 minutes from 07:00 to 23:00, and the sessions start at 09:00, 12:00, 15:30, 18:00 and 21:30, which are all watcher ticks.

## Reproduction

Scratch copy of `scripts/` and `data/` in a throwaway git repository with no remote and with the log paths redirected. `https.get` was stubbed to answer after 700 ms, and the price cache held ITX at EUR 54, below its stop of 54.504. `update-portfolio.js` was started, then `stoploss-watch.sh` 1.2 s later:

```
before
{"CASH":2522.72,"XEON":3.0311,"ITX":19.555182,"ALV":0.515047}
after watcher
{"CASH":3688.99,"XEON":3.0311,"ALV":0.515047}
after update-portfolio
{"CASH":2522.72,"XEON":3.0311,"ITX":19.555182,"ALV":0.515047}
```

`validate-data.js` then reported `ALL CHECKS PASS`. A second watcher run sold the same 19.555182 units again:

```
["2026-12-25","23:01 UTC","SELL","ITX",19.555182,1167.44]
["2026-12-25","23:01 UTC","SELL","ITX",19.555182,1055.98]
```

## Impact

- The trade log and the holdings disagree, and the log can hold two sales of one position.
- Neither the validator nor the pipeline reports it.
- No past occurrence was found in the committed data. This is a reproduced hazard, not a known corruption.
- TSK-006 may add price fetches to the watcher, which would make overlaps more likely.

## Not covered elsewhere

TSK-020 covers stale order files, TSK-016 covers the price used for proceeds, and TSK-021 covers the weak validator check. None of them serialises the writers.

## Suggested direction

Take one shared lock (for example `flock` on a file outside the repository) in `session.sh`, `daily-update.sh`, `stoploss-watch.sh` and `pre-session.sh` around the steps that read and write portfolio state.
