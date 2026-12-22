---
id: RPT-045
title: Weekend session trades stocks and ETFs on closed markets although it is documented as crypto only
type: bug
severity: medium
status: triaged
created: 2026-12-22
triaged: 2026-12-22
task-id: TSK-049
---

## Summary

`scripts/session.sh:3` says "weekends (crypto only)" and AGENTS.md:93 describes `session.sh weekend` as "Crypto check (24/7 market)". No code implements that. `SESSION_LABEL` is only used in log lines, the prompt, the commit subject and alerts. `scripts/execute-signals.js:237` loops over every asset in the quant signals, and `apply-trades.js` executes whatever it receives. A search for `weekend`, `getDay` and `weekday` in `scripts/` finds only the header comment.

## Evidence: it has already happened

2026-04-11 was a Saturday. `data/trades/2026-04.json` records:

```
{"date":"2026-04-11","time":"08:00 UTC","action":"BUY","asset":"EQQQ","units":3.617747,"price_eur":524.6,"amount_eur":1897.87,...}
```

EQQQ trades on Xetra (`EQQQ.DE`), which is closed on Saturdays.

## Reproduction

Scratch copy, clock preloaded to Saturday 2026-12-19 09:00 UTC, crafted signals (risk-on, SAP BUY score 30, ITX SELL score -30):

```
$ node -r sat.js scripts/execute-signals.js
ORDERS (2):
    SELL ITX   Amount: EUR 579.42
    BUY  SAP   Amount: EUR 657.68

$ node -r sat.js scripts/apply-trades.js --dry-run
  SELL ITX: 9.8307 units @ EUR 58.94 = EUR 579.42 (fee EUR 0.58)
  BUY SAP: 3.4586 units @ EUR 190.16 = EUR 657.68 (fee EUR 0.66)
```

## Impact

RULES.md section 5 requires execution at the next available market price. Weekend stock and ETF orders fill at the last weekday price instead, with no exposure to the Monday opening gap, so simulated results can differ from what was achievable.

## Suggested direction

Block non-crypto orders on Saturday and Sunday (Europe/Madrid) in the order generator, including dust and limit-violation sells, with a warning per skipped order. Leave the 2026-04-11 record unchanged and flag it in FINDINGS.md: correcting it would move past balances.
