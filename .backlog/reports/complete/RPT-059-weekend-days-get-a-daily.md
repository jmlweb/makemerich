---
id: RPT-059
title: Weekend days get a daily file but no LEDGER entry, although RULES.md requires exactly one entry per calendar day
type: bug
severity: low
status: triaged
created: 2027-01-01
triaged: 2027-01-01
task-id: TSK-063
---

## Summary

RULES.md section 1 requires exactly one ledger entry per calendar day (Europe/Madrid). The weekend run writes `data/YYYY-MM-DD.json` and increments the day number, but appends to LEDGER.md only when trades were executed. The 21:30 close, which always appends, runs Monday to Friday only.

## Where

- `RULES.md:6`: "Exactly one ledger entry per calendar day".
- `scripts/session.sh:233`: appends only if `TRADES_EXECUTED` is greater than 0.
- `AGENTS.md:93`: weekends run only `scripts/session.sh weekend`; the close is listed as Mon-Fri. RULES.md outranks AGENTS.md.

## Observed output

Comparing `data/2026-*.json` and `data/2027-*.json` with the `### Day N` headers in LEDGER.md, from 2026-04-08 to 2027-01-01:

- 47 days have a daily file and no LEDGER entry. All 47 are Saturdays or Sundays; every weekday with a daily file has an entry. Two are 2026-04-25 and 2026-04-26; the other 45 fall between 2026-07-05 and 2026-12-27.
- 10 more days have neither a daily file nor an entry, so they are not in the 47: 2026-07-12 and 2026-09-12 to 2026-09-20. Five of them are weekend days (2026-07-12, 2026-09-12, 2026-09-13, 2026-09-19 and 2026-09-20). The day number does not advance across these gaps, so no session was recorded; that is a different problem from the one reported here.
- Latest cases: 2026-12-19, 2026-12-20 and 2026-12-27 (Day 307). LEDGER.md goes from Day 306 to Day 308.
- Until 2026-07-04 most weekends did have an entry. Since 2026-07-05 the only weekend entry is 2026-12-26, a day with a trade (SXR8 BUY). Of the 51 weekend days from 2026-07-05 to 2026-12-27, 1 has an entry, 45 have only a daily file and 5 have neither.

## Impact

The public ledger skips day numbers, and a top-level rule is broken every weekend. `validate-data.js` does not compare LEDGER.md with the daily files, so nothing reports it.
