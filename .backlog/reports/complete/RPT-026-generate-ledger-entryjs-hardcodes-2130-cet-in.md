---
id: RPT-026
title: generate-ledger-entry.js hardcodes 21:30 CET in the LEDGER header, mislabelling every summer-time entry
type: bug
severity: low
status: triaged
created: 2026-11-28
triaged: 2026-11-28
task-id: TSK-030
---

## Summary

The LEDGER draft header always ends with `21:30 CET`. Europe/Madrid observes CEST (UTC+2) from the last Sunday of March to the last Sunday of October. Every entry written in that window gets the wrong zone label.

## Evidence

- `scripts/generate-ledger-entry.js:94`: ``lines.push(`### Day ${dayNumber} — ${dateFormatted} 21:30 CET`);``. The zone is a literal. The script does no timezone lookup.
- DST ended on 2026-10-25, so 2026-10-20 was CEST.

## Observed output

`LEDGER.md:341`:

```
### Day 239 — October 20, 2026 21:30 CET
```

Every entry from 2026-03-29 to 2026-10-24 carries the same `CET` label. For example, `LEDGER.md:398` and `:456` are October 19 and October 16.

## Impact

Public ledger timestamps are off by one hour for about seven months a year. Derive the abbreviation for the entry date in Europe/Madrid instead, e.g. with `Intl.DateTimeFormat('en-GB', { timeZone: 'Europe/Madrid', timeZoneName: 'short' })` (stdlib, no dependency). Past entries stay as written (invariant 3).
