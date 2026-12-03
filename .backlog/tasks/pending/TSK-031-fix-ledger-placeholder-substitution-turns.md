---
id: TSK-031
title: Fix: LEDGER placeholder substitution turns every & in agent text into the placeholder
status: pending
priority: P3
tags: []
created: 2026-12-02
source: report/RPT-027
depends-on: []
---

# Fix: LEDGER placeholder substitution turns every & in agent text into the placeholder

## Description

### Context

See RPT-027. Bash 5.2 enables `patsub_replacement` by default, so `&` in the replacement of `${var/pattern/replacement}` expands to the matched placeholder. The agent's "S&P 500" lands in LEDGER.md as "S{{ANALYSIS}}P 500" (9 entries so far).

### Approach

Quote the replacement variable in all four substitutions (`scripts/daily-update.sh:171-172`, `scripts/session.sh:238-239`), or disable `patsub_replacement` at the top of both scripts. Exercise the fix through the real substitution code, not a simulator.

## Acceptance Criteria

- [ ] daily-update.sh fill_and_append_ledger and session.sh:238-239 insert ANALYSIS and DECISION text verbatim, including & characters (quoted replacement or shopt -u patsub_replacement)
- [ ] A replay with agent text containing S&P 500 produces a LEDGER draft containing S&P 500 and no leftover {{ANALYSIS}} or {{DECISION}} placeholder
- [ ] bash -n passes for daily-update.sh and session.sh
- [ ] The 9 corrupted past LEDGER.md entries are recorded in FINDINGS.md and not edited (LEDGER.md is append-only)

## Notes

## Learnings

## Progress Log

- [2026-12-02] Created