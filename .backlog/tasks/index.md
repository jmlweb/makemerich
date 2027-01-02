# makemerich - Task Index

## Stats

| Status | Count |
|--------|-------|
| Pending | 59 |
| Active | 0 |
| Blocked | 0 |
| Complete | 4 |

## Active Tasks

_No active tasks._

## Pending Tasks

| ID | Title | Priority | Tags | Created |
|----|-------|----------|------|---------|
| TSK-005 | Fix: session.sh and stoploss-watch.sh commit data/ without running validate-data.js | P3 |  | 2026-10-29 |
| TSK-006 | Fix: stoploss-watch.sh never refreshes prices, so the 5-minute stop check only sees session snapshots | P3 |  | 2026-10-29 |
| TSK-007 | Fix: apply-trades.js labels every pipeline trade session makemerich-2130 | P4 |  | 2026-10-29 |
| TSK-008 | Fix: Live BUY/SELL path charges crypto 0.1% fee while RULES.md and stoploss-watch.sh charge 0.5% | P3 |  | 2026-11-01 |
| TSK-009 | Fix: apply-trades.js resets entry_price to market price when a BUY averages into an existing position | P2 | apply-trades, data-integrity | 2026-11-04 |
| TSK-010 | Fix: pre-session-summary.sh drops NEAR and TRIGGERED stop-loss alerts from the session-start summary | P4 | pre-session, signals | 2026-11-04 |
| TSK-011 | Fix: check-alerts.js uses a -20% stop-loss threshold while RULES.md sets -15% | P4 | check-alerts, rules | 2026-11-04 |
| TSK-012 | Fix: execute-signals.js lets several BUYs in one run breach the 30% high-risk and 15% inverse limits | P2 |  | 2026-11-04 |
| TSK-013 | Fix: update-portfolio.js zeroes the daily change on every re-run of the same day | P3 |  | 2026-11-12 |
| TSK-014 | Fix: fetch-prices.js exits 0 and writes a fresh-stamped empty price file when every fetch fails | P3 |  | 2026-11-12 |
| TSK-015 | Fix: generate-summary.js reports CASH as the best or worst position in the daily summary | P4 |  | 2026-11-10 |
| TSK-016 | Fix: stoploss-watch.sh credits stop-loss and take-profit proceeds from the stale amount_eur, not units x trigger price | P4 |  | 2026-11-10 |
| TSK-017 | Fix: NOVO BUY gets a DKK stop price stored as stop_loss_eur, so stoploss-watch.sh sells it within 5 minutes | P2 |  | 2026-11-14 |
| TSK-018 | Fix: _send-telegram.js hardcodes a personal Telegram chat ID in the public repo | P3 |  | 2026-11-18 |
| TSK-019 | Fix: session.sh and daily-update.sh glob only data/2026-*.json, so January 2027 day change compares against 2026-12-31 | P4 |  | 2026-11-18 |
| TSK-020 | Fix: apply-trades.js re-applies a stale .trade-orders.json when execute-signals.js fails | P2 |  | 2026-11-16 |
| TSK-021 | Fix: validate-data.js check 5 accepts any unit change as long as one trade exists in the window | P3 |  | 2026-11-18 |
| TSK-022 | Fix: session.sh stop-loss and drawdown alert lines are always empty because the JSON parse always fails | P4 |  | 2026-11-18 |
| TSK-023 | Fix: Pipeline git push is rejected non-fast-forward since 2026-10-29 and only logs a warning | P2 |  | 2026-11-20 |
| TSK-024 | Fix: update-readme.js computes README position allocation against starting capital, not current balance | P3 |  | 2026-11-24 |
| TSK-025 | Fix: append-ledger.js and update-readme.js chart derive day number from file count, off by one versus the day field | P4 |  | 2026-11-24 |
| TSK-026 | Fix: execute-signals.js skips regime gating when regime is unknown, allowing BUYs during a VIX/SP500 data outage | P3 |  | 2026-11-22 |
| TSK-027 | Fix: generate-quant-signals.js classifies boundary scores with strict comparisons, diverging from RULES.md and backtest.js | P3 |  | 2026-11-26 |
| TSK-028 | Fix: fetch-history.js treats any cache whose last bar is today as fresh, so later sessions reuse the first same-day fetch | P3 |  | 2026-11-26 |
| TSK-029 | Fix: generate-ledger-entry.js prints losing days' Day P&L as a positive euro amount | P4 |  | 2026-11-28 |
| TSK-030 | Fix: generate-ledger-entry.js hardcodes 21:30 CET in the LEDGER header, mislabelling every summer-time entry | P4 |  | 2026-11-28 |
| TSK-031 | Fix: LEDGER placeholder substitution turns every & in agent text into the placeholder | P3 |  | 2026-12-02 |
| TSK-032 | Fix: LEDGER decision, commit label and close-report trigger come from the agent's free text, not from executed trades | P3 |  | 2026-12-02 |
| TSK-033 | Fix: execute-signals.js caps a BUY at the cash above the 5% reserve, then adds the fee on top, so the order leaves cash below the reserve | P4 |  | 2026-11-30 |
| TSK-034 | Fix: generate-signals.js and validate-rules.js keep reporting take-profit levels as TRIGGERED after stoploss-watch.sh has already sold them | P4 |  | 2026-11-30 |
| TSK-035 | Fix: Risk-off and crisis regimes can never buy XEON or 4GLD: defensive BUY path is unreachable | P3 |  | 2026-12-04 |
| TSK-036 | Fix: rebalance-suggester.js crashes with TypeError on every daily file: reads missing entry.allocation | P4 |  | 2026-12-04 |
| TSK-037 | Fix: analyze-portfolio.js correlation matrix prints 0.00 for every asset pair | P4 |  | 2026-12-04 |
| TSK-038 | Fix: generate-quant-signals.js computes regime and signals from stale history caches without any age check | P3 |  | 2026-12-06 |
| TSK-039 | Fix: update-portfolio.js defaults --date to the UTC day, so a run after midnight Madrid overwrites yesterday's daily file | P4 |  | 2026-12-06 |
| TSK-040 | Fix: update-portfolio.js values non-EUR holdings at a hardcoded USD 1.08 / DKK 7.46 rate when the FX fetch fails | P4 |  | 2026-12-08 |
| TSK-041 | Fix: generate-dashboard.js crashes with TypeError because daily files have no allocation.cash | P3 |  | 2026-12-10 |
| TSK-042 | Fix: generate-entry.js reads summary.json as the last daily entry and crashes | P4 |  | 2026-12-10 |
| TSK-043 | Fix: session.sh pre-check ignores TRIGGERED stop-loss and CRITICAL drawdown alerts, so a breached stop is reported as nothing actionable | P3 |  | 2026-12-12 |
| TSK-044 | Fix: pre-session-summary.sh lists every quant signal as HOLD because it reads a recommendation field generate-quant-signals.js never writes | P3 |  | 2026-12-14 |
| TSK-045 | Fix: append-ledger.js always logs 'entry inserted at top', so every run reports a second insert | P4 |  | 2026-12-16 |
| TSK-046 | Fix: fetch-prices.js returns the previous session's close when Yahoo's newest daily bar has a null close | P3 |  | 2026-12-18 |
| TSK-047 | Fix: calculate-balance.js flags CASH as a 50% position-limit breach, ignores its documented --date flag and uses a -20% stop-loss | P4 |  | 2026-12-20 |
| TSK-048 | Fix: generate-ledger-entry.js crashes when the market regime is unknown, and daily-update.sh then aborts the close with no LEDGER, commit or Telegram | P3 |  | 2026-12-22 |
| TSK-049 | Fix: Weekend session trades stocks and ETFs on closed markets although it is documented as crypto only | P3 |  | 2026-12-22 |
| TSK-050 | Fix: A stalled HTTP connection hangs the pipeline: fetch-prices.js has no timeout and the other fetchers never abort the request | P3 |  | 2026-12-22 |
| TSK-051 | Fix: stoploss-watch.sh and update-portfolio.js write portfolio.json without a lock, so a stop-loss exit can be undone and sold again | P3 |  | 2026-12-24 |
| TSK-052 | Fix: backtest.js max drawdown ignores open positions and losses inside a trade, so it can be smaller than the total loss | P4 |  | 2026-12-24 |
| TSK-053 | Fix: No pipeline script enforces the 2027-01-27 end of the simulation, so trading continues after the final day | P2 |  | 2026-12-26 |
| TSK-054 | Fix: backtest.js --period counts calendar days as trading bars, so 6mo tests over 8 months and an unknown period is ignored | P4 |  | 2026-12-26 |
| TSK-055 | Fix: Weekday sessions trade stocks and ETFs on exchange holidays: EQQQ was bought on Christmas Day at the 23 December close | P3 |  | 2026-12-28 |
| TSK-056 | Fix: validate-data.js never reconciles CASH with the trade log, so EUR 1,000 of phantom cash passes every check | P3 |  | 2026-12-28 |
| TSK-057 | Fix: fetch-history.js accepts a zero-volume outlier bar from Yahoo, which distorts the EQQQ ATR, position size and stop | P3 |  | 2026-12-28 |
| TSK-058 | Fix: execute-signals.js allocates the daily deploy cap in watchlist order, not by score, so a weak BUY takes the budget and a STRONG_BUY is dropped | P3 |  | 2026-12-30 |
| TSK-059 | Fix: SIGNALS.md claims to be auto-generated each session but no script writes it: it lists active stops for ETH, DXS3 and 4GLD, none of them held | P4 |  | 2026-12-30 |
| TSK-060 | Fix: update-portfolio.js stores a two-session move as change24h because chartPreviousClose with range=2d is the close before the first bar | P4 |  | 2026-12-30 |
| TSK-061 | Fix: execute-signals.js repeats the 50% SELL in every session while the signal persists, so one SELL signal liquidates the whole position within a day | P3 |  | 2027-01-01 |
| TSK-062 | Fix: simulate-history.js run without flags deletes every live daily file and trade log and overwrites portfolio.json | P3 |  | 2027-01-01 |
| TSK-063 | Fix: Weekend days get a daily file but no LEDGER entry, although RULES.md requires exactly one entry per calendar day | P4 |  | 2027-01-01 |

## Recently Completed

| ID | Title | Completed |
|----|-------|-----------|
| TSK-001 | Prereq: port simulate-history.js to main and verify BTC data | 2026-04-07 |
| TSK-002 | Phase A: regime filter — implement and validate in isolation | 2026-04-07 |
| TSK-003 | Phase B: deployment velocity control + XEON auto-parking | 2026-04-07 |
| TSK-004 | Phase C: update RULES.md and STRATEGY.md with new regime rules | 2026-04-07 |
