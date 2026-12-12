---
id: TSK-043
title: Fix: session.sh pre-check ignores TRIGGERED stop-loss and CRITICAL drawdown alerts, so a breached stop is reported as nothing actionable
status: pending
priority: P3
tags: []
created: 2026-12-12
source: report/RPT-039
depends-on: []
---

# Fix: session.sh pre-check ignores TRIGGERED stop-loss and CRITICAL drawdown alerts, so a breached stop is reported as nothing actionable

## Description

Source: RPT-039. `scripts/session.sh:136` derives `NEAR_TRIGGERS` only from the `NEAR TRIGGER:` section of `generate-signals.js` output, while `scripts/generate-signals.js:144-155` prints breached stops (`TRIGGERED`), take-profit alerts and a CRITICAL (<= -20%) drawdown under a separate `TRIGGERED:` section. The pre-check at `scripts/session.sh:150` then skips the agent and LEDGER draft and reports "sin novedades". Fix: count actionable alerts from `data/.signals-latest.json` by status instead of grepping the text section header.

## Acceptance Criteria

- [ ] session.sh pre-check treats any alert with status NEAR, WARNING, TRIGGERED or CRITICAL in data/.signals-latest.json as actionable
- [ ] Running the session.sh trigger detection against a portfolio.json with VWCE stop_loss_eur above its current price yields a non-empty trigger list and no pre-check skip
- [ ] A portfolio with pnl_pct <= -20 (CRITICAL drawdown) and no NEAR stops does not take the pre-check skip
- [ ] bash -n scripts/session.sh passes and validate-data.js passes after a session.sh run

## Notes

## Learnings

## Progress Log

- [2026-12-12] Created