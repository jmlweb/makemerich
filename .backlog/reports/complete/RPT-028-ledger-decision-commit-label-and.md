---
id: RPT-028
title: LEDGER decision, commit label and close-report trigger come from the agent's free text, not from executed trades
type: bug
severity: medium
status: triaged
created: 2026-12-02
triaged: 2026-12-02
task-id: TSK-032
---

## Summary

CLAUDE.md invariant 1 says the only valid trade order is the output of `execute-signals.js` and "no orders = HOLD". The pipeline nevertheless takes the published decision word from the text-only agent call:

- `scripts/daily-update.sh:119` asks the agent for "DECISION: One word (HOLD/BUY/SELL)". The prompt (`:112-119`) contains only the LEDGER draft and never receives the number of trades `apply-trades.js` executed at step 8.
- `scripts/daily-update.sh:193` sets `DECISION_WORD` from that free text. It is written into the LEDGER entry (`fill_and_append_ledger`, `:172`), the commit subject (`:222`, `log: Day N — $DECISION_WORD ...`) and the Telegram message.
- `scripts/daily-update.sh:260-262` adds `decision:<word>` to `ALERT_SIGNAL` only when the agent's word is not HOLD. Executed trades are never added to `ALERT_SIGNAL`. The comment at `:17-19` says the close report is sent when "a trade" happened. A close where `apply-trades.js` executed orders but the agent wrote HOLD (or the agent was down and the fallback HOLD at `:179` applied) is suppressed as a "quiet daily close".
- `scripts/session.sh:224` and `:247` use the same agent word for the LEDGER decision line and the commit subject.

## Observed output

The public LEDGER records BUY decisions on days with no trade and no holdings change:

- LEDGER.md:7277, Day 83 (May 7, 2026): "**BUY — Incrementar 4GLD con el efectivo disponible (€213.78) ...**". There is no `data/trades/2026-05.json`, and `jq '.positions[]|select(.asset=="4GLD").units' data/2026-05-07.json data/2026-05-08.json` returns `3.7704` for both days.
- LEDGER.md:4412, Day 141 (July 4, 2026): "**BUY — ... iniciar posición pequeña en TTE ...**". There is no `data/trades/2026-07.json`; TTE is absent from `data/2026-07-03.json`, `data/2026-07-06.json` and `data/2026-07-07.json`; the first TTE trade in any trades file is dated 2026-09-11.

## Expected

The decision word, the commit label and the close-report trigger are derived from the executed orders (`tradesExecuted` from `apply-trades.js`, or `data/.trade-orders.json`): HOLD when nothing executed, BUY/SELL when orders executed. Executed trades count as an event for `send_tg_routine` in `daily-update.sh`. The agent supplies only the analysis sentence and the Spanish reason text.

## Notes

LEDGER.md is append-only; the two past entries above must not be edited. Record them in FINDINGS.md when the fix lands.
