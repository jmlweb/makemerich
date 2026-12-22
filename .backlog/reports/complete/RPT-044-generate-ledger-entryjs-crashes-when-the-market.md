---
id: RPT-044
title: generate-ledger-entry.js crashes when the market regime is unknown, and daily-update.sh then aborts the close with no LEDGER, commit or Telegram
type: bug
severity: medium
status: triaged
created: 2026-12-22
triaged: 2026-12-22
task-id: TSK-048
---

## Summary

When SP500 or VIX history is missing, unreadable or too short, `scripts/generate-quant-signals.js` writes `marketRegime: { regime: 'unknown' }` without the numeric fields. `scripts/generate-ledger-entry.js:165` then calls `quant.marketRegime.sp500vsSma50Pct.toFixed(2)` unconditionally and throws.

- `scripts/daily-update.sh:87` runs that script in a plain assignment under `set -euo pipefail`, with no `||` handler. The close stops there: no LEDGER entry, no validation gate, no commit or push, and no Telegram alert.
- `scripts/session.sh:175` does have a handler, but `scripts/session.sh:195` and the append block ending at `:241` then read `data/.ledger-draft.md`. That file is committed, so it still holds the previous draft. If the session executed trades, `append-ledger.js` receives an entry for an older day (found by reading the code, not replayed).

## Reproduction

Run 2026-12-23 in a scratch copy with no `data/history/`, `fetch-history.js` stubbed to exit 1, an empty HOME and an unreachable git remote:

```
$ bash scripts/daily-update.sh; echo "exit=$?"
...
[9/10] Regenerating summaries...
[10/10] Generating LEDGER draft...
exit=1

$ tail makemerich-daily.log
TypeError: Cannot read properties of undefined (reading 'toFixed')
    at main (scripts/generate-ledger-entry.js:165:164)

$ jq -c .marketRegime data/.quant-signals-latest.json
{"regime":"unknown"}
```

HEAD was unchanged, and updated data files were left uncommitted. After a second failing run of `generate-ledger-entry.js`, `data/.ledger-draft.md` still had the header of the older day.

## Impact

A history outage without a usable cache silently loses the daily close. CLAUDE.md asks for graceful degradation: a non-critical step warns and continues, a critical one alerts by Telegram.

## Not covered elsewhere

TSK-026 changes BUY gating for an unknown regime and TSK-044 fixes the same field access in `pre-session-summary.sh`. Neither touches the LEDGER draft or the close. TSK-026 and TSK-038 may make `unknown` more frequent.

## Suggested direction

Print the regime without figures when they are absent. Give `daily-update.sh:87` an explicit failure path, and never reuse a draft whose date is not today.
