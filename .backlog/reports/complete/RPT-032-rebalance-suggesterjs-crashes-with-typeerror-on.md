---
id: RPT-032
title: rebalance-suggester.js crashes with TypeError on every daily file: reads missing entry.allocation
type: bug
severity: low
status: triaged
created: 2026-12-04
triaged: 2026-12-04
task-id: TSK-036
---

## Observed

`scripts/rebalance-suggester.js:57` reads `entry.allocation.cash`. No daily file has an `allocation` key: current files have `balance, change, date, day, metadata, positions, totalReturn` (`data/2026-10-28.json`), and `rg -l '"allocation"' data/2026-*.json` matches none. AGENTS.md:150 lists the script as the manual "Suggest rebalancing" tool. It cannot run.

## Reproduction

```
$ node scripts/rebalance-suggester.js
/…/scripts/rebalance-suggester.js:57
  currentAlloc.cash = (entry.allocation.cash || 500) / total;
                                        ^
TypeError: Cannot read properties of undefined (reading 'cash')
    at suggestRebalance (scripts/rebalance-suggester.js:57:41)
```

## Expected

Read cash from the `CASH` entry in `positions` (which the loop above already puts in `currentAlloc.CASH`) and drop the `|| 500` placeholder. Otherwise remove the script and its AGENTS.md row.
