---
id: RPT-027
title: LEDGER placeholder substitution turns every & in agent text into the placeholder (bash 5.2 patsub_replacement)
type: bug
severity: medium
status: triaged
created: 2026-12-02
triaged: 2026-12-02
task-id: TSK-031
---

## Summary

`scripts/daily-update.sh:171-172` (`fill_and_append_ledger`) and `scripts/session.sh:238-239` fill the LEDGER draft with bash pattern substitution:

```bash
draft="${draft/\{\{ANALYSIS\}\}/$analysis}"
draft="${draft/\{\{DECISION\}\}/$decision}"
```

On bash 5.2 (the scheduler host runs GNU bash 5.2.21), the `patsub_replacement` shell option is on by default. An unquoted `&` in the replacement string expands to the matched text. Every `&` in the agent's ANALYSIS or DECISION text is therefore replaced by the literal placeholder `{{ANALYSIS}}` or `{{DECISION}}` before the entry is appended to the public, append-only LEDGER.md.

## Reproduction

```
$ bash --version | head -1
GNU bash, version 5.2.21(1)-release (x86_64-pc-linux-gnu)
$ bash -c 'd="x {{A}} y"; a="S&P"; echo "${d/\{\{A\}\}/$a}"'
x S{{A}}P y
```

## Observed output

`rg -n 'S\{\{ANALYSIS\}\}P' LEDGER.md` shows 9 corrupted lines: 221, 281, 449, 625, 857, 1032, 4606, 5693, 7876. Example, LEDGER.md:221 (Day 242):

> Risk-off day: Nasdaq fell 2.75% and S{{ANALYSIS}}P 500 fell 1.65%, ...

## Expected

The agent text is inserted verbatim ("S&P 500").

## Fix direction

Quote the replacement (`${draft/\{\{ANALYSIS\}\}/"$analysis"}`) or run `shopt -u patsub_replacement` before the substitutions. Apply the fix to both placeholders in both scripts. LEDGER.md is append-only (CLAUDE.md invariant 3): the 9 past entries must not be edited; record the corruption in FINDINGS.md instead.
