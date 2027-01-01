---
id: RPT-058
title: simulate-history.js run without flags deletes every live daily file and trade log and overwrites portfolio.json
type: bug
severity: medium
status: triaged
created: 2027-01-01
triaged: 2027-01-01
task-id: TSK-062
---

## Summary

`simulate-history.js` replays 2026-01-27 to 2026-04-07. Its default mode writes into the live `data/` directory: it deletes all daily files and all trade logs, then writes back only the replay. Saving is the default; `--dry-run` is opt-in. There is no confirmation, no check that live data exists after the replay window, and the header does not mention the deletion.

## Where

- `scripts/simulate-history.js:857-859`: unlinks every `data/YYYY-MM-DD.json`.
- `scripts/simulate-history.js:873-875`: unlinks every `data/trades/*.json`.
- `scripts/simulate-history.js:931` and `:944`: overwrite `portfolio.json` and `summary.json`.
- `scripts/simulate-history.js:15`: the usage line shows `[--dry-run]` as optional with no warning.

## Reproduction

Scratch copy of `scripts/` and `data/` with synthetic `data/history/*.json` series (the real caches are gitignored), then `node scripts/simulate-history.js`:

```
before: 313 daily files, 11 files in data/trades
Saved: 53 daily entries, 19 trades        (exit 0)
after:  52 daily files, last 2026-04-07; data/trades holds only 2026-01.json and 2026-02.json
portfolio.json: balance EUR 5157.57, last_updated 2026-04-07   (live: EUR 4414.13)
validate-data.js: 22 FAILURE(S)
```

## Impact

One manual run without the flag replaces the live portfolio. Committed files can be restored from git, but `session.sh` commits with `git add -A` and no validation gate (TSK-005), so the next scheduled session could publish the deletion and trade on the replayed portfolio. AGENTS.md lists the script as a manual tool, and FINDINGS.md A4 records a re-run in October 2026 for which `--dry-run` was needed. CLAUDE.md requires asking Jose before any deletion of committed data files.
