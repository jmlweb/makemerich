# 💰 MakeMeRich

A public experiment in AI-assisted investing — and in figuring out what AI should actually do vs what it shouldn't.

## 📊 Portfolio Performance

![Balance Chart](https://quickchart.io/chart?c=%7B%22type%22%3A%22line%22%2C%22data%22%3A%7B%22labels%22%3A%5B1%2C6%2C11%2C17%2C22%2C27%2C32%2C37%2C43%2C48%2C53%2C58%2C63%2C69%2C74%2C79%2C84%2C89%2C95%2C100%2C105%2C110%2C115%2C121%2C126%2C131%2C136%2C141%2C147%2C152%2C157%2C162%2C168%2C173%2C178%2C183%2C188%2C194%2C199%2C204%2C209%2C214%2C220%2C225%2C230%2C235%2C240%2C246%2C251%2C256%2C261%2C266%2C272%2C277%2C282%2C287%2C292%2C298%2C303%2C308%5D%2C%22datasets%22%3A%5B%7B%22label%22%3A%22Balance%20%E2%82%AC%22%2C%22data%22%3A%5B5000%2C4610.73%2C4631.56%2C4585.68%2C4707.77%2C4828.61%2C4730.38%2C4835.59%2C4644.76%2C4267.56%2C4277.96%2C4313.53%2C4446.11%2C4532.05%2C4482.66%2C4491.29%2C4593.65%2C4592.5%2C4528.95%2C4546.31%2C4571.98%2C4542.96%2C4481.66%2C4480.41%2C4559.16%2C4486.73%2C4480.24%2C4530.7%2C4493.11%2C4441.25%2C4385.32%2C4380.27%2C4366.42%2C4545.82%2C4562.33%2C4560.26%2C4469.5%2C4494.97%2C4502.05%2C4493.54%2C4404.99%2C4509.74%2C4547.1%2C4590.74%2C4593.46%2C4532.16%2C4519.81%2C4524.11%2C4447.38%2C4422.79%2C4467.06%2C4500.58%2C4344.5%2C4363.13%2C4348.37%2C4387.91%2C4360.19%2C4353.63%2C4384.55%2C4395.86%5D%2C%22borderColor%22%3A%22%2336a2eb%22%2C%22backgroundColor%22%3A%22rgba%2854%2C162%2C235%2C0.2%29%22%2C%22fill%22%3Atrue%7D%5D%7D%2C%22options%22%3A%7B%22scales%22%3A%7B%22yAxes%22%3A%5B%7B%22ticks%22%3A%7B%22min%22%3A4167.56%2C%22max%22%3A5100%7D%7D%5D%7D%7D%7D)

| Metric | Value |
|--------|-------|
| Starting Capital | €5,000.00 |
| Current Balance | €4395.86 |
| Total Return | **-12.08%** |
| Days Active | 307 |

## Current Positions

| Asset | Allocation | P/L |
|-------|------------|-----|
| 💵 CASH | 24.0% (€1202.44) | — |
| 📊 ITX | 23.3% (€1167.44) | +11.67% |
| 📊 EQQQ | 13.2% (€659.58) | +0.00% |
| 📊 SXR8 | 13.2% (€659.38) | +0.00% |
| 📊 XEON | 9.2% (€458.46) | +7.65% |
| 📊 ALV | 5.0% (€248.56) | +10.87% |

> **Day 307 Close:** ITX +11.67%, SXR8 +0.00%.


## What is this?

A public experiment where an AI system manages €5,000 of simulated capital, making real investment decisions based on real market data.

**This is NOT financial advice.** Simulation for educational/entertainment purposes only.

## How it evolved

The system has gone through two distinct phases:

### Phase 1: Autonomous AI (Days 1-43)

Claude (Anthropic's AI) had full control. It analyzed markets, chose assets, decided position sizes, and executed trades — all autonomously. The AI agent ran 5x daily via cron, using tools (file editing, shell commands) to directly modify the portfolio.

Results: the AI made some good calls (ETH, gold) but also costly ones (a large inverse S&P 500 bet that went wrong). More importantly, the automation was fragile — the agent would timeout, exhaust its turn limit, or fail silently. When it worked, it consumed thousands of tokens per session on tasks that didn't require intelligence.

### Phase 2: Quantitative system + AI analysis (Day 44+)

After analyzing the failures with Claude, we redesigned the architecture around a principle: **if it doesn't require reasoning, don't use AI for it**.

Now the system works like this:
- **Deterministic scripts** handle everything mechanical: fetching prices, computing signals (SMA, RSI, MACD, ATR), generating trade orders, applying trades to the portfolio, writing the daily log, git commits, and sending Telegram reports
- **Claude** does one thing: reads the pre-computed data and writes 2-3 sentences of market analysis. One turn, no tools, 45 seconds. If it fails, the system continues without it — nothing breaks

The quantitative signal pipeline (`generate-quant-signals.js` + `execute-signals.js`) replaced narrative-driven trading with systematic rules: trend following, momentum, mean reversion, and volatility filters with position sizing based on ATR.

Token consumption dropped ~80%. Reliability went from "fails weekly" to "never fails".

## Rules

1. **Legal investments only** — anything legal in Spain
2. **Real market data** — actual prices and conditions
3. **Full transparency** — all decisions and reasoning public
4. **No private data** — nothing confidential published

## End Conditions

- 📉 Balance reaches €0 (game over)
- 📅 One year passes (January 27, 2027)
- 🏆 Balance reaches €50,000 (10x victory!)

## Architecture

```
makemerich/
├── README.md              # This file (auto-updated)
├── LEDGER.md              # Daily log (reverse chronological)
├── STRATEGY.md            # Investment rules and approach
├── RULES.md               # Hard constraints (position limits, stops)
├── data/                  # Portfolio state, prices, signals, trades
│   ├── portfolio.json     # Current holdings
│   ├── .prices-latest.json
│   ├── .signals-latest.json
│   ├── .quant-signals-latest.json
│   ├── .trade-orders.json
│   └── trades/            # Monthly trade logs
└── scripts/
    ├── fetch-prices.js          # Yahoo Finance + Coinbase
    ├── fetch-history.js         # Historical OHLCV data
    ├── update-portfolio.js      # Recalc at current prices
    ├── validate-rules.js        # Check position limits, stops
    ├── generate-signals.js      # Threshold-based alerts
    ├── generate-quant-signals.js # Technical analysis (SMA, RSI, MACD, ATR)
    ├── execute-signals.js       # Generate binding trade orders
    ├── apply-trades.js          # Apply orders to portfolio.json
    ├── generate-ledger-entry.js # Build LEDGER draft (data only)
    ├── append-ledger.js         # Insert entry at top of LEDGER
    ├── update-readme.js         # Update this file
    └── daily-update.sh          # Orchestrator (cron entry point)
```

## Links

- 📒 [Investment Ledger](LEDGER.md)
- 📋 [Strategy Document](STRATEGY.md)

---

*Last updated: 2026-12-27 by Hustle*
