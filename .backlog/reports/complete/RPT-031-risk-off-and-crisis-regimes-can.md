---
id: RPT-031
title: Risk-off and crisis regimes can never buy XEON or 4GLD: defensive BUY path is unreachable
type: bug
severity: medium
status: triaged
created: 2026-12-04
triaged: 2026-12-04
task-id: TSK-035
---

## Observed

RULES.md:83-84, STRATEGY.md:133-134 and HUSTLE.md:19 say that in **risk-off** the system may still buy the defensive assets XEON and 4GLD on a STRONG_BUY, and in **crisis** it may still buy XEON. The live pipeline can never produce either order.

- `scripts/generate-quant-signals.js:408` — the watchlist is `BTC, EQQQ, SOL, SXR8, VWCE, SAP, ASML, MC, ITX, SIE, AIR, NOVO, ALV, TTE, DTE`. XEON and 4GLD are analyzed only when they are already held (`getSymbolsToAnalyze()`, line 396).
- `scripts/execute-signals.js:275` — a BUY is considered only when `!hasPosition`.

So a defensive asset is either not scored (not held) or scored but not buyable (held). The regime branches at `scripts/execute-signals.js:279` (crisis, XEON exception) and the risk-off `isDefensive()` branch never let an order through. In risk-off and crisis, the live system is "no BUYs at all", not "defensive BUYs only". `simulate-history.js:579` models the documented behavior, so the simulator and the pipeline diverge.

## Reproduction

Same universe logic as `getSymbolsToAnalyze()` against the current `data/portfolio.json`:

```
$ node -e "const held=Object.keys(require('./data/portfolio.json').holdings).filter(a=>a!=='CASH');
const wl=['BTC','EQQQ','SOL','SXR8','VWCE','SAP','ASML','MC','ITX','SIE','AIR','NOVO','ALV','TTE','DTE'];
const u=new Set([...held,...wl]);
for (const s of ['XEON','4GLD']) console.log(s,'analyzed:',u.has(s),'held:',held.includes(s),'BUY-eligible:',u.has(s)&&!held.includes(s));"
XEON analyzed: true held: true BUY-eligible: false
4GLD analyzed: false held: false BUY-eligible: false
```

## Expected

Either add XEON and 4GLD to the live watchlist so the documented defensive BUYs can fire, or document in RULES/STRATEGY/HUSTLE and the AGENTS.md Rule Enforcement Map that risk-off and crisis block all BUYs. Any trading-logic change needs a `backtest.js` run.
