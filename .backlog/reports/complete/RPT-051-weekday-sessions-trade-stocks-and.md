---
id: RPT-051
title: Weekday sessions trade stocks and ETFs on exchange holidays: EQQQ was bought on Christmas Day at the 23 December close
type: bug
severity: medium
status: triaged
created: 2026-12-28
triaged: 2026-12-28
task-id: TSK-055
---

## Summary

No script knows whether an exchange is open. On a weekday exchange holiday the scheduled sessions generate and apply stock and ETF orders at the last close. TSK-049 covers Saturdays and Sundays only and states that exchange holidays are out of scope.

## Evidence: it has already happened

`data/trades/2026-12.json` records a buy on Friday 2026-12-25:

```
{"date":"2026-12-25","time":"08:00 UTC","action":"BUY","asset":"EQQQ","units":1.041332,"price_eur":633.4,"amount_eur":659.58,...}
```

EQQQ trades on Xetra (`EQQQ.DE`). Yahoo has no EQQQ.DE bar between 2026-12-23 and 2026-12-28, and 633.40 is the 2026-12-23 close:

```
2026-12-23  close 633.4
2026-12-28  open 633.5  close 635.7
```

## Where

- `scripts/execute-signals.js:237`: loops over every asset with no market-open check.
- `scripts/apply-trades.js:78`: takes the price from `.prices-latest.json` without checking which session it belongs to.
- `rg -n 'getDay|weekend|holiday' scripts` finds only the header comment in `scripts/session.sh:3`.

## Reproduction

Scratch copy of `scripts/` and `data/`, EQQQ and SXR8 removed from the holdings, December trades emptied, a synthetic risk-on EQQQ BUY signal with `dataAsOf` 2026-12-23, and a `node -r` preload that sets the clock to 2026-12-25 08:00 UTC:

```
$ node -r ./xmas.js scripts/execute-signals.js
ORDERS (1):
    BUY  EQQQ
    Amount: EUR 661.28 (fee: EUR 0.66)
$ node -r ./xmas.js scripts/apply-trades.js --dry-run
  BUY EQQQ: 1.0402 units @ EUR 635.70 = EUR 661.28 (fee EUR 0.66)
```

## Impact

RULES.md section 5 requires execution at the next available market price. A holiday order fills at an old close and skips the opening gap. The gap was EUR 0.10 per unit this time, but nothing bounds it. Holidays differ per exchange: Yahoo has 2026-12-24 bars for Paris and Madrid listings and none for Xetra.
