# 💰 MakeMeRich

A public experiment in AI-assisted investing — and in figuring out what AI should actually do vs what it shouldn't.

## 📊 Portfolio Performance

![Balance Chart](https://quickchart.io/chart?c=%7B%22type%22%3A%22line%22%2C%22data%22%3A%7B%22labels%22%3A%5B1%2C6%2C11%2C17%2C22%2C27%2C32%2C38%2C43%2C48%2C53%2C59%2C64%2C69%2C74%2C80%2C85%2C90%2C95%2C101%2C106%2C111%2C116%2C121%2C127%2C132%2C137%2C142%2C148%2C153%2C158%2C163%2C169%2C174%2C179%2C184%2C190%2C195%2C200%2C205%2C210%2C216%2C221%2C226%2C231%2C237%2C242%2C247%2C252%2C258%2C263%2C268%2C273%2C279%2C284%2C289%2C294%2C300%2C305%2C310%5D%2C%22datasets%22%3A%5B%7B%22label%22%3A%22Balance%20%E2%82%AC%22%2C%22data%22%3A%5B5000%2C4610.73%2C4631.56%2C4585.68%2C4707.77%2C4828.61%2C4730.38%2C4754.27%2C4644.76%2C4267.56%2C4277.96%2C4304.97%2C4518.94%2C4532.05%2C4482.66%2C4496.68%2C4636.9%2C4625.07%2C4528.95%2C4598.61%2C4579.51%2C4519.81%2C4464.92%2C4480.41%2C4548.65%2C4494.57%2C4470.81%2C4530.7%2C4488.91%2C4424.11%2C4427.65%2C4380.27%2C4366.42%2C4537.23%2C4558.33%2C4560.26%2C4492.98%2C4506.52%2C4478.63%2C4493.54%2C4419.99%2C4529.2%2C4527.23%2C4624.74%2C4593.46%2C4511.28%2C4482.43%2C4555.29%2C4447.38%2C4405.57%2C4541.08%2C4422.49%2C4344.5%2C4365.66%2C4386.13%2C4387.67%2C4360.19%2C4376.36%2C4397.18%2C4413.36%5D%2C%22borderColor%22%3A%22%2336a2eb%22%2C%22backgroundColor%22%3A%22rgba%2854%2C162%2C235%2C0.2%29%22%2C%22fill%22%3Atrue%7D%5D%7D%2C%22options%22%3A%7B%22scales%22%3A%7B%22yAxes%22%3A%5B%7B%22ticks%22%3A%7B%22min%22%3A4167.56%2C%22max%22%3A5100%7D%7D%5D%7D%7D%7D)

| Metric | Value |
|--------|-------|
| Starting Capital | €5,000.00 |
| Current Balance | €4413.36 |
| Total Return | **-11.73%** |
| Days Active | 309 |

## Current Positions

| Asset | Allocation | P/L |
|-------|------------|-----|
| 💵 CASH | 24.0% (€1202.44) | — |
| 📊 ITX | 23.4% (€1169.40) | +11.86% |
| 📊 SXR8 | 13.3% (€667.03) | +1.16% |
| 📊 EQQQ | 13.3% (€665.83) | +0.95% |
| 📊 XEON | 9.2% (€458.61) | +7.69% |
| 📊 ALV | 5.0% (€250.06) | +11.53% |

> **Day 309 Close:** ITX +11.86%, EQQQ +0.95%.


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

*Last updated: 2026-12-29 by Hustle*
