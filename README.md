# 💰 MakeMeRich

A public experiment in AI-assisted investing — and in figuring out what AI should actually do vs what it shouldn't.

## 📊 Portfolio Performance

![Balance Chart](https://quickchart.io/chart?c=%7B%22type%22%3A%22line%22%2C%22data%22%3A%7B%22labels%22%3A%5B1%2C5%2C10%2C14%2C18%2C22%2C27%2C31%2C35%2C39%2C44%2C48%2C52%2C57%2C61%2C65%2C69%2C74%2C78%2C82%2C86%2C91%2C95%2C99%2C104%2C108%2C112%2C116%2C121%2C125%2C129%2C133%2C138%2C142%2C146%2C150%2C155%2C159%2C163%2C168%2C172%2C176%2C180%2C185%2C189%2C193%2C197%2C202%2C206%2C210%2C215%2C219%2C223%2C227%2C232%2C236%2C240%2C244%2C249%2C253%5D%2C%22datasets%22%3A%5B%7B%22label%22%3A%22Balance%20%E2%82%AC%22%2C%22data%22%3A%5B5000%2C4596.69%2C4666.81%2C4620.53%2C4593.48%2C4707.77%2C4828.61%2C4737.81%2C4878.69%2C4709.31%2C3768.05%2C4267.56%2C4216.34%2C4322.76%2C4387.99%2C4506.51%2C4532.05%2C4482.66%2C4495%2C4592.37%2C4625%2C4690.18%2C4528.95%2C4577.65%2C4564.69%2C4576.91%2C4513.2%2C4464.92%2C4480.41%2C4533.54%2C4548.65%2C4490.97%2C4516.97%2C4530.7%2C4407.66%2C4464%2C4362.68%2C4445.75%2C4380.27%2C4366.42%2C4513.12%2C4556.64%2C4554.71%2C4551.16%2C4492.98%2C4490.98%2C4545.2%2C4477.98%2C4501.48%2C4419.99%2C4529.2%2C4525.3%2C4571.32%2C4606.09%2C4592.92%2C4511.28%2C4519.81%2C4494.95%2C4522.16%2C4458.94%5D%2C%22borderColor%22%3A%22%2336a2eb%22%2C%22backgroundColor%22%3A%22rgba%2854%2C162%2C235%2C0.2%29%22%2C%22fill%22%3Atrue%7D%5D%7D%2C%22options%22%3A%7B%22scales%22%3A%7B%22yAxes%22%3A%5B%7B%22ticks%22%3A%7B%22min%22%3A3668.05%2C%22max%22%3A5100%7D%7D%5D%7D%7D%7D)

| Metric | Value |
|--------|-------|
| Starting Capital | €5,000.00 |
| Current Balance | €4458.94 |
| Total Return | **-10.82%** |
| Days Active | 252 |

## Current Positions

| Asset | Allocation | P/L |
|-------|------------|-----|
| 📊 EQQQ | 42.3% (€2112.98) | +18.99% |
| 📊 ITX | 22.2% (€1109.95) | +6.17% |
| 📊 XEON | 9.1% (€456.69) | +7.24% |
| 💵 CASH | 4.6% (€227.72) | — |
| 📊 ALV | 4.5% (€225.49) | +0.57% |
| 📊 VWCE | 3.9% (€193.82) | -0.60% |
| 📊 TTE | 2.6% (€132.29) | +3.37% |

> **Day 252 Close:** EQQQ +18.99%, VWCE -0.60%.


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

*Last updated: 2026-11-02 by Hustle*
