---
id: TSK-053
title: Fix: No pipeline script enforces the 2027-01-27 end of the simulation, so trading continues after the final day
status: pending
priority: P2
tags: []
created: 2026-12-26
source: report/RPT-049
depends-on: []
---

# Fix: No pipeline script enforces the 2027-01-27 end of the simulation, so trading continues after the final day

## Description

See RPT-049. RULES.md ends the simulation on 2027-01-27, but no script checks the date, so the scheduled pipeline would keep trading and committing.

Add one end-date guard and call it at the start of `scripts/session.sh`, `scripts/daily-update.sh` and `scripts/stoploss-watch.sh`. Add the same check to `scripts/execute-signals.js` and `scripts/apply-trades.js`, because `pre-session.sh` and manual runs reach the first one without the shell guard.

Must land before 2027-01-28. Out of scope: liquidating positions at the end, and disabling the external hustle workers.

## Acceptance Criteria

- [ ] session.sh, daily-update.sh and stoploss-watch.sh exit 0 before any fetch, order, trade or commit when the Europe/Madrid date is after 2027-01-27, and log one line that says the simulation ended
- [ ] On 2027-01-27 all three scripts still run in full, including the 21:30 close
- [ ] The end date is defined in one place with a from RULES.md comment and the three scripts read it from there
- [ ] execute-signals.js and apply-trades.js produce no order and no trade when the clock is after the end date
- [ ] A scratch replay with the clock at 2027-01-28 leaves data/, LEDGER.md and git history unchanged for each of the three scripts
- [ ] The AGENTS.md Rule Enforcement Map has a row for the end condition with the live script:line
- [ ] bash -n and node --check pass on every changed script

## Notes

## Learnings

## Progress Log

- [2026-12-26] Created