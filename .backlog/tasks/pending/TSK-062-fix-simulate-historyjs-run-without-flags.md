---
id: TSK-062
title: Fix: simulate-history.js run without flags deletes every live daily file and trade log and overwrites portfolio.json
status: pending
priority: P3
tags: []
created: 2027-01-01
source: report/RPT-058
depends-on: []
---

# Fix: simulate-history.js run without flags deletes every live daily file and trade log and overwrites portfolio.json

## Description

See RPT-058 for the scratch run: 313 daily files became 52 and the live portfolio was replaced.

`saveResults()` (`scripts/simulate-history.js:837`) deletes and rewrites files in `DATA_DIR` whenever `--dry-run` is absent. The seed it produced in April 2026 is long superseded by live data, so no current workflow needs it to write there.

Approach: make the no-write mode the default, and write only to a directory given explicitly (for example `--out <dir>`). Reading `data/history` stays as it is.

## Acceptance Criteria

- [ ] node scripts/simulate-history.js with no flags writes and deletes nothing under data/
- [ ] Results are saved only when an output directory is passed explicitly, and the script refuses the live data/ directory with a non-zero exit code
- [ ] Replay in an isolated copy: a run without flags leaves the daily files, data/trades, portfolio.json and summary.json byte-identical
- [ ] --dry-run keeps working, and the simulation figures printed for the same history are unchanged
- [ ] The header comment and the AGENTS.md entry for the script describe the new default and the output option
- [ ] node --check passes and validate-data.js passes on the live data after the change

## Notes

## Learnings

## Progress Log

- [2027-01-01] Created