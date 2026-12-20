---
id: RPT-043
title: calculate-balance.js flags CASH as a 50% position-limit breach, ignores its documented --date flag and uses a -20% stop-loss
type: bug
severity: low
status: triaged
created: 2026-12-20
triaged: 2026-12-20
task-id: TSK-047
---

## Observed

`scripts/calculate-balance.js` (the `npm run balance` tool, listed in AGENTS.md:146) disagrees with `scripts/validate-rules.js` and RULES.md on the same data.

On 2026-12-20 (Day 300) both scripts read the same portfolio:

```
$ node scripts/calculate-balance.js
...
Warnings:
  WARNING: CASH exceeds 50% limit (57.6%)

$ node scripts/validate-rules.js
...
Cash: 57.6%
PASS — All rules satisfied
```

## Defects

1. `scripts/calculate-balance.js:47-52` applies the "Max single position 50%" limit (RULES.md:48) to every entry in `positions`, CASH included. `scripts/validate-rules.js:56` skips CASH (`if (asset === 'CASH') continue;`). Cash is not a position under RULES.md section 4, so the warning is a false breach.
2. `scripts/calculate-balance.js:8` documents `--date YYYY-MM-DD`, but `main()` (`:76-79`) never parses argv and always reads the newest daily file. `node scripts/calculate-balance.js --date 2026-06-01` prints `Date: 2026-12-20`.
3. `scripts/calculate-balance.js:53` warns STOP-LOSS at `pnlPercent <= -20`; RULES.md section 6 sets the stop at -15%. TSK-011 fixes the same mismatch in `check-alerts.js` only.

## Impact

Manual tool, not wired into the pipeline (AGENTS.md:169). A maintainer running it gets a false limit breach and misses positions between -15% and -20%, which can lead to a wrong FINDINGS entry.

## Reproduction

`node scripts/calculate-balance.js` on the current repo; then `node scripts/calculate-balance.js --date 2026-06-01` and compare the printed Date.
