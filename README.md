# 💰 MakeMeRich

A public experiment in AI-assisted investing — and in figuring out what AI should actually do vs what it shouldn't.

## 📊 Portfolio Performance

![Balance Chart](https://quickchart.io/chart?c=%7B%22type%22%3A%22line%22%2C%22data%22%3A%7B%22labels%22%3A%5B1%2C6%2C11%2C16%2C21%2C26%2C31%2C36%2C41%2C46%2C50%2C55%2C60%2C65%2C70%2C75%2C80%2C85%2C90%2C95%2C100%2C105%2C110%2C115%2C120%2C125%2C130%2C135%2C140%2C145%2C149%2C154%2C159%2C164%2C169%2C174%2C179%2C184%2C189%2C194%2C199%2C204%2C209%2C214%2C219%2C224%2C229%2C234%2C239%2C244%2C248%2C253%2C258%2C263%2C268%2C273%2C278%2C283%2C288%2C293%5D%2C%22datasets%22%3A%5B%7B%22label%22%3A%22Balance%20%E2%82%AC%22%2C%22data%22%3A%5B5000%2C4610.73%2C4631.56%2C4580.69%2C4552.4%2C4647.7%2C4737.81%2C4884.56%2C4704.38%2C4235.32%2C4221.71%2C4311.31%2C4314.02%2C4506.51%2C4495.88%2C4481.08%2C4496.68%2C4636.9%2C4625.07%2C4528.95%2C4546.31%2C4571.98%2C4542.96%2C4481.66%2C4480.41%2C4533.54%2C4542.13%2C4480.24%2C4504.73%2C4471.65%2C4488.91%2C4362.68%2C4445.75%2C4363.86%2C4366.42%2C4537.23%2C4558.33%2C4560.26%2C4492.98%2C4494.97%2C4502.05%2C4493.54%2C4404.99%2C4509.74%2C4525.3%2C4571.32%2C4593.46%2C4565.59%2C4526.58%2C4494.95%2C4558.83%2C4472.49%2C4405.57%2C4541.08%2C4422.49%2C4344.5%2C4365.66%2C4371.06%2C4392.75%2C4360.19%5D%2C%22borderColor%22%3A%22%2336a2eb%22%2C%22backgroundColor%22%3A%22rgba%2854%2C162%2C235%2C0.2%29%22%2C%22fill%22%3Atrue%7D%5D%7D%2C%22options%22%3A%7B%22scales%22%3A%7B%22yAxes%22%3A%5B%7B%22ticks%22%3A%7B%22min%22%3A4121.71%2C%22max%22%3A5100%7D%7D%5D%7D%7D%7D)

| Metric | Value |
|--------|-------|
| Starting Capital | €5,000.00 |
| Current Balance | €4360.19 |
| Total Return | **-12.80%** |
| Days Active | 292 |

## Current Positions

| Asset | Allocation | P/L |
|-------|------------|-----|
| 💵 CASH | 50.5% (€2522.72) | — |
| 📊 ITX | 22.9% (€1146.72) | +9.69% |
| 📊 XEON | 9.2% (€458.01) | +7.55% |
| 📊 ALV | 4.7% (€232.75) | +3.81% |

> **Day 292 Close:** ITX +9.69%, ALV +3.81%.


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

*Last updated: 2026-12-12 by Hustle*
