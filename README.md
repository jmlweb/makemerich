# 💰 MakeMeRich

A public experiment in AI-assisted investing — and in figuring out what AI should actually do vs what it shouldn't.

## 📊 Portfolio Performance

![Balance Chart](https://quickchart.io/chart?c=%7B%22type%22%3A%22line%22%2C%22data%22%3A%7B%22labels%22%3A%5B1%2C6%2C10%2C15%2C20%2C24%2C29%2C33%2C38%2C43%2C47%2C52%2C57%2C61%2C66%2C70%2C75%2C80%2C84%2C89%2C94%2C98%2C103%2C107%2C112%2C117%2C121%2C126%2C131%2C135%2C140%2C144%2C149%2C154%2C158%2C163%2C168%2C172%2C177%2C181%2C186%2C191%2C195%2C200%2C205%2C209%2C214%2C218%2C223%2C228%2C232%2C237%2C242%2C246%2C251%2C255%2C260%2C265%2C269%2C274%5D%2C%22datasets%22%3A%5B%7B%22label%22%3A%22Balance%20%E2%82%AC%22%2C%22data%22%3A%5B5000%2C4610.73%2C4666.81%2C4583.51%2C4534.9%2C4593.74%2C4646.88%2C4722.23%2C4754.27%2C4644.76%2C4274.53%2C4216.34%2C4322.76%2C4387.99%2C4456.71%2C4495.88%2C4481.08%2C4496.68%2C4593.65%2C4592.5%2C4606.84%2C4572.5%2C4588.06%2C4572.41%2C4513.2%2C4424.61%2C4480.41%2C4559.16%2C4486.73%2C4480.24%2C4504.73%2C4520.79%2C4488.91%2C4362.68%2C4427.65%2C4380.27%2C4366.42%2C4513.12%2C4556.64%2C4583.41%2C4503.59%2C4492.98%2C4506.52%2C4478.63%2C4493.54%2C4404.99%2C4509.74%2C4514.75%2C4571.32%2C4583.68%2C4592.92%2C4511.28%2C4482.43%2C4524.11%2C4447.38%2C4497.51%2C4450.41%2C4500.58%2C4436.68%2C4355.52%5D%2C%22borderColor%22%3A%22%2336a2eb%22%2C%22backgroundColor%22%3A%22rgba%2854%2C162%2C235%2C0.2%29%22%2C%22fill%22%3Atrue%7D%5D%7D%2C%22options%22%3A%7B%22scales%22%3A%7B%22yAxes%22%3A%5B%7B%22ticks%22%3A%7B%22min%22%3A4116.34%2C%22max%22%3A5100%7D%7D%5D%7D%7D%7D)

| Metric | Value |
|--------|-------|
| Starting Capital | €5,000.00 |
| Current Balance | €4355.52 |
| Total Return | **-12.89%** |
| Days Active | 273 |

## Current Positions

| Asset | Allocation | P/L |
|-------|------------|-----|
| 💵 CASH | 48.0% (€2400.98) | — |
| 📊 ITX | 22.8% (€1140.07) | +9.05% |
| 📊 XEON | 9.1% (€457.25) | +7.37% |
| 📊 ALV | 4.7% (€233.52) | +4.16% |
| 📊 TTE | 2.5% (€123.70) | -3.34% |

> **Day 273 Close:** ITX +9.05%, TTE -3.34%.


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

*Last updated: 2026-11-23 by Hustle*
