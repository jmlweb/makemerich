---
id: TSK-032
title: Fix: LEDGER decision, commit label and close-report trigger come from the agent's free text, not from executed trades
status: pending
priority: P3
tags: []
created: 2026-12-02
source: report/RPT-028
depends-on: []
---

# Fix: LEDGER decision, commit label and close-report trigger come from the agent's free text, not from executed trades

## Description

### Context

See RPT-028. The decision word published in LEDGER.md, in the `log: Day N — <word>` commit subject and in the Telegram close is the agent's free-text choice. LEDGER Day 83 (4GLD) and Day 141 (TTE) record BUY decisions with no trade and no holdings change. The close-report trigger ignores executed trades, so a trading close with an agent HOLD is suppressed.

### Approach

Parse `tradesExecuted` from `apply-trades.js` output in `daily-update.sh` (as `session.sh:164` already does). Build the decision word from it (and the action of the executed orders), keep the agent only for analysis and reason text, and add a `trades:<n>` token to `ALERT_SIGNAL` when trades executed. Apply the same decision-word derivation in `session.sh:224/247`.

## Acceptance Criteria

- [ ] daily-update.sh and session.sh derive DECISION_WORD from executed orders (tradesExecuted from apply-trades.js): HOLD when none executed, BUY/SELL when orders executed
- [ ] The agent call supplies only the ANALYSIS sentence and the Spanish reason; an agent reply of BUY/SELL on a no-trade run cannot change the LEDGER decision word or the commit subject
- [ ] daily-update.sh adds executed trades to ALERT_SIGNAL so a close that executed orders is sent even when the agent says HOLD or is unavailable
- [ ] Pipeline still completes with the agent down (fallback text kept)
- [ ] Replay of daily-update.sh with and without trade orders shows the expected decision word, commit subject and Telegram trigger
- [ ] Days 83 and 141 are recorded in FINDINGS.md; past LEDGER.md entries are not edited

## Notes

## Learnings

## Progress Log

- [2026-12-02] Created