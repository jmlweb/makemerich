# 💰 MakeMeRich

A public experiment in AI-assisted investing — and in figuring out what AI should actually do vs what it shouldn't.

## 📊 Portfolio Performance

![Balance Chart](https://quickchart.io/chart?c=%7B%22type%22%3A%22line%22%2C%22data%22%3A%7B%22labels%22%3A%5B1%2C6%2C10%2C15%2C19%2C24%2C28%2C33%2C37%2C42%2C46%2C51%2C55%2C60%2C64%2C69%2C73%2C78%2C82%2C87%2C92%2C96%2C101%2C105%2C110%2C114%2C119%2C123%2C128%2C132%2C137%2C141%2C146%2C150%2C155%2C159%2C164%2C168%2C173%2C177%2C182%2C187%2C191%2C196%2C200%2C205%2C209%2C214%2C218%2C223%2C227%2C232%2C236%2C241%2C245%2C250%2C254%2C259%2C263%2C268%5D%2C%22datasets%22%3A%5B%7B%22label%22%3A%22Balance%20%E2%82%AC%22%2C%22data%22%3A%5B5000%2C4610.73%2C4666.81%2C4583.51%2C4633.7%2C4593.74%2C4749.02%2C4722.23%2C4835.59%2C4753.81%2C4235.32%2C4225.38%2C4311.31%2C4314.02%2C4518.94%2C4532.05%2C4519.39%2C4495%2C4592.37%2C4632.25%2C4617.48%2C4522.4%2C4598.61%2C4571.98%2C4542.96%2C4481.66%2C4398.48%2C4564.67%2C4548.65%2C4494.57%2C4470.81%2C4530.7%2C4407.66%2C4464%2C4362.68%2C4445.75%2C4363.86%2C4366.42%2C4545.82%2C4556.64%2C4560.26%2C4509.33%2C4492.98%2C4545.2%2C4478.63%2C4493.54%2C4404.99%2C4509.74%2C4514.75%2C4571.32%2C4606.09%2C4592.92%2C4511.28%2C4551.24%2C4494.95%2C4447.38%2C4415.79%2C4405.57%2C4541.08%2C4422.49%5D%2C%22borderColor%22%3A%22%2336a2eb%22%2C%22backgroundColor%22%3A%22rgba%2854%2C162%2C235%2C0.2%29%22%2C%22fill%22%3Atrue%7D%5D%7D%2C%22options%22%3A%7B%22scales%22%3A%7B%22yAxes%22%3A%5B%7B%22ticks%22%3A%7B%22min%22%3A4125.38%2C%22max%22%3A5100%7D%7D%5D%7D%7D%7D)

| Metric | Value |
|--------|-------|
| Starting Capital | €5,000.00 |
| Current Balance | €4422.49 |
| Total Return | **-11.55%** |
| Days Active | 267 |

## Current Positions

| Asset | Allocation | P/L |
|-------|------------|-----|
| 📊 EQQQ | 40.3% (€2012.78) | +13.34% |
| 📊 ITX | 23.3% (€1164.71) | +11.41% |
| 📊 XEON | 9.1% (€457.11) | +7.33% |
| 💵 CASH | 8.4% (€417.95) | — |
| 📊 ALV | 4.8% (€240.27) | +7.17% |
| 📊 TTE | 2.6% (€129.68) | +1.33% |

> **Day 267 Close:** EQQQ +13.34%, TTE +1.33%.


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

*Last updated: 2026-11-17 by Hustle*
