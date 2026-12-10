---
id: RPT-038
title: generate-entry.js reads summary.json as the last daily entry and crashes
type: bug
severity: low
status: triaged
created: 2026-12-10
triaged: 2026-12-10
task-id: TSK-042
---

## Summary

`scripts/generate-entry.js:28-36` (`getLastEntry`) keeps every `*.json` in `data/` and takes the last one after sorting. `summary.json` and `portfolio.json` sort after the `2026-*.json` daily files, so "last entry" is `data/summary.json`. That file has no `balance.total`, so `:99` throws. Even with `--balance` given, `:47` would compute `day` from `summary.json` (`undefined + 1` = `NaN`). The script is exposed as `npm run generate` (`package.json:8`) and listed in AGENTS.md as a manual tool.

## Reproduction

Run it on a scratch copy:

```
D=$(mktemp -d) && cp -r scripts data "$D"/ && cd "$D" && node scripts/generate-entry.js --date 2026-12-11
```

Observed output:

```
/tmp/tmp.blCZbNGOqw/scripts/generate-entry.js:99
  const balance = parseFloat(args.balance) || (lastEntry ? lastEntry.balance.total : 5000);
                                                                             ^

TypeError: Cannot read properties of undefined (reading 'total')
```

## Expected

`getLastEntry` should only look at `^\d{4}-\d{2}-\d{2}\.json$` files, the same filter that `calculate-balance.js:32` and `check-alerts.js:33` already use.
