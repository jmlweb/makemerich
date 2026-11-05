# 💰 MakeMeRich

A public experiment in AI-assisted investing — and in figuring out what AI should actually do vs what it shouldn't.

## 📊 Portfolio Performance

![Balance Chart](https://quickchart.io/chart?c=%7B%22type%22%3A%22line%22%2C%22data%22%3A%7B%22labels%22%3A%5B1%2C5%2C10%2C14%2C18%2C23%2C27%2C31%2C36%2C40%2C44%2C49%2C53%2C57%2C62%2C66%2C70%2C74%2C79%2C83%2C87%2C92%2C96%2C100%2C105%2C109%2C113%2C118%2C122%2C126%2C131%2C135%2C139%2C144%2C148%2C152%2C157%2C161%2C165%2C170%2C174%2C178%2C183%2C187%2C191%2C195%2C200%2C204%2C208%2C213%2C217%2C221%2C226%2C230%2C234%2C239%2C243%2C247%2C252%2C256%5D%2C%22datasets%22%3A%5B%7B%22label%22%3A%22Balance%20%E2%82%AC%22%2C%22data%22%3A%5B5000%2C4596.69%2C4666.81%2C4620.53%2C4593.48%2C4664.71%2C4828.61%2C4737.81%2C4884.56%2C4716.37%2C3768.05%2C4220.58%2C4277.96%2C4322.76%2C4427.82%2C4456.71%2C4495.88%2C4482.66%2C4491.29%2C4627.39%2C4632.25%2C4617.48%2C4522.4%2C4546.31%2C4571.98%2C4578.36%2C4481.66%2C4386.39%2C4480.41%2C4559.16%2C4486.73%2C4480.24%2C4535.72%2C4520.79%2C4488.91%2C4441.25%2C4385.32%2C4380.27%2C4380.47%2C4366.42%2C4537.23%2C4562.33%2C4560.26%2C4509.33%2C4492.98%2C4506.52%2C4478.63%2C4493.54%2C4423.42%2C4523.06%2C4529.2%2C4527.23%2C4624.74%2C4593.46%2C4565.59%2C4526.58%2C4494.95%2C4555.29%2C4447.38%2C4422.98%5D%2C%22borderColor%22%3A%22%2336a2eb%22%2C%22backgroundColor%22%3A%22rgba%2854%2C162%2C235%2C0.2%29%22%2C%22fill%22%3Atrue%7D%5D%7D%2C%22options%22%3A%7B%22scales%22%3A%7B%22yAxes%22%3A%5B%7B%22ticks%22%3A%7B%22min%22%3A3668.05%2C%22max%22%3A5100%7D%7D%5D%7D%7D%7D)

| Metric | Value |
|--------|-------|
| Starting Capital | €5,000.00 |
| Current Balance | €4422.98 |
| Total Return | **-11.54%** |
| Days Active | 255 |

## Current Positions

| Asset | Allocation | P/L |
|-------|------------|-----|
| 📊 EQQQ | 40.1% (€2006.35) | +12.98% |
| 📊 ITX | 23.5% (€1174.48) | +12.35% |
| 📊 XEON | 9.1% (€456.80) | +7.26% |
| 📊 ALV | 4.8% (€239.55) | +6.85% |
| 💵 CASH | 4.6% (€227.72) | — |
| 📊 VWCE | 3.8% (€190.42) | -2.34% |
| 📊 TTE | 2.6% (€127.65) | -0.25% |

> **Day 255 Close:** EQQQ +12.98%, VWCE -2.34%.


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

*Last updated: 2026-11-05 by Hustle*
