# 💰 MakeMeRich

A public experiment in AI-assisted investing — and in figuring out what AI should actually do vs what it shouldn't.

## 📊 Portfolio Performance

![Balance Chart](https://quickchart.io/chart?c=%7B%22type%22%3A%22line%22%2C%22data%22%3A%7B%22labels%22%3A%5B1%2C5%2C10%2C14%2C19%2C23%2C28%2C32%2C37%2C41%2C46%2C50%2C55%2C59%2C64%2C68%2C73%2C77%2C82%2C86%2C91%2C95%2C100%2C104%2C109%2C113%2C118%2C122%2C127%2C131%2C136%2C140%2C145%2C149%2C154%2C158%2C163%2C167%2C172%2C176%2C181%2C185%2C190%2C194%2C199%2C203%2C208%2C212%2C217%2C221%2C226%2C230%2C235%2C239%2C244%2C248%2C253%2C257%2C262%2C266%5D%2C%22datasets%22%3A%5B%7B%22label%22%3A%22Balance%20%E2%82%AC%22%2C%22data%22%3A%5B5000%2C4596.69%2C4666.81%2C4620.53%2C4633.7%2C4664.71%2C4749.02%2C4730.38%2C4835.59%2C4704.38%2C4235.32%2C4221.71%2C4311.31%2C4304.97%2C4518.94%2C4451.46%2C4519.39%2C4471.97%2C4592.37%2C4625%2C4690.18%2C4528.95%2C4546.31%2C4564.69%2C4578.36%2C4481.66%2C4386.39%2C4480.41%2C4548.65%2C4486.73%2C4480.24%2C4504.73%2C4471.65%2C4488.91%2C4362.68%2C4427.65%2C4380.27%2C4379.46%2C4513.12%2C4556.64%2C4583.41%2C4551.16%2C4492.98%2C4494.97%2C4502.05%2C4493.54%2C4423.42%2C4525.13%2C4529.2%2C4527.23%2C4624.74%2C4593.46%2C4532.16%2C4526.58%2C4494.95%2C4558.83%2C4472.49%2C4405.57%2C4534.82%2C4500.58%5D%2C%22borderColor%22%3A%22%2336a2eb%22%2C%22backgroundColor%22%3A%22rgba%2854%2C162%2C235%2C0.2%29%22%2C%22fill%22%3Atrue%7D%5D%7D%2C%22options%22%3A%7B%22scales%22%3A%7B%22yAxes%22%3A%5B%7B%22ticks%22%3A%7B%22min%22%3A4121.71%2C%22max%22%3A5100%7D%7D%5D%7D%7D%7D)

| Metric | Value |
|--------|-------|
| Starting Capital | €5,000.00 |
| Current Balance | €4500.58 |
| Total Return | **-9.99%** |
| Days Active | 265 |

## Current Positions

| Asset | Allocation | P/L |
|-------|------------|-----|
| 📊 EQQQ | 41.7% (€2083.53) | +17.33% |
| 📊 ITX | 23.3% (€1166.27) | +11.56% |
| 📊 XEON | 9.1% (€457.07) | +7.33% |
| 💵 CASH | 8.4% (€417.95) | — |
| 📊 ALV | 4.9% (€245.78) | +9.63% |
| 📊 TTE | 2.6% (€129.98) | +1.57% |

> **Day 265 Close:** EQQQ +17.33%, TTE +1.57%.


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

*Last updated: 2026-11-15 by Hustle*
