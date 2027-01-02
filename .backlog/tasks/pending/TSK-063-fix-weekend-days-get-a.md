---
id: TSK-063
title: Fix: Weekend days get a daily file but no LEDGER entry, although RULES.md requires exactly one entry per calendar day
status: pending
priority: P4
tags: []
created: 2027-01-01
source: report/RPT-059
depends-on: []
---

# Fix: Weekend days get a daily file but no LEDGER entry, although RULES.md requires exactly one entry per calendar day

## Description

See RPT-059 for the comparison of daily files and LEDGER headers.

`scripts/session.sh:233` appends to LEDGER.md only when trades were executed. That is right on weekdays, where `daily-update.sh` writes the close, but no close runs at weekends. The pre-check can also exit before the LEDGER draft is generated, so the weekend append must cover that path too.

Approach: on Saturday and Sunday (Europe/Madrid) skip the early exit and append the filled draft regardless of `TRADES_EXECUTED`. `append-ledger.js` already replaces an existing entry for the same day, so repeated runs are safe. RULES.md is not edited.

The draft header hardcodes "21:30 CET" (`scripts/generate-ledger-entry.js:94`). TSK-030 fixes only the zone label, so this task must also make a weekend entry show its real run time.

## Acceptance Criteria

- [ ] A weekend run of session.sh appends one LEDGER entry for the day even when no trade was executed, including when the pre-check finds nothing actionable
- [ ] Running the weekend session twice on one day leaves a single ### Day N header for that day
- [ ] Weekday intraday sessions without trades still append nothing, and the 21:30 close is unchanged
- [ ] A check in the pipeline reports daily files dated after the fix that have no LEDGER entry; older gaps do not fail it
- [ ] Past LEDGER.md entries are not edited and no missing entry is back-filled; the 47 weekend days since 2026-04-08 that have a daily file but no entry are recorded in FINDINGS.md (the 5 weekend days with neither are listed separately, see RPT-059)
- [ ] AGENTS.md schedule describes the weekend LEDGER entry, and a session.sh weekend replay in an isolated copy is run end to end with the agent unavailable
- [ ] The header of a weekend entry shows the actual Europe/Madrid run time, not 21:30

## Notes

## Learnings

## Progress Log

- [2027-01-01] Created