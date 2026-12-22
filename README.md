# 💰 MakeMeRich

A public experiment in AI-assisted investing — and in figuring out what AI should actually do vs what it shouldn't.

## 📊 Portfolio Performance

![Balance Chart](https://quickchart.io/chart?c=%7B%22type%22%3A%22line%22%2C%22data%22%3A%7B%22labels%22%3A%5B1%2C6%2C11%2C16%2C21%2C27%2C32%2C37%2C42%2C47%2C52%2C57%2C62%2C68%2C73%2C78%2C83%2C88%2C93%2C98%2C103%2C108%2C114%2C119%2C124%2C129%2C134%2C139%2C144%2C149%2C155%2C160%2C165%2C170%2C175%2C180%2C185%2C190%2C196%2C201%2C206%2C211%2C216%2C221%2C226%2C231%2C236%2C242%2C247%2C252%2C257%2C262%2C267%2C272%2C277%2C283%2C288%2C293%2C298%2C303%5D%2C%22datasets%22%3A%5B%7B%22label%22%3A%22Balance%20%E2%82%AC%22%2C%22data%22%3A%5B5000%2C4610.73%2C4631.56%2C4580.69%2C4552.4%2C4828.61%2C4730.38%2C4835.59%2C4753.81%2C4274.53%2C4216.34%2C4322.76%2C4427.82%2C4451.46%2C4519.39%2C4495%2C4627.39%2C4655.01%2C4611.26%2C4572.5%2C4588.06%2C4576.91%2C4481.66%2C4398.48%2C4526.62%2C4548.65%2C4480.24%2C4535.72%2C4520.79%2C4488.91%2C4362.68%2C4370.66%2C4380.47%2C4366.42%2C4556.64%2C4554.71%2C4551.16%2C4492.98%2C4545.2%2C4447.08%2C4501.48%2C4461.92%2C4529.2%2C4527.23%2C4624.74%2C4593.46%2C4511.28%2C4482.43%2C4555.29%2C4447.38%2C4405.57%2C4534.82%2C4496.23%2C4344.5%2C4363.13%2C4371.06%2C4392.75%2C4360.19%2C4353.63%2C4384.55%5D%2C%22borderColor%22%3A%22%2336a2eb%22%2C%22backgroundColor%22%3A%22rgba%2854%2C162%2C235%2C0.2%29%22%2C%22fill%22%3Atrue%7D%5D%7D%2C%22options%22%3A%7B%22scales%22%3A%7B%22yAxes%22%3A%5B%7B%22ticks%22%3A%7B%22min%22%3A4116.34%2C%22max%22%3A5100%7D%7D%5D%7D%7D%7D)

| Metric | Value |
|--------|-------|
| Starting Capital | €5,000.00 |
| Current Balance | €4384.55 |
| Total Return | **-12.31%** |
| Days Active | 302 |

## Current Positions

| Asset | Allocation | P/L |
|-------|------------|-----|
| 💵 CASH | 50.5% (€2522.72) | — |
| 📊 ITX | 23.2% (€1158.84) | +10.85% |
| 📊 XEON | 9.2% (€458.29) | +7.61% |
| 📊 ALV | 4.9% (€244.70) | +9.14% |

> **Day 302 Close:** ITX +10.85%, XEON +7.61%.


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

*Last updated: 2026-12-22 by Hustle*
