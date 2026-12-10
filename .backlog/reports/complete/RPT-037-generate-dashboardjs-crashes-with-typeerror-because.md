---
id: RPT-037
title: generate-dashboard.js crashes with TypeError because daily files have no allocation.cash
type: bug
severity: medium
status: triaged
created: 2026-12-10
triaged: 2026-12-10
task-id: TSK-041
---

## Summary

`scripts/generate-dashboard.js:101` reads `latest.allocation.cash`, and `:185` does the same for the doughnut chart. No daily snapshot carries `allocation.cash`: every `data/YYYY-MM-DD.json` from 2026-01-27 to 2026-10-28 has `allocation` null or without `cash` (checked with `jq 'select(.allocation==null or .allocation.cash==null)'`). The script therefore throws before writing `dashboard.html`. The monthly-audit skill (`.claude/skills/monthly-audit/SKILL.md:71`) and the AGENTS.md audit checklist (`AGENTS.md:149`, `:254`) still tell the operator to run it, so a documented audit step always fails.

## Reproduction

Run it on a scratch copy so the tracked repo is untouched:

```
D=$(mktemp -d) && cp -r scripts data "$D"/ && cd "$D" && node scripts/generate-dashboard.js
```

Observed output:

```
/tmp/tmp.blCZbNGOqw/scripts/generate-dashboard.js:101
      <div class="stat-value">€${(latest.allocation.cash || 500).toFixed(0)}</div>
                                                    ^

TypeError: Cannot read properties of undefined (reading 'cash')
```

## Expected

The dashboard builds from current data. Cash should come from the `CASH` position or `portfolio.json`, not from a missing field. The hardcoded `|| 500` fallback would show a made-up cash figure even after the crash is fixed.
